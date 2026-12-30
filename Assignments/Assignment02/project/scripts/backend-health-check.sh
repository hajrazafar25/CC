#!/usr/bin/env bash

BACKENDS=(
  "web-1 10.0.10.189"
  "web-2 10.0.10.52"
  "web-3 10.0.10.228"
)

LOG_FILE="/var/log/assignment02-backend-health.log"

while true; do
    for entry in "${BACKENDS[@]}"; do
        read -r name ip <<< "$entry"

        if curl -fsS --connect-timeout 3 --max-time 5 \
            "http://$ip/" -o /dev/null; then

            echo "$(date -u '+%Y-%m-%d %H:%M:%S UTC') $name ($ip): HEALTHY" \
                | tee -a "$LOG_FILE"

        else
            echo "$(date -u '+%Y-%m-%d %H:%M:%S UTC') $name ($ip): FAILED" \
                | tee -a "$LOG_FILE"

            logger -p user.warning \
                "Assignment02 backend $name ($ip) health check FAILED"
        fi
    done

    sleep 30
done
