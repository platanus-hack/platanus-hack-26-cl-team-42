from django.conf import settings
from django.http import FileResponse
from django.urls import re_path
from django.views.decorators.http import require_safe

from conf.urls import urlpatterns as backend_urlpatterns


@require_safe
def frontend(request):
    return FileResponse((settings.FRONTEND_DIST / "index.html").open("rb"))


urlpatterns = [
    *backend_urlpatterns,
    # Leave backend and missing Vite asset URLs to Django's normal 404 handling.
    re_path(r"^(?!(?:-|assets)(?:/|$)).*$", frontend),
]
