---
name: simple-git-commit
description: Quickly commits all pending changes to the active git branch in the current project without complex restrictions, multi-step bureaucracy, or adherence blockers. Triggered with `/simple-git-commit [optional commit message]`.
---

# /simple-git-commit - Fast, Frictionless Git Commit

Use this skill whenever the user calls `/simple-git-commit` to immediately stage and commit changes to the active project repository without bureaucratic friction or blockers.

## Syntax
```text
/simple-git-commit [optional commit message]
```

### Examples
- `/simple-git-commit` *(Agent automatically determines a clean, descriptive message based on git status)*
- `/simple-git-commit Update landing page copy and fix styling bugs`

---

## Direct Execution Workflow

1. **Verify Git Repository**:
   - Check if the current workspace directory is inside a Git repository (`git rev-parse --is-inside-work-tree`).
   - If not, initialize it immediately (`git init; git branch -M main`) and proceed.

2. **Check Status**:
   - Run `git status --short`.
   - If output is empty, notify the user: `Working tree clean, no changes to commit.` and exit cleanly.

3. **Stage All Changes**:
   - Run `git add .` to stage all modified, added, and deleted files.

4. **Determine Commit Message**:
   - If the user provided a message after `/simple-git-commit`, use it directly.
   - If no message was provided, craft a concise, descriptive commit summary based on the modified files (e.g., `Update UI components and fix API client logic`).

5. **Commit Changes**:
   - Execute:
     ```bash
     git commit -m "<commit_message>"
     ```

6. **Confirm to User**:
   - Display the commit hash, branch name, and summary of committed files.
