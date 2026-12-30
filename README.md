# AI Skills Library (`agentskills.io`)

Cross-harness global AI skills designed for Antigravity, Claude Code, Hermes, Cursor, and any `agentskills.io`-compatible agent.

## Install Any Single Skill

```bash
npx skills add <owner>/ai-skills --skill <skill-name>
```

Or run the interactive picker:

```bash
npx skills add <owner>/ai-skills
```

## Full Cross-Harness Onboarding (Author & Operator)

Copy and paste [`ONBOARDING_PROMPT.md`](./ONBOARDING_PROMPT.md) into your AI harness tool.

## Repository Layout

```text
ai-skills/
├── ONBOARDING_PROMPT.md    # One-paste setup prompt for any harness
├── _tools/
│   ├── audit-skill-privacy.{ps1,sh}   # Pre-commit secret/PII/path gate
│   └── sync-skill.{ps1,sh}            # Two-tier sync + sparse-checkout helper
└── skills/
    └── <skill-name>/
        ├── SKILL.md
        ├── .env.example    # Optional local config template
        ├── scripts/        # Optional executable helpers
        ├── references/     # Optional deep-dive docs
        └── assets/         # Optional templates & static files
```

## Privacy Standard

Every skill in this public repository is audited by `_tools/audit-skill-privacy.{ps1,sh}` before committing. Machine-specific paths, emails, org defaults, and tokens belong in a gitignored `.env` file paired with a tracked `.env.example`.
