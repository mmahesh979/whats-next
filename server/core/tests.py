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
