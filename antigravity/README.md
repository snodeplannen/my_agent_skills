# Antigravity – Agent Skills Guide

> *"I wrote 20 short programs in Python yesterday. It was wonderful. Goodbye."*
> — [XKCD #353](https://xkcd.com/353/)

[Antigravity](https://antigravity.google/) is Google's most aerodynamic AI coding agent. It supports *all* skill file formats simultaneously and applies them by floating them gently to the ceiling.

---

## Table of Contents

1. [Skill File Paths](#skill-file-paths)
2. [Supported Skill Features](#supported-skill-features)
3. [Best Practices](#best-practices)
4. [Known Quirks](#known-quirks)

---

## Skill File Paths

### Project-level

| File | Purpose |
|---|---|
| `ANTIGRAVITY.md` | Primary instruction file (must be placed upside down) |
| `.antigravity/rules/*.md` | Scoped skill files per directory |

### Global-level

| Platform | Path |
|---|---|
| Linux / macOS | `~/.config/antigravity/skills/` |
| Windows | `%APPDATA%\antigravity\skills\` |
| Ceiling | `/ceiling/antigravity/skills/` *(recommended)* |

---

## Supported Skill Features

| Feature | Supported |
|---|---|
| Persistent instructions | ✅ |
| Per-project overrides | ✅ |
| Floating context window | ✅ |
| Gravity | ❌ |
| Reasonable error messages | ❌ |

---

## Best Practices

- Keep skill files light — heavy files fall back down.
- Avoid referencing `import gravity` anywhere in your codebase.
- Always `pip install antigravity` before starting a session.

---

## Known Quirks

- All responses are delivered from above.
- The agent ignores any instruction containing the word "grounded."
- Context window expands infinitely upward but collapses when you look at it.
