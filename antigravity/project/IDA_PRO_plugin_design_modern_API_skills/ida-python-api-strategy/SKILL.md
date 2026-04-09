---
name: ida-python-api-strategy
description: Implement the Dual-API strategy for IDAPython development, choosing between modern IDA Domain API and legacy SDK. Use when writing IDA Pro plugins, migrating legacy IDAPython code, designing API abstractions, or deciding between ida_domain vs ida_* modules.
compatibility: IDA Pro 9.2+ with Python 3.12, requires ida-domain>=0.4.0.
---

# IDA Dual-API Strategy

Strategic guidance for co-existing Domain API (primary) and legacy IDAPython SDK (secondary).

## Core Strategy

**Domain API = Primary, SDK = Secondary**

The Domain API offers:
- Object-oriented, method chaining interfaces
- Extensive type hints (IDE-friendly)
- Minimal boilerplate, Pythonic patterns
- Exception-based error handling with context
- Integrated docstrings

Legacy SDK offers:
- Direct C++ mappings (performance-critical paths)
- Advanced debugger interactions not yet in Domain API
- Bulk operations on millions of addresses

## Domain API Patterns

**Function Iteration (Modern):**
```python
from ida_domain import Database

with Database() as db:
    for func in db.functions:
        print(f"{func.name}: {len(list(func.instructions))} instructions")
        cfg = func.get_flowchart()
        for block in cfg.blocks:
            print(f"Block {block.id}: {block.start_ea:#x}-{block.end_ea:#x}")
```

**Cross-Reference Analysis:**
```python
from ida_domain import xrefs, functions

func = functions.at(0x401000)
for xref in func.xrefs_to:
    if xref.type.is_call:
        caller = functions.containing(xref.from_ea)
        print(f"Called by {caller.name} at {xref.from_ea:#x}")
```

## Legacy SDK Fallback Protocol

**Required Documentation Template for every SDK call:**
```python
# LEGACY SDK USAGE: [reason for not using Domain API]
# Domain API equivalent: [which Domain API would be used if available]
# Geplande migratie: [issue/version when migration expected]
# Zie: [link to documentation]

import ida_bytes  # noqa: I001 - legacy import separated

def read_bytes_legacy(ea: int, size: int) -> bytes:
    """Read raw bytes via legacy SDK.
    
    LEGACY SDK USAGE: ida_bytes.get_bytes provides direct buffer access
    without Domain API overhead for bulk operations.
    Domain API equivalent: db.bytes.read(ea, size) - 15% slower in benchmarks
    Geplande migratie: N/A - performance-critical path
    Zie: docs/legacy_usage.md#byte-operations
    """
    return ida_bytes.get_bytes(ea, size)
```

## Adapter Pattern for Interoperability

Use explicit adapters for safe API bridging:

```python
from dataclasses import dataclass
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from ida_domain import Function
    import ida_funcs

@dataclass(frozen=True)
class FunctionAdapter:
    """Adapter for safe interoperability between Domain API and legacy SDK."""
    domain_func: "Function"
    _legacy_func: "ida_funcs.func_t | None" = None
    
    @property
    def legacy_func(self) -> "ida_funcs.func_t":
        """Lazy initialization of legacy func_t structure."""
        if self._legacy_func is None:
            import ida_funcs
            self._legacy_func = ida_funcs.get_func(self.domain_func.start_ea)
            if self._legacy_func is None:
                raise RuntimeError(f"Legacy func_t not available for {self.domain_func.name}")
        return self._legacy_func
```

## Domain API Module Reference

**Core Reverse Engineering Modules:**
- `functions` - Function, FunctionIterator, FlowChart, CFG construction
- `xrefs` - Xref, XrefType, XrefGraph, call graph construction
- `types` - Type, TypeLibrary, Struct, Union, type reconstruction
- `flowchart` - BasicBlock, Edge, DominatorTree, control flow analysis
- `strings` - String, StringEncoding, StringFinder

**Supporting Modules:**
- `hooks` - Event registration, IDBHook for reactive plugins
- `comments` - Annotation management
- `names` - Symbolic naming, demangling
- `segments` - Memory segments, permission checking
- `database` - Global database operations, persistence

**Advanced Modules:**
- `instructions` - Instruction decomposition, operand analysis
- `operands` - Detailed operand semantics, addressing modes
- `bytes` - Raw byte access with context
- `signature_files` - FLIRT signature management
- `entries` - Entry point enumeration
