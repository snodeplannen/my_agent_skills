---
name: run-headless-ida-tests
description: Execute Python scripts or test suites within the IDA Pro 9.2+ environment in batch/headless mode against a specific sample database. Use this skill to test IDAPython code that has idaapi dependencies.
license: MIT
metadata:
  author: Antigravity Agent
  version: "1.0.0"
---

# Run Headless IDA Tests

This skill runs Python scripts or test suites within the IDA Pro 9.2+ environment in batch/headless mode against a specific sample database.

## When to use

Use this skill when you need to:
- Test IDAPython code that depends on `idaapi`, `idc`, or `idautils`
- Run automated tests against a binary database
- Execute scripts that require the IDA environment

## Prerequisites

- IDA Pro 9.2+ installed and licensed on the host
- Python 3.12+ environment with `idapro` and `ida-domain` installed
- A valid `.i64` or `.idb` database file or binary sample

## Usage

Run a script against a database:

```powershell
python scripts/run.py --script "tests/run_tests_in_ida.py" --db "sample_data/binary.i64"
```

Or via stdin:

```powershell
echo '{"script_path": "tests/test.py", "sample_database": "sample_data/binary.i64"}' | python scripts/run.py
```

### Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `script_path` | string | Yes | Path to the Python script or pytest runner |
| `sample_database` | string | Yes | Path to the `.i64` database or binary sample |

### Output

Returns a JSON object:

```json
{
  "success": true,
  "returncode": 0,
  "stdout": "Test output...",
  "stderr": ""
}
```

## How it works

1. The skill acts as a simple orchestration wrapper over the native Python `idalib` API execution
2. It executes the specified script using the active Python executable (`sys.executable`)
3. The script *must* orchestrate its own IDA lifecycle via `idapro` (e.g. `try: import idapro; from ida_domain import Database...`).
4. `run.py` captures stdout and stderr from the subprocess
5. Returns the result with exit code

## Error handling

- **"ImportError: No module named idapro"**: The execution environment does not have `pip install idapro` configured
- **Licensing Errors**: IDA Pro 9.2 natively checks the local machine license when importing `idapro`; verify your hex-rays config.
- **Non-zero return code**: Script failed; check `stderr` for details

