#!/usr/bin/env bash
set -euo pipefail

TMP_CRL="/tmp/issuing-ca.crl.new"
DEST_CRL="/opt/dhrubotara/tls/issuing-ca.crl"

curl -fsSL http://crl.dhrubotara.test/issuing-ca.crl -o "$TMP_CRL"
openssl crl -in "$TMP_CRL" -noout >/dev/null
mv "$TMP_CRL" "$DEST_CRL"
chmod 644 "$DEST_CRL"
systemctl reload apache2

echo "[OK] CRL synced and Apache reloaded."
openssl crl -in "$DEST_CRL" -noout -text | grep -E "Last Update|Next Update|Revoked Certificates|Serial Number|CRL Reason" -A1 || true
