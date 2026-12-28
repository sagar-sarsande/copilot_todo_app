---
name: integration-sync
description: 'Synchronize Jira tickets, Confluence documentation, and GitHub draft PRs. Use for Jira user stories, Atlassian documentation, external write operations, and PR creation.'
argument-hint: 'jira story key, confluence page action, or github draft PR'
user-invocable: true
---

# Jira, Confluence, and GitHub Integration

## Required Environment Variables

- `JIRA_BASE_URL`
- `JIRA_PROJECT_KEY`
- `JIRA_PAT`
- `CONFLUENCE_BASE_URL`
- `CONFLUENCE_PAT`
- `CONFLUENCE_SPACE_KEY`
- `CONFLUENCE_PARENT_PAGE_ID`

Never add credentials to files. Use `.env` for Atlassian credentials and the signed-in GitHub MCP session.

## Procedure

1. Validate configuration and target IDs.
2. Ask for human approval before creating or updating an external resource.
3. Perform the narrow integration operation.
4. Record the returned URL or ID in the stage artifact.
5. Mark missing configuration or API failure explicitly; never claim success without a response.

## Resources

- [MCP configuration](../../../mcp.json)
- [Local integration server](../../../mcp/server.py)
