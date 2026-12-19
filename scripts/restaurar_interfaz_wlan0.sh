#!/usr/bin/env bash
# ==============================================================================
# restaurar_interfaz_wlan0.sh — Cierra el laboratorio fisico y restaura Wi-Fi
# Uso: sudo ./restaurar_interfaz_wlan0.sh [NOMBRE_CONEXION_NMCLI]
# ==============================================================================
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
    echo "Ejecute este script con sudo."
    exit 1
fi

IFACE="${IFACE:-wlan0}"
CONN_NAME="${1:-}"

echo "[1/4] Deteniendo procesos residuales de dnsmasq..."
pkill dnsmasq 2>/dev/null || true

echo "[2/4] Limpiando direccionamiento temporal de $IFACE..."
ip addr flush dev "$IFACE" || true

echo "[3/4] Devolviendo $IFACE a NetworkManager..."
nmcli device set "$IFACE" managed yes
nmcli device wifi rescan || true

if [[ -n "$CONN_NAME" ]]; then
    echo "[4/4] Reconectando a '$CONN_NAME'..."
    nmcli connection up "$CONN_NAME" || true
else
    echo "[4/4] Estado actual de dispositivos:"
    nmcli device status
fi
