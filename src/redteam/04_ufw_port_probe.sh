#!/bin/bash
echo "[*] Probing restricted ports protected by UFW default-deny..."
echo "------------------------------------------------------------"
for target in "10.10.15.10:8085:Verifier-Backend" "10.10.15.10:8086:Issuer-Backend" "10.10.15.10:3306:Database-Port" "10.10.15.11:443:IssuingCA-HTTPS"; do
  IFS=":" read -r host port label <<< "$target"
  if timeout 2 bash -c "</dev/tcp/$host/$port" 2>/dev/null; then
    echo "[OPEN]    $host:$port ($label)"
  else
    echo "[BLOCKED] $host:$port ($label) — Dropped/Refused by UFW"
  fi
done
