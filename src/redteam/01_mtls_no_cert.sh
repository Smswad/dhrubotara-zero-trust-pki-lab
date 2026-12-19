#!/bin/bash
echo "[*] Target: https://upload.dhrubotara.test/issuer/"
echo "[*] Mode: Unauthenticated request (NO client certificate)"
echo "------------------------------------------------------------"
curl -sv --max-time 6 https://upload.dhrubotara.test/issuer/ 2>&1 | grep -Ei "Connected to|SSL connection|TLSv1|alert|HTTP/|curl:"
