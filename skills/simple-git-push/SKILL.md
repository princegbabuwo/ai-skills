---
name: simple-git-push
description: Directly pushes committed changes on the active branch to the remote repository (origin) without complex checks, bureaucratic delays, or adherence blockers. Triggered with `/simple-git-push [optional branch]`.
---

# /simple-git-push - Fast, Frictionless Git Push

Use this skill whenever the user calls `/simple-git-push` to immediately push commits from the current local branch to the remote repository.

## Syntax
```text
/simple-git-push [optional branch_name]
```

### Examples
- `/simple-git-push` *(Pushes current active branch to origin)*
- `/simple-git-push main`

---

## Direct Execution Workflow

1. **Identify Current Branch & Remote**:
   - Get the active branch:
     ```bash
     git branch --show-current
     ```
   - Check remotes:
     ```bash
     git remote -v
     ```
   - If no remote is configured, notify the user immediately with the option to set one up or use `/create-repo`.

2. **Push to Remote**:
   - Push with upstream tracking to handle newly created branches cleanly:
     ```bash
     git push -u origin <branch_name>
     ```
   - If git returns that the remote is up to date, report: `Everything up-to-date on origin/<branch_name>`.
   - If new commits were pushed, confirm with the branch name and commit range.

3. **Confirm to User**:
   - Show remote target URL and branch tracking status.
