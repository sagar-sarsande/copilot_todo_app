# MCP Integration Server

The project MCP configuration is in the root `mcp.json` file.

## Servers

- `github`: Official GitHub MCP server
- `playwright`: Browser automation for UI verification
- `agentic-sdlc`: Local stdio server for Jira, Confluence, and workflow state

## Required environment variables

The local server loads `.env` from the repository root.

- `JIRA_BASE_URL=https://jiraeu.epam.com`
- `JIRA_PROJECT_KEY=EPMCDMETST`
- `JIRA_PAT`
- `JIRA_USER` optional
- `CONFLUENCE_BASE_URL=https://kb.epam.com`
- `CONFLUENCE_PAT`
- `CONFLUENCE_USER` optional
- `CONFLUENCE_SPACE_KEY`
- `CONFLUENCE_PARENT_PAGE_ID=3046524632`

GitHub authentication is managed by the official GitHub MCP server and must not be written to `mcp.json` or `.env`.

## Local tools

- `jira_get_issue`
- `jira_create_issue`
- `confluence_get_page`
- `confluence_create_page`
- `workflow_state_get`
- `workflow_state_set`

## Approval Enforcement

Jira creation requires a planning-stage approval unless another approved stage is supplied.
Confluence creation requires an architecture-stage approval unless another approved stage is supplied.
GitHub and draft PR approval remains controlled by the SDLC agents and HITL hooks.

## Start

MCP clients start the servers automatically from root `mcp.json`. The local server is stdio-based and loads `.env` from the repository root.
