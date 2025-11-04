# 🚀 План развертывания TDB Console на VPS

## 📋 Информация о сервере
- **IP**: 84.247.181.82
- **OS**: Linux (20105)
- **User**: root
- **Region**: EU
- **VNC**: Enabled
- **Plan**: Cloud VPS 30 NVMe (200 GB)
- **Applications**: Docker

---

## 📝 План развертывания

### Этап 1: Подготовка проекта (Локально)
### Этап 2: Настройка VPS сервера
### Этап 3: Установка необходимого ПО
### Этап 4: Развертывание приложения
### Этап 5: Настройка Nginx и SSL
### Этап 6: Настройка автозапуска

---

## 🔧 ЭТАП 1: Подготовка проекта (на локальном компьютере)

### 1.1 Создать production build

```bash
cd C:\Users\User\StudioProjects\TDB_console
npm run build
```

### 1.2 Проверить что build создан
- Должна появиться папка `dist/` с файлами

### 1.3 Создать .env для production

Создайте файл `.env.production`:
```env
VITE_GOOGLE_SHEETS_API_KEY=AIzaSyAd4ve2zSkTrTqjymqkatse47QtjQzzlQQ
VITE_GOOGLE_SHEETS_SPREADSHEET_ID=1smqA0JUfpkXuXFS5QBo_wYrL_rqh8NMaiq9pwMbi_lg
VITE_GOOGLE_SHEETS_EXPENSES_SPREADSHEET_ID=1c3iDkYFzG_fJMYmSMoyf8VpyBZ0YkLO5tfh1OW59o3Y
```

### 1.4 Пересобрать с production переменными

```bash
npm run build
```

---

## 🖥️ ЭТАП 2: Подключение к VPS

### 2.1 Подключиться по SSH

```bash
ssh root@84.247.181.82
```

При первом подключении система спросит подтверждение - напишите `yes`

### 2.2 Обновить систему

```bash
apt update && apt upgrade -y
```

---

## 📦 ЭТАП 3: Установка необходимого ПО

### 3.1 Установить Node.js и npm

```bash
# Установка Node.js 20.x
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs

# Проверка версий
node --version
npm --version
```

### 3.2 Установить Nginx

```bash
apt install -y nginx

# Запустить и добавить в автозагрузку
systemctl start nginx
systemctl enable nginx

# Проверить статус
systemctl status nginx
```

### 3.3 Установить Git (если нет)

```bash
apt install -y git
```

### 3.4 Установить PM2 (менеджер процессов)

```bash
npm install -g pm2
```

---

## 🚀 ЭТАП 4: Развертывание приложения

### 4.1 Создать директорию для приложения

```bash
mkdir -p /var/www/tdb-console
cd /var/www/tdb-console
```

### 4.2 Загрузить файлы (Вариант A - через Git)

**На локальном компьютере:**

```bash
cd C:\Users\User\StudioProjects\TDB_console

# Создать git репозиторий (если еще не создан)
git init
git add .
git commit -m "Initial commit"

# Добавить удаленный репозиторий (GitHub/GitLab)
# git remote add origin YOUR_REPO_URL
# git push -u origin main
```

**На VPS:**

```bash
cd /var/www/tdb-console
git clone YOUR_REPO_URL .
```

### 4.2 Загрузить файлы (Вариант B - через SCP)

**На локальном компьютере (PowerShell):**

```powershell
# Загрузить build
scp -r C:\Users\User\StudioProjects\TDB_console\dist\* root@84.247.181.82:/var/www/tdb-console/

# Загрузить package.json и другие файлы
scp C:\Users\User\StudioProjects\TDB_console\package.json root@84.247.181.82:/var/www/tdb-console/
scp C:\Users\User\StudioProjects\TDB_console\.env.production root@84.247.181.82:/var/www/tdb-console/.env
```

### 4.3 Установить зависимости (если нужен сервер)

**На VPS:**

```bash
cd /var/www/tdb-console
npm install --production
```

---

## 🌐 ЭТАП 5: Настройка Nginx

### 5.1 Создать конфигурацию Nginx

```bash
nano /etc/nginx/sites-available/tdb-console
```

Вставьте следующую конфигурацию:

```nginx
server {
    listen 80;
    server_name 84.247.181.82;  # Замените на ваш домен, если есть
    
    root /var/www/tdb-console/dist;
    index index.html;

    # Логи
    access_log /var/log/nginx/tdb-console-access.log;
    error_log /var/log/nginx/tdb-console-error.log;

    # Основная локация для SPA
    location / {
        try_files $uri $uri/ /index.html;
    }

    # Кеширование статических файлов
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # Отключить логирование для favicon и robots
    location = /favicon.ico {
        log_not_found off;
        access_log off;
    }

    location = /robots.txt {
        log_not_found off;
        access_log off;
    }

    # Сжатие
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript 
               application/x-javascript application/xml+rss 
               application/javascript application/json;
}
```

Сохраните: `Ctrl+X`, затем `Y`, затем `Enter`

### 5.2 Активировать конфигурацию

```bash
# Создать символическую ссылку
ln -s /etc/nginx/sites-available/tdb-console /etc/nginx/sites-enabled/

# Удалить дефолтную конфигурацию (если есть)
rm /etc/nginx/sites-enabled/default

# Проверить конфигурацию
nginx -t

# Перезапустить Nginx
systemctl restart nginx
```

### 5.3 Открыть порты в firewall

```bash
# Если используется ufw
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 22/tcp  # SSH
ufw enable
ufw status
```

---

## 🔒 ЭТАП 6: Настройка SSL (HTTPS) - ОПЦИОНАЛЬНО

### 6.1 Установить Certbot

```bash
apt install -y certbot python3-certbot-nginx
```

### 6.2 Получить SSL сертификат

**⚠️ ВАЖНО:** Для этого нужен домен. Если используете только IP, пропустите этот шаг.

```bash
# Замените your-domain.com на ваш домен
certbot --nginx -d your-domain.com
```

Следуйте инструкциям на экране.

### 6.3 Автообновление сертификата

```bash
# Тест автообновления
certbot renew --dry-run
```

---

## 🔄 ЭТАП 7: Проверка и тестирование

### 7.1 Проверить статус Nginx

```bash
systemctl status nginx
```

### 7.2 Проверить логи

```bash
# Логи Nginx
tail -f /var/log/nginx/tdb-console-access.log
tail -f /var/log/nginx/tdb-console-error.log
```

### 7.3 Открыть в браузере

Перейдите по адресу: **http://84.247.181.82**

### 7.4 Проверить что работает:
- ✅ Страница загружается
- ✅ Вход в систему (admin@example.com)
- ✅ Данные из Google Sheets загружаются
- ✅ Dashboard отображает метрики
- ✅ Финансы показывают доходы/расходы
- ✅ Лиды отображаются корректно

---

## 🔧 ЭТАП 8: Обслуживание и обновления

### 8.1 Обновление приложения

**Вариант A - через Git:**

```bash
cd /var/www/tdb-console
git pull origin main
systemctl restart nginx
```

**Вариант B - через SCP:**

```powershell
# На локальном компьютере
npm run build
scp -r C:\Users\User\StudioProjects\TDB_console\dist\* root@84.247.181.82:/var/www/tdb-console/dist/
```

```bash
# На VPS
systemctl restart nginx
```

### 8.2 Просмотр логов

```bash
# Nginx логи
tail -f /var/log/nginx/tdb-console-error.log

# Системные логи
journalctl -xe
```

### 8.3 Перезапуск сервисов

```bash
systemctl restart nginx
```

---

## 🐛 Устранение неполадок

### Проблема: Страница не загружается

```bash
# Проверить статус Nginx
systemctl status nginx

# Проверить конфигурацию
nginx -t

# Проверить что файлы на месте
ls -la /var/www/tdb-console/dist/

# Проверить права доступа
chmod -R 755 /var/www/tdb-console/dist/
```

### Проблема: Ошибка 502 Bad Gateway

```bash
# Проверить логи
tail -f /var/log/nginx/tdb-console-error.log

# Перезапустить Nginx
systemctl restart nginx
```

### Проблема: CSS/JS не загружаются

```bash
# Проверить права
chmod -R 755 /var/www/tdb-console/dist/

# Проверить MIME types в Nginx
cat /etc/nginx/mime.types
```

---

## 📊 Мониторинг

### Установить мониторинг (опционально)

```bash
# Установить htop для мониторинга ресурсов
apt install -y htop

# Запустить
htop
```

### Проверка использования диска

```bash
df -h
du -sh /var/www/tdb-console/
```

### Проверка использования памяти

```bash
free -h
```

---

## 🔐 Безопасность

### 1. Настроить SSH ключи (вместо пароля)

**На локальном компьютере:**

```powershell
ssh-keygen -t rsa -b 4096
ssh-copy-id root@84.247.181.82
```

### 2. Отключить вход по паролю

```bash
nano /etc/ssh/sshd_config

# Изменить:
PasswordAuthentication no

# Перезапустить SSH
systemctl restart sshd
```

### 3. Настроить fail2ban

```bash
apt install -y fail2ban
systemctl enable fail2ban
systemctl start fail2ban
```

---

## 📝 Чек-лист развертывания

- [ ] Создан production build локально
- [ ] Подключение к VPS по SSH работает
- [ ] Система обновлена (apt update && upgrade)
- [ ] Node.js установлен
- [ ] Nginx установлен и запущен
- [ ] Файлы загружены на VPS
- [ ] Nginx сконфигурирован
- [ ] Firewall настроен
- [ ] Приложение открывается в браузере
- [ ] Google Sheets API работает
- [ ] SSL сертификат установлен (если нужен)
- [ ] Резервное копирование настроено

---

## 🎯 Быстрый старт (копировать построчно)

```bash
# 1. Подключиться к VPS
ssh root@84.247.181.82

# 2. Обновить систему
apt update && apt upgrade -y

# 3. Установить Node.js
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs

# 4. Установить Nginx
apt install -y nginx
systemctl start nginx
systemctl enable nginx

# 5. Создать директорию
mkdir -p /var/www/tdb-console/dist

# 6. Выйти и загрузить файлы (на локальной машине)
exit
```

```powershell
# На Windows (PowerShell)
cd C:\Users\User\StudioProjects\TDB_console
npm run build
scp -r dist/* root@84.247.181.82:/var/www/tdb-console/dist/
```

```bash
# Вернуться на VPS
ssh root@84.247.181.82

# 7. Настроить Nginx (скопировать конфигурацию выше)
nano /etc/nginx/sites-available/tdb-console
ln -s /etc/nginx/sites-available/tdb-console /etc/nginx/sites-enabled/
rm /etc/nginx/sites-enabled/default
nginx -t
systemctl restart nginx

# 8. Открыть браузер: http://84.247.181.82
```

---

## 📞 Поддержка

Если возникнут проблемы:
1. Проверьте логи: `tail -f /var/log/nginx/tdb-console-error.log`
2. Проверьте статус: `systemctl status nginx`
3. Проверьте файлы: `ls -la /var/www/tdb-console/dist/`

**Удачи с развертыванием! 🚀**

