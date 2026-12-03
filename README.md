# Kittygram

[![kittygram_final workflow](https://github.com/Pavel14701/kittygram_final/actions/workflows/main.yml/badge.svg)](https://github.com/Pavel14701/kittygram_final/actions/workflows/main.yml)

Учебный проект [Яндекс Практикума](https://practicum.yandex.com/): «Киттиграм» — социальная сеть для обмена фотографиями любимых питомцев. Финальное задание спринта «Финальный проект: контейнеры и CI/CD для Kittygram».

Проект состоит из трёх частей:
- **backend** — REST API на Django 5.1 / Django REST Framework (приложение `cats`: котики, достижения, пользователи через Djoser, аутентификация по токену);
- **frontend** — SPA на React (CRA), собранный в статику;
- **nginx** (gateway) — раздаёт статику фронтенда и Django (`/static/`, `/media/`), проксирует запросы к API и админке на backend.

## Запуск проекта локально в контейнерах

### 1. Что понадобится

Docker и Docker Compose (v2). Проверить готовность:

```bash
docker --version
docker compose version
```

### 2. Настройте переменные окружения

Все секреты и настройки проект берёт из файла `.env` в корне репозитория (он не хранится в git). Шаблон — [.env.example](.env.example):

```bash
cp .env.example .env
# затем отредактируйте .env: задайте свой POSTGRES_PASSWORD и SECRET_KEY
```

| Переменная | Зачем нужна |
|---|---|
| `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD` | параметры БД PostgreSQL, которую поднимает контейнер `db` |
| `DB_NAME`, `DB_HOST`, `DB_PORT` | как backend находит БД (`DB_HOST=db` — имя сервиса из compose-сети) |
| `SECRET_KEY` | ключ Django для подписи токенов и сессий |
| `ALLOWED_HOSTS` | хосты, с которых Django принимает запросы |
| `DOCKERHUB_USERNAME` | владелец образов в `docker-compose.production.yml` |

### 3. Запуск «как в продакшене» — из готовых образов

`docker-compose.production.yml` **ничего не собирает**: он запускает готовые образы из Docker Hub — ровно так проект разворачивается на сервере (в `infra/`-практике этому соответствует деплой без пересборки).

```bash
docker compose -f docker-compose.production.yml up -d
```

Что произойдёт и почему:
- `db` — поднимется PostgreSQL 16 с healthcheck; данные живут в volume `pg_data`;
- `backend` — дождётся готовности БД (entrypoint-скрипт в `backend/Dockerfile`), применит миграции, соберёт статику (`collectstatic`) и запустит Gunicorn на `0.0.0.0:8000`;
- `frontend` — собранный React-бандл скопирует в общий volume `static` и завершится (это разовая задача);
- `gateway` — nginx отдаст `/static/` и `/media/` из volume'ов, а `/api/` и `/admin/` спроксирует на backend.

Сайт будет доступен на `http://localhost:8080` (порт проброшен на loopback — в проде наружу его открывает host-nginx с HTTPS).

### 4. Запуск «для разработки» — со сборкой из исходников

`docker-compose.yml` собирает образы на месте: удобно, когда меняете код и хотите проверить сборку.

```bash
docker compose up --build
```

Сайт — на `http://localhost:9000` (порт указан в самом файле).

### 5. Создайте суперпользователя

```bash
docker compose -f docker-compose.production.yml exec backend \
  python manage.py createsuperuser
```

Админка: `http://localhost:8080/admin/`, API: `http://localhost:8080/api/`.

## CI/CD

Workflow (`.github/workflows/main.yml`, его копия — `kittygram_workflow.yml` в корне) запускается на каждый пуш в `main`:

1. **tests** — автотесты проекта (`pytest tests/`);
2. **build_and_push_to_docker_hub** — собирает и публикует три образа: `kittygram_backend`, `kittygram_frontend`, `kittygram_gateway`;
3. **deploy** — деплой на сервер (pull-based: сервер сам забирает свежий `main` и перекатывает стек);
4. **send_message** — уведомление об успешном деплое в Telegram.

Для работы workflow в Secrets репозитория должны быть: `DOCKER_USERNAME`, `DOCKER_PASSWORD`, `TELEGRAM_TOKEN`, `TELEGRAM_TO`.

Параметры для чекера — в [tests.yml](tests.yml): там же ссылки на живые инстансы Kittygram и Taski.

## Автотесты

```bash
python -m venv venv && source venv/bin/activate
pip install -r backend/requirements.txt
pytest
```

## Авторы

Шаблон проекта — [yandex-praktikum/kittygram_final](https://github.com/yandex-praktikum/kittygram_final). Реализация и инфраструктура — [Pavel14701](https://github.com/Pavel14701).
