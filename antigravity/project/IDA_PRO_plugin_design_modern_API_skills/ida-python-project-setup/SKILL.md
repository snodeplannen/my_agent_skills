---
name: ida-python-project-setup
description: Initialize and configure professional IDAPython plugin projects with proper directory structure, UV package management, and Git workflows. Use when creating new IDA Pro plugins, setting up IDAPython development environments, configuring project scaffolding, or establishing version control for reverse engineering tools.
compatibility: Requires UV package manager, Python 3.12+, IDA Pro 9.2+, Windows (primary) or Linux.
---

# IDAPython Project Setup

Professional project scaffolding for IDA Pro 9.2+ plugin development.

## Directory Structure

Create this mandatory structure:

```
project-name/
├── tests/              # Unit, integration, e2e tests
├── examples/           # Working plugin examples, tutorials
├── sample_data/        # Test binaries (.exe, .dll, .elf), IDB files
├── assets/             # Release archives, installers, docs
├── pyproject.toml      # UV-generated, central configuration
├── .gitignore          # Extended Python + IDA Pro patterns
└── README.md           # Installation, usage, troubleshooting
```

### Subdirectory Requirements

**tests/**: Hierarchical structure required:
- `unit/` - Isolated component tests (no IDA runtime)
- `integration/` - IDA Pro-dependent tests
- `fixtures/` - Shared testdata, mock objects
- `e2e/` - End-to-end scenarios

**sample_data/**: Each sample requires README.md with:
- Compilation instructions
- Expected analysis results
- Specific test scenarios supported
- Use Git LFS for IDB files >10MB

## UV Package Management

**Initial Setup Protocol:**
```bash
uv init <projectname>
cd <projectname>
uv venv --python 3.12
uv sync
```

**Daily Workflow Commands:**
- `uv run python script.py` - Execute with implicit venv activation
- `uv add <package>` - Add production dependency
- `uv add --dev <package>` - Add development dependency
- `uv sync` - Restore exact versions from uv.lock
- `uv lock --upgrade` - Update to newest compatible versions

**Required pyproject.toml Sections:**
```toml
[project]
requires-python = ">=3.12"
dependencies = ["ida-domain>=0.4.0", "typing-extensions>=4.0.0"]

[project.optional-dependencies]
dev = ["pytest>=8.0.0", "pytest-cov>=4.0.0", "mypy>=1.8.0", "ruff>=0.2.0"]

[tool.mypy]
python_version = "3.12"
strict = true

[tool.ruff]
line-length = 100
select = ["E", "F", "I", "N", "W", "UP", "B", "C4", "SIM"]
```

## Git Configuration

**Critical .gitignore Patterns:**
```gitignore
# Python Build Artifacts
__pycache__/, *.py[cod], build/, dist/

# IDA Pro Specific
*.idb, *.i64, *.til, *.nam, *.id0-9, *.log, *.dmp, *.bak

# Secrets and Credentials
.env, *.key, *.pem, secrets/, credentials/, config.local.py
```

**Commit Workflow (mandatory after changes):**
1. Update CHANGELOG.md (Keep a Changelog format, Semantic Versioning)
2. Synchronize docstrings and README
3. Create logically grouped commits following Conventional Commits:
   - `feat(scope): description`
   - `fix(scope): description`
   - `docs(scope): description`
   - `refactor(scope): description`

## Cross-Platform Considerations

- Use `pathlib.Path` for path manipulation
- Avoid Windows-specific APIs in core logic
- Use conditional imports for platform-dependent functionality
