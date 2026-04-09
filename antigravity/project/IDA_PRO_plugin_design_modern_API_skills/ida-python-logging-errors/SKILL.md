---
name: ida-python-logging-errors
description: Implement robust logging and error handling for IDAPython plugins with structured output, exception hierarchies, and defensive programming. Use when adding logging to IDA Pro plugins, handling IDA API failures, implementing graceful degradation, or creating production-ready error handling for reverse engineering tools.
compatibility: Python logging module, IDA Pro 9.2+ with ida_kernwin for UI logging.
---

# IDAPython Logging and Error Handling

Production-grade observability and resilience.

## Logging Infrastructure

**Module-Level Loggers:**
Always use `logging.getLogger(__name__)` for hierarchical structure.

**Central Configuration:**
```python
import logging
import sys
from pathlib import Path

def configure_logging(
    level: int = logging.INFO,
    log_file: Path | None = None,
    ida_integration: bool = True
) -> logging.Logger:
    """Configure centralized logging for IDA Pro plugin."""
    handlers: list[logging.Handler] = []
    
    # Console handler for development
    console = logging.StreamHandler(sys.stdout)
    console.setFormatter(logging.Formatter("%(levelname)s: %(message)s"))
    handlers.append(console)
    
    # File handler for persistence
    if log_file:
        file_handler = logging.FileHandler(log_file, encoding="utf-8")
        file_handler.setFormatter(logging.Formatter(
            "%(asctime)s | %(name)s | %(levelname)s | %(filename)s:%(lineno)d | %(message)s"
        ))
        handlers.append(file_handler)
    
    # IDA Pro output window (if available)
    if ida_integration:
        try:
            import ida_kernwin
            ida_handler = IDAProLogHandler()  # Custom handler implementation
            handlers.append(ida_handler)
        except ImportError:
            pass  # Running outside IDA Pro
    
    logging.basicConfig(level=level, handlers=handlers, force=True)
    return logging.getLogger(__name__)
```

**Log Levels Usage:**
| Level | Pattern | Example | Audience |
|-------|---------|---------|----------|
| DEBUG | Detailed diagnostics | "Iterating block at 0x{block.start_ea:08x}" | Developer debugging |
| INFO | Normal operations | "Analyzed {count} functions, found {n} strings" | Developer, advanced user |
| WARNING | Handled anomalies | "Skipping thunk function at 0x401000" | Developer, operator |
| ERROR | Functional impact | "Failed to decompile at 0x402000: timeout" | Developer, operator, user |
| CRITICAL | Unrecoverable | "Database corruption, terminating" | All stakeholders |

**Structured Logging:**
Include context for machine parsing:
```python
logger.info(
    "Processing function: name=%s, address=0x%x, size=%d bytes",
    func.name,
    func.address,
    func.size,
    extra={
        "function_name": func.name,
        "function_ea": func.address,
        "analysis_phase": "control_flow"
    }
)
```

## Exception Handling Strategy

**Golden Rule:** Catch specific exceptions, never bare `except:` or `except Exception:`.

**IDA Domain Exception Hierarchy:**
```python
from ida_domain import exceptions as ida_exc

def analyze_with_error_handling(func: functions.Function) -> "AnalysisResult | None":
    """Analyze function with robust error handling."""
    try:
        return complex_analysis(func)
    
    except ida_exc.DecompilationFailure as e:
        # Specific: decompiler unavailable or failed
        logger.warning(
            "Decompilation failed for %s at 0x%x: %s",
            func.name, func.start_ea, e,
            exc_info=True
        )
        return fallback_disassembly_analysis(func)
    
    except ida_exc.DatabaseError as e:
        # Critical: database inconsistency
        logger.error(
            "Database error analyzing %s: %s",
            func.name, e,
            exc_info=True
        )
        raise AnalysisAbortedError(f"Cannot analyze {func.name}") from e
    
    except Exception as e:
        # Unexpected: log and re-raise for debugging
        logger.exception("Unexpected error in analysis")
        raise
```

**Error Propagation Strategies:**
- **Graceful Degradation**: Partial failure acceptable, fallback algorithm, continue with rest
- **Fail Fast**: Critical invariant violated, immediate exception with context
- **Result Type**: Complex error semantics using `Result[T, E]` with `ok()`/`err()`

## Defensive Programming

**Input Validation Pattern:**
```python
def validate_and_analyze(ea: int, max_depth: int) -> "AnalysisResult":
    """Validate input and execute analysis."""
    # Precondition: valid address
    if not isinstance(ea, int) or ea < 0:
        raise ValueError(f"Invalid address: {ea}")
    
    # Precondition: positive depth
    if max_depth <= 0:
        raise ValueError(f"max_depth must be positive, got {max_depth}")
    
    # Precondition: address within database
    db = Database.current()
    if not (db.min_ea <= ea <= db.max_ea):
        raise ValueError(f"Address 0x{ea:x} outside database range")
    
    # ... execution ...
    
    # Postcondition: result has expected structure
    assert result.functions_analyzed >= 0, "Invariant violated: negative count"
    
    return result
```

**Exception Safety:**
- Always use context managers (`with` statements) for resources
- Implement `try/finally` for cleanup
- Use `atexit` handlers for critical cleanup

**Context-Rich Errors:**
Include relevant context in all error messages:
- Function names and addresses
- Analysis phase where error occurred
- Input parameters that caused failure
- Suggested remediation steps
