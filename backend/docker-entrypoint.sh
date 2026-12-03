#!/bin/sh
set -e

echo "Waiting for postgres..."
until python -c "
import os, sys
import psycopg2
try:
    psycopg2.connect(
        host=os.getenv('DB_HOST', 'db'),
        port=os.getenv('DB_PORT', '5432'),
        dbname=os.getenv('POSTGRES_DB', os.getenv('DB_NAME', 'kittygram')),
        user=os.getenv('POSTGRES_USER', 'kittygram_user'),
        password=os.getenv('POSTGRES_PASSWORD', 'kittygram_password'),
    )
except Exception:
    sys.exit(1)
sys.exit(0)
"; do
  sleep 1
done
echo "Postgres is up."

python manage.py migrate --noinput
python manage.py collectstatic --noinput

exec gunicorn kittygram_backend.wsgi:application \
    --bind 0.0.0.0:8000 \
    --workers 3
