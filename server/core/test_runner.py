from django.conf import settings
from django.test.runner import DiscoverRunner


class TestRunner(DiscoverRunner):
    """Uses plain static storage, so pages render without running collectstatic first."""

    def setup_test_environment(self, **kwargs):
        super().setup_test_environment(**kwargs)
        settings.STORAGES = {
            **settings.STORAGES,
            "staticfiles": {"BACKEND": "django.contrib.staticfiles.storage.StaticFilesStorage"},
        }
