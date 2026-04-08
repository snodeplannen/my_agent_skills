# Google Gemini Code Assist & Jules – Agent Skills Guide

This folder covers two Google AI coding products:

- **[Gemini Code Assist](https://cloud.google.com/gemini/docs/codeassist/overview)** – Google's AI coding assistant, available in VS Code, JetBrains IDEs, and as an API. The successor to Duet AI.
- **[Jules](https://jules.google)** – Google's autonomous AI coding agent that works asynchronously on GitHub issues and pull requests.

Both products share the Google Gemini model family and support overlapping instruction mechanisms, but have different entry points and skill file conventions.

---

## Table of Contents

1. [Skill File Paths](#skill-file-paths)
2. [File & Directory Naming](#file--directory-naming)
3. [Supported Skill Features](#supported-skill-features)
4. [GEMINI.md Format Reference](#geminimd-format-reference)
5. [Style Guide File](#style-guide-file)
6. [Jules – Autonomous Agent Mode](#jules--autonomous-agent-mode)
7. [Workflows](#workflows)
8. [Checklists](#checklists)
9. [Cross-referencing Other Skill Files](#cross-referencing-other-skill-files)
10. [Best Practices](#best-practices)
11. [Known Quirks](#known-quirks)

---

## Skill File Paths

### Gemini Code Assist – Project-level

| Path | Notes |
|---|---|
| `GEMINI.md` | Primary project memory file; loaded automatically |
| `.gemini/styleguide.md` | Style guide injected into every coding request |
| `.gemini/context.md` | Additional project context (architecture, glossary, etc.) |

### Gemini Code Assist – Global (user-level)

| OS | Path |
|---|---|
| Windows | `%USERPROFILE%\.gemini\GEMINI.md` |
| macOS / Linux | `~/.gemini/GEMINI.md` |

> Global `GEMINI.md` is loaded for every project. Project-level files are merged on top of the global file.

### Jules – Autonomous Agent

Jules reads context from:

| Source | Notes |
|---|---|
| `GEMINI.md` (project root) | Primary instruction file; Jules reads this before starting any task |
| GitHub issue body / PR description | The task specification Jules acts on |
| Repository `README.md` | Background context about the project |
| Open/referenced code files | Jules reads relevant files as it plans its work |

---

## File & Directory Naming

```
your-project/
├── GEMINI.md                  ← primary memory file (plain Markdown)
└── .gemini/
    ├── styleguide.md          ← injected into every code-generation request
    └── context.md             ← architecture & domain knowledge
```

- All files are **plain Markdown** – no special frontmatter syntax is required.
- The `.gemini/` directory is hidden by convention (dot-prefix) and should be committed to version control.
- `GEMINI.md` at the project root takes priority over `~/.gemini/GEMINI.md`.

---

## Supported Skill Features

| Feature | Gemini Code Assist | Jules | Notes |
|---|---|---|---|
| Project memory | ✅ | ✅ | `GEMINI.md` |
| Global memory | ✅ | ❌ | `~/.gemini/GEMINI.md` |
| Style guide injection | ✅ | ✅ | `.gemini/styleguide.md` |
| Custom slash commands | ❌ | ❌ | Not supported (use IDE shortcuts) |
| Autonomous task execution | ❌ | ✅ | Jules only |
| GitHub issue integration | ❌ | ✅ | Jules triggered by issue assignment |
| PR creation | ❌ | ✅ | Jules opens PRs automatically |
| MCP tool servers | ✅ | ❌ | VS Code extension supports MCP |
| Workflows | ⚠️ | ✅ | Markdown steps in `GEMINI.md` |
| Checklists | ✅ | ✅ | Markdown task lists |
| Cross-file references | ✅ | ✅ | `@path/to/file` syntax |
| Web grounding | ✅ | ✅ | Gemini has real-time web access |
| Long-context (1M tokens) | ✅ | ✅ | Entire repos can fit in context |

---

## GEMINI.md Format Reference

`GEMINI.md` is read as plain Markdown. Use clear headings so Gemini can navigate the document:

```markdown
# Project: InventoryService

## Overview
A Python microservice that manages warehouse inventory via a REST API.
Tech stack: FastAPI · PostgreSQL · Redis · Docker.

## Repository Layout
- `src/` – application source code
- `tests/` – pytest test suite
- `migrations/` – Alembic migration scripts
- `docs/` – API and architecture documentation

## Build & Run
```bash
# Install
uv sync

# Run locally
docker compose up -d db redis
uvicorn src.main:app --reload

# Test
pytest -q

# Lint
ruff check . && mypy src/
```

## Coding Conventions
- Python 3.12+; use the latest language features.
- Async everywhere: `async def` for all route handlers and service methods.
- Pydantic v2 for all data models and validation.
- Use `structlog` for logging; never use `print()` or bare `logging`.
- All DB access through the repository pattern in `src/repositories/`.

## Domain Glossary
- **SKU** – Stock Keeping Unit; unique product identifier.
- **Bin** – A physical storage location in the warehouse.
- **Putaway** – The process of placing received goods into bins.
```

---

## Style Guide File

`.gemini/styleguide.md` is injected into every code-generation and review request. Keep it focused on style rules:

```markdown
# Code Style

## Naming
- Classes: `PascalCase`
- Functions/variables: `snake_case`
- Constants: `SCREAMING_SNAKE_CASE`
- Private members: prefix with `_`

## Formatting
- Line length: 88 characters (Black default).
- Strings: double quotes.
- Imports: `isort` order (stdlib → third-party → local).

## Documentation
- All public functions must have a one-line docstring.
- Complex logic requires inline comments.
- Never leave TODO comments without a linked issue number.

## Error Handling
- Raise specific exception types; never `raise Exception(...)`.
- Log the exception context before re-raising.
- Use `contextlib.suppress` for intentionally swallowed exceptions.
```

---

## Jules – Autonomous Agent Mode

Jules is assigned work via GitHub issues:

1. **Assign Jules** to a GitHub issue (label or direct assignment depending on org settings).
2. Jules reads the issue, the repository `GEMINI.md`, and relevant source files.
3. Jules creates a plan, implements the changes, runs tests, and opens a PR.
4. Jules posts progress updates as issue comments.

### Writing Issues Jules Can Act On

| Principle | Example |
|---|---|
| Be specific | "Add a `DELETE /inventory/{sku}` endpoint that soft-deletes the SKU and returns 204" |
| Link context | "See the existing `GET /inventory/{sku}` implementation in `src/routes/inventory.py`" |
| Define done | "All existing tests must pass; add at least one test for the new endpoint" |
| Specify constraints | "Do not use raw SQL; use the repository pattern as in `src/repositories/inventory.py`" |

### GEMINI.md for Jules

Add a `## Jules Workflow` section to `GEMINI.md` to guide autonomous behaviour:

```markdown
## Jules Workflow

When implementing any change:
1. Read the issue description and all linked files.
2. Check `docs/architecture.md` for design constraints.
3. Write or update tests **before** changing application code.
4. Run `pytest -q` – must be green before committing.
5. Run `ruff check . --fix && mypy src/` – zero errors.
6. Commit with Conventional Commits format.
7. Open a PR and fill in the PR template at `.github/pull_request_template.md`.
```

---

## Workflows

Define workflows as numbered lists in `GEMINI.md`:

```markdown
## Standard Feature Workflow

1. Create a feature branch: `git checkout -b feat/<issue-number>-<slug>`.
2. Read `docs/adr/` for any relevant architecture decision records.
3. Update `docs/openapi.yaml` if the public API changes.
4. Write failing tests first.
5. Implement the feature.
6. Run the full test suite: `pytest -q`.
7. Run linters: `ruff check . --fix && mypy src/`.
8. Update `CHANGELOG.md` under `## Unreleased`.
9. Push and open a PR against `main`.
```

---

## Checklists

Markdown task lists are interpreted by both Gemini Code Assist and Jules:

```markdown
## PR Checklist

- [ ] Tests written and passing
- [ ] Type annotations on all new functions
- [ ] Docstrings on all public methods
- [ ] `CHANGELOG.md` updated
- [ ] No secrets in diff
- [ ] Database migration included (if schema changed)
- [ ] OpenAPI spec updated (if API changed)
```

---

## Cross-referencing Other Skill Files

Use `@` references to point to other files:

```markdown
See @docs/architecture.md for the system design.
All API endpoints must follow the standards in @docs/api-guidelines.md.
```

Standard Markdown links also work and Gemini will attempt to read the referenced file:

```markdown
See [architecture](docs/architecture.md) before implementing any cross-service feature.
```

---

## Best Practices

1. **Keep `GEMINI.md` under 2,000 lines** – even though Gemini supports 1M-token context, a focused `GEMINI.md` gets better results than a massive dump of documentation.
2. **Put build commands early** – Gemini (and Jules) will run them to validate changes; make them easy to find.
3. **Add a domain glossary** – Gemini is a general model; domain-specific terms (SKU, Putaway, etc.) should be defined.
4. **Write Jules issues like tickets** – clear acceptance criteria, specific file references, and explicit constraints lead to better autonomous results.
5. **Use `.gemini/styleguide.md` for style rules** – this keeps `GEMINI.md` focused on architecture and keeps style concerns in one place.
6. **Commit all `.gemini/` files** – they are project configuration and should be reviewed like code.
7. **Test Jules on small tasks first** – start with clearly scoped, low-risk tasks (add a new route, fix a specific bug) before giving Jules complex multi-file changes.

---

## Known Quirks

- **`GEMINI.md` vs `README.md`** – Jules reads both; don't duplicate information between them.
- **Jules sandbox limitations** – Jules executes commands in a sandboxed environment; it cannot access external services (databases, APIs) at runtime. Use mocks in tests.
- **Jules re-reads the issue on each iteration** – keep issue descriptions stable; editing an issue description while Jules is working may cause inconsistent behaviour.
- **`.gemini/styleguide.md` is loaded for every request** – keep it concise (< 200 lines) to avoid wasting context tokens.
- **Web grounding is on by default** – Gemini may augment its answers with live web search results; this is generally helpful but can introduce information not in your codebase. Pin library versions in `GEMINI.md` if consistency matters.
- **Long-context does not mean unlimited** – Gemini 1.5 Pro supports 1 million tokens but API pricing and latency increase with context size; don't include entire build artefacts in context.
- **Jules PR branch names** – Jules uses its own branch naming scheme; you cannot customise it through `GEMINI.md` today.
- **Gemini Code Assist MCP is VS Code-only** – JetBrains and CLI integrations do not currently support MCP tool servers.
