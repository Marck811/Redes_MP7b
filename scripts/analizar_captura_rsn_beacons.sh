#!/usr/bin/env bash
# ==============================================================================
# analizar_captura_rsn_beacons.sh — Analisis defensivo de capturas Wi-Fi (MP7b)
# Uso: ./analizar_captura_rsn_beacons.sh <captura.pcapng> [BSSID_AUTORIZADO]
# ==============================================================================
set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Uso: $0 <archivo.pcapng> [BSSID_AUTORIZADO]"
    echo "Ejemplo: $0 04_ssid_duplicado.pcapng 02:00:00:00:00:00"
    exit 1
fi

PCAP="$1"
AUTHORIZED_BSSID="${2:-02:00:00:00:00:00}"

if [[ ! -f "$PCAP" ]]; then
    echo "Error: No existe el archivo '$PCAP'."
    exit 1
fi

if ! command -v tshark >/dev/null 2>&1; then
    echo "Error: tshark no esta instalado."
    exit 1
fi

echo "=== Archivo analizado: $PCAP ==="
echo "=== BSSID autorizado de referencia: $AUTHORIZED_BSSID ==="

echo ""
echo "--- 1. Conteo total de balizas (Beacon frames, subtype 8) ---"
tshark -r "$PCAP" -Y "wlan.fc.type_subtype == 0x0008" 2>/dev/null | wc -l

echo ""
echo "--- 2. Anunciantes de SSID, BSSID, canal, intervalo (TU) y RSN Capabilities ---"
tshark -r "$PCAP" -Y "wlan.fc.type_subtype == 0x0008" \
    -T fields \
    -e wlan.bssid \
    -e wlan.ssid \
    -e wlan_radio.channel \
    -e wlan.fixed.beacon \
    -e wlan.rsn.capabilities \
    -e wlan.rsn.capabilities.mfpc \
    -e wlan.rsn.capabilities.mfpr \
    2>/dev/null | sort -u | awk -F'\t' -v auth="$AUTHORIZED_BSSID" '
BEGIN {
    printf "%-19s %-16s %-5s %-8s %-10s %-5s %-5s %s\n",
           "BSSID", "SSID", "CH", "BEACON", "RSN_CAP", "MFPC", "MFPR", "INVENTARIO"
}
{
    estado = (tolower($1) == tolower(auth)) ? "AUTORIZADO" : "NO_INVENTARIADO"
    printf "%-19s %-16s %-5s %-8s %-10s %-5s %-5s %s\n",
           $1, $2, $3, $4, $5, $6, $7, estado
}'

echo ""
echo "--- 3. Interpretacion de capacidades PMF observadas ---"
echo "  * 0x0080 -> MFPC=1, MFPR=0 (PMF opcional / capaz)"
echo "  * 0x00c0 -> MFPC=1, MFPR=1 (PMF obligatorio / requerido - IEEE 802.11w)"

echo ""
echo "--- 4. Tramas de desautenticacion y disociacion registradas ---"
DEAUTH_COUNT=$(tshark -r "$PCAP" -Y "wlan.fc.type_subtype == 0x000c || wlan.fc.type_subtype == 0x000a" 2>/dev/null | wc -l)
echo "Total tramas deauth/disassoc: $DEAUTH_COUNT"
if [[ "$DEAUTH_COUNT" -gt 0 ]]; then
    tshark -r "$PCAP" -Y "wlan.fc.type_subtype == 0x000c || wlan.fc.type_subtype == 0x000a" \
        -T fields -e frame.time_relative -e wlan.sa -e wlan.da -e wlan.bssid -e wlan.fixed.reason_code \
        2>/dev/null | head -n 20
fi
