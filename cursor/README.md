# Cursor – Agent Skills Guide

[Cursor](https://cursor.sh) is an AI-powered code editor built on VS Code. It supports persistent, reusable instructions through **rules** that are injected into every AI request automatically.

---

## Table of Contents

1. [Skill File Paths](#skill-file-paths)
2. [File & Directory Naming](#file--directory-naming)
3. [Supported Skill Features](#supported-skill-features)
4. [Rule Types](#rule-types)
5. [MDC Format Reference](#mdc-format-reference)
6. [Workflows](#workflows)
7. [Checklists](#checklists)
8. [Cross-referencing Other Skill Files](#cross-referencing-other-skill-files)
9. [Best Practices](#best-practices)
10. [Known Quirks](#known-quirks)

---

## Skill File Paths

### Global (user-level)

| OS | Path |
|---|---|
| Windows | `%APPDATA%\Cursor\User\globalStorage\cursor.rules\` |
| macOS | `~/Library/Application Support/Cursor/User/globalStorage/cursor.rules/` |
| Linux | `~/.config/Cursor/User/globalStorage/cursor.rules/` |

> Global rules are applied to **every** project you open in Cursor. Use them for your personal coding style, language preferences, and tool conventions.

### Project-level

| Method | Path | Notes |
|---|---|---|
| **Preferred (v0.45+)** | `.cursor/rules/*.mdc` | Supports metadata; multiple files |
| **Legacy** | `.cursorrules` | Single flat file; still supported |

Cursor merges global rules with project-level rules before each request. Project rules always take precedence over global rules when there is a conflict.

---

## File & Directory Naming

```
your-project/
└── .cursor/
    └── rules/
        ├── code-style.mdc       ← naming convention: kebab-case + .mdc
        ├── testing.mdc
        ├── git-workflow.mdc
        └── python-specifics.mdc
```

- Extension must be **`.mdc`** (Markdown with Cursor metadata).
- File names are arbitrary; use descriptive kebab-case names.
- There is **no enforced limit** on the number of `.mdc` files.
- The legacy `.cursorrules` file lives directly in the project root (no subdirectory).

---

## Supported Skill Features

| Feature | Supported | Notes |
|---|---|---|
| Always-apply rules | ✅ | `alwaysApply: true` in frontmatter |
| Pattern-scoped rules | ✅ | `globs` frontmatter field |
| Agent-only rules | ✅ | `type: agent` in frontmatter |
| Manual / on-demand rules | ✅ | `type: manual` – user must mention `@ruleName` |
| Referencing other files | ✅ | `@filename` in rule body |
| Nested includes | ⚠️ | Only one level deep |
| Slash commands | ❌ | Use keyboard shortcuts instead |
| Custom tools / MCP | ✅ | Configure in Cursor Settings → MCP |
| Workflows (multi-step) | ⚠️ | Via rule chaining + agent mode |

---

## Rule Types

Cursor supports four rule types, declared in the MDC frontmatter:

| Type | Frontmatter | When applied |
|---|---|---|
| `always` | `alwaysApply: true` | Injected into every AI call |
| `auto` (default) | `globs: ["**/*.py"]` | Injected when matched files are in context |
| `agent` | `type: agent` | Only when Cursor is in **Agent mode** |
| `manual` | `type: manual` | Only when user types `@<rule-name>` |

---

## MDC Format Reference

Every `.mdc` file starts with a YAML frontmatter block, followed by Markdown content:

```mdc
---
description: "Enforce our Python code-style conventions"
globs:
  - "**/*.py"
  - "**/*.pyi"
alwaysApply: false
---

# Python Code Style

- Use `ruff` for formatting and linting.
- Maximum line length is **88 characters** (Black default).
- Prefer f-strings over `.format()` and `%`.
- Always annotate function signatures with type hints.
- Use `pathlib.Path` instead of `os.path`.
```

### Frontmatter Fields

| Field | Type | Description |
|---|---|---|
| `description` | string | Short description shown in Cursor UI |
| `globs` | string[] | Glob patterns that trigger this rule |
| `alwaysApply` | boolean | Apply regardless of context |
| `type` | `"agent"` \| `"manual"` | Restrict to agent or manual invocation |

---

## Workflows

Cursor does not have a first-class "workflow" primitive, but you can simulate multi-step workflows by:

1. **Chaining rules** – create one rule per step and reference them with `@ruleName` in a manual rule that acts as an orchestrator.
2. **Agent mode + long instructions** – write a rule that describes a sequence of actions using numbered steps; Cursor's Agent will execute them in order.
3. **`.cursor/tasks/` convention** – some teams store task definition files here and reference them from rules.

Example orchestrator rule:

```mdc
---
description: "Full feature workflow"
type: manual
---

Follow these steps exactly:
1. @create-branch
2. @write-tests
3. @implement-feature
4. @run-linter
5. @open-pr
```

---

## Checklists

Embed Markdown task lists inside any rule to guide the agent step-by-step:

```mdc
---
description: "PR readiness checklist"
type: manual
---

Before opening a PR, verify:
- [ ] All tests pass (`pytest -q`)
- [ ] Linter shows no errors (`ruff check .`)
- [ ] Changelog entry added
- [ ] Type annotations complete
- [ ] No secrets committed (`gitleaks detect`)
```

---

## Cross-referencing Other Skill Files

Use the `@filename` syntax inside any rule body to pull in another rule or file:

```mdc
See our shared conventions in @code-style and @testing for context.
```

- The referenced file must exist inside `.cursor/rules/` (use the file name without extension) or be an open file in the editor context.
- Cross-references are resolved at request time, not at save time.
- Circular references are silently ignored.

---

## Best Practices

1. **Keep rules short** – aim for < 50 lines per rule; split large topics into focused files.
2. **Use `globs`** – scope rules to relevant file types to avoid token waste.
3. **Prefer `auto` over `alwaysApply`** – only mark truly universal conventions as always-apply.
4. **Version control your `.cursor/rules/`** – commit the directory; it is project infrastructure.
5. **Name rules by concern** – `python-style.mdc`, `react-components.mdc`, not `rules1.mdc`.
6. **Document the "why"** – a one-sentence rationale in each rule helps the agent make better decisions.
7. **Test rules in Composer** – use Cursor Composer (`Ctrl+I`) to verify a rule behaves as expected before committing.

---

## Known Quirks

- **Token budget** – all injected rules count against the context window. If you have many large `alwaysApply` rules, responses may truncate. Keep total injected rule text under ~4,000 tokens.
- **`.cursorrules` is deprecated** – it still works but Cursor's UI only surfaces `.mdc` rules. Migrate when possible.
- **Glob matching is case-sensitive on Linux** – `**/*.TS` will not match `index.ts` on Linux; always use lowercase extensions.
- **`type: agent` rules are ignored in Chat mode** – they only fire when the Agent toggle is active.
- **Rule order is not guaranteed** – do not rely on a specific rule being injected before another; design rules to be order-independent.
- **MDC frontmatter must be the very first thing in the file** – even a blank line before `---` will cause the frontmatter to be treated as body text.
