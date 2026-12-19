#!/usr/bin/env bash
# ==============================================================================
# exportar_certs_movil.sh — Prepara CA (.crt) y certificado cliente (.p12)
# para instalacion en dispositivo movil fisico (MP7b).
# ==============================================================================
set -euo pipefail

CERT_DIR="${1:-$HOME/MP7b/certs}"
OUT_DIR="${2:-$HOME/MP7b/telefono}"

for f in "$CERT_DIR/ca.pem" "$CERT_DIR/cliente.pem" "$CERT_DIR/cliente.key"; do
    if [[ ! -f "$f" ]]; then
        echo "Error: Falta el archivo requerido: $f"
        exit 1
    fi
done

mkdir -p "$OUT_DIR"
cp "$CERT_DIR/ca.pem" "$OUT_DIR/CA-MP7b-Local.crt"

echo "Exportando paquete PKCS#12 para Android/iOS (se solicitara contraseña de exportacion)..."
openssl pkcs12 -legacy -export \
    -inkey "$CERT_DIR/cliente.key" \
    -in "$CERT_DIR/cliente.pem" \
    -certfile "$CERT_DIR/ca.pem" \
    -out "$OUT_DIR/estudiante-mp7b.p12"

echo ""
echo "Archivos generados en $OUT_DIR:"
ls -lh "$OUT_DIR/CA-MP7b-Local.crt" "$OUT_DIR/estudiante-mp7b.p12"
