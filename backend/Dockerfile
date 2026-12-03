FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

RUN pip install --no-cache-dir gunicorn==23.0.0

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY docker-entrypoint.sh .
COPY manage.py .
COPY kittygram_backend ./kittygram_backend
COPY cats ./cats

RUN chmod +x docker-entrypoint.sh \
    && mkdir -p /app/static /app/media

ENTRYPOINT ["./docker-entrypoint.sh"]
