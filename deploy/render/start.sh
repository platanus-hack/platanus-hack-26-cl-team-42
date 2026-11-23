#!/bin/sh
set -eu

: "${DJANGO_DATABASE_URL:?Set DJANGO_DATABASE_URL to the Render Postgres internal URL}"
if [ -n "${RENDER_EXTERNAL_HOSTNAME:-}" ]; then
    export DJANGO_ALLOWED_HOSTS="${DJANGO_ALLOWED_HOSTS:-$RENDER_EXTERNAL_HOSTNAME}"
    export DJANGO_FRONTEND_URL="${DJANGO_FRONTEND_URL:-https://$RENDER_EXTERNAL_HOSTNAME}"
    export DJANGO_CSRF_TRUSTED_ORIGINS="${DJANGO_CSRF_TRUSTED_ORIGINS:-$DJANGO_FRONTEND_URL}"
fi

python manage.py migrate --noinput
python manage.py collectstatic --noinput

if [ -n "${DEMO_SEED_PASSWORD:-}" ]; then
    python manage.py load_deploy_demo --password "$DEMO_SEED_PASSWORD" >/dev/null
    unset DEMO_SEED_PASSWORD
fi

exec gunicorn wsgi:application --bind "0.0.0.0:${PORT:-10000}" --workers 1 --timeout 120
