from django.http import HttpResponseNotFound

# Tailscale Serve adds identity headers to requests from tailnet users and strips any copies a client sends.
# Funnel (public internet) requests never carry them. https://tailscale.com/kb/1312/serve#identity-headers
TAILNET_IDENTITY_HEADER = "Tailscale-User-Login"
# Any of these means the request was proxied (by Tailscale), not made directly to gunicorn.
PROXY_HEADERS = ("X-Forwarded-For", "X-Forwarded-Host", "X-Forwarded-Proto")


class FunnelApiOnlyMiddleware:
    """Serve only /api/ to the public, even if Tailscale is misconfigured to expose more.

    Requests that came through Tailscale (any X-Forwarded-* header) must carry a tailnet identity
    to reach anything else, such as /admin/. Direct local requests to gunicorn are unaffected.
    """

    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        via_tailscale = any(h in request.headers for h in PROXY_HEADERS)
        from_tailnet = TAILNET_IDENTITY_HEADER in request.headers
        if via_tailscale and not from_tailnet and not request.path.startswith("/api/"):
            return HttpResponseNotFound()
        return self.get_response(request)
