---
name: ida-python-testing
description: Implement comprehensive testing strategies for IDAPython plugins including unit tests with mocks, integration tests with IDA runtime, and end-to-end validation. Use when writing tests for IDA Pro plugins, creating test fixtures for binary analysis, setting up CI/CD for reverse engineering tools, or validating plugin correctness.
compatibility: pytest>=8.0.0, pytest-cov, requires sample_data/ directory with test binaries.
---

# IDAPython Testing Strategy

Multi-layer testing for reliable reverse engineering tools.

## Test Hierarchy

| Level | Location | Goal | IDA Required |
|-------|----------|------|--------------|
| Unit | `tests/unit/` | Isolated components, pure logic | No (mocking) |
| Integration | `tests/integration/` | Module interactions, Domain API | Yes (headless) |
| E2E | `tests/e2e/` | Full workflows, GUI | Yes (full IDA) |
| Examples | `examples/` | Functional specification | Yes (manual) |

## Unit Testing (No IDA Runtime)

Test pure logic without IDA Pro:

```python
# tests/unit/test_analysis_logic.py
import pytest
from unittest.mock import MagicMock

def test_call_graph_builder():
    """Test graph construction with mock functions."""
    mock_func = MagicMock()
    mock_func.start_ea = 0x401000
    mock_func.name = "test_function"
    mock_func.xrefs_to = []
    
    builder = CallGraphBuilder()
    graph = builder.build([mock_func])
    
    assert graph.has_node(0x401000)
    assert graph.get_name(0x401000) == "test_function"
```

**Mock Objects for IDA Types:**
- Create `MockFunction`, `MockInstruction`, `MockXref` classes
- Match Domain API interfaces (properties: `name`, `start_ea`, `flags`)
- Use `pytest.fixture` in `conftest.py` for reusable mocks

## Integration Testing (With IDA)

**Headless IDA Execution:**
```python
# tests/integration/test_domain_api.py
import pytest
from ida_domain import Database, functions

@pytest.fixture(scope="module")
def ida_db():
    """Load test database once for all tests in module."""
    db = Database.open("tests/fixtures/simple_program.i64")
    yield db
    db.close()

def test_function_iteration(ida_db):
    """Test function iteration with real IDA runtime."""
    funcs = list(ida_db.functions)
    assert len(funcs) > 0
    assert all(hasattr(f, 'start_ea') for f in funcs)
```

**Test Data Requirements:**
- `sample_data/` must contain:
  - Simple "hello world" binary for baseline tests
  - Binaries with known compiler optimizations
  - Malware samples with documented obfuscation (for advanced tests)
  - Edge case binaries (extreme sizes, unusual sections)

**Git LFS Management:**
Track large files in `sample_data/`:
```bash
git lfs track "*.i64"
git lfs track "*.idb"
git lfs track "sample_data/**/*.exe"
```

## E2E Testing

Full workflow validation:
```python
# tests/e2e/test_plugin_workflow.py
def test_complete_analysis_workflow():
    """End-to-end plugin operation."""
    # Load plugin
    # Execute analysis
    # Verify database modifications
    # Check output files
    pass
```

## Validation Practices

**Pre-Commit Checklist:**
1. `mypy --strict` - Static type checking
2. `ruff check && ruff format` - Linting and formatting
3. `pytest-cov` - Coverage >80% target
4. Manual spot-check on sample outputs

**Coverage Strategy:**
- Unit tests: 100% coverage of pure logic
- Integration: Cover all Domain API interactions
- E2E: Critical user journeys only

**Fixtures Organization:**
```
tests/
├── fixtures/
│   ├── binaries/          # .exe, .dll, .elf files
│   ├── idbs/             # Pre-analyzed databases
│   ├── mocks/            # Mock object definitions
│   └── conftest.py       # Shared pytest fixtures
```

**Example Validation:**
All `examples/` must be:
- Executable (complete scripts, not snippets)
- Progressive in complexity (hello world → advanced)
- Regression-tested (detect API changes immediately)
