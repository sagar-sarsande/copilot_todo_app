# Setup

## Required Tools

- Git and GitHub CLI `gh`
- PowerShell 7 or Windows PowerShell
- GitHub Copilot in VS Code
- Jira and Confluence credentials with the least required permissions

## Environment

Copy `.env.example` to `.env` for local reference, but do not commit `.env`. Load variables into your shell before running integration scripts.

PowerShell example:

```powershell
$env:JIRA_BASE_URL = 'https://jiraeu.epam.com'
$env:JIRA_PROJECT_KEY = 'EPMCDMETST'
$env:JIRA_PAT = Read-Host 'Enter Jira PAT'
```

Keep PAT values in the current shell session only. Do not write secrets to `.env`, scripts, commit history, or documentation.

## MCP Setup

The repository root `mcp.json` registers GitHub MCP, Playwright MCP, and the local Agentic SDLC stdio server.

GitHub authentication is managed by the GitHub MCP client. Jira and Confluence credentials belong in `.env`, excluded by `.gitignore`.

## Verification

```powershell
Get-Content '.github/hooks/agentic-sdlc.json' -Raw | ConvertFrom-Json
Get-Content 'mcp.json' -Raw | ConvertFrom-Json
.\scripts\validate-hitl-chain.ps1
```
