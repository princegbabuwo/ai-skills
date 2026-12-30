---
name: create-repo
description: Creates a new collaborative GitHub repository or upgrades an existing repository with paid-tier default-branch rulesets, agentskills.io directory hygiene, gitignored scratch/, and autonomous Git workflow rules/hooks. Triggered with `/create-repo <project_name> [public] [--org <org>|--personal]`.
compatibility: Requires Git and GitHub CLI (gh) authenticated with repo and admin:org permissions (for organization repos). Uses PowerShell scripts on Windows.
metadata:
  standard: agentskills.io
  version: "2.0.0"
---

# /create-repo — Collaborative Repository Initializer & Upgrader

Turns any local folder into a collaborative, self-guarding GitHub repository—or upgrades an existing repository in place—enforcing `agentskills.io` structure, default-branch rulesets, and autonomous Git workflow rules/hooks.

## Local Configuration (`.env`)

Copy [`.env.example`](./.env.example) to `.env` (gitignored) inside this skill folder to set your defaults without hardcoding org or personal data in this public skill:
- `DEFAULT_GITHUB_ORG` — Default GitHub organization for new repos (leave blank to use the authenticated personal account).
- `DEFAULT_VISIBILITY` — `private` (default) or `public`.

## Syntax

- **Create / Upgrade with configured `.env` default owner (Private by default)**:
  `/create-repo <project_name>`
- **Public repository**:
  `/create-repo <project_name> public`
- **Explicit organization or personal account**:
  `/create-repo <project_name> [--org <org> | --personal]`

---

## Execution Workflow

1. **Locate Target Project & Mode**:
   - Resolve `<project_name>` to the target directory (current workspace or matching folder under Documents).
   - Detect mode: **Upgrade** (already has `.git` / remote) vs. **Create New**.

2. **Classify Project Archetype**:
   - Match the repository against [`references/archetype-registry.md`](./references/archetype-registry.md) (`ai-project`, `python`, `node-ts`, or `generic`).

3. **Enforce Structural Hygiene & `agentskills.io` Layout**:
   - Create `scratch/` at the repository root and ensure `scratch/` is listed in `.gitignore`.
   - Ensure archetype-appropriate `.gitignore` entries exist (secrets like `.env`/`env.md`, virtualenvs, OS junk, large media binaries).
   - For **`ai-project`** repositories:
     - Skill-specific `scripts/`, `references/`, and `assets/` MUST remain inside their respective skill folder.
     - Non-skill project scripts MUST live in root `scripts/`.
     - Quarantine stray scratch/installer files to `scratch/`.
   - Run [`scripts/audit-structure.ps1`](./scripts/audit-structure.ps1) and resolve any blocking violations before pushing.

4. **Install Per-Project Collaborative Git Rule & Hard Hook**:
   - Render [`assets/git-workflow.md.tmpl`](./assets/git-workflow.md.tmpl) into `<project>/.agents/rules/git-workflow.md` with the detected `Project Profile`.
   - Copy [`scripts/branch-guard-hook.ps1`](./scripts/branch-guard-hook.ps1) and [`scripts/audit-structure.ps1`](./scripts/audit-structure.ps1) into `<project>/.agents/hooks/`.
   - Copy [`assets/hooks.json.tmpl`](./assets/hooks.json.tmpl) into `<project>/.agents/hooks.json`.

5. **Create/Verify GitHub Repo & Provision Paid-Tier Ruleset**:
   - Run [`scripts/provision-ruleset.ps1`](./scripts/provision-ruleset.ps1):
     - `-RepoName <repo>` (`-UpgradeOnly` if repo already exists, `-Owner <org>` or `-Personal`, `-Visibility <private|public>`).
   - Provisions an active `~DEFAULT_BRANCH` ruleset with:
     - `deletion` (blocks branch deletion)
     - `non_fast_forward` (blocks force-pushes)
     - `pull_request` (`required_approving_review_count: 0`)
   - **Strict Hard-Fail Policy:** If ruleset creation fails due to HTTP `402`/`403`, subscription tier, or missing permissions, **stop immediately** and prompt the user to fix their GitHub paid subscription / token permissions. **Never** fall back to Fork/PR.

6. **Bootstrap Push (New Repos) or PR Branch (Existing Repos)**:
   - **New repos:** Temporarily create `<project>/.agents/.bootstrap-lock`, commit initial clean baseline to `main`, push `main`, then **immediately remove `.agents/.bootstrap-lock`** so the branch guard is active from that point on.
   - **Upgrade mode:** Create branch `<person>/upgrade-collaborative-workflow`, commit all upgrade changes on that branch, run `audit-structure.ps1`, push, and open a Pull Request against the default branch.

7. **Self-Updating Protocol**:
   - If the project exhibits an archetype, directory layout, or verification nuance not covered in [`references/archetype-registry.md`](./references/archetype-registry.md), merge a concise, deduplicated entry into `references/archetype-registry.md`. Keep `SKILL.md` lean.
