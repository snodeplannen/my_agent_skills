# Generic Agent Skills – Portable & agentskills.io Format

This folder contains agent-agnostic skills – instructions and conventions that are useful across multiple AI coding agents and can be adapted to any platform. It also documents the **[agentskills.io](https://agentskills.io)** community standard for sharing reusable agent skills.

---

## Table of Contents

1. [What Are Generic Skills?](#what-are-generic-skills)
2. [Skill File Paths](#skill-file-paths)
3. [File & Directory Naming](#file--directory-naming)
4. [Supported Skill Features](#supported-skill-features)
5. [AGENTS.md – The Universal Memory File](#agentsmd--the-universal-memory-file)
6. [agentskills.io Skill Format](#agentskillsio-skill-format)
7. [Adapting Skills to Specific Agents](#adapting-skills-to-specific-agents)
8. [Workflows](#workflows)
9. [Checklists](#checklists)
10. [Cross-referencing Other Skill Files](#cross-referencing-other-skill-files)
11. [Best Practices](#best-practices)
12. [Known Quirks & Portability Gotchas](#known-quirks--portability-gotchas)

---

## What Are Generic Skills?

A generic skill is a skill written to be **agent-independent**:

- Uses plain Markdown (no agent-specific frontmatter).
- Relies only on conventions that are widely understood across LLMs.
- Can be copied to any agent's skill directory with minimal modification.

Generic skills are the right choice when:
- You switch between multiple agents on the same project.
- You want to share skills with other developers who may use different agents.
- You are publishing skills to the [agentskills.io](https://agentskills.io) community repository.

---

## Skill File Paths

### Recommended Universal Locations

| File | Purpose |
|---|---|
| `AGENTS.md` | Primary project-wide instruction file (recognised by OpenAI Codex, Devin, and others) |
| `CLAUDE.md` | Claude Code (symlink or copy of `AGENTS.md`) |
| `GEMINI.md` | Gemini Code Assist (symlink or copy) |
| `.github/copilot-instructions.md` | GitHub Copilot (symlink or copy) |
| `.cursorrules` | Cursor (symlink or copy) |

**The canonical source is `AGENTS.md`** – other files can be symlinks or identical copies.

### Symlinking Strategy (macOS / Linux)

```bash
# From the project root
ln -s AGENTS.md CLAUDE.md
ln -s AGENTS.md GEMINI.md
ln -s AGENTS.md .cursorrules
cp AGENTS.md .github/copilot-instructions.md  # Copilot requires a real file in .github/
```

### Windows Symlink Strategy

```powershell
# Run as Administrator
New-Item -ItemType SymbolicLink -Path "CLAUDE.md"  -Target "AGENTS.md"
New-Item -ItemType SymbolicLink -Path "GEMINI.md"  -Target "AGENTS.md"
New-Item -ItemType SymbolicLink -Path ".cursorrules" -Target "AGENTS.md"
Copy-Item "AGENTS.md" ".github\copilot-instructions.md"
```

---

## File & Directory Naming

```
your-project/
├── AGENTS.md                          ← universal memory (source of truth)
├── CLAUDE.md                          ← symlink → AGENTS.md
├── GEMINI.md                          ← symlink → AGENTS.md
├── .cursorrules                       ← symlink → AGENTS.md
├── .github/
│   └── copilot-instructions.md        ← copy of AGENTS.md (real file required)
└── .agentskills/
    ├── skills/
    │   ├── code-review.md             ← portable skill definition
    │   ├── commit-message.md
    │   └── security-audit.md
    └── workflows/
        ├── feature-workflow.md
        └── release-workflow.md
```

---

## Supported Skill Features

| Feature | Universal Support | Notes |
|---|---|---|
| Plain Markdown instructions | ✅ | Understood by all major agents |
| Numbered step workflows | ✅ | All agents follow numbered lists |
| Markdown checklists | ✅ | `- [ ]` syntax is widely supported |
| Relative file references | ⚠️ | Syntax varies by agent (`@file` vs `#file:`) |
| YAML frontmatter | ⚠️ | Only some agents parse frontmatter |
| Custom slash commands | ❌ | Agent-specific; not portable |
| Agent skill YAML (`.github/agents/*.yml`) | ❌ | GitHub Copilot only |
| MCP tool definitions | ❌ | Agent-specific configuration |
| Glob-based scoping | ⚠️ | Cursor MDC and Copilot `.instructions.md` only |

---

## AGENTS.md – The Universal Memory File

`AGENTS.md` is the community-converging standard for project-level AI agent instructions. It is recognised natively by:

- **OpenAI Codex** (the origin of the `AGENTS.md` convention)
- **Devin** (Cognition AI)
- **SWE-agent**
- **AutoCodeRover**
- Many open-source coding agent frameworks

Claude Code, Gemini, and GitHub Copilot do **not** load `AGENTS.md` natively by name, but they will read it if you reference it in their native instruction file.

### AGENTS.md Template

```markdown
# <Project Name>

## Purpose
One paragraph describing what this project does and who it is for.

## Repository Layout
Describe the top-level directory structure concisely.

## Setup
```bash
# Minimal commands to get a working dev environment
<install command>
<start command>
```

## How to Run Tests
```bash
<test command>
```

## How to Lint / Format
```bash
<lint command>
```

## Architecture Notes
Brief description of key design decisions, patterns used, and important modules.

## Coding Conventions
- Language version and runtime requirements.
- Formatting tool and configuration.
- Linting tool and configuration.
- Naming conventions.
- Error handling approach.
- Logging approach.

## Common Tasks
Short recipes for the most frequent tasks a contributor will perform.

## Do Not
Explicit list of things the agent must never do (e.g. "never modify migration files directly").
```

---

## agentskills.io Skill Format

[agentskills.io](https://agentskills.io) is a community platform for sharing, discovering, and rating AI agent skills. Skills are stored as Markdown files with an optional YAML frontmatter header.

### Skill File Structure

```markdown
---
name: conventional-commits
version: 1.0.0
description: Enforce Conventional Commits specification for all commit messages
tags: [git, commits, workflow]
agents: [cursor, claude-code, github-copilot, google-gemini, generic]
author: your-github-handle
license: MIT
---

# Conventional Commits

All commit messages must follow the [Conventional Commits](https://www.conventionalcommits.org/) specification.

## Format

```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

## Types

| Type | When to use |
|---|---|
| `feat` | New feature |
| `fix` | Bug fix |
| `docs` | Documentation only |
| `style` | Formatting, no logic change |
| `refactor` | Code restructure, no behaviour change |
| `test` | Adding or fixing tests |
| `chore` | Build, CI, dependency updates |
| `perf` | Performance improvement |
| `ci` | CI configuration changes |

## Rules

- Subject line must be ≤ 72 characters.
- Subject must use imperative mood: "add feature" not "added feature".
- Do not end the subject line with a period.
- Breaking changes must include `BREAKING CHANGE:` in the footer.
- Reference issue numbers in the footer: `Closes #123`.
```

### Frontmatter Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `name` | string | ✅ | Unique skill identifier (kebab-case) |
| `version` | semver | ✅ | Skill version |
| `description` | string | ✅ | One-line summary |
| `tags` | string[] | ✅ | Searchable tags |
| `agents` | string[] | ✅ | Compatible agents |
| `author` | string | ✅ | GitHub username or email |
| `license` | string | ✅ | SPDX license identifier |
| `requires` | string[] | ❌ | Other skills this one depends on |
| `conflicts` | string[] | ❌ | Skills that conflict with this one |

---

## Adapting Skills to Specific Agents

When porting a generic skill to a specific agent:

### → Cursor

Wrap the Markdown body in a `.mdc` file with appropriate frontmatter:

```mdc
---
description: "Enforce Conventional Commits"
alwaysApply: true
---

<paste generic skill body here>
```

### → Claude Code

Drop the Markdown body directly into `CLAUDE.md` or a `.claude/commands/` file. No conversion needed.

### → GitHub Copilot

Drop the Markdown body into `.github/copilot-instructions.md`. For a scoped version, create `.github/instructions/git.instructions.md`.

### → Gemini Code Assist

Drop the Markdown body into `GEMINI.md` or `.gemini/styleguide.md`. No conversion needed.

---

## Workflows

Generic workflows use numbered Markdown lists and are understood by all agents:

```markdown
## Feature Development Workflow

When asked to implement a new feature:

1. **Understand the requirement** – read the issue or task description carefully; ask clarifying questions if anything is ambiguous.
2. **Explore the codebase** – read related files before writing any code.
3. **Write tests first** – create a failing test that captures the expected behaviour.
4. **Implement** – make the test pass with the simplest correct implementation.
5. **Refactor** – clean up without changing behaviour; run tests after every change.
6. **Lint and format** – run the project's linter and formatter.
7. **Document** – update docstrings, `README.md`, and `CHANGELOG.md` as needed.
8. **Commit** – use Conventional Commits format.
9. **Open PR** – fill in the PR template; link the issue.
```

---

## Checklists

Markdown task lists are universally understood:

```markdown
## Code Review Checklist

- [ ] Code solves the stated problem
- [ ] Edge cases are handled
- [ ] Error conditions are handled gracefully
- [ ] No hardcoded secrets or credentials
- [ ] No commented-out dead code
- [ ] Tests cover the new/changed behaviour
- [ ] Public APIs are documented
- [ ] Performance implications considered
- [ ] Security implications considered
- [ ] Accessibility implications considered (for UI changes)
```

---

## Cross-referencing Other Skill Files

Use standard Markdown relative links – every agent can follow them if given the instruction to read referenced files:

```markdown
Before writing any code, read the following:
- [Architecture overview](docs/architecture.md)
- [API guidelines](docs/api-guidelines.md)
- [Security policy](SECURITY.md)
```

For agents that support `@` references (Claude Code, Gemini), you can also use:

```markdown
See @docs/architecture.md and @CONTRIBUTING.md for context.
```

---

## Best Practices

1. **Write for the lowest common denominator** – if a convention cannot be expressed in plain Markdown, it is not truly portable.
2. **Avoid agent-specific syntax in `AGENTS.md`** – no `@mentions`, no YAML frontmatter, no `${{ inputs.x }}` templates.
3. **Prioritise the "Do Not" section** – agents are more reliable at avoiding bad patterns than at always following complex patterns.
4. **Use examples** – concrete before/after code examples are more effective than abstract rules.
5. **Semantic versioning for skills** – increment versions when skills change meaning; this helps teams track which version is deployed.
6. **Publish portable skills to agentskills.io** – generic skills benefit the whole community; private skills stay in `project/` folders.
7. **Test portability** – run the same task prompt with each agent you intend to support; verify consistent results.

---

## Known Quirks & Portability Gotchas

- **`AGENTS.md` is not natively loaded by Claude, Copilot, or Gemini** – you must either symlink/copy it or reference it from their native instruction file.
- **Symlinks may not work on Windows without elevated permissions** – use file copies on Windows CI or devcontainers.
- **File size limits vary** – Cursor rules: ~4,000 tokens per rule; Copilot instructions: ~8,000 characters; Claude Code and Gemini: much larger. Keep the canonical `AGENTS.md` concise and use `@references` for detail.
- **Numbered lists vs. checklists** – some agents (especially in inline completion mode) may not process `- [ ]` checklists as action items; use numbered lists for critical workflow steps.
- **Code blocks in instructions** – some agents execute code blocks they see in instructions; wrap examples in clear "do not run this, it is an example" language if needed.
- **Instruction file conflicts** – if `AGENTS.md` and a native file (e.g., `CLAUDE.md`) contain contradictory instructions, the native file usually wins. Keep them in sync.
- **YAML frontmatter ignored by some agents** – Claude Code and Gemini treat YAML frontmatter as body text rather than metadata. This is harmless but looks odd; omit frontmatter from shared versions.
