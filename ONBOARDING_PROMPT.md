# Cross-Harness AI Skills Onboarding Prompt

Copy and paste the prompt block below into **any AI coding harness** (Antigravity, Claude Code, Hermes, Cursor, etc.) to onboard either yourself (**Author**) or a team member (**Operator**) to this skills repository.

---

```text
Please onboard this machine to my cross-harness AI skills library (`agentskills.io` standard).

1. Ask me ONE quick question before making changes:
   - Am I setting up as **Author** (read/write access to both public `ai-skills` and private `ai-skills-private` repos)
     or **Operator** (read-only access to public `ai-skills` only)?
   - Ask for my GitHub username (or confirm the public repo URL) if not obvious from `git`/`gh`.

2. Detect my OS (Windows PowerShell vs. macOS/Linux Bash) and active AI harness (Antigravity, Claude Code, Hermes, Cursor, etc.).

3. Clone into the harness-agnostic root `~/ai-skills/`:
   - Author:
     - Clone `<GITHUB_USER>/ai-skills` into `~/ai-skills/public`
     - Clone `<GITHUB_USER>/ai-skills-private` into `~/ai-skills/private`
   - Operator:
     - Clone `<GITHUB_USER>/ai-skills` into `~/ai-skills/public` using `git sparse-checkout init --cone`
     - (Or offer direct single-skill install via `npx skills add <GITHUB_USER>/ai-skills --skill <skill-name>`)

4. Wire my active harness to discover the skills:
   - Antigravity: register `~/ai-skills/public/skills` (and `~/ai-skills/private/skills` for Author) in `~/.gemini/config/skills.json`.
   - Claude Code / Hermes / other harnesses: symlink or register the `skills/` directories in the harness's global skills folder.

5. Configure lifecycle hooks (if supported by the harness):
   - Both Author & Operator: install a `PreToolUse` freshness hook calling `_tools/sync-skill.{ps1,sh}` (`refresh` action, cached 4 min, 3s timeout, fail-open offline; Operator mode resets local drift before pulling).
   - Author ONLY: install a `PostToolUse` hook calling `_tools/sync-skill.{ps1,sh}` (`push` action) detached in the background so edits auto-commit and push only the edited `skills/<skill-name>/` directory.

6. Rules for ongoing skill management:
   - Public-by-default: new global skills go into `~/ai-skills/public/skills/<skill-name>/` using the `agentskills.io` structure (`SKILL.md`, optional `scripts/`, `references/`, `assets/`).
   - Mandatory privacy gate: every public skill MUST pass `_tools/audit-skill-privacy.{ps1,sh}` before committing/pushing. Never hardcode personal paths, emails, org names, or tokens—use `.env` (gitignored) + `.env.example` (tracked).
   - Private skills: place confidential skills in `~/ai-skills/private/skills/<skill-name>/` (or move between repos using `_tools/sync-skill.{ps1,sh}` with `--action move`).
   - Operators downloading a new skill on demand run `_tools/sync-skill.{ps1,sh}` with `--action add --skill <skill-name>`.
```
