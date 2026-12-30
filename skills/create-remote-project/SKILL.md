---
name: create-remote-project
description: Creates a new AI/software project on a remote cloud host or server infrastructure via SSH. Handles default SSH path resolution, registers the project in Antigravity's project list, creates a private GitHub repo, syncs Git over SSH, and scaffolds remote agent instructions (GEMINI.md) and preliminaries. Triggered with `/create-remote-project <project_name> [--host <host>] [--path <path>]` or natural language.
---

# /create-remote-project - Remote Cloud & Server Project Initializer

This global skill creates, scaffolds, and configures a new AI/software project on remote cloud hosts or server infrastructure accessible via SSH. It resolves SSH endpoints and default remote paths from local configuration (`.env` / `remote_projects_config.json`), provisions a **private GitHub repository** via `/create-repo`, syncs Git over SSH, configures server-grade agent instructions (`GEMINI.md`), and registers the project in Antigravity's projects registry.

## Local Configuration (`.env`)

Copy [`.env.example`](./.env.example) to `.env` (gitignored) inside this skill folder:
- `REMOTE_CONFIG_PATH` — Path to `remote_projects_config.json` (default: `~/.gemini/config/remote_projects_config.json`).
- `DEFAULT_SSH_HOST` — Optional fallback SSH host if not in `remote_projects_config.json`.
- `DEFAULT_REMOTE_PATH` — Default remote projects parent directory (default: `~/projects`).
- `GITHUB_OWNER` — GitHub username or organization for newly created repos.
- `GIT_USER_NAME` — Git author name configured on the remote host.
- `GIT_USER_EMAIL` — Git author email configured on the remote host.

---

## Invocation Syntax

- **Default SSH Host & Default Path**: `/create-remote-project <project_name>`
- **Custom Remote Path Override**: `/create-remote-project <project_name> --path /opt/apps/ai`
- **Custom SSH Host Override**: `/create-remote-project <project_name> --host user@gpu-server-01`
- **Fully Specified**: `/create-remote-project <project_name> --host dev-server --path /data/projects`

---

## SSH Host & Path Resolution Logic

1. If user passed `--host <host>`, use it.
2. Else if `defaultHost` is set in `${REMOTE_CONFIG_PATH}`, use it.
3. Else if `DEFAULT_SSH_HOST` is set in `./.env`, use it.
4. Else if `hosts` array in `${REMOTE_CONFIG_PATH}` has **exactly one entry**, select it.
5. Else if `~/.ssh/config` has **exactly one Host block** (excluding `*`), select it.
6. Otherwise, prompt the user for their SSH connection string (`user@host` or alias).

### Example `remote_projects_config.json`
```json
{
  "defaultHost": "gpu-cloud",
  "defaultPath": "~/projects",
  "hosts": [
    {
      "alias": "gpu-cloud",
      "host": "your-server.example.com",
      "user": "ubuntu",
      "port": 22,
      "identityFile": "~/.ssh/id_ed25519",
      "defaultPath": "~/projects"
    }
  ]
}
```

---

## Execution Workflow

### Step 1: Verify SSH Connectivity
```powershell
ssh -o BatchMode=yes -o ConnectTimeout=8 <target-host> "echo SSH_CONNECTED"
```

### Step 2: Scaffold Remote Directory Structure via SSH
```powershell
$remoteDir = "$resolvedPath/$projectName"
ssh <target-host> "bash -c 'set -e; mkdir -p $remoteDir/{src,tests,config,scripts,scratch}; cd $remoteDir; [ ! -d .git ] && git init -b main || true'"
```

### Step 3: Deploy Remote Scaffolding & Agent Instructions (`GEMINI.md`)
- Deploy server-grade `GEMINI.md` (headless execution, `systemd`/`tmux`/`docker compose`, GPU awareness, `127.0.0.1` binding).
- Deploy `.gitignore` (including `.venv/`, `.env`, `scratch/`, large model weights).
- Deploy `requirements.txt`, `.env.example`, and starter `src/main.py`.

### Step 4: Create Private GitHub Repository
Invoke the `/create-repo` skill workflow targeting `${GITHUB_OWNER}` (from `./.env` or `/create-repo`'s `.env`), `private: true`.

### Step 5: Remote Git Commit & GitHub Sync
Configure git identity on the remote host using `${GIT_USER_NAME}` and `${GIT_USER_EMAIL}` from `./.env`:
```powershell
ssh <target-host> "bash -c '
    set -e
    cd $remoteDir
    git config user.name \"$gitUserName\"
    git config user.email \"$gitUserEmail\"
    git add .
    git commit -m \"Initial commit: scaffold <Project Title> on <target-host> via /create-remote-project\"
    git remote add origin git@github.com:${githubOwner}/${projectName}.git 2>/dev/null || git remote set-url origin git@github.com:${githubOwner}/${projectName}.git
    git push -u origin main
'"
```

### Step 6: Antigravity Project Registration
Create a local mirror under `$env:USERPROFILE\Documents\RemoteProjects\$projectName` and register `$env:USERPROFILE\.gemini\config\projects\<uuid>.json` with `settings.remoteHost` and `settings.remotePath`.

### Step 7: Confirmation Summary
Report Project Title, Remote Host, Remote Path, SSH quick-connect command, GitHub repo URL, and local mirror link.
