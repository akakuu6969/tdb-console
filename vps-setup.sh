#!/bin/bash

# TDB Console VPS Setup Script
# Выполнить на VPS сервере

set -e

echo "=== ЭТАП 2: Настройка VPS ==="

# 2.1 Обновление системы
echo "=== 2.1: Обновление системы ==="
sudo apt update
sudo apt upgrade -y

# 2.2 Установка Nginx
echo "=== 2.2: Установка Nginx ==="
sudo apt install -y nginx
sudo systemctl start nginx
sudo systemctl enable nginx
echo "Nginx установлен и запущен"

# 2.3 Установка Certbot для SSL
echo "=== 2.3: Установка Certbot ==="
sudo apt install -y certbot python3-certbot-nginx
echo "Certbot установлен"

# 2.4 Настройка Firewall
echo "=== 2.4: Настройка Firewall ==="
sudo ufw allow 'Nginx Full'
sudo ufw allow OpenSSH
sudo ufw --force enable
echo "Firewall настроен"

# 2.5 Создание директории для приложения
echo "=== 2.5: Создание директории ==="
sudo mkdir -p /var/www/tdb-console
sudo chown -R $USER:$USER /var/www/tdb-console
echo "Директория создана: /var/www/tdb-console"

echo ""
echo "=== ЭТАП 2 ЗАВЕРШЕН ==="
echo "Следующий шаг: Загрузить файлы на сервер"
echo ""
echo "Команда для загрузки с вашего ПК:"
echo "scp tdb-console-dist.zip user@YOUR_VPS_IP:/var/www/tdb-console/"

