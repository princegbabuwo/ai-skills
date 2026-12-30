# Project Archetype Registry

Structured, deduplicated registry used by `/create-repo` to detect project nature, enforce directory rules, and configure pre-push verification checks. Keep entries concise and merge updates in place rather than appending duplicate prose.

| Archetype | Detection Signals | Required Layout | Mandatory `.gitignore` Additions | Pre-Push Integrity Checks |
| :--- | :--- | :--- | :--- | :--- |
| `ai-project` | `.agents/skills/`, `skills/`, `inputs/`, `outputs/`, `brand_assets/` | Skill-specific `scripts/`, `references/`, `assets/` inside each skill folder; non-skill scripts in root `scripts/`; gitignored `scratch/` | `scratch/`, `.env`, `env.md`, `.venv/`, `__pycache__/`, `*.mp4`, `*.mov`, `*.wav`, `*.mp3`, `*.m4a` | `audit-structure.ps1`, skill `SKILL.md` presence, zero staged secrets/media, Python `py_compile` if `scripts/*.py` changed |
| `python` | `pyproject.toml`, `requirements.txt`, `src/*.py` | `src/`, `tests/`, `scripts/`, gitignored `scratch/` | `scratch/`, `.venv/`, `__pycache__/`, `*.pyc`, `.env`, `.pytest_cache/` | `audit-structure.ps1`, `python -m py_compile` or `pytest` if configured |
| `node-ts` | `package.json`, `tsconfig.json` | `src/`, `scripts/`, gitignored `scratch/` | `scratch/`, `node_modules/`, `dist/`, `.env`, `.env.local` | `audit-structure.ps1`, `npm run lint` / `npm test` if scripts exist |
| `generic` | None of the above matched | `scripts/` (if any scripts exist), gitignored `scratch/` | `scratch/`, `.env`, `.DS_Store`, `Thumbs.db` | `audit-structure.ps1`, zero staged secrets |
