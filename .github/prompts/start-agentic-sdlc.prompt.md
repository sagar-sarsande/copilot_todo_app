---
description: "Start the Agentic SDLC workflow for a Jira story or local requirement."
agent: "sdlc-orchestrator"
argument-hint: "Jira issue key, story text, or document path"
tools: [read, search, todo, agent]
---

Start the Agentic SDLC workflow using this input:

$ARGUMENTS

Before producing requirements:
- Ask at least 2 focused clarifying questions before writing or updating requirements.
- Wait for the user's answers, then apply them to `docs/requirements.md`.
- Ask only for missing details that materially affect functional behavior, acceptance criteria, constraints, target environment, or out-of-scope behavior.
- Identify the Jira project and Confluence destination if integration is requested.
- Present unresolved assumptions clearly.
- Stop after requirements and wait for explicit human approval.
