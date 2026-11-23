FROM node:22-alpine AS frontend-build

WORKDIR /src
RUN corepack enable && corepack prepare pnpm@11.1.1 --activate
COPY frontend/package.json frontend/pnpm-lock.yaml frontend/pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile
COPY frontend/ ./
RUN pnpm run build

FROM python:3.13-slim

COPY --from=ghcr.io/astral-sh/uv:0.11.20 /uv /usr/local/bin/uv
ENV PATH="/app/backend/.venv/bin:$PATH" \
    PYTHONPATH="/app/backend/lib:/app/render" \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    DJANGO_SETTINGS_MODULE=render_settings \
    UNCOUPLE_REQUIRE_SECURE=1

RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg gettext \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home app-user

WORKDIR /app/backend
COPY backend/pyproject.toml backend/uv.lock ./
RUN uv sync --locked --no-dev --no-install-project
COPY --chown=app-user:app-user backend/ ./
COPY sample_audios/demo/ /app/sample_audios/demo/
COPY deploy/render/ /app/render/
COPY --from=frontend-build /src/dist /app/frontend/
RUN find . -name .venv -prune -o -name django.po -execdir msgfmt -o django.mo django.po \; \
    && install -d -o app-user -g app-user staticfiles apps/media

USER app-user
EXPOSE 10000
CMD ["/bin/sh", "/app/render/start.sh"]
