# Настройка переменных окружения

## Быстрая настройка

Создайте файл `.env.local` в корне проекта и добавьте следующие переменные:

```env
# Google Sheets API Configuration
VITE_GOOGLE_SHEETS_API_KEY=ваш_api_ключ_здесь

# ID вашей таблицы из Google Drive
VITE_GOOGLE_SHEETS_SPREADSHEET_ID=1eOJibTCcoA03u670ixCL6mDUZ7jlSvos

# Опционально: Webhooks для n8n
VITE_N8N_WEBHOOK_URL=

# Опционально: Stripe для приема платежей
VITE_STRIPE_PUBLIC_KEY=

# Опционально: PayPal
VITE_PAYPAL_CLIENT_ID=
```

## Получение Google Sheets API ключа

### Шаг 1: Создание проекта в Google Cloud
1. Перейдите: https://console.developers.google.com/
2. Создайте новый проект или выберите существующий
3. Включите "Google Sheets API" в библиотеке API

### Шаг 2: Создание API ключа
1. Перейдите в "APIs & Services" → "Credentials"
2. Нажмите "Create Credentials" → "API Key"
3. Скопируйте созданный API ключ
4. Вставьте его в `.env.local` как `VITE_GOOGLE_SHEETS_API_KEY`

### Шаг 3: Настройка доступа к таблицам
1. Откройте таблицу: https://drive.google.com/drive/folders/1eOJibTCcoA03u670ixCL6mDUZ7jlSvos
2. Нажмите "Share" → "Anyone with the link can view"
3. Убедитесь, что таблицы "TDB_Cust" и "TDB. Exp_Pavel" доступны

## Структура таблиц

### TDB_Cust (Лиды)
```
Имя | Email | Телефон | Компания | Должность | Источник | Статус | Бюджет | Валюта | Дата создания | Заметки
```

### TDB. Exp_Pavel (Расходы)
```
Тип | Категория | Сумма | Валюта | Описание | Дата
```

## Перезапуск приложения

После создания `.env.local`:
```bash
# Остановите сервер (Ctrl+C)
npm run dev
```

## Проверка работы

1. Откройте приложение: http://localhost:3000
2. Войдите: admin@example.com / password
3. Проверьте разделы "Лиды" и "Финансы"
4. Данные должны загружаться из Google Sheets

## Без API ключа

Приложение работает с mock-данными, если API ключ не настроен.

