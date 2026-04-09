# Antigravity – Agent Skills Guide

[Antigravity](https://antigravity.google/) is Google's AI coding agent. It supports persistent instructions through **rules**, reusable **workflows**, and installable **skills**, all stored as Markdown files in your project or globally on your machine.

---

## Table of Contents

1. [Skill File Paths](#skill-file-paths)
2. [File & Directory Naming](#file--directory-naming)
3. [Supported Skill Features](#supported-skill-features)
4. [ANTIGRAVITY.md Format Reference](#antigravitymd-format-reference)
5. [Rule Types](#rule-types)
6. [Skills (agentskills.io)](#skills-agentskillsio)
7. [Workflows](#workflows)
8. [Checklists](#checklists)
9. [Cross-referencing Other Skill Files](#cross-referencing-other-skill-files)
10. [Best Practices](#best-practices)
11. [Known Quirks](#known-quirks)

---

## Skill File Paths

### Project-level

| Path | Purpose |
|---|---|
| `ANTIGRAVITY.md` | Primary instruction file; loaded automatically at session start |
| `.agents/rules/*.md` | Scoped rule files; activation type is set per file |
| `.agents/workflows/*.md` | Reusable workflow definitions; invoked with slash commands |
| `.agents/skills/<name>/SKILL.md` | Installable skills following the agentskills.io specification |

### Global (user-level)

| Platform | Path |
|---|---|
| Linux / macOS | `~/.config/antigravity/` |
| Windows | `%APPDATA%\antigravity\` |

> Global files are loaded for every project. Project-level files are merged on top of global files; project-level rules take precedence when there is a conflict.

---

## File & Directory Naming

```
your-project/
├── ANTIGRAVITY.md                    ← primary instruction file (plain Markdown)
└── .agents/
    ├── rules/
    │   ├── code-style.md             ← always-on rule
    │   ├── security.md               ← model-decision rule
    │   └── python.md                 ← glob-scoped rule (*.py)
    ├── workflows/
    │   ├── feature-workflow.md       ← /feature-workflow slash command
    │   └── release-workflow.md       ← /release-workflow slash command
    └── skills/
        └── code-review/
            ├── SKILL.md              ← required: metadata + instructions
            └── scripts/              ← optional: helper scripts
```

- All rule and workflow files are **plain Markdown** — no special frontmatter syntax is required for basic use.
- The `.agents/` directory should be committed to version control.
- `ANTIGRAVITY.md` at the project root takes priority over the global `ANTIGRAVITY.md`.

---

## Supported Skill Features

| Feature | Supported | Notes |
|---|---|---|
| Project-level instructions | ✅ | `ANTIGRAVITY.md` at project root |
| Global instructions | ✅ | `~/.config/antigravity/ANTIGRAVITY.md` |
| Rule scoping (glob patterns) | ✅ | Activate rules only for matching files |
| Rule activation types | ✅ | Manual, Always On, Model Decision, Glob |
| Workflows (slash commands) | ✅ | `/command-name` invokes `.agents/workflows/<name>.md` |
| Workflow chaining | ✅ | Workflows can invoke other workflows |
| Skills (agentskills.io) | ✅ | `.agents/skills/<name>/SKILL.md` |
| Cross-file references | ✅ | `@path/to/file` syntax |
| Checklists | ✅ | Markdown task lists |

---

## ANTIGRAVITY.md Format Reference

`ANTIGRAVITY.md` is read as plain Markdown. Use clear headings so Antigravity can navigate the document:

```markdown
# Project: OrderService

## Overview
A Node.js microservice that processes customer orders via a REST API.
Tech stack: Express · PostgreSQL · Redis · Docker.

## Repository Layout
- `src/` – application source code
- `tests/` – Jest test suite
- `migrations/` – database migration scripts
- `docs/` – API and architecture documentation

## Build & Run
```bash
# Install
npm ci

# Run locally
docker compose up -d db redis
npm run dev

# Test
npm test

# Lint
npm run lint
```

## Coding Conventions
- TypeScript everywhere; no plain JavaScript.
- `async/await` for all asynchronous operations; no callback patterns.
- Zod for all request validation.
- Use `winston` for logging; never use `console.log()` in production code.
- All DB access through the repository pattern in `src/repositories/`.

## Domain Glossary
- **Order** – a customer's request to purchase one or more products.
- **Fulfilment** – the process of picking, packing, and shipping an order.
```

---

## Rule Types

Antigravity supports four rule activation types. Declare the type in a YAML frontmatter block at the top of each rule file:

| Type | Frontmatter | When applied |
|---|---|---|
| Always On | `activation: always` | Injected into every request |
| Model Decision | `activation: model` | Applied when the agent's LLM judges it relevant |
| Glob | `activation: glob` + `globs:` list | Applied when a matched file is in context |
| Manual | `activation: manual` | Only when the user explicitly references the rule |

```markdown
---
activation: glob
globs:
  - "**/*.ts"
  - "**/*.tsx"
---

# TypeScript Rules

- Use strict mode: `"strict": true` in `tsconfig.json`.
- Prefer `interface` over `type` for object shapes.
- Never use `any`; use `unknown` and narrow the type.
```

---

## Skills (agentskills.io)

Antigravity supports the [agentskills.io](https://agentskills.io) skill format. Each skill is a subdirectory under `.agents/skills/` containing a required `SKILL.md` file.

### SKILL.md Format

```markdown
---
name: code-review
description: >
  Perform a structured code review on changed files. Use when asked to review
  code, check a diff, or audit a pull request.
license: MIT
compatibility: Antigravity 1.0+
metadata:
  author: your-github-handle
  version: "1.0"
---

# Code Review

Review all changed files and report findings grouped by severity.

## Steps

1. Read the diff and identify changed files.
2. For each file, check:
   - Logic errors or off-by-one mistakes
   - Missing error handling
   - Security issues (injection, exposed secrets, improper auth)
   - Test coverage gaps
3. Summarise findings as **Critical**, **Warning**, or **Info**.
4. Suggest concrete fixes for all Critical and Warning items.
```

### SKILL.md Frontmatter Fields

| Field | Required | Description |
|---|---|---|
| `name` | ✅ | Lowercase letters, numbers, hyphens; max 64 chars; must match directory name |
| `description` | ✅ | 1–1024 chars; say what the skill does and when to use it |
| `license` | ❌ | License name or reference to a bundled file |
| `compatibility` | ❌ | Environment requirements and dependencies (max 500 chars) |
| `metadata` | ❌ | Arbitrary key-value pairs (author, version, etc.) |
| `allowed-tools` | ❌ | Space-delimited list of pre-approved tools (experimental) |

### Optional Skill Subdirectories

| Directory | Purpose |
|---|---|
| `scripts/` | Executable helper scripts referenced by the skill |
| `references/` | Documentation or specification files |
| `assets/` | Templates, images, or other resources |

---

## Workflows

Workflows are Markdown files stored in `.agents/workflows/`. The file name (without `.md`) becomes the slash command name.

```markdown
<!-- .agents/workflows/feature-workflow.md -->
# Feature Workflow

Steps to implement a new feature from ticket to merged PR:

1. Create a feature branch: `git checkout -b feat/<ticket>-<slug>`.
2. Read `docs/architecture.md` for design constraints.
3. Write failing tests first.
4. Implement the feature.
5. Run the full test suite: `npm test`.
6. Run linters: `npm run lint` – zero errors.
7. Update `CHANGELOG.md` under `## Unreleased`.
8. Open a PR against `main` using the PR template.
```

Invoke with `/feature-workflow` in the Antigravity chat. Workflows can reference other workflows using `@workflow-name`.

---

## Checklists

Markdown task lists are interpreted as actionable checklists:

```markdown
## PR Checklist

- [ ] Tests written and passing
- [ ] Type annotations on all new functions
- [ ] Docstrings on all public methods
- [ ] `CHANGELOG.md` updated
- [ ] No secrets in diff
- [ ] Database migration included (if schema changed)
- [ ] API documentation updated (if API changed)
```

---

## Cross-referencing Other Skill Files

Use `@` references to point Antigravity to other files:

```markdown
See @docs/architecture.md for the system design before starting.
All API endpoints must follow the standards in @docs/api-guidelines.md.
```

Standard Markdown links also work:

```markdown
See [architecture](docs/architecture.md) before implementing any cross-service feature.
```

---

## Best Practices

1. **Put build commands early in `ANTIGRAVITY.md`** – Antigravity runs them to validate changes; make them easy to find.
2. **Use rule activation types intentionally** – prefer `glob` or `model` over `always` to avoid wasting context tokens on irrelevant rules.
3. **Add a domain glossary** – Antigravity is a general model; domain-specific terms should be defined explicitly.
4. **Create workflows for repetitive tasks** – any process you repeat more than twice deserves a `/workflow` command.
5. **Name skills and rules by concern** – `code-review/`, `python-style.md`, not `skill1/`, `rules.md`.
6. **Keep `ANTIGRAVITY.md` focused** – use `@references` to link to detailed docs rather than pasting everything inline.
7. **Commit all `.agents/` files** – they are project configuration and should be reviewed like code.

---

## Known Quirks

- **`ANTIGRAVITY.md` is not reloaded mid-session** – edits made during a session take effect only on the next session start.
- **Glob pattern matching is case-sensitive on Linux** – `**/*.TS` will not match `index.ts`; always use lowercase extensions in glob rules.
- **Workflow slash commands require exact file names** – a workflow in `feature-workflow.md` is invoked as `/feature-workflow`, not `/feature_workflow` or `/FeatureWorkflow`.
- **`activation: model` rules are non-deterministic** – the LLM decides relevance, so the same rule may or may not fire across different sessions for similar prompts. Use `activation: always` for critical conventions.
- **`allowed-tools` in SKILL.md is experimental** – behaviour may change across Antigravity versions; avoid relying on it for production skills.
