#!/bin/bash

# Knight-XHTTP - Скрипт установки сервера
# Автоматическое развертывание VLESS + XHTTP на Ubuntu/Debian

set -e

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # Без цвета

# Конфигурация
XRAY_VERSION="latest"
INSTALL_DIR="/usr/local/etc/xray"
CONFIG_FILE="${INSTALL_DIR}/config.json"
SERVICE_FILE="/etc/systemd/system/xray.service"
LOG_DIR="/var/log/xray"

# Вывод цветного сообщения
print_msg() {
    local color=$1
    shift
    echo -e "${color}$@${NC}"
}

# Проверка root прав
check_root() {
    if [[ $EUID -ne 0 ]]; then
        print_msg $RED "Этот скрипт должен быть запущен от root (используйте sudo)"
        exit 1
    fi
}

# Определение ОС
detect_os() {
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        OS=$ID
        VER=$VERSION_ID
    else
        print_msg $RED "Не удалось определить ОС. Поддерживаются: Ubuntu 20.04+, Debian 11+"
        exit 1
    fi

    if [[ "$OS" != "ubuntu" && "$OS" != "debian" ]]; then
        print_msg $RED "Неподдерживаемая ОС: $OS. Используйте Ubuntu или Debian."
        exit 1
    fi

    print_msg $GREEN "Обнаружена ОС: $OS $VER"
}

# Проверка системных требований
check_requirements() {
    print_msg $BLUE "Проверка системных требований..."

    # Проверка CPU
    cpu_cores=$(nproc)
    if [[ $cpu_cores -lt 1 ]]; then
        print_msg $RED "Недостаточно ядер CPU. Минимум: 1"
        exit 1
    fi

    # Проверка RAM
    total_ram=$(free -m | awk '/^Mem:/{print $2}')
    if [[ $total_ram -lt 512 ]]; then
        print_msg $YELLOW "Внимание: RAM меньше 512МБ. Производительность может быть снижена."
    fi

    # Проверка свободного места
    free_space=$(df / | awk 'NR==2 {print $4}')
    if [[ $free_space -lt 1048576 ]]; then  # 1GB в KB
        print_msg $RED "Недостаточно свободного места. Минимум: 1GB"
        exit 1
    fi

    print_msg $GREEN "Проверка системных требований пройдена"
}

# Установка зависимостей
install_dependencies() {
    print_msg $BLUE "Установка зависимостей..."

    apt-get update -qq
    apt-get install -y curl wget unzip tar gzip qrencode jq ufw fail2ban \
        ca-certificates openssl socat cron nginx-light > /dev/null 2>&1

    print_msg $GREEN "Зависимости установлены"
}

# Установка Xray-core
install_xray() {
    print_msg $BLUE "Установка Xray-core..."

    # Скачивание и запуск официального скрипта установки
    bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install

    # Создание директорий
    mkdir -p $INSTALL_DIR
    mkdir -p $LOG_DIR

    # Проверка установки
    if ! command -v xray &> /dev/null; then
        print_msg $RED "Установка Xray завершилась с ошибкой"
        exit 1
    fi

    local version=$(xray version | head -n 1)
    print_msg $GREEN "Xray установлен: $version"
}

# Генерация UUID
generate_uuid() {
    cat /proc/sys/kernel/random/uuid
}

# Генерация случайного short ID (hex, 2-16 символов)
generate_short_id() {
    openssl rand -hex 8
}

# Генерация ключей X25519
generate_x25519_keys() {
    xray x25519
}

# Получение IP сервера
get_server_ip() {
    # Попытка получить публичный IP несколькими способами
    local ip=$(curl -s -4 https://api.ipify.org 2>/dev/null)
    if [[ -z "$ip" ]]; then
        ip=$(curl -s -4 http://ifconfig.me 2>/dev/null)
    fi
    if [[ -z "$ip" ]]; then
        ip=$(wget -qO- -4 http://ipecho.net/plain 2>/dev/null)
    fi
    echo "$ip"
}

# Настройка Xray с VLESS + XHTTP
configure_xray() {
    print_msg $BLUE "Настройка Xray с VLESS + XHTTP..."

    # Генерация учетных данных
    local UUID=$(generate_uuid)
    local SHORT_ID=$(generate_short_id)

    # Генерация пары ключей
    print_msg $YELLOW "Генерация пары ключей X25519..."
    local KEYS=$(generate_x25519_keys)
    local PRIVATE_KEY=$(echo "$KEYS" | grep "Private key:" | awk '{print $3}')
    local PUBLIC_KEY=$(echo "$KEYS" | grep "Public key:" | awk '{print $3}')

    # Получение IP сервера
    local SERVER_IP=$(get_server_ip)

    # Порт сервера
    local PORT=443

    # Цель для маскировки (популярный сайт)
    local DEST_SITE="www.microsoft.com"
    local DEST_PORT=443

    # Создание конфигурации Xray сервера
    cat > $CONFIG_FILE <<EOF
{
  "log": {
    "loglevel": "warning",
    "access": "${LOG_DIR}/access.log",
    "error": "${LOG_DIR}/error.log"
  },
  "inbounds": [
    {
      "port": ${PORT},
      "protocol": "vless",
      "settings": {
        "clients": [
          {
            "id": "${UUID}",
            "flow": ""
          }
        ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "xhttp",
        "security": "reality",
        "realitySettings": {
          "show": false,
          "dest": "${DEST_SITE}:${DEST_PORT}",
          "xver": 0,
          "serverNames": [
            "${DEST_SITE}",
            "microsoft.com"
          ],
          "privateKey": "${PRIVATE_KEY}",
          "shortIds": [
            "${SHORT_ID}",
            ""
          ]
        },
        "xhttpSettings": {
          "mode": "auto",
          "host": "${DEST_SITE}",
          "path": "/",
          "keepAlivePeriod": 300,
          "noGRPCHeader": false
        }
      },
      "sniffing": {
        "enabled": true,
        "destOverride": [
          "http",
          "tls",
          "quic"
        ]
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom",
      "tag": "direct"
    },
    {
      "protocol": "blackhole",
      "tag": "block"
    }
  ],
  "routing": {
    "domainStrategy": "IPIfNonMatch",
    "rules": [
      {
        "type": "field",
        "protocol": ["bittorrent"],
        "outboundTag": "block"
      },
      {
        "type": "field",
        "ip": [
          "geoip:private"
        ],
        "outboundTag": "block"
      }
    ]
  }
}
EOF

    # Сохранение конфигурации клиента (формат Knight-XHTTP)
    local CLIENT_CONFIG="/root/knight-xhttp-client.json"
    cat > $CLIENT_CONFIG <<EOF
{
  "name": "Knight-XHTTP Сервер",
  "server": "${SERVER_IP}",
  "server_port": ${PORT},
  "uuid": "${UUID}",
  "protocol": "vless",
  "network": "xhttp",
  "security": "reality",
  "reality": {
    "public_key": "${PUBLIC_KEY}",
    "short_id": "${SHORT_ID}",
    "server_name": "${DEST_SITE}",
    "fingerprint": "chrome"
  },
  "xhttp": {
    "mode": "auto",
    "host": "${DEST_SITE}",
    "path": "/"
  }
}
EOF

    # Сохранение конфигурации для AmneziaVPN
    local AMNEZIA_CONFIG="/root/amnezia-config.json"
    cat > $AMNEZIA_CONFIG <<EOF
{
  "containers": [
    {
      "container": "amnezia-xray",
      "xrayConfig": {
        "log": {
          "loglevel": "warning"
        },
        "inbounds": [
          {
            "listen": "127.0.0.1",
            "port": 10808,
            "protocol": "socks",
            "settings": {
              "auth": "noauth",
              "udp": true
            }
          }
        ],
        "outbounds": [
          {
            "protocol": "vless",
            "settings": {
              "vnext": [
                {
                  "address": "${SERVER_IP}",
                  "port": ${PORT},
                  "users": [
                    {
                      "id": "${UUID}",
                      "encryption": "none",
                      "flow": ""
                    }
                  ]
                }
              ]
            },
            "streamSettings": {
              "network": "xhttp",
              "security": "reality",
              "realitySettings": {
                "show": false,
                "fingerprint": "chrome",
                "serverName": "${DEST_SITE}",
                "publicKey": "${PUBLIC_KEY}",
                "shortId": "${SHORT_ID}"
              },
              "xhttpSettings": {
                "mode": "auto",
                "host": "${DEST_SITE}",
                "path": "/"
              }
            }
          }
        ]
      }
    }
  ],
  "defaultContainer": "amnezia-xray",
  "description": "Knight-XHTTP конфигурация для AmneziaVPN"
}
EOF

    # Генерация строки подключения
    local CONNECTION_STRING="vless://${UUID}@${SERVER_IP}:${PORT}?encryption=none&security=reality&sni=${DEST_SITE}&fp=chrome&pbk=${PUBLIC_KEY}&sid=${SHORT_ID}&type=xhttp&host=${DEST_SITE}&path=%2F#Knight-XHTTP"

    # Сохранение информации о подключении
    cat > /root/knight-xhttp-info.txt <<EOF
═══════════════════════════════════════════════════════════════
        УСТАНОВКА СЕРВЕРА KNIGHT-XHTTP ЗАВЕРШЕНА
═══════════════════════════════════════════════════════════════

IP Сервера:     ${SERVER_IP}
Порт:           ${PORT}
Протокол:       VLESS + XHTTP + Reality
UUID:           ${UUID}
Публичный ключ: ${PUBLIC_KEY}
Short ID:       ${SHORT_ID}
Имя сервера:    ${DEST_SITE}

═══════════════════════════════════════════════════════════════
                    СТРОКА ПОДКЛЮЧЕНИЯ
═══════════════════════════════════════════════════════════════

${CONNECTION_STRING}

═══════════════════════════════════════════════════════════════

Конфигурация клиента сохранена в: ${CLIENT_CONFIG}
Конфигурация для AmneziaVPN: ${AMNEZIA_CONFIG}

СПОСОБЫ ПОДКЛЮЧЕНИЯ:

1. Knight-XHTTP клиент:
   - Импортируйте строку подключения выше
   - Или используйте файл: ${CLIENT_CONFIG}

2. AmneziaVPN:
   - Импортируйте конфигурацию: ${AMNEZIA_CONFIG}
   - Или используйте строку подключения
   - Или сканируйте QR-код ниже:

EOF

    print_msg $GREEN "Конфигурация Xray создана"

    # Сохранение учетных данных для последующего использования
    echo "UUID=${UUID}" > /root/.knight-xhttp-env
    echo "PUBLIC_KEY=${PUBLIC_KEY}" >> /root/.knight-xhttp-env
    echo "PRIVATE_KEY=${PRIVATE_KEY}" >> /root/.knight-xhttp-env
    echo "SHORT_ID=${SHORT_ID}" >> /root/.knight-xhttp-env
    echo "SERVER_IP=${SERVER_IP}" >> /root/.knight-xhttp-env
    echo "PORT=${PORT}" >> /root/.knight-xhttp-env

    # Экспорт для использования в этом скрипте
    export UUID PUBLIC_KEY PRIVATE_KEY SHORT_ID SERVER_IP PORT CONNECTION_STRING
}

# Настройка systemd сервиса
configure_systemd() {
    print_msg $BLUE "Настройка systemd сервиса..."

    # Сервис должен быть создан скриптом установки, но убедимся что он корректен
    systemctl daemon-reload
    systemctl enable xray
    systemctl restart xray

    # Подождем немного для запуска сервиса
    sleep 2

    # Проверка работы сервиса
    if systemctl is-active --quiet xray; then
        print_msg $GREEN "Сервис Xray запущен"
    else
        print_msg $RED "Сервис Xray не запустился. Проверьте логи: journalctl -u xray -n 50"
        exit 1
    fi
}

# Настройка файрвола
configure_firewall() {
    print_msg $BLUE "Настройка файрвола..."

    # Включение UFW если еще не включен
    if ! ufw status | grep -q "Status: active"; then
        ufw --force enable
    fi

    # Разрешение SSH (предотвращение блокировки)
    ufw allow ssh
    ufw allow 22/tcp

    # Разрешение порта Xray
    ufw allow ${PORT}/tcp

    # Перезагрузка UFW
    ufw --force reload

    print_msg $GREEN "Файрвол настроен"
}

# Оптимизация системы для VPN
optimize_system() {
    print_msg $BLUE "Оптимизация системы для VPN..."

    # BBR congestion control
    if ! grep -q "net.core.default_qdisc=fq" /etc/sysctl.conf; then
        cat >> /etc/sysctl.conf <<EOF

# Оптимизации Knight-XHTTP
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr
net.ipv4.tcp_fastopen=3
net.ipv4.tcp_slow_start_after_idle=0
net.ipv4.tcp_no_metrics_save=1
net.ipv4.ip_forward=1
net.core.rmem_max=134217728
net.core.wmem_max=134217728
net.ipv4.tcp_rmem=4096 87380 67108864
net.ipv4.tcp_wmem=4096 65536 67108864
net.ipv4.tcp_mtu_probing=1
EOF
        sysctl -p > /dev/null 2>&1
    fi

    print_msg $GREEN "Система оптимизирована"
}

# Настройка ротации логов
setup_log_rotation() {
    print_msg $BLUE "Настройка ротации логов..."

    cat > /etc/logrotate.d/xray <<EOF
${LOG_DIR}/*.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    create 0640 nobody nogroup
    sharedscripts
    postrotate
        systemctl reload xray > /dev/null 2>&1 || true
    endscript
}
EOF

    print_msg $GREEN "Ротация логов настроена"
}

# Вывод информации о подключении
display_info() {
    clear
    cat /root/knight-xhttp-info.txt

    # Генерация и вывод QR-кода
    print_msg $BLUE "QR-код для импорта в мобильные приложения:"
    echo ""
    qrencode -t ANSIUTF8 "$CONNECTION_STRING"
    echo ""

    print_msg $GREEN "═══════════════════════════════════════════════════════════════"
    print_msg $YELLOW "Команды управления:"
    print_msg $NC "  - Статус:         systemctl status xray"
    print_msg $NC "  - Логи:           journalctl -u xray -f"
    print_msg $NC "  - Перезапуск:     systemctl restart xray"
    print_msg $NC "  - Остановка:      systemctl stop xray"
    print_msg $GREEN "═══════════════════════════════════════════════════════════════"
    print_msg $YELLOW "Файлы конфигурации:"
    print_msg $NC "  - Сервер:         ${CONFIG_FILE}"
    print_msg $NC "  - Клиент:         /root/knight-xhttp-client.json"
    print_msg $NC "  - AmneziaVPN:     /root/amnezia-config.json"
    print_msg $NC "  - Информация:     /root/knight-xhttp-info.txt"
    print_msg $GREEN "═══════════════════════════════════════════════════════════════"
    print_msg $YELLOW "Следующие шаги:"
    print_msg $NC "  1. Скачайте Knight-XHTTP клиент или AmneziaVPN"
    print_msg $NC "  2. Импортируйте строку подключения или QR-код"
    print_msg $NC "  3. Подключитесь и наслаждайтесь безопасным интернетом!"
    print_msg $GREEN "═══════════════════════════════════════════════════════════════"
}

# Основной процесс установки
main() {
    clear
    print_msg $BLUE "═══════════════════════════════════════════════════════════════"
    print_msg $BLUE "        Скрипт установки сервера Knight-XHTTP"
    print_msg $BLUE "           Протокол VLESS + XHTTP + Reality"
    print_msg $BLUE "═══════════════════════════════════════════════════════════════"
    echo ""

    check_root
    detect_os
    check_requirements

    print_msg $YELLOW "Начинается установка..."
    echo ""

    install_dependencies
    install_xray
    configure_xray
    configure_systemd
    configure_firewall
    optimize_system
    setup_log_rotation

    print_msg $GREEN "Установка успешно завершена!"
    sleep 2

    display_info
}

# Запуск основной функции
main
