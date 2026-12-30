---
name: organize-directory
description: Structures and organizes any directory into established, well-connected subdirectories with cohesive architecture, updated references, and directory navigation manifests. Triggered with `/organize-directory [path]` or when asked to organize, structure, modularize, or clean up any project, repository, or folder.
---

# /organize-directory - Structured, Well-Connected Directory Organizer

This global skill analyzes, designs, and restructures any target directory into an established, logical, and well-connected directory architecture.

Rather than merely dumping loose files into isolated folders, this skill enforces **well-connected subdirectories**:
1. **Explicit Architectural Boundaries**: Each directory has a single, well-defined role with a clear dependency hierarchy (e.g., `controllers` -> `services` -> `repositories`).
2. **Import & Link Integrity**: Automatically updates all code imports, asset paths, and documentation links so nothing breaks upon relocation.
3. **Module Interconnectivity**: Establishes entry points (barrel files, `__init__.py`, index files) connecting submodules cleanly.
4. **Directory Navigation Manifest**: Documents the structure in a `DIR_MAP.md` or `README.md` diagram explaining the purpose, boundaries, and communication flow between subdirectories.

---

## Invocation Syntax

- **Current Workspace / Directory**:
  ```text
  /organize-directory
  ```
- **Specific Target Directory**:
  ```text
  /organize-directory <path_to_directory>
  ```
- **Natural Language Triggers**:
  - *"Organize this project into well-connected subdirectories."*
  - *"Structure this messy folder according to best practices."*
  - *"Modularize and clean up the root directory."*

---

## Execution Workflow

Follow these 6 sequential steps to organize any directory safely and effectively:

```mermaid
flowchart TD
    A["1. Deep Scan & Dependency Audit"] --> B["2. Archetype Selection & Blueprinting"]
    B --> C["3. Impact Analysis & User Preview"]
    C --> D["4. Safe Relocation (git mv / fs)"]
    D --> E["5. Reference Rewriting & Barrel Linking"]
    E --> F["6. Navigation Manifest (DIR_MAP.md) & Verification"]
```

### Step 1: Deep Scan & Dependency Audit
1. **Resolve Target Path**: Default to the current workspace root or the user-specified directory.
2. **Filter Exclusions**: Never move or alter protected root directories and files:
   - VCS & metadata: `.git/`, `.svn/`, `.hg/`
   - Package caches & virtual environments: `node_modules/`, `.venv/`, `venv/`, `__pycache__/`, `.tox/`, `target/`, `dist/`, `build/`
   - Critical root configurations: `.gitignore`, `.env*`, `package.json`, `tsconfig.json`, `pyproject.toml`, `Cargo.toml`, `go.mod`, `Makefile`, `Dockerfile`
3. **Identify File Relationships**:
   - Inspect internal import paths (JS/TS `import/require`, Python `from . import`, Go packages).
   - Inspect cross-file Markdown references and relative media links (`./assets/...`).
   - Group files currently sitting loose in the root or in haphazard folders.

### Step 2: Archetype Selection & Blueprinting
Match the directory to an established industry archetype (see [references/archetypes.md](./references/archetypes.md) for detailed schemas):

| Project / Directory Type | Primary Archetype Pattern | Key Subdirectories |
| :--- | :--- | :--- |
| **Web / Fullstack App** | Feature-based or Layer-based | `src/{components, pages, services, hooks, utils, types}`, `public/`, `tests/` |
| **Backend / API Service** | Clean Architecture / Ports & Adapters | `src/{api, controllers, services, repositories, models, middleware, config}`, `tests/` |
| **Python / Data Science / ML** | Cookiecutter Data Science | `data/{raw, processed}`, `notebooks/`, `src/{data, features, models}`, `reports/` |
| **CLI / Systems (Go / Rust)** | Standard Go / Cargo Layout | `cmd/`, `internal/`, `pkg/`, `api/`, `configs/`, `docs/`, `scripts/` |
| **Documentation / Knowledge Wiki**| Hierarchical Topic Tree | `guides/`, `tutorials/`, `architecture/`, `reference/`, `assets/images/` |
| **Assets / Media Library** | MIME & Purpose Taxonomy | `images/{raster, vector}`, `video/`, `audio/`, `fonts/`, `brand/`, `templates/` |
| **General / Mixed Workspace** | Domain / Affinity Grouping | `projects/`, `documents/`, `scripts/`, `archives/`, `notes/` |

**Enforce Connection Rules**:
- Higher-level modules may depend on lower-level modules (e.g., UI -> State -> API -> Common Utils), but never cyclically.
- Shared utilities or models must live in a dedicated common directory (`utils/`, `types/`, `shared/`, or `pkg/`).

### Step 3: Impact Analysis & User Preview
Before moving files:
1. Formulate the exact source-to-destination migration plan:
   ```text
   Source File                -> Destination Subdirectory
   -------------------------------------------------------
   auth_handler.py            -> src/api/handlers/auth_handler.py
   db_connector.py            -> src/database/db_connector.py
   chart_helper.py            -> src/utils/chart_helper.py
   guide.md                   -> docs/guides/guide.md
   ```
2. Identify all references that will require updating.
3. For large-scale restructuring (> 15 files moved), present the blueprint to the user and request confirmation unless explicitly asked to execute immediately.

### Step 4: Safe Relocation
1. Create necessary destination subdirectories.
2. Relocate files:
   - **Inside Git Repository**: Use `git mv "<src>" "<dest>"` to preserve full version history and blame continuity.
   - **Non-Git Directory**: Use standard filesystem moves.
3. Keep root clean: only primary configuration manifests, README, and top-level entrypoints should remain at the root.

### Step 5: Reference Rewriting & Barrel Linking
To ensure subdirectories are **well-connected** rather than broken or isolated:

1. **Update Code Imports**:
   - Calculate the new relative path offsets for moved source files.
   - Update `import`, `export`, and `require` statements across all affected files.
   - When project aliases are configured (e.g., `@/...` in `tsconfig.json`), leverage path aliases for cleaner cross-directory connections.
2. **Update Documentation & Asset Links**:
   - Rewrite relative Markdown image tags `![alt](../assets/img.png)` and hyperlinks `[link](../docs/api.md)`.
3. **Generate Inter-Module Entry Points**:
   - Add barrel/export files (`index.ts`, `__init__.py`, `mod.rs`) where appropriate so sibling subdirectories can consume modules cleanly through clear public APIs.

### Step 6: Navigation Manifest & Verification
1. **Create / Update `DIR_MAP.md`** (or a dedicated section in `README.md`):
   - Provide an ASCII or Markdown tree of the new structure.
   - Document each subdirectory's purpose, boundary, and connections to other folders.
   - Outline conventions for where future contributors should add new files.
2. **Integrity Check**:
   - Scan for dangling/unresolved imports or broken relative links.
   - Run available linters, type checks, or test suites (`npm test`, `pytest`, `cargo test`, `go test ./...`) if available in the workspace.
   - Summarize the transformation and report the results to the user.
