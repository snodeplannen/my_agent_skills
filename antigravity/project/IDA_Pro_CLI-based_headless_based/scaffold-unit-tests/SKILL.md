---
name: scaffold-unit-tests
description: Scaffold pytest unit tests for IDAPython plugins and modules. Use this skill when you need to create test files with proper structure, mocking for IDA APIs, and coverage for IDAPython code.
license: MIT
metadata:
  author: Antigravity Agent
  version: "1.0.0"
---

# Scaffold Unit Tests

This skill generates pytest unit test files for IDAPython plugins and modules with proper structure, IDA API mocking, and coverage configuration.

## When to use

Use this skill when you need to:
- Create new test files for IDAPython plugins
- Generate tests with proper IDA API mocking (since IDA is not available in test environment)
- Set up pytest configuration and conftest.py fixtures
- Add test coverage for existing plugin code

## Prerequisites

- Python 3.12+
- pytest and pytest-cov installed (`uv add --dev pytest pytest-cov`)

## Usage

Generate a test file for a module:

```powershell
python scripts/generate.py --module "src/plugin.py" --output "tests/test_plugin.py"
```

Or via stdin:

```powershell
echo '{"module_path": "src/plugin.py", "test_path": "tests/test_plugin.py"}' | python scripts/generate.py
```

### Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `module_path` | string | Yes | Path to the Python module to test |
| `test_path` | string | Yes | Path where the test file should be created |

### Output

Returns a JSON object:

```json
{
  "success": true,
  "test_path": "tests/test_plugin.py",
  "functions_found": ["analyze_current_function", "setup_logger"],
  "message": "Test file generated successfully"
}
```

## Generated Test Structure

The generated test file includes:

1. **Imports**: pytest, logging, and the module under test
2. **IDA Mocking**: Mock `idaapi`, `idc`, `idautils` for tests outside IDA
3. **Test Functions**: One test per function found in the module
4. **Log Verification**: Assert on log messages to verify execution flow
5. **Expected vs Actual**: Clear assertions comparing expected and actual outcomes

## Example Generated Test

```python
import pytest
import logging
from src.plugin import analyze_current_function

def test_analyze_current_function_no_ida_env(caplog):
    """Test when running outside IDA environment."""
    caplog.set_level(logging.INFO)
    test_address: int = 0x140001000
    
    result = analyze_current_function(test_address)
    
    assert result is None
    assert any("Start analyse" in msg for msg in caplog.messages)
```

## Best Practices

- Tests should verify both success and failure paths
- Log messages are checked to ensure proper execution flow
- IDA-dependent code is mocked or tested for graceful degradation
- Type hints are preserved in test signatures
