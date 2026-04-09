# my_agent_skills

A curated collection of custom skills, rules, and instructions for AI coding agents. Each agent folder contains ready-to-use files together with a detailed guide that explains exactly how that agent loads and applies skills.

---

## What Are Agent Skills?

AI coding agents (Cursor, Claude Code, GitHub Copilot, Google Gemini, …) all support some form of persistent, reusable instructions that you can attach to a project or set globally. Different vendors call them *rules*, *memories*, *instructions*, *context files*, or *skills* – but the idea is always the same: **tell the agent how you want it to behave so you don't have to repeat yourself every session**.

This repository stores the skills I use daily, organised by agent so you can drop the right files straight into your project.

---

## Project Structure

```
my_agent_skills/
│
├── README.md                  ← you are here
│
├── cursor/                    ← Skills for Cursor IDE
│   └── README.md
│
├── claude-code/               ← Skills for Anthropic Claude Code (CLI/SDK)
│   └── README.md
│
├── github-copilot/            ← Skills for GitHub Copilot (VS Code / JetBrains / CLI)
│   └── README.md
│
├── google-gemini/             ← Skills for Google Gemini Code Assist & Jules
│   └── README.md
│
├── generic/                   ← Agent-agnostic skills (agentskills.io compatible)
│   └── README.md
│
├── personal_prompts/          ← A place to store personal and frequently used system prompts
│   └── README.md
│
└── antigravity/               ← Skills for Antigravity (https://antigravity.google/)
    └── README.md
```

Each agent directory follows the same internal layout:

| Path inside agent dir | Purpose |
|---|---|
| `README.md` | Agent-specific guide (paths, features, quirks) |
| `global/` | Skills meant for your user-level / global config |
| `project/` | Skills meant to be dropped into a project root |

---

## Quick Start

1. **Pick your agent** – navigate to the matching subdirectory.
2. **Read the README** – it explains exactly which file goes where.
3. **Copy the skill files** – drop `global/` files into your agent's global config folder and `project/` files into your project root.
4. **Customise** – every skill file is plain Markdown (or YAML where required); edit to taste.

---

## Agent Overview

| Folder | Agent | Key skill file(s) |
|---|---|---|
| `cursor/` | [Cursor](https://cursor.sh) | `.cursor/rules/*.mdc` · `.cursorrules` |
| `claude-code/` | [Claude Code](https://docs.anthropic.com/claude-code) | `CLAUDE.md` · `.claude/commands/*.md` |
| `github-copilot/` | [GitHub Copilot](https://github.com/features/copilot) | `.github/copilot-instructions.md` · `.github/agents/*.yml` |
| `google-gemini/` | [Gemini Code Assist / Jules](https://cloud.google.com/gemini/docs/codeassist/overview) | `GEMINI.md` · `.gemini/styleguide.md` |
| `generic/` | Any agent (agentskills.io) | `AGENTS.md` · skill YAML files |
| `antigravity/` | [Antigravity](https://antigravity.google/) | `ANTIGRAVITY.md` · `.antigravity/rules/*.md` |

---

## Recently Added Custom Skills

A variety of highly specialized skills have been added to the project, primarily located within the `antigravity` platform folder or under generic `TEST` branches for integration. 

### 1. IDA Pro Development & Reverse Engineering
Located in: [`antigravity/project/IDA_PRO_plugin_design_modern_API_skills`](antigravity/project/IDA_PRO_plugin_design_modern_API_skills/README.md)
* **ida-python-project-setup** & **ida-python-plugin-lifecycle**: Manage the structural setup, CI layout, and execution environment of complex UI-based and headless IDAPython scripts.
* **ida-python-api-strategy**: Focuses on bridging the modern `ida_domain` API versus legacy `ida_*` wrappers.
* **ida-python-code-quality**, **ida-python-logging-errors**, **ida-python-testing**: Enforce rigorous typing, proper error degradation, Google-style docstrings, and layered testing in reverse-engineering components.
* **ida-python-reverse-engineering**: Applies advanced pattern-based analysis, like control flow graph construction and automated resolving of indirect calls.

### 2. IDA Pro Headless Automation & Tooling
Located in: [`antigravity/project/IDA_Pro_CLI-based_headless_based`](antigravity/project/IDA_Pro_CLI-based_headless_based/README.md)
* **extract-hexrays-context**: Interfaces with the Hex-Rays Decompiler to dump C pseudo-code.
* **search-ida-docs**: Allows the AI to query the local IDA Pro Domain API documentation and C++ headers to avoid hallucinations.
* **scaffold-worker-task** & **scaffold-unit-tests**: Quickly scaffold background execution queues and isolated pytest fixtures.
* **run-headless-ida-tests**: Standardizes the execution of headless test suites inside of an activated IDA Pro instance.

### 3. Global & Tooling Enhancements
Located in: `antigravity/global` or generic directories.
* **windows-build-environment**: Dynamically configures PowerShell sessions with MSVC, MinGW, or CMake.
* **docfx-csharp-setup**: Governs C# documentation generation using `docfx`.
* **burp-suite-testing** / **dotnet-autodebug**: Provide specialized testing, intercepting, and runtime debugging parameters for .NET crash dumps and web interception.

---

## Contributing

Skills are plain text – pull requests are welcome! Please:

- Keep one skill per file and give it a descriptive file name.
- Add or update the agent `README.md` if you introduce a new pattern.
- Test your skill against the real agent before submitting.

---

## License

MIT – see individual skill files for any embedded third-party content.
