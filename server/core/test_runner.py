from django.test.runner import DiscoverRunner
from django.test.utils import override_settings


class TestRunner(DiscoverRunner):
    """Uses plain static storage, so pages render without running collectstatic first."""

    def setup_test_environment(self, **kwargs):
        super().setup_test_environment(**kwargs)
        from django.conf import settings

        self._storages = override_settings(
            STORAGES={
                **settings.STORAGES,
                "staticfiles": {"BACKEND": "django.contrib.staticfiles.storage.StaticFilesStorage"},
            }
        )
        self._storages.enable()

    def teardown_test_environment(self, **kwargs):
        self._storages.disable()
        super().teardown_test_environment(**kwargs)
