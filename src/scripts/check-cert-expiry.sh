#!/bin/bash
THRESHOLD_DAYS=30
THRESHOLD_SEC=$((THRESHOLD_DAYS * 86400))

echo "=== Dhrubotara Certificate Expiry Monitor (Threshold: ${THRESHOLD_DAYS} days) ==="
for cert in "$@"; do
    [ -f "$cert" ] || continue
    subj=$(openssl x509 -in "$cert" -noout -subject | sed 's/^subject=//')
    enddate=$(openssl x509 -in "$cert" -noout -enddate | cut -d= -f2)
    end_epoch=$(date -d "$enddate" +%s)
    now_epoch=$(date +%s)
    days_left=$(( (end_epoch - now_epoch) / 86400 ))

    if openssl x509 -in "$cert" -noout -checkend "$THRESHOLD_SEC" >/dev/null 2>&1; then
        echo "[OK]      ${days_left} days left | ${cert} (${subj})"
    else
        echo "[WARNING] EXPIRING SOON (${days_left} days left, expires ${enddate}) | ${cert} (${subj})"
    fi
done
