import os
from pathlib import Path
from typing import Optional
from urllib.parse import urlsplit

import httpx
from dotenv import load_dotenv
from mcp.server.fastmcp import FastMCP

ROOT = Path(__file__).resolve().parent.parent
load_dotenv(ROOT / ".env")
STATE_PATH = ROOT / "docs" / "checkpoints" / "state.json"
CHECKPOINT_DIR = ROOT / "docs" / "checkpoints"

mcp = FastMCP("agentic-sdlc-integrations")


def _headers(token: Optional[str], user: Optional[str] = None) -> dict:
    headers = {"Accept": "application/json"}
    if token:
        if user:
            import base64

            credentials = base64.b64encode(f"{user}:{token}".encode()).decode()
            headers["Authorization"] = f"Basic {credentials}"
        else:
            headers["Authorization"] = f"Bearer {token}"
    return headers


def _require(value: Optional[str], name: str) -> str:
    if not value:
        raise RuntimeError(f"Missing environment variable: {name}")
    return value


def _require_base_url(value: Optional[str], name: str) -> str:
    base_url = _require(value, name).rstrip("/")
    parsed = urlsplit(base_url)
    if parsed.scheme not in {"http", "https"} or not parsed.netloc:
        raise RuntimeError(f"Invalid base URL in {name}: use an absolute HTTP(S) URL")
    if parsed.username or parsed.password or parsed.query or parsed.fragment:
        raise RuntimeError(f"Credential-bearing or unsafe URL is not allowed in {name}")
    return base_url


def _require_write_approval(stage: str) -> Path:
    approval = CHECKPOINT_DIR / f"{stage}-approval.md"
    if not approval.is_file():
        raise RuntimeError(f"HITL approval required: {approval}")
    text = approval.read_text(encoding="utf-8")
    if "- Status: approved" not in text:
        raise RuntimeError(f"HITL approval is not approved: {approval}")
    return approval


@mcp.tool()
async def jira_get_issue(issue_key: str) -> dict:
    """Read a Jira issue from the configured Jira project."""
    base_url = _require_base_url(os.getenv("JIRA_BASE_URL"), "JIRA_BASE_URL")
    token = _require(os.getenv("JIRA_PAT"), "JIRA_PAT")
    async with httpx.AsyncClient(timeout=30) as client:
        response = await client.get(
            f"{base_url}/rest/api/2/issue/{issue_key}",
            headers=_headers(token, os.getenv("JIRA_USER") or None),
        )
        response.raise_for_status()
        return response.json()


@mcp.tool()
async def jira_create_issue(title: str, description: str, approved_stage: str = "planning") -> dict:
    """Create a Jira Task only after the named stage approval exists."""
    _require_write_approval(approved_stage)
    base_url = _require_base_url(os.getenv("JIRA_BASE_URL"), "JIRA_BASE_URL")
    project = _require(os.getenv("JIRA_PROJECT_KEY"), "JIRA_PROJECT_KEY")
    token = _require(os.getenv("JIRA_PAT"), "JIRA_PAT")
    payload = {
        "fields": {
            "project": {"key": project},
            "summary": title,
            "description": description,
            "issuetype": {"name": "Task"},
        }
    }
    async with httpx.AsyncClient(timeout=30) as client:
        response = await client.post(
            f"{base_url}/rest/api/2/issue",
            headers=_headers(token, os.getenv("JIRA_USER") or None),
            json=payload,
        )
        response.raise_for_status()
        return response.json()


@mcp.tool()
async def confluence_get_page(page_id: str) -> dict:
    """Read a Confluence page by ID."""
    base_url = _require_base_url(os.getenv("CONFLUENCE_BASE_URL"), "CONFLUENCE_BASE_URL")
    token = _require(os.getenv("CONFLUENCE_PAT"), "CONFLUENCE_PAT")
    async with httpx.AsyncClient(timeout=30) as client:
        response = await client.get(
            f"{base_url}/rest/api/content/{page_id}?expand=body.storage,version",
            headers=_headers(token, os.getenv("CONFLUENCE_USER") or None),
        )
        response.raise_for_status()
        return response.json()


@mcp.tool()
async def confluence_create_page(title: str, body: str, approved_stage: str = "architecture") -> dict:
    """Create a Confluence page only after the named stage approval exists."""
    _require_write_approval(approved_stage)
    base_url = _require_base_url(os.getenv("CONFLUENCE_BASE_URL"), "CONFLUENCE_BASE_URL")
    space = _require(os.getenv("CONFLUENCE_SPACE_KEY"), "CONFLUENCE_SPACE_KEY")
    parent = _require(os.getenv("CONFLUENCE_PARENT_PAGE_ID"), "CONFLUENCE_PARENT_PAGE_ID")
    token = _require(os.getenv("CONFLUENCE_PAT"), "CONFLUENCE_PAT")
    payload = {
        "type": "page",
        "title": title,
        "space": {"key": space},
        "ancestors": [{"id": parent}],
        "body": {"storage": {"value": body, "representation": "storage"}},
    }
    async with httpx.AsyncClient(timeout=30) as client:
        response = await client.post(
            f"{base_url}/rest/api/content",
            headers=_headers(token, os.getenv("CONFLUENCE_USER") or None),
            json=payload,
        )
        response.raise_for_status()
        return response.json()


@mcp.tool()
def workflow_state_get() -> dict:
    """Return the central Agentic SDLC stage state."""
    if not STATE_PATH.is_file():
        raise RuntimeError(f"State file not found: {STATE_PATH}")
    import json

    return json.loads(STATE_PATH.read_text(encoding="utf-8"))


@mcp.tool()
def workflow_state_set(stage: str, status: str, artifact: Optional[str] = None) -> dict:
    """Set a workflow stage status. External writes should use an approval script first."""
    allowed_statuses = {"pending", "in-review", "approved", "changes-requested", "rejected", "blocked"}
    if status not in allowed_statuses:
        raise RuntimeError(f"Invalid status: {status}")
    if not STATE_PATH.is_file():
        raise RuntimeError(f"State file not found: {STATE_PATH}")

    import json
    from datetime import datetime, timezone

    state = json.loads(STATE_PATH.read_text(encoding="utf-8"))
    stages = state["stages"]
    if stage not in stages:
        raise RuntimeError(f"Unknown stage: {stage}")
    stages[stage]["status"] = status
    if artifact is not None:
        stages[stage]["artifact"] = artifact
    state["currentStage"] = stage
    state["updatedAt"] = datetime.now(timezone.utc).isoformat()
    STATE_PATH.write_text(json.dumps(state, indent=2) + "\n", encoding="utf-8")
    return state


if __name__ == "__main__":
    mcp.run(transport="stdio")
