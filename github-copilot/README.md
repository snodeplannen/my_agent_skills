# GitHub Copilot – Agent Skills Guide

[GitHub Copilot](https://github.com/features/copilot) is GitHub's AI coding assistant, available in VS Code, JetBrains IDEs, Visual Studio, Neovim, and the GitHub CLI. It supports persistent, reusable instructions through **custom instructions** files and **agent skill** YAML definitions.

---

## Table of Contents

1. [Skill File Paths](#skill-file-paths)
2. [File & Directory Naming](#file--directory-naming)
3. [Supported Skill Features](#supported-skill-features)
4. [Custom Instructions Format](#custom-instructions-format)
5. [Agent Skills (Coding Agent)](#agent-skills-coding-agent)
6. [Workflows](#workflows)
7. [Checklists](#checklists)
8. [Cross-referencing Other Skill Files](#cross-referencing-other-skill-files)
9. [Knowledge Bases](#knowledge-bases)
10. [Best Practices](#best-practices)
11. [Known Quirks](#known-quirks)

---

## Skill File Paths

### Project-level instructions

| Path | Scope | Notes |
|---|---|---|
| `.github/copilot-instructions.md` | All Copilot features in this repo | Primary project instruction file |
| `.github/agents/*.yml` | Copilot coding agent only | Per-skill YAML definitions |
| `.github/instructions/*.instructions.md` | Scoped instructions (VS Code) | Supports `applyTo` glob filtering |

### Global (user-level) instructions

| Location | How to set |
|---|---|
| VS Code user settings | `github.copilot.chat.codeGeneration.instructions` (JSON array) |
| VS Code `settings.json` | Add objects with `text` or `file` keys pointing to `.md` files |
| GitHub Copilot settings (github.com) | Under *Copilot → Instructions* for personal/org account |

> **Precedence:** Global instructions are prepended first; project instructions follow. When both exist, both are injected.

---

## File & Directory Naming

```
your-project/
├── .github/
│   ├── copilot-instructions.md       ← primary instruction file (all Copilot features)
│   ├── agents/                       ← coding-agent skill definitions
│   │   ├── 01-setup-environment.yml
│   │   └── 02-run-tests.yml
│   └── instructions/                 ← scoped instruction files (VS Code extension ≥ 1.99)
│       ├── python.instructions.md    ← applied to **/*.py files
│       ├── react.instructions.md     ← applied to **/*.tsx files
│       └── pr-review.instructions.md ← applied manually or via applyTo
```

- `copilot-instructions.md` – plain Markdown, no frontmatter required.
- Agent skill files – **YAML** with a defined schema (see below).
- Scoped instruction files – Markdown with optional YAML frontmatter containing `applyTo`.

---

## Supported Skill Features

| Feature | Supported | Notes |
|---|---|---|
| Project-wide instructions | ✅ | `.github/copilot-instructions.md` |
| File-pattern scoped instructions | ✅ | `applyTo` frontmatter in `.instructions.md` files |
| Global user instructions | ✅ | VS Code settings or github.com |
| Agent coding skills (YAML) | ✅ | `.github/agents/*.yml` – Copilot coding agent only |
| Workflows (multi-step tasks) | ✅ | Via agent skill `steps` array |
| Checklists | ✅ | Markdown task lists in instruction files |
| Cross-referencing skill files | ✅ | Relative Markdown links + `file:` references in skills |
| Knowledge bases | ✅ | Bing index / GitHub docs (Enterprise) |
| MCP tool servers | ✅ | VS Code: configure in settings; CLI: `--mcp-config` |
| Custom chat participants | ✅ | VS Code extension API |
| Pull request summarisation | ✅ | Auto-generated PR descriptions |
| Code review instructions | ✅ | `.github/copilot-instructions.md` reviewed section |

---

## Custom Instructions Format

`.github/copilot-instructions.md` is plain Markdown. Keep it clear and direct:

```markdown
# Copilot Instructions

## General Style
- Use TypeScript everywhere; avoid plain JavaScript.
- Prefer functional components with hooks over class components.
- Use `pnpm` for package management; never commit a `package-lock.json`.

## Testing
- Write tests with Vitest.
- Every new function must have at least one unit test.
- Use `@testing-library/react` for component tests.

## Git Conventions
- Branch names: `feat/<ticket>-<slug>`, `fix/<ticket>-<slug>`.
- Commit messages follow Conventional Commits: `feat(scope): message`.
- Never force-push to `main`.

## Security
- Validate all user input with Zod schemas before processing.
- Never log sensitive fields (passwords, tokens, PII).
- Use environment variables for all secrets; no hard-coded values.
```

### Scoped Instruction Files (VS Code ≥ 1.99)

Place files with a `.instructions.md` extension in `.github/instructions/`. Add an optional `applyTo` frontmatter to restrict the file to certain paths:

```markdown
---
applyTo: "**/*.py"
---

# Python Instructions

- Use `uv` for virtual environments.
- All code must be compatible with Python 3.11+.
- Use `structlog` for logging; never use `print()` in production code.
```

---

## Agent Skills (Coding Agent)

GitHub Copilot's **coding agent** (available on Copilot Enterprise and some Copilot Individual plans) supports YAML-defined skills stored in `.github/agents/`.

### Skill Schema

```yaml
# .github/agents/run-tests.yml
name: run-tests
description: Run the full test suite and report results
steps:
  - name: Install dependencies
    run: pip install -e ".[dev]"
  - name: Run pytest
    run: pytest -q --tb=short
  - name: Upload coverage
    run: coverage xml && cat coverage.xml
```

| Field | Type | Required | Description |
|---|---|---|---|
| `name` | string | ✅ | Unique identifier; used to invoke the skill |
| `description` | string | ✅ | Shown in Copilot UI |
| `steps` | array | ✅ | Ordered list of steps |
| `steps[].name` | string | ✅ | Step label |
| `steps[].run` | string | ✅ | Shell command(s) to execute |
| `steps[].if` | string | ❌ | Conditional expression (GitHub Actions syntax) |
| `inputs` | map | ❌ | Parameterised inputs with `description` and `default` |

### Parameterised Skill

```yaml
name: create-feature-branch
description: Create a feature branch and push it
inputs:
  ticket:
    description: Jira ticket number
    required: true
  description:
    description: Short slug for the branch name
    required: true
steps:
  - name: Create branch
    run: git checkout -b feat/${{ inputs.ticket }}-${{ inputs.description }}
  - name: Push branch
    run: git push -u origin HEAD
```

---

## Workflows

Multi-step workflows are modelled as sequential `steps` in an agent skill YAML, or as numbered lists in `copilot-instructions.md`.

**YAML workflow:**

```yaml
name: feature-complete-workflow
description: Full workflow from ticket to open PR
steps:
  - name: Create branch
    run: git checkout -b feat/${{ inputs.ticket }}-${{ inputs.slug }}
  - name: Run existing tests
    run: pytest -q
  - name: Implement feature
    run: echo "Implement ${{ inputs.description }}"
  - name: Lint
    run: ruff check . --fix
  - name: Commit
    run: git add -A && git commit -m "feat(${{ inputs.ticket }}): ${{ inputs.description }}"
  - name: Open PR
    run: gh pr create --title "feat(${{ inputs.ticket }}): ${{ inputs.description }}" --body "Closes #${{ inputs.ticket }}"
```

**Markdown workflow (inside `copilot-instructions.md`):**

```markdown
## Bugfix Workflow

When asked to fix a bug:
1. Reproduce the bug with a failing test.
2. Identify the root cause.
3. Fix the code, not just the symptom.
4. Verify the test now passes.
5. Check for the same bug pattern elsewhere in the codebase.
6. Commit with `fix(<scope>): <description>`.
```

---

## Checklists

Embed Markdown task lists in `copilot-instructions.md` or instruction files:

```markdown
## PR Review Checklist

When reviewing or creating a PR, verify:
- [ ] No new `any` types without justification.
- [ ] All new endpoints have OpenAPI `@schema` annotations.
- [ ] Database migrations are reversible.
- [ ] Feature flags used for incomplete features.
- [ ] CHANGELOG.md updated.
- [ ] No secrets in diff (`gitleaks protect --staged`).
```

---

## Cross-referencing Other Skill Files

In `copilot-instructions.md` and `.instructions.md` files you can use standard Markdown relative links:

```markdown
See [architecture overview](../docs/architecture.md) before starting.
Follow the conventions in [CONTRIBUTING.md](../CONTRIBUTING.md).
```

In YAML skill files, use the `file:` prefix to reference another file's content:

```yaml
steps:
  - name: Read coding conventions
    run: cat .github/copilot-instructions.md
```

> Copilot does not automatically inline referenced files; the agent must explicitly read them as part of a step or the user must attach them with `#file:path` in the chat.

### Attaching Files in Chat

In the Copilot Chat UI, type `#file:<path>` to include a specific file:

```
#file:.github/copilot-instructions.md  Summarise the conventions.
```

---

## Knowledge Bases

**GitHub Copilot Enterprise** supports indexed knowledge bases:

- Configured at the organisation or enterprise level in GitHub settings.
- Can index GitHub repos, Confluence spaces, or custom Bing indexes.
- Referenced in chat with `#<knowledge-base-name>`.
- Individual repos can be included in or excluded from the index.

---

## Best Practices

1. **Use `.github/copilot-instructions.md` as the single source of truth** – don't split core conventions across multiple files unless you use scoped `.instructions.md` for file-type specifics.
2. **Be concise** – Copilot has a limited context budget for instructions; aim for < 500 lines total across all loaded instruction files.
3. **Use scoped instructions for large polyglot projects** – a Python rule file won't pollute TypeScript sessions.
4. **Name agent skills with a verb-noun pattern** – `run-tests.yml`, `create-branch.yml`, `deploy-staging.yml`.
5. **Parameterise skills** – avoid hard-coded values; use `inputs` so skills are reusable across projects.
6. **Commit instruction files** – they are project infrastructure and should be reviewed like code.
7. **Test skills in isolation** – run `gh copilot suggest` or the VS Code agent panel to verify each skill works before writing dependent skills.

---

## Known Quirks

- **`copilot-instructions.md` is case-sensitive on Linux** – the path must be exactly `.github/copilot-instructions.md`.
- **Instructions are not applied in classic inline completions** – they only affect Copilot Chat and the coding agent, not the ghost-text autocomplete.
- **Agent skills require a running environment** – the coding agent executes `run` commands in a sandboxed VM; local machine tools (Docker, custom binaries) may not be available.
- **`applyTo` glob matching uses VS Code's glob engine** – standard globs work; brace expansion `{a,b}` is supported but negation `!` must come as a separate entry.
- **Instruction file size limit** – individual instruction files should be under ~8 000 characters; larger files may be truncated.
- **MCP tool availability varies by client** – MCP tools configured in VS Code are not automatically available in the GitHub.com chat interface.
- **Coding agent is not available in all plans** – agent skills YAML is only processed when the coding agent feature is enabled for your account/org.
- **Sensitive data in instructions** – `.github/copilot-instructions.md` is committed to the repository and is therefore visible to anyone with repo access; never put secrets or personal data in instruction files.
