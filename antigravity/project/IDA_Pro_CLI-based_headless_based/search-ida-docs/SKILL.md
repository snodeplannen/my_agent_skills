---
name: search-ida-docs
description: Search the local IDA Pro Domain API reference and IDAPython stubs for function definitions, modules, and API usage. Use this skill to verify IDA API functions before implementing code to avoid hallucinating non-existent functions.
license: MIT
metadata:
  author: Antigravity Agent
  version: "1.0.0"
---

# Search IDA Documentation

This skill searches the local IDA Pro Domain API reference and IDAPython stubs for function definitions, modules, and API usage.

## When to use

Use this skill when you need to:
- Find the correct function name or module for an IDA operation
- Verify API signatures before implementing IDAPython code
- Look up documentation for a specific IDA function
- Avoid hallucinating non-existent API functions

## Prerequisites

- Local IDAPython stubs or documentation files
- `IDA_DOCS_PATH` environment variable set (default: `./assets/ida_stubs`)

## Usage

Search for a function:

```powershell
python scripts/search.py --term "get_func_name" --type exact
```

Or via stdin:

```powershell
echo '{"search_term": "get_func_name", "search_type": "exact"}' | python scripts/search.py
```

### Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `search_term` | string | Yes | Function name, class, or module to search for |
| `search_type` | string | No | `exact` (default) or `contains` |

### Output

Returns a JSON object:

```json
{
  "success": true,
  "hits": 5,
  "results": [
    {
      "Line": "def get_func_name(ea):",
      "LineNumber": 42,
      "Path": "assets/ida_stubs/idc.pyi"
    }
  ]
}
```

## How it works

1. Uses PowerShell `Select-String` to search through documentation files
2. Searches `.py`, `.html`, and `.md` files in the documentation path
3. Returns up to 50 matches with line content, line number, and file path
4. For exact searches, prepends `def ` to find function definitions

## Search Types

- **exact**: Searches for `def <term>(` to find function definitions
- **contains**: Searches for the term anywhere in the file

## Error handling

- **"Documentation path not found"**: Check `IDA_DOCS_PATH` in your `.env` file
- **No results**: Try a different search term or use `contains` search type
