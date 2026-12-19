#!/usr/bin/env bash
# ==============================================================================
# levantar_ap_fisico_defensivo.sh — Arranca AP legitimo o seguro sobre wlan0
# Uso: sudo ./levantar_ap_fisico_defensivo.sh [legitimo|seguro] [ruta_conf]
# ==============================================================================
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
    echo "Ejecute este script con sudo."
    exit 1
fi

MODO="${1:-legitimo}"
IFACE="${IFACE:-wlan0}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

case "$MODO" in
    legitimo)
        CONF="${2:-$REPO_ROOT/configs/hostapd/hostapd-legitimo-real.conf}"
        ;;
    seguro)
        CONF="${2:-$REPO_ROOT/configs/hostapd/hostapd-seguro-real.conf}"
        ;;
    *)
        echo "Modo no valido: $MODO. Use 'legitimo' o 'seguro'."
        exit 1
        ;;
esac

if [[ ! -f "$CONF" ]]; then
    echo "Error: No se encontro la configuracion $CONF"
    exit 1
fi

if grep -q "<REEMPLAZAR_SECRETO_RADIUS>" "$CONF"; then
    echo "Error: Reemplace <REEMPLAZAR_SECRETO_RADIUS> en una copia local antes de iniciar hostapd."
    exit 1
fi

echo "[1/5] Descargando mac80211_hwsim si esta cargado..."
modprobe -r mac80211_hwsim 2>/dev/null || true

echo "[2/5] Liberando $IFACE de NetworkManager..."
nmcli device disconnect "$IFACE" 2>/dev/null || true
nmcli device set "$IFACE" managed no
rfkill unblock wifi

echo "[3/5] Asignando IP 10.77.0.1/24 a $IFACE..."
ip addr flush dev "$IFACE"
ip addr add 10.77.0.1/24 dev "$IFACE"

echo "[4/5] Iniciando dnsmasq en modo DHCP (10.77.0.10-10.77.0.50)..."
pkill -f "dnsmasq -i ${IFACE}" 2>/dev/null || true
dnsmasq -i "$IFACE" --port=0 --dhcp-range=10.77.0.10,10.77.0.50,12h --no-daemon &
DNSMASQ_PID=$!

cleanup() {
    echo ""
    echo "Deteniendo dnsmasq (PID $DNSMASQ_PID)..."
    kill "$DNSMASQ_PID" 2>/dev/null || true
}
trap cleanup EXIT

echo "[5/5] Iniciando hostapd ($MODO) con $CONF..."
echo "Asegurese de tener FreeRADIUS activo: sudo docker exec -it mp7b-radius freeradius -X"
hostapd "$CONF"
