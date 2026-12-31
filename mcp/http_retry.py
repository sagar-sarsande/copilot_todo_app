import asyncio
from datetime import datetime, timezone
from email.utils import parsedate_to_datetime
from typing import Awaitable, Callable, Optional

import httpx

MAX_ATTEMPTS = 3
MAX_RETRY_AFTER_SECONDS = 60
FALLBACK_DELAYS = (5, 15)


class RequestFailedError(RuntimeError):
    """Sanitized failure raised after an HTTP request fails or retries are exhausted."""


def _retry_after_seconds(response: httpx.Response) -> Optional[float]:
    value = response.headers.get("Retry-After")
    if not value:
        return None

    try:
        seconds = float(value)
        return seconds if seconds >= 0 else None
    except ValueError:
        try:
            retry_at = parsedate_to_datetime(value)
        except (TypeError, ValueError, OverflowError):
            return None
        if retry_at.tzinfo is None:
            retry_at = retry_at.replace(tzinfo=timezone.utc)
        return max(0.0, (retry_at - datetime.now(timezone.utc)).total_seconds())


async def request_json(
    client: httpx.AsyncClient,
    method: str,
    url: str,
    *,
    headers: Optional[dict] = None,
    json_body: Optional[dict] = None,
    sleep: Optional[Callable[[float], Awaitable[None]]] = None,
) -> dict:
    method = method.upper()
    if method not in {"GET", "POST"}:
        raise ValueError("Retry helper supports only GET and POST.")

    sleep_fn = sleep or asyncio.sleep
    for attempt in range(1, MAX_ATTEMPTS + 1):
        try:
            response = await client.request(method, url, headers=headers, json=json_body)
        except (httpx.TimeoutException, httpx.NetworkError) as error:
            if method == "GET" and attempt < MAX_ATTEMPTS:
                await sleep_fn(FALLBACK_DELAYS[attempt - 1])
                continue
            raise RequestFailedError(
                f"{method} request failed after {attempt} attempt(s) with {type(error).__name__}."
            ) from error

        retryable_status = response.status_code == 429 or (
            method == "GET" and 500 <= response.status_code <= 599
        )
        if retryable_status:
            if attempt == MAX_ATTEMPTS:
                raise RequestFailedError(
                    f"{method} request failed with HTTP {response.status_code} after {attempt} attempts."
                )

            retry_after = _retry_after_seconds(response)
            if retry_after is not None and retry_after > MAX_RETRY_AFTER_SECONDS:
                raise RequestFailedError(
                    f"{method} request returned HTTP {response.status_code} with Retry-After above the 60-second limit."
                )
            delay = retry_after if retry_after is not None else FALLBACK_DELAYS[attempt - 1]
            await sleep_fn(delay)
            continue

        if response.status_code >= 400:
            raise RequestFailedError(
                f"{method} request failed with HTTP {response.status_code} after {attempt} attempt(s)."
            )
        return response.json()

    raise RequestFailedError(f"{method} request exhausted its retry limit.")
