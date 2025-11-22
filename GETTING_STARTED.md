# Getting Started with Knight-XHTTP

## 🚀 Первые шаги

Проект Knight-XHTTP полностью готов к использованию! Вот что нужно сделать дальше.

## 📤 Загрузка в GitHub

Код уже находится в репозитории: https://github.com/Salamander5876/Knight-XHTTP

Если нужно обновить файлы:

```bash
cd "c:\Users\Vovan\OneDrive\Рабочий стол\Knight-XHTTP"

# Инициализация git (если еще не сделано)
git init
git remote add origin https://github.com/Salamander5876/Knight-XHTTP.git

# Добавление всех файлов
git add .

# Коммит
git commit -m "Initial release: Knight-XHTTP VPN solution

- Server automated installation script
- Desktop client with Wails v2 + Svelte
- VLESS + XHTTP + Reality protocol
- Complete documentation
- Ready for testing"

# Push в GitHub
git branch -M main
git push -u origin main
```

## 🧪 Тестирование на VPS

### Шаг 1: Подготовка VPS

Вам понадобится VPS с:
- Ubuntu 20.04+ или Debian 11+
- Минимум 512MB RAM
- Root доступ

Рекомендуемые провайдеры:
- [Vultr](https://vultr.com) - $5/месяц
- [DigitalOcean](https://digitalocean.com) - $6/месяц
- [Linode](https://linode.com) - $5/месяц

### Шаг 2: Установка сервера

```bash
# Подключитесь к VPS
ssh root@YOUR_VPS_IP

# Скачайте и запустите установочный скрипт
wget -O install.sh https://raw.githubusercontent.com/Salamander5876/Knight-XHTTP/main/server/scripts/install.sh
chmod +x install.sh
sudo ./install.sh
```

### Шаг 3: Сохраните данные подключения

После установки вы увидите:
```
═══════════════════════════════════════════
     KNIGHT-XHTTP SERVER INSTALLATION COMPLETE
═══════════════════════════════════════════

Server IP:      1.2.3.4
Port:           443
Protocol:       VLESS + XHTTP + Reality
UUID:           xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
Public Key:     xxxxxxxxxxxxxxxxxxxxxxxxxxxx
Short ID:       xxxxxxxxxxxxxxxx
Server Name:    www.microsoft.com

═══════════════════════════════════════════
              CONNECTION STRING
═══════════════════════════════════════════

vless://UUID@IP:443?...

[QR CODE]
```

**ВАЖНО**: Скопируйте connection string - он понадобится для клиента!

### Шаг 4: Проверка работы сервера

```bash
# Проверьте статус
sudo systemctl status xray

# Должно быть: Active: active (running)

# Просмотр логов
sudo journalctl -u xray -f
```

## 💻 Тестирование клиента (Dev mode)

### Подготовка окружения

1. **Установите Go 1.21+**:
   - Скачайте с https://go.dev/dl/
   - Или через chocolatey: `choco install golang`

2. **Установите Node.js 18+**:
   - Скачайте с https://nodejs.org/
   - Или через chocolatey: `choco install nodejs`

3. **Установите Wails CLI**:
```bash
go install github.com/wailsapp/wails/v2/cmd/wails@latest
```

4. **Для Windows также нужен WebView2**:
   - Обычно уже установлен в Windows 10/11
   - Если нет: https://go.microsoft.com/fwlink/p/?LinkId=2124703

### Запуск клиента

```bash
# Перейдите в директорию клиента
cd client

# Установите зависимости Go
go mod download

# Установите зависимости frontend
cd frontend
npm install
cd ..

# Запустите в dev режиме
wails dev
```

Это откроет окно приложения с hot-reload.

### Первое подключение

1. В приложении перейдите на вкладку **Profiles**
2. Нажмите **Add Profile**
3. Вставьте connection string с вашего сервера
4. Нажмите **Import**
5. Перейдите на **Connection**
6. Выберите профиль и нажмите **Connect**

**Примечание**: В dev режиме реальное подключение может не работать, т.к. требуется бинарник Xray. Для полного тестирования нужно собрать production версию.

## 🏗️ Сборка production версии

```bash
cd client

# Сборка для текущей платформы
wails build

# Бинарник будет в client/build/bin/
```

Для сборки всех платформ см. [DEVELOPMENT.md](DEVELOPMENT.md).

## 📋 Чек-лист первого запуска

### Сервер
- [ ] VPS создан и доступен
- [ ] install.sh успешно выполнен
- [ ] Xray service запущен
- [ ] Connection string сохранен
- [ ] Firewall настроен (порт 443 открыт)

### Клиент (dev)
- [ ] Go 1.21+ установлен
- [ ] Node.js 18+ установлен
- [ ] Wails CLI установлен
- [ ] Зависимости установлены
- [ ] `wails dev` запускается
- [ ] UI отображается корректно

### Подключение
- [ ] Профиль импортирован
- [ ] Можно выбрать профиль
- [ ] Кнопка Connect работает
- [ ] Статус отображается

## 🐛 Если что-то не работает

### Проблемы с сервером

**Xray не запускается**:
```bash
# Проверьте логи
sudo journalctl -u xray -n 50

# Проверьте конфигурацию
xray run -test -c /usr/local/etc/xray/config.json
```

**Порт занят**:
```bash
# Проверьте что использует порт 443
sudo lsof -i :443

# Остановите конфликтующий сервис (например nginx)
sudo systemctl stop nginx
sudo systemctl disable nginx
```

### Проблемы с клиентом

**`wails: command not found`**:
```bash
# Добавьте Go bin в PATH
# Windows:
set PATH=%PATH%;%USERPROFILE%\go\bin

# Linux/macOS:
export PATH=$PATH:$(go env GOPATH)/bin
```

**WebView2 не найден (Windows)**:
- Скачайте: https://go.microsoft.com/fwlink/p/?LinkId=2124703
- Установите

**Frontend не собирается**:
```bash
cd client/frontend
rm -rf node_modules package-lock.json
npm install
```

## 📚 Следующие шаги

1. **Протестируйте базовые функции**:
   - Импорт конфигурации
   - Подключение
   - Просмотр статистики

2. **Проверьте работу VPN**:
   - Откройте https://whoer.net
   - IP должен измениться на IP вашего VPS

3. **Тестирование продвинутых функций**:
   - Множественные профили
   - Настройки (Kill Switch, Auto-connect)
   - Split Tunneling (если реализовано)

4. **Соберите production версию**:
   - См. [DEVELOPMENT.md](DEVELOPMENT.md)
   - Протестируйте на чистой системе

5. **Создайте Release на GitHub**:
   - Соберите для всех платформ
   - Создайте tag: `git tag v1.0.0`
   - Push tag: `git push origin v1.0.0`
   - Создайте Release и загрузите бинарники

## 🎯 Готовность к production

Перед публичным релизом:

- [ ] Все файлы загружены на GitHub
- [ ] README.md актуален
- [ ] Документация полная
- [ ] Серверные скрипты протестированы
- [ ] Клиент собирается для всех платформ
- [ ] E2E тестирование пройдено
- [ ] Создан первый Release

## 💬 Получение помощи

- **Документация**: [Полная документация](docs/)
- **Issues**: https://github.com/Salamander5876/Knight-XHTTP/issues
- **Discussions**: https://github.com/Salamander5876/Knight-XHTTP/discussions

## 🎉 Успехов!

Проект полностью готов к использованию. Удачи в тестировании и развертывании!

---

**Полезные ссылки**:
- [Быстрый старт](QUICKSTART.md)
- [Руководство разработчика](DEVELOPMENT.md)
- [Развертывание в production](DEPLOYMENT-GUIDE.md)
- [Детали реализации](PROJECT_SUMMARY.md)
