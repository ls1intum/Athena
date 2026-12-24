"""Test the version reported to the Artemis admin health page."""

import os
from unittest import TestCase
from unittest.mock import patch

from fastapi.testclient import TestClient

from assessment_module_manager.endpoints import health_endpoint


class HealthEndpointTest(TestCase):
    def test_build_version(self):
        client = TestClient(health_endpoint.app)
        for build, expected in (("v3.10.0", "v3.10.0"), ("", None)):
            with (
                self.subTest(build=build),
                patch.dict(os.environ, ATHENA_VERSION=build),
                patch.object(health_endpoint, "get_modules", return_value=[]),
            ):
                response = client.get("/health")
                self.assertEqual(response.status_code, 200)
                self.assertEqual(response.json(), {"status": "ok", "modules": {}, "version": expected})
