#!/bin/bash

APP_URL="http://localhost:8080"
TOTAL_REQUESTS=50
DELAY_MS=500


for i in $(seq 1 $TOTAL_REQUESTS); do    
    # Отправляем запрос (в фоне для скорости)
    curl -s "${APP_URL}/generate_alerts?type=all" > /dev/null &
    
    # Задержка
    sleep $(echo "scale=3; $DELAY_MS/1000" | bc)
done

wait