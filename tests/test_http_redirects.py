import contextlib
import io
import json
import os
import runpy
import threading
import unittest
from http.client import HTTPMessage
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
from urllib.request import HTTPSHandler
from urllib.response import addinfourl


ROOT = Path(__file__).resolve().parents[1]
TOKEN = "synthetic-redirect-regression-token"
REDIRECT_CODES = (301, 302, 303, 307, 308)

helper = SimpleNamespace(**runpy.run_path(str(ROOT / "omarchy-homeassistant-ac")))
logger = SimpleNamespace(**runpy.run_path(str(ROOT / "remote-history-logger.py")))


class RecordingHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.respond()

    def do_POST(self):
        self.respond()

    def respond(self):
        body = self.rfile.read(int(self.headers.get("Content-Length", "0")))
        self.server.requests.append({
            "method": self.command,
            "path": self.path,
            "authorization": self.headers.get("Authorization"),
            "content_type": self.headers.get("Content-Type"),
            "body": body,
        })
        self.send_response(self.server.status)
        if self.server.location is not None:
            self.send_header("Location", self.server.location)
        payload = self.server.payload
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

    def log_message(self, *_args):
        pass


class AuthenticatedRequestTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        # Ignore workstation proxy settings only inside this test process.
        proxy_env = patch.dict(os.environ, {"no_proxy": "*", "NO_PROXY": "*"})
        proxy_env.start()
        cls.addClassCleanup(proxy_env.stop)
        cls.servers = []
        for _ in range(2):
            server = ThreadingHTTPServer(("127.0.0.1", 0), RecordingHandler)
            cls.addClassCleanup(server.server_close)
            worker = threading.Thread(target=server.serve_forever, daemon=True)
            worker.start()
            cls.addClassCleanup(worker.join, 5)
            cls.addClassCleanup(server.shutdown)
            cls.servers.append(server)
        cls.origin, cls.target = cls.servers
        cls.origin_url = f"http://127.0.0.1:{cls.origin.server_port}"
        cls.target_url = f"http://127.0.0.1:{cls.target.server_port}"

    def setUp(self):
        self.reset_servers()

    def reset_servers(self):
        for server in self.servers:
            server.requests = []
            server.status = 200
            server.location = None
            server.payload = b'{"ok": true}'

    def cases(self):
        return (
            ("helper discovery", helper, "GET", "/api/"),
            ("helper states", helper, "GET", "/api/states"),
            ("helper state", helper, "GET", "/api/states/climate.office"),
            ("helper service", helper, "POST", "/api/services/climate/turn_off"),
            ("logger discovery", logger, "GET", "/api/states"),
            ("logger state", logger, "GET", "/api/states/climate.office"),
        )

    def request(self, client, method, path, url=None):
        url = self.origin_url if url is None else url
        if client is logger:
            return logger.api_json(url, TOKEN, path)
        body = {"entity_id": "climate.office"} if method == "POST" else None
        return helper.api_request(url, TOKEN, method, path, body)

    def assert_redirect_rejected(self, location):
        for code in REDIRECT_CODES:
            for name, client, method, path in self.cases():
                with self.subTest(status=code, client=name, location=location):
                    self.reset_servers()
                    self.origin.status = code
                    self.origin.location = location
                    self.origin.payload = f"untrusted response: {TOKEN}".encode()
                    error = ValueError if client is logger else helper.HomeAssistantError
                    stdout, stderr = io.StringIO(), io.StringIO()
                    with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
                        with self.assertRaises(error) as raised:
                            self.request(client, method, path)
                    self.assertEqual(str(raised.exception), (
                        f"Home Assistant returned a redirect (HTTP {code}); configure its final URL directly"
                    ))
                    self.assertNotIn(TOKEN, str(raised.exception) + stdout.getvalue() + stderr.getvalue())
                    self.assertEqual(len(self.origin.requests), 1)
                    self.assertEqual(self.origin.requests[0]["authorization"], f"Bearer {TOKEN}")
                    self.assertEqual(self.origin.requests[0]["method"], method)
                    self.assertEqual(self.target.requests, [])

    def test_rejects_cross_port_redirects(self):
        self.assert_redirect_rejected(self.target_url + "/redirected")

    def test_rejects_cross_host_redirects(self):
        self.assert_redirect_rejected(self.target_url.replace("127.0.0.1", "localhost") + "/redirected")

    def test_rejects_scheme_relative_redirects(self):
        self.assert_redirect_rejected(self.target_url.removeprefix("http:") + "/redirected")

    def test_rejects_same_origin_absolute_redirects(self):
        self.assert_redirect_rejected(self.origin_url + "/redirected")

    def test_rejects_relative_redirects(self):
        self.assert_redirect_rejected("/redirected")

    def test_rejects_redirects_without_location(self):
        self.assert_redirect_rejected(None)

    def test_rejects_https_downgrade_without_contacting_http_target(self):
        for code in REDIRECT_CODES:
            for name, client, method, path in self.cases():
                with self.subTest(status=code, client=name):
                    self.reset_servers()
                    headers = HTTPMessage()
                    headers["Location"] = self.target_url + "/redirected"
                    response = addinfourl(io.BytesIO(b""), headers, "https://ha.example.test" + path, code)
                    response.msg = "Redirect"
                    error = ValueError if client is logger else helper.HomeAssistantError
                    # Stub TLS transport; keep the client's real redirect/error handlers.
                    with patch.object(HTTPSHandler, "do_open", return_value=response) as transport:
                        with self.assertRaisesRegex(error, f"redirect \\(HTTP {code}\\)"):
                            self.request(client, method, path, "https://ha.example.test")
                    transport.assert_called_once()
                    request = transport.call_args.args[1]
                    self.assertEqual(request.get_header("Authorization"), f"Bearer {TOKEN}")
                    self.assertTrue(response.closed)
                    self.assertEqual(self.target.requests, [])

    def test_direct_requests_keep_authentication_and_json_body(self):
        for name, client, method, path in self.cases():
            with self.subTest(client=name):
                self.reset_servers()
                self.assertEqual(self.request(client, method, path), {"ok": True})
                self.assertEqual(len(self.origin.requests), 1)
                request = self.origin.requests[0]
                self.assertEqual(request["authorization"], f"Bearer {TOKEN}")
                self.assertEqual(request["method"], method)
                self.assertEqual(request["path"], path)
                if method == "POST":
                    self.assertEqual(json.loads(request["body"]), {"entity_id": "climate.office"})
                    self.assertEqual(request["content_type"], "application/json")
                else:
                    self.assertEqual(request["body"], b"")

    def test_direct_http_errors_do_not_expose_response_body(self):
        for status in (401, 404, 500):
            for name, client, method, path in self.cases():
                with self.subTest(status=status, client=name):
                    self.reset_servers()
                    self.origin.status = status
                    self.origin.payload = TOKEN.encode()
                    error = ValueError if client is logger else helper.HomeAssistantError
                    with self.assertRaises(error) as raised:
                        self.request(client, method, path)
                    self.assertIn(str(status), str(raised.exception))
                    self.assertNotIn(TOKEN, str(raised.exception))
                    self.assertEqual(self.target.requests, [])

    def test_invalid_json_remains_an_error(self):
        self.origin.payload = b"not json"
        for name, client, method, path in self.cases():
            with self.subTest(client=name):
                error = ValueError if client is logger else helper.HomeAssistantError
                with self.assertRaisesRegex(error, "invalid JSON"):
                    self.request(client, method, path)


if __name__ == "__main__":
    unittest.main()
