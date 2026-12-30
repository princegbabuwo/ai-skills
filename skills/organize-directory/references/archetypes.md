# Established Directory Archetypes & Connectivity Matrix

This reference provides established, industry-standard directory layouts and their interconnection rules for various software domains, data workflows, and repositories.

---

## 1. Web Application / Fullstack (TypeScript / JavaScript)

### Directory Structure
```text
project-root/
├── public/                 # Static assets directly served by web server
│   ├── favicon.ico
│   └── robots.txt
├── src/                    # Primary application source
│   ├── assets/             # Bundled media (SVGs, images, fonts)
│   ├── components/         # Reusable UI components
│   │   ├── common/         # Buttons, inputs, modals, layout primitives
│   │   └── index.ts        # Barrel export for external consumption
│   ├── features/           # Domain/feature modules (slices)
│   │   ├── auth/           # Feature-specific components, hooks, api
│   │   └── dashboard/
│   ├── hooks/              # Global custom React/Vue hooks
│   ├── layouts/            # Page shell templates (Sidebar, Header, Footer)
│   ├── services/           # HTTP/API clients, SDK wrappers, external integrations
│   ├── stores/             # Global state management (Zustand, Redux, Pinia)
│   ├── types/              # Global TypeScript interfaces & type definitions
│   └── utils/              # Pure utility functions (formatting, date, math)
├── tests/                  # Integration and End-to-End test suites
│   ├── e2e/
│   └── setup.ts
├── package.json
└── tsconfig.json
```

### Connectivity Flow & Boundary Rules
- **Dependency Flow**: `features` & `pages` $\rightarrow$ `components` & `hooks` $\rightarrow$ `services` & `stores` $\rightarrow$ `utils` & `types`.
- **Strict Rule**: `utils/` and `types/` must never import from `components/` or `features/`.
- **Inter-Feature Communication**: Features must not import directly from another feature's internal folders; use public barrel files (`features/auth/index.ts`) or pass data through shared `stores/` or `services/`.

---

## 2. Backend / Microservice (Clean Architecture / Layered)

### Directory Structure
```text
backend-service/
├── cmd/                    # Application entry points (main binaries)
│   └── server/
│       └── main.go (or index.ts / main.py)
├── internal/ (or src/)
│   ├── api/                # Delivery layer / HTTP controllers & routers
│   │   ├── middleware/     # Request validation, auth, CORS, logging
│   │   └── routes/         # Endpoint definitions and handler bindings
│   ├── domain/             # Core business entities & domain models (zero external deps)
│   ├── services/           # Business logic & use case orchestrators
│   ├── repositories/       # Data persistence & database queries (Postgres, Mongo, Redis)
│   ├── integrations/       # 3rd-party vendor clients (Stripe, Twilio, SendGrid)
│   └── config/             # Environment parsing, secrets, configuration structs
├── migrations/             # SQL migration files
├── tests/                  # Unit and integration tests mirroring internal/
│   ├── unit/
│   └── integration/
├── scripts/                # Database seeding, deployment, and maintenance scripts
├── Dockerfile
└── README.md
```

### Connectivity Flow & Boundary Rules
- **Dependency Inversion**: `api/routes` $\rightarrow$ `services` $\rightarrow$ `repositories` & `integrations` $\rightarrow$ `domain`.
- **Domain Purity**: `domain/` contains pure schemas/entities with no dependencies on HTTP frameworks, ORMs, or databases.
- **Repository Isolation**: `api/` must never directly call `repositories/`; all database operations flow through `services/`.

---

## 3. Python Data Science / Machine Learning Project

### Directory Structure (Cookiecutter-Inspired)
```text
ml-project/
├── data/
│   ├── raw/                # Immutable original source data dumps
│   ├── interim/            # Intermediate transformed/cleaned datasets
│   └── processed/          # Final feature sets ready for training/modeling
├── notebooks/              # Exploratory analysis and scratchpads (prefixed by sequence)
│   ├── 01_eda.ipynb
│   └── 02_model_eval.ipynb
├── src/                    # Reusable Python package
│   ├── __init__.py
│   ├── data/               # Scripts to fetch, download, or ingest raw data
│   ├── features/           # Feature engineering and transformation pipelines
│   ├── models/             # Model architectures, training routines, and inference
│   └── visualization/      # Plotting scripts, dashboards, and reporting helpers
├── models/                 # Serialized weights, checkpoints, pickle/onnx artifacts
├── reports/                # Generated analysis, figures, and presentation summaries
│   └── figures/
├── tests/                  # Pytest unit tests for src/ modules
├── pyproject.toml
└── README.md
```

### Connectivity Flow & Boundary Rules
- **Data Lineage**: `data/raw` $\rightarrow$ `src/data` $\rightarrow$ `data/interim` $\rightarrow$ `src/features` $\rightarrow$ `data/processed` $\rightarrow$ `src/models` $\rightarrow$ `models/`.
- **Notebook Hygiene**: Notebooks import from `src.*` rather than defining monolithic code blocks in cells; helper functions discovered in notebooks are refactored into `src/`.

---

## 4. Documentation & Knowledge Hub

### Directory Structure
```text
docs-hub/
├── getting-started/        # Installation, quickstarts, and onboarding
│   ├── installation.md
│   └── quickstart.md
├── architecture/           # System design, ADRs (Decisions), data flow diagrams
│   ├── adr/
│   │   └── 0001-use-postgres.md
│   └── system-overview.md
├── guides/                 # How-to articles and procedural workflows
│   ├── deployment.md
│   └── troubleshooting.md
├── reference/              # Comprehensive API, CLI, and configuration reference
│   ├── cli-commands.md
│   └── api-spec.md
├── assets/                 # Shared media referenced across documentation
│   └── diagrams/
│       └── architecture.png
└── README.md               # Master index table linking to all sections
```

### Connectivity Flow & Boundary Rules
- **Master Index**: `README.md` serves as the table of contents with relative Markdown links (`[Quickstart](getting-started/quickstart.md)`).
- **Asset Centralization**: All images and diagrams reside in `assets/` to avoid broken duplicate media.

---

## 5. General / Multi-Purpose Project or Workspace

### Directory Structure
```text
workspace/
├── docs/                   # Specifications, project notes, proposals
├── src/                    # All source files and implementation modules
├── scripts/                # Automation, shell scripts, utility tools
├── tests/                  # Test suites or validation scripts
├── config/                 # Static configs, environment templates, schemas
├── assets/                 # Non-code assets (media, documents, templates)
└── README.md               # Overview of project and directory purposes
```

---

## `DIR_MAP.md` Template

When creating the navigation manifest at the conclusion of organization, format it as follows:

```markdown
# Directory Map & Architecture Overview

## Layout
```text
<ASCII tree representation>
```

## Directory Responsibilities & Interconnections

| Directory | Purpose / Domain | Allowed Dependencies | Inbound Consumers |
| :--- | :--- | :--- | :--- |
| `src/components` | Reusable UI widgets | `src/utils`, `src/types` | `src/features`, `src/pages` |
| `src/services`   | Network & external API calls | `src/types`, `src/utils` | `src/features`, `src/hooks` |
| `src/utils`      | Pure helper functions | None (Pure) | Entire project |

## Contribution Guidelines for New Files
- Place new reusable UI components into `src/components/common/` and export via `src/components/index.ts`.
- Pure business logic belongs in `src/services/` with comprehensive unit tests in `tests/`.
- Do not create flat files in the root folder; place configs in `config/` or scripts in `scripts/`.
```
