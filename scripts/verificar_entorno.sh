#!/usr/bin/env bash
# ==============================================================================
# verificar_entorno.sh — Diagnostico de infraestructura defensiva MP7b
# ==============================================================================
set -euo pipefail

RADIUS_CONTAINER="${RADIUS_CONTAINER:-mp7b-radius}"
RADIUS_IP="${RADIUS_IP:-172.28.50.10}"

echo "=== 1. Interfaces inalambricas (iw dev) ==="
iw dev || true

echo ""
echo "=== 2. Modos y combinaciones soportadas (iw list) ==="
iw list | grep -i -A 10 "Supported interface modes" || true
iw list | grep -A 8 "valid interface combinations" || echo "(Sin combinaciones multi-AP reportadas por el driver)"

echo ""
echo "=== 3. Estado del contenedor FreeRADIUS ($RADIUS_CONTAINER) ==="
if command -v docker >/dev/null 2>&1; then
    docker ps -a --filter "name=${RADIUS_CONTAINER}" --format "table {{.Names}}\t{{.Status}}\t{{.Networks}}" || true
else
    echo "Docker no disponible en PATH."
fi

echo ""
echo "=== 4. Conectividad hacia FreeRADIUS ($RADIUS_IP) ==="
ping -c 3 -W 2 "$RADIUS_IP" || echo "ADVERTENCIA: No hay respuesta ICMP desde $RADIUS_IP"

echo ""
echo "=== 5. Estado de NetworkManager ==="
nmcli device status 2>/dev/null || true
