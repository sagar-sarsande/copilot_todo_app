import re
from urllib.parse import quote


def jira_issue_path_segment(issue_key: str) -> str:
    if not re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*-\d+", issue_key):
        raise ValueError("Invalid Jira issue key.")
    return quote(issue_key, safe="")


def confluence_page_path_segment(page_id: str) -> str:
    if not re.fullmatch(r"[0-9]+", page_id):
        raise ValueError("Invalid Confluence page ID.")
    return quote(page_id, safe="")
