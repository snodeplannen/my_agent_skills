# Claude Code – Agent Skills Guide

[Claude Code](https://docs.anthropic.com/claude-code) is Anthropic's agentic coding tool. It runs as a CLI, an SDK, and an IDE extension, and supports persistent context through **CLAUDE.md** memory files and custom slash commands.

---

## Table of Contents

1. [Skill File Paths](#skill-file-paths)
2. [File & Directory Naming](#file--directory-naming)
3. [Supported Skill Features](#supported-skill-features)
4. [CLAUDE.md Format Reference](#claudemd-format-reference)
5. [Memory Types](#memory-types)
6. [Custom Slash Commands](#custom-slash-commands)
7. [Workflows](#workflows)
8. [Checklists](#checklists)
9. [Cross-referencing Other Skill Files](#cross-referencing-other-skill-files)
10. [MCP Tool Integration](#mcp-tool-integration)
11. [Best Practices](#best-practices)
12. [Known Quirks](#known-quirks)

---

## Skill File Paths

### Global (user-level)

| OS | Path |
|---|---|
| Windows | `%USERPROFILE%\.claude\CLAUDE.md` |
| macOS / Linux | `~/.claude/CLAUDE.md` |

The global `CLAUDE.md` is loaded for **every** Claude Code session regardless of working directory.

### Project-level

| Path | Notes |
|---|---|
| `<project-root>/CLAUDE.md` | Loaded automatically when Claude Code is started from that directory |
| `<project-root>/.claude/CLAUDE.md` | Alternative location; also loaded automatically |

### Subdirectory memories

You can place a `CLAUDE.md` in any subdirectory. Claude Code loads it when it navigates into that directory during a task:

```
my-project/
├── CLAUDE.md                   ← project-wide instructions
├── frontend/
│   └── CLAUDE.md               ← frontend-specific instructions
└── backend/
    └── CLAUDE.md               ← backend-specific instructions
```

### Custom commands directory

```
~/.claude/commands/             ← global slash commands
<project-root>/.claude/commands/ ← project-scoped slash commands
```

---

## File & Directory Naming

```
your-project/
├── CLAUDE.md                   ← primary project memory (plain Markdown)
└── .claude/
    ├── CLAUDE.md               ← alternative project memory location
    └── commands/
        ├── review.md           ← defines /project:review command
        ├── deploy.md           ← defines /project:deploy command
        └── test-coverage.md    ← defines /project:test-coverage command
```

Global commands live in `~/.claude/commands/` and are invoked as `/user:<name>`.  
Project commands live in `.claude/commands/` and are invoked as `/project:<name>`.

---

## Supported Skill Features

| Feature | Supported | Notes |
|---|---|---|
| Project-level memory | ✅ | `CLAUDE.md` at project root |
| Global memory | ✅ | `~/.claude/CLAUDE.md` |
| Subdirectory memory | ✅ | `CLAUDE.md` in any sub-folder |
| Custom slash commands | ✅ | `.claude/commands/*.md` |
| Parameterised commands | ✅ | `$ARGUMENTS` placeholder |
| MCP tool servers | ✅ | Configured via `claude mcp add` |
| Bash command allow-list | ✅ | `allowed_tools` in settings |
| Workflows (multi-step) | ✅ | Numbered lists in `CLAUDE.md` or commands |
| Checklists | ✅ | Markdown task lists |
| Cross-file references | ✅ | `@path/to/file` syntax |
| Image / screenshot context | ✅ | Drag-and-drop into CLI |
| Web search | ⚠️ | Via MCP tool only |

---

## CLAUDE.md Format Reference

`CLAUDE.md` is **plain Markdown** – no special frontmatter required. Claude Code reads the entire file into context.

```markdown
# Project: MyApp

## Build & Test Commands
- Install deps: `pip install -e ".[dev]"`
- Run tests: `pytest -q`
- Lint: `ruff check . && mypy .`
- Format: `ruff format .`

## Architecture Overview
MyApp is a FastAPI service backed by PostgreSQL. The main modules are:
- `app/api/` – HTTP route handlers
- `app/services/` – business logic
- `app/models/` – SQLAlchemy ORM models

## Coding Conventions
- Use `async/await` throughout; no sync DB calls.
- Pydantic v2 models for all request/response schemas.
- Raise `HTTPException` with explicit status codes; never return 200 on error.
- All new code must have type annotations.

## Important Files
- `docs/architecture.md` – system design
- `docs/api.md` – public API contract
- `.env.example` – required environment variables
```

### Recommended Sections

| Section | Purpose |
|---|---|
| Build & Test Commands | Prevents Claude from guessing how to run/test the project |
| Architecture Overview | Gives Claude a mental model without reading all source files |
| Coding Conventions | Style rules, preferred libraries, anti-patterns to avoid |
| Important Files | Pointers to docs Claude should read before starting a task |
| Workflow | Step-by-step process for common tasks (feature, bugfix, release) |

---

## Memory Types

Claude Code uses a three-level memory hierarchy:

| Level | File | Scope | Persists across sessions |
|---|---|---|---|
| Global | `~/.claude/CLAUDE.md` | All projects | ✅ |
| Project | `<root>/CLAUDE.md` | Current project | ✅ |
| Subdirectory | `<sub>/CLAUDE.md` | That subtree | ✅ |
| In-session | `/memory` command | Current session only | ❌ |

Use the `/memory` command inside a session to view or edit the active memory files interactively.

---

## Custom Slash Commands

A slash command is a Markdown file in a `commands/` directory. The file name (without `.md`) becomes the command name.

```markdown
<!-- .claude/commands/review.md -->
Review the code changes in the current git diff.

For each changed file:
1. Check for obvious bugs or logic errors.
2. Verify type annotations are complete.
3. Check that new functions have docstrings.
4. Confirm tests exist for new behaviour.
5. Look for security issues (SQL injection, path traversal, secret leaks).

Summarise findings grouped by severity: **Critical**, **Warning**, **Info**.
```

Invoke with `/project:review`.

### Parameterised Commands

Use `$ARGUMENTS` to pass free-form input to a command:

```markdown
<!-- .claude/commands/explain.md -->
Explain the following code clearly, for a junior developer:

$ARGUMENTS
```

Invoke with `/project:explain <paste code here>`.

---

## Workflows

Define multi-step workflows as numbered lists in `CLAUDE.md` or in a dedicated command file:

```markdown
## Feature Workflow

When implementing a new feature, follow these steps in order:
1. Create a branch: `git checkout -b feature/<name>`
2. Read `docs/architecture.md` to understand where the feature fits.
3. Write failing tests first (`tests/` directory).
4. Implement the feature in `app/`.
5. Run `pytest -q` – all tests must pass.
6. Run `ruff check . && mypy .` – zero errors.
7. Commit with `git commit -m "feat(<scope>): <description>"`.
8. Open a pull request using the PR template in `.github/pull_request_template.md`.
```

---

## Checklists

Markdown task lists work as checklists inside `CLAUDE.md` or command files:

```markdown
## Release Checklist

Before tagging a release:
- [ ] `CHANGELOG.md` updated
- [ ] Version bumped in `pyproject.toml`
- [ ] All CI checks green
- [ ] Migration scripts tested on a staging DB
- [ ] `docs/` updated for any API changes
- [ ] Security scan: `bandit -r app/`
```

---

## Cross-referencing Other Skill Files

Use `@` followed by a relative or absolute path to tell Claude to read another file:

```markdown
See @docs/architecture.md for the system design before starting.
Follow the conventions in @CONTRIBUTING.md.
```

- Paths are relative to the **project root** by default.
- Claude Code resolves the reference and reads the file into context automatically.
- Works in `CLAUDE.md`, slash command files, and interactively in the chat.

---

## MCP Tool Integration

Model Context Protocol (MCP) servers extend Claude Code with extra tools (web search, database access, custom APIs, …).

```bash
# Add a local MCP server
claude mcp add my-tool -- node /path/to/mcp-server.js

# Add a remote MCP server (HTTP)
claude mcp add weather-api --transport http https://api.example.com/mcp

# List registered servers
claude mcp list
```

Once added, the tools provided by the server appear automatically in every session.

---

## Best Practices

1. **Put build commands first** – the very first thing in `CLAUDE.md` should be how to install, build, and test. Claude checks this before writing any code.
2. **Be explicit about conventions** – don't say "follow best practices"; specify exactly which linter, formatter, and naming style you use.
3. **Use subdirectory `CLAUDE.md` files** – keep frontend, backend, and infra instructions separate so Claude only loads what is relevant.
4. **Create slash commands for repetitive tasks** – every workflow you type more than twice deserves a `/project:` command.
5. **Keep global memory minimal** – global `CLAUDE.md` is loaded for every project; put only truly universal preferences there.
6. **Reference docs, not content** – instead of pasting your entire API spec into `CLAUDE.md`, use `@docs/api.md` to reference it.
7. **Use imperative mood** – "Use `ruff` for formatting" not "You should probably use `ruff`".

---

## Known Quirks

- **Context window limits** – all memory files are concatenated; if the total exceeds the context window (~200 k tokens for Claude 3.x), older content is silently truncated from the top.
- **`CLAUDE.md` is read-only at session start** – edits made to `CLAUDE.md` during a session are not reloaded until the next session (use `/memory` for live edits).
- **`/project:` vs `/user:` prefix** – project commands only work when Claude Code is invoked from inside the project directory; global commands work everywhere.
- **`$ARGUMENTS` is positional** – there is only one `$ARGUMENTS` placeholder per command; it receives everything the user types after the command name.
- **Bash tool is opt-in on first run** – Claude Code will ask permission before running each new shell command class; use `--allowedTools` to pre-approve common commands in CI.
- **MCP servers must be running before Claude Code starts** – servers launched after Claude Code starts will not be detected in that session.
- **Windows path separators** – on Windows, use forward slashes in `@` references inside `CLAUDE.md` (e.g., `@docs/api.md`, not `@docs\api.md`).
