#!/bin/bash
echo "[*] Target: https://portal.dhrubotara.test/"
echo "[*] Mode: Forcing deprecated TLS 1.1 (--tls-max 1.1)"
echo "------------------------------------------------------------"
curl -sv --max-time 6 --tls-max 1.1 https://portal.dhrubotara.test/ 2>&1 | grep -Ei "Connected to|TLSv1|alert|protocol|error|curl:"
