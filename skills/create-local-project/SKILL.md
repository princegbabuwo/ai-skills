---
name: create-local-project
description: Creates a new local AI/software project in the user's Documents folder, registers it in Antigravity's project list, creates a private GitHub repository, syncs with Git, and initializes agent instructions (GEMINI.md) and project preliminaries. Triggered with `/create-local-project <project_name> [project_type]` or natural language.
---

# /create-local-project - Local Antigravity Project Initializer

This global skill creates and scaffolds a new local AI/software project inside your configured projects root (`${PROJECTS_ROOT}`, defaulting to `$env:USERPROFILE\Documents\<project-name>`), automatically registers it in Antigravity's projects registry, sets up a private GitHub repository via `/create-repo`, syncs Git tracking, and configures agent instructions (`GEMINI.md`) and project preliminaries.

## Local Configuration (`.env`)

Copy [`.env.example`](./.env.example) to `.env` (gitignored) inside this skill folder to configure your machine-specific defaults:
- `PROJECTS_ROOT` — Parent folder for new local projects (default: `$env:USERPROFILE\Documents`).
- `GITHUB_OWNER` — GitHub username or organization for newly created repos (or passed via `/create-repo`).
- `GITHUB_REMOTE_PROTOCOL` — `https` or `ssh`.
- `DEFAULT_VISIBILITY` — `private` (default) or `public`.

---

## Invocation Syntax

- **Basic Invocation**:
  ```text
  /create-local-project <project_name>
  ```
- **With Project Type / Description**:
  ```text
  /create-local-project <project_name> [ai-agent | web-app | api-service | ml-pipeline]
  ```
- **Natural Language Triggers**:
  - *"Create a new project on the local machine named <project_name>."*
  - *"Initialize a local AI project for <project_name> in Documents."*
  - *"Set up a new Antigravity project called <project_name> with GitHub sync."*

---

## Execution Workflow

```mermaid
flowchart TD
    A["1. Resolve Name & PROJECTS_ROOT (.env)"] --> B["2. Scaffold Project Architecture & Preliminaries"]
    B --> C["3. Configure GEMINI.md Agent Instructions"]
    C --> D["4. Register Project in Antigravity Registry"]
    D --> E["5. Create Private GitHub Repo (/create-repo)"]
    E --> F["6. Initialize Git, Commit & Push"]
```

---

### Step 1: Directory Resolution & Project Titling

1. **Target Directory**:
   - Load `PROJECTS_ROOT` from `./.env` (if present), otherwise default to `$env:USERPROFILE\Documents`.
   - Resolve the project folder path:
     ```powershell
     $projectFolder = Join-Path -Path $projectsRoot -ChildPath "<project-name>"
     ```
   - Check if the folder already exists. If it exists, warn the user and avoid overwriting existing work.
   - Create the directory:
     ```powershell
     New-Item -ItemType Directory -Path $projectFolder -Force
     ```

2. **Project Title**:
   - Derive a polished human-readable title from `<project-name>` (e.g., `neural-search-engine` -> `Neural Search Engine`).

---

### Step 2: Project Preliminaries & Scaffolding

Scaffold standard AI project directories and files inside `$projectFolder`:

```text
<project-name>/
├── .agents/
├── config/
│   └── settings.py
├── scripts/
├── scratch/              # Gitignored stray files & throwaway tests
├── src/
│   ├── __init__.py
│   └── main.py
├── tests/
│   ├── __init__.py
│   └── test_main.py
├── .env.example
├── .gitignore
├── GEMINI.md
├── README.md
└── requirements.txt
```

Include a standard AI-ready `.gitignore` ignoring `.venv/`, `__pycache__/`, `.env` (except `.env.example`), `scratch/`, credentials, and large model weights (`*.pt`, `*.pth`, `*.bin`, `*.onnx`, `*.safetensors`, `*.h5`).

---

### Step 3: Agent Instructions (`GEMINI.md`)

Create `GEMINI.md` at the project root documenting:
- Project overview, path, and objective
- Architectural principles (`src/`, `tests/`, `scripts/`, gitignored `scratch/`, `.env` secrets)
- Virtualenv setup, install, run, and test commands

---

### Step 4: Register in Antigravity Projects Registry

Antigravity stores registered projects in `$env:USERPROFILE\.gemini\config\projects\<uuid>.json`.

1. Generate a new UUID v4.
2. Build the URL-encoded folder URI for the project path:
   - e.g., `C:\Users\<user>\Documents\my-project` -> `file:///c%3A/Users/<user>/Documents/my-project`
3. Create the registration JSON file in `$env:USERPROFILE\.gemini\config\projects\$uuid.json`.

---

### Step 5: Create Private GitHub Repository (`/create-repo`)

Invoke the `/create-repo` skill workflow:
1. Target repository name: `<project-name>` (slugified if needed).
2. Owner: `${GITHUB_OWNER}` from `./.env` (or `/create-repo`'s own `.env` default).
3. Visibility: **Always PRIVATE** unless explicitly overridden.
4. Provisions the collaborative ruleset on the default branch and installs `.agents/rules/git-workflow.md` + `.agents/hooks.json`.

---

### Step 6: Confirmation & Workspace Recommendation

Summarize the completed setup for the user:
- **Project Folder**: clickable `file:///` link
- **Title**: `<Project Title>`
- **Antigravity Status**: Registered in `~/.gemini/config/projects/`
- **GitHub Repository**: `https://github.com/${GITHUB_OWNER}/<project-name>`
- **Next Step**: Recommend setting this folder as the active workspace in Antigravity.
