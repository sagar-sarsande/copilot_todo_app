import importlib.util
import unittest
from pathlib import Path

import httpx


MODULE_PATH = Path(__file__).resolve().parents[1] / "mcp" / "http_retry.py"
SPEC = importlib.util.spec_from_file_location("mcp_http_retry", MODULE_PATH)
retry_module = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(retry_module)
VALIDATION_PATH = MODULE_PATH.with_name("validation.py")
VALIDATION_SPEC = importlib.util.spec_from_file_location("mcp_validation", VALIDATION_PATH)
validation_module = importlib.util.module_from_spec(VALIDATION_SPEC)
VALIDATION_SPEC.loader.exec_module(validation_module)


class McpHttpRetryTests(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self):
        self.delays = []

    async def sleep(self, delay):
        self.delays.append(delay)

    async def test_get_retries_server_errors_with_bounded_delays(self):
        calls = []

        def handler(request):
            calls.append(request)
            status = 503 if len(calls) < 3 else 200
            return httpx.Response(status, json={"ok": True}, request=request)

        async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
            result = await retry_module.request_json(
                client, "GET", "https://example.test/items", sleep=self.sleep
            )

        self.assertEqual(result, {"ok": True})
        self.assertEqual(len(calls), 3)
        self.assertEqual(self.delays, [5, 15])

    async def test_get_retries_transient_network_failure(self):
        calls = []

        def handler(request):
            calls.append(request)
            if len(calls) == 1:
                raise httpx.ConnectError("connection reset", request=request)
            return httpx.Response(200, json={"ok": True}, request=request)

        async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
            result = await retry_module.request_json(
                client, "GET", "https://example.test/items", sleep=self.sleep
            )

        self.assertEqual(result, {"ok": True})
        self.assertEqual(len(calls), 2)
        self.assertEqual(self.delays, [5])

    async def test_get_retries_timeout(self):
        calls = []

        def handler(request):
            calls.append(request)
            if len(calls) == 1:
                raise httpx.ReadTimeout("read timed out", request=request)
            return httpx.Response(200, json={"ok": True}, request=request)

        async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
            result = await retry_module.request_json(
                client, "GET", "https://example.test/items", sleep=self.sleep
            )

        self.assertEqual(result, {"ok": True})
        self.assertEqual(len(calls), 2)
        self.assertEqual(self.delays, [5])

    async def test_get_does_not_retry_permanent_client_error(self):
        calls = []

        def handler(request):
            calls.append(request)
            return httpx.Response(401, text="do not expose response body", request=request)

        async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
            with self.assertRaises(retry_module.RequestFailedError) as raised:
                await retry_module.request_json(
                    client, "GET", "https://example.test/items", sleep=self.sleep
                )

        self.assertEqual(len(calls), 1)
        self.assertEqual(self.delays, [])
        self.assertNotIn("do not expose response body", str(raised.exception))

    async def test_post_retries_explicit_429_and_honors_retry_after(self):
        calls = []

        def handler(request):
            calls.append(request)
            if len(calls) == 1:
                return httpx.Response(
                    429, headers={"Retry-After": "2"}, request=request
                )
            return httpx.Response(201, json={"created": True}, request=request)

        async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
            result = await retry_module.request_json(
                client,
                "POST",
                "https://example.test/items",
                json_body={"name": "item"},
                sleep=self.sleep,
            )

        self.assertEqual(result, {"created": True})
        self.assertEqual(len(calls), 2)
        self.assertEqual(self.delays, [2])

    async def test_get_retries_explicit_429(self):
        calls = []

        def handler(request):
            calls.append(request)
            if len(calls) == 1:
                return httpx.Response(429, request=request)
            return httpx.Response(200, json={"ok": True}, request=request)

        async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
            result = await retry_module.request_json(
                client, "GET", "https://example.test/items", sleep=self.sleep
            )

        self.assertEqual(result, {"ok": True})
        self.assertEqual(len(calls), 2)
        self.assertEqual(self.delays, [5])

    async def test_post_429_stops_after_three_attempts(self):
        calls = []

        def handler(request):
            calls.append(request)
            return httpx.Response(429, headers={"Retry-After": "0"}, request=request)

        async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
            with self.assertRaisesRegex(
                retry_module.RequestFailedError, "after 3 attempts"
            ):
                await retry_module.request_json(
                    client,
                    "POST",
                    "https://example.test/items",
                    json_body={"name": "item"},
                    sleep=self.sleep,
                )

        self.assertEqual(len(calls), 3)
        self.assertEqual(self.delays, [0, 0])

    async def test_post_does_not_retry_network_failure_or_server_error(self):
        for outcome in ("network", "server"):
            calls = []

            def handler(request):
                calls.append(request)
                if outcome == "network":
                    raise httpx.ConnectError("connection reset", request=request)
                return httpx.Response(503, request=request)

            async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
                with self.assertRaises(retry_module.RequestFailedError):
                    await retry_module.request_json(
                        client,
                        "POST",
                        "https://example.test/items",
                        json_body={"name": "item"},
                        sleep=self.sleep,
                    )

            self.assertEqual(len(calls), 1)
        self.assertEqual(self.delays, [])

    async def test_retry_after_above_limit_stops_without_retrying_early(self):
        calls = []

        def handler(request):
            calls.append(request)
            return httpx.Response(
                429, headers={"Retry-After": "61"}, request=request
            )

        async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
            with self.assertRaises(retry_module.RequestFailedError):
                await retry_module.request_json(
                    client,
                    "GET",
                    "https://example.test/items",
                    sleep=self.sleep,
                )

        self.assertEqual(len(calls), 1)
        self.assertEqual(self.delays, [])

    async def test_retry_after_sixty_seconds_is_accepted(self):
        calls = []

        def handler(request):
            calls.append(request)
            if len(calls) == 1:
                return httpx.Response(
                    429, headers={"Retry-After": "60"}, request=request
                )
            return httpx.Response(200, json={"ok": True}, request=request)

        async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
            result = await retry_module.request_json(
                client, "GET", "https://example.test/items", sleep=self.sleep
            )

        self.assertEqual(result, {"ok": True})
        self.assertEqual(len(calls), 2)
        self.assertEqual(self.delays, [60])

    async def test_http_date_retry_after_is_honored(self):
        from datetime import datetime, timedelta, timezone
        from email.utils import format_datetime

        retry_date = format_datetime(datetime.now(timezone.utc) + timedelta(seconds=10), usegmt=True)
        response = httpx.Response(429, headers={"Retry-After": retry_date})
        delay = retry_module._retry_after_seconds(response)
        self.assertIsNotNone(delay)
        self.assertGreater(delay, 0)
        self.assertLessEqual(delay, 10)

    async def test_exhausted_get_retries_report_attempt_count_without_body(self):
        calls = []

        def handler(request):
            calls.append(request)
            return httpx.Response(503, text="server response body", request=request)

        async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
            with self.assertRaisesRegex(
                retry_module.RequestFailedError, "after 3 attempts"
            ) as raised:
                await retry_module.request_json(
                    client, "GET", "https://example.test/items", sleep=self.sleep
                )

        self.assertEqual(len(calls), 3)
        self.assertEqual(self.delays, [5, 15])
        self.assertNotIn("server response body", str(raised.exception))

    def test_api_path_segments_validate_and_encode_ids(self):
        self.assertEqual(
            validation_module.jira_issue_path_segment("PROJECT_1-42"), "PROJECT_1-42"
        )
        self.assertEqual(
            validation_module.confluence_page_path_segment("3046524632"), "3046524632"
        )
        for invalid in ("", "../admin", "ABC-1/more", "ABC-1?expand=all"):
            with self.subTest(value=invalid):
                with self.assertRaises(ValueError):
                    validation_module.jira_issue_path_segment(invalid)
        for invalid in ("", "../1", "12/3", "12?expand=all", "１２"):
            with self.subTest(value=invalid):
                with self.assertRaises(ValueError):
                    validation_module.confluence_page_path_segment(invalid)


if __name__ == "__main__":
    unittest.main()
