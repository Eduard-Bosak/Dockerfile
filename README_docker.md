# Докеризация минимального Node.js приложения

## Как это устроено
- `server.js` — простой HTTP‑сервер без зависимостей. Слушает `PORT` (по умолчанию 3000), отвечает на `/` и `/health`.
- `Dockerfile` — базовый одностадийный образ.
- `Dockerfile.multistage` — оптимизированная сборка (пример для проектов с шагом `npm run build`).
- `.dockerignore` — исключает лишние файлы из контекста сборки.

## Сборка и запуск (Windows PowerShell)
```powershell
# 1) Сборка образа
docker build -t my-node-app .

# 2) Запуск контейнера
#    Пробрасываем порт 3000 наружу и задаём переменную окружения
docker run -d -p 3000:3000 --name my-node-app -e NODE_ENV=production my-node-app

# 3) Проверка
#    Откройте http://localhost:3000 или endpoint здоровья:
#    http://localhost:3000/health

# 4) Просмотр логов
docker logs -f my-node-app

# 5) Остановка и удаление
docker stop my-node-app
docker rm my-node-app
```

## Multi‑stage вариант
Если у вас есть команда `npm run build`, можно использовать `Dockerfile.multistage`:
```powershell
# Сборка с альтернативным Dockerfile
docker build -f Dockerfile.multistage -t my-node-app:optimized .

# Запуск
docker run -d -p 3000:3000 --name my-node-app-optimized my-node-app:optimized
```

## Частые вопросы
- Приложение не доступно по порту: убедитесь, что слушаете `0.0.0.0` внутри контейнера (в шаблоне это так) и что порт проброшен `-p 3000:3000`.
- Нет package-lock.json: он уже добавлен минимальный, поэтому `npm ci` отработает.
- Нужен другой порт: запустите с `-e PORT=8080` и поменяйте проброс на `-p 8080:8080`.

*** Конец. Удачной сборки! ***

## Автотест (K1–K3)
Чтобы быстро подтвердить выполнение задания и получить логи:

```powershell
# запуск автотеста
./test.ps1

# удалить образ(ы) после теста
./test.ps1 -CleanImages
```
