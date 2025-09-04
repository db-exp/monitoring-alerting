#!/bin/bash

# Скрипт для генерации конфигурации Alertmanager с подстановкой переменных

CONFIG_TEMPLATE="alertmanager/alertmanager.template.yml"
CONFIG_OUTPUT="alertmanager/alertmanager.yml"

# Проверяем переменные окружения
if [ -z "$TELEGRAM_BOT_TOKEN" ] || [ -z "$TELEGRAM_CHAT_ID" ]; then
    echo "ERROR: TELEGRAM_BOT_TOKEN and TELEGRAM_CHAT_ID must be set"
    exit 1
fi

# Создаем временный конфиг с подстановкой переменных
cat > "$CONFIG_OUTPUT" << EOF
global:
  resolve_timeout: 5m

templates:
  - '/etc/alertmanager/templates/*.tmpl'

route:
  receiver: 'telegram-default'
  
  group_by: ['alertname', 'severity']
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 1h
  
  routes:
    - match:
        severity: critical
        service: app
      receiver: 'telegram-critical'
      group_by: ['alertname']
      group_wait: 10s
      group_interval: 2m
      repeat_interval: 30m
    
    - match:
        severity: warning
        service: app
      receiver: 'telegram-warning'
      group_by: ['alertname']
      group_wait: 30s
      group_interval: 5m
      repeat_interval: 2h

receivers:
  - name: 'telegram-default'
    telegram_configs:
      - api_url: https://api.telegram.org
        bot_token: '$TELEGRAM_BOT_TOKEN'
        chat_id: $TELEGRAM_CHAT_ID
        parse_mode: 'HTML'
        message: '{{ template "telegram.default" . }}'
        send_resolved: true

  - name: 'telegram-critical'
    telegram_configs:
      - api_url: https://api.telegram.org
        bot_token: '$TELEGRAM_BOT_TOKEN'
        chat_id: $TELEGRAM_CHAT_ID
        parse_mode: 'HTML'
        message: '{{ template "telegram.critical" . }}'
        send_resolved: true

  - name: 'telegram-warning'
    telegram_configs:
      - api_url: https://api.telegram.org
        bot_token: '$TELEGRAM_BOT_TOKEN'
        chat_id: $TELEGRAM_CHAT_ID
        parse_mode: 'HTML'
        message: '{{ template "telegram.warning" . }}'
        send_resolved: true
EOF

echo "Configuration generated successfully!"