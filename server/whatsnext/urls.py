from django.contrib import admin
from django.urls import path

from core.views import health

# Only /api/ is exposed publicly (Tailscale Funnel). /admin/ is reachable on the tailnet only.
urlpatterns = [
    path("api/health", health, name="health"),
    path("admin/", admin.site.urls),
]
