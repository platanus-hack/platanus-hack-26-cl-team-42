from pathlib import Path

from conf.settings import *  # noqa: F403
from conf.settings import INSTALLED_APPS as BASE_INSTALLED_APPS

INSTALLED_APPS = [app for app in BASE_INSTALLED_APPS if app != "django_extensions"]
ROOT_URLCONF = "render_urls"
FRONTEND_DIST = Path("/app/frontend")
WHITENOISE_ROOT = FRONTEND_DIST
SESSION_COOKIE_SECURE = True
CSRF_COOKIE_SECURE = True
