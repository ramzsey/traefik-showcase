#!/usr/bin/env bash
# Generate a local CA
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
CERT_DIR="$ROOT/certs"
mkdir -p "$CERT_DIR"

if [[ -f "$CERT_DIR/ca.crt" && -f "$CERT_DIR/edge.crt" && -f "$CERT_DIR/backend.crt" ]]; then
  echo "Certs already exist in $CERT_DIR — delete them first to regenerate."
  exit 0
fi

echo "==> Creating local CA"
openssl genrsa -out "$CERT_DIR/ca.key" 4096
openssl req -x509 -new -nodes -key "$CERT_DIR/ca.key" -sha256 -days 825 \
  -out "$CERT_DIR/ca.crt" -subj "/CN=Traefik Showcase Local CA/O=Traefik Showcase/C=US"

echo "==> Edge certificate (Traefik public TLS)"
openssl genrsa -out "$CERT_DIR/edge.key" 2048
openssl req -new -key "$CERT_DIR/edge.key" -out "$CERT_DIR/edge.csr" \
  -subj "/CN=*.localhost/O=Traefik Showcase/C=US"
cat > "$CERT_DIR/edge.ext" <<'EOF'
subjectAltName=DNS:localhost,DNS:*.localhost,DNS:traefik.localhost,DNS:service1.localhost,DNS:service2.localhost,DNS:service3.localhost
extendedKeyUsage=serverAuth
EOF
openssl x509 -req -in "$CERT_DIR/edge.csr" -CA "$CERT_DIR/ca.crt" -CAkey "$CERT_DIR/ca.key" \
  -CAcreateserial -out "$CERT_DIR/edge.crt" -days 825 -sha256 -extfile "$CERT_DIR/edge.ext"

echo "==> Backend certificate (nginx internal TLS)"
openssl genrsa -out "$CERT_DIR/backend.key" 2048
openssl req -new -key "$CERT_DIR/backend.key" -out "$CERT_DIR/backend.csr" \
  -subj "/CN=backend.internal/O=Traefik Showcase/C=US"
cat > "$CERT_DIR/backend.ext" <<'EOF'
subjectAltName=DNS:service1,DNS:service2,DNS:service3
extendedKeyUsage=serverAuth
EOF
openssl x509 -req -in "$CERT_DIR/backend.csr" -CA "$CERT_DIR/ca.crt" -CAkey "$CERT_DIR/ca.key" \
  -CAcreateserial -out "$CERT_DIR/backend.crt" -days 825 -sha256 -extfile "$CERT_DIR/backend.ext"

chmod 600 "$CERT_DIR"/*.key
chmod 644 "$CERT_DIR"/*.crt
rm -f "$CERT_DIR"/*.csr "$CERT_DIR"/*.ext "$CERT_DIR"/*.srl

echo
echo "Done. Certificates written to $CERT_DIR/"
echo "  ca.crt / ca.key       — local CA"
echo "  edge.crt / edge.key   — Traefik public HTTPS (*.localhost)"
echo "  backend.crt / backend.key — nginx internal HTTPS (service1/2/3)"
