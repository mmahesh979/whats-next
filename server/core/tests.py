from unittest import mock

from django.db import connection
from django.test import TestCase


class HealthTests(TestCase):
    def test_ok_when_database_reachable(self):
        response = self.client.get("/api/health")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json(), {"status": "ok", "db": True})

    def test_degraded_when_database_unreachable(self):
        with mock.patch.object(connection, "cursor", side_effect=Exception("down")):
            response = self.client.get("/api/health")
        self.assertEqual(response.status_code, 503)
        self.assertEqual(response.json(), {"status": "degraded", "db": False})

    def test_runs_against_test_database(self):
        self.assertEqual(connection.settings_dict["NAME"], "whats_test")


class FunnelApiOnlyTests(TestCase):
    def test_public_request_can_reach_api(self):
        response = self.client.get("/api/health", headers={"X-Forwarded-Proto": "https"})
        self.assertEqual(response.status_code, 200)

    def test_public_request_cannot_reach_admin(self):
        response = self.client.get("/admin/login/", headers={"X-Forwarded-Proto": "https"})
        self.assertEqual(response.status_code, 404)

    def test_public_request_cannot_reach_static(self):
        response = self.client.get("/static/admin/css/base.css", headers={"X-Forwarded-Proto": "https"})
        self.assertEqual(response.status_code, 404)

    def test_any_proxy_header_marks_request_public(self):
        for header in ("X-Forwarded-For", "X-Forwarded-Host", "X-Forwarded-Proto"):
            with self.subTest(header=header):
                response = self.client.get("/admin/login/", headers={header: "x"})
                self.assertEqual(response.status_code, 404)

    def test_tailnet_request_can_reach_admin(self):
        response = self.client.get(
            "/admin/login/",
            headers={"X-Forwarded-Proto": "https", "Tailscale-User-Login": "someone@example.com"},
        )
        self.assertEqual(response.status_code, 200)

    def test_local_request_can_reach_admin(self):
        self.assertEqual(self.client.get("/admin/login/").status_code, 200)


class EnvFileTests(TestCase):
    def test_strips_matching_quotes(self):
        import os
        import tempfile
        from pathlib import Path

        from whatsnext import settings

        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "env"
            path.write_text("WN_TEST_A=\"quoted\"\nWN_TEST_B='single'\nWN_TEST_C=plain\n")
            with mock.patch.dict(os.environ, {"WHATSNEXT_ENV_FILE": str(path)}):
                settings._load_env_file()
                self.assertEqual(
                    [os.environ.pop(k) for k in ("WN_TEST_A", "WN_TEST_B", "WN_TEST_C")],
                    ["quoted", "single", "plain"],
                )
