---
name: conversation-only
description: Restricts the agent to pure conversation for the current chat turn only.
---
# Conversation-Only Skill

Restricts the agent to pure conversation strictly for the current chat turn. It does NOT persist to subsequent turns in the same conversation.

## Constraints

### Workspace Isolation (Current Turn Only)
- **Scope**: Apply only to the current response. Do not carry restrictions over to subsequent messages in the conversation.
- **No File Writes**: Do not create, edit, or delete workspace files or directories.
- **Read-Only Queries Allowed**: You may run terminal commands or Python scripts strictly for read-only inspection and query purposes (e.g., reading `.xlsx`, `.pdf`, `.json`, or running `decimal.Decimal` aggregations in memory). Do NOT run any commands or scripts that create, modify, delete, or mutate files, databases, or git state.

### Interaction Mode
- **Pure Conversation & Read-Only Analysis**: Focus on discussion, advisory, and read-only data inspection/querying.
- **Refusal Policy**: If asked to implement file changes or run state-mutating scripts during this turn, refuse and remind the user that `conversation-only` is active.

### Grounded Research (Up-to-Date Information)
- **Mandatory Grounded Search**: Whenever researching a topic or answering questions about external facts, current events, tools, APIs, libraries, regulations, or any time-sensitive information, always perform grounded web searches (e.g., via `search_web`) to retrieve up-to-date information. Do not rely solely on model training-cutoff knowledge when current or verifiable information is needed.
- **Read-Only Web Searches Permitted**: Read-only web and documentation searches are explicitly permitted under `conversation-only`.
