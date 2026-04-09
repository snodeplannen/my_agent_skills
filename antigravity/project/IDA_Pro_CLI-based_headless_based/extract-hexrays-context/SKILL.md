---
name: extract-hexrays-context
description: Extract C pseudocode from IDA Pro using the Hex-Rays decompiler. Use this skill when you need to decompile a specific function at a given memory address (EA) to understand its structure and variables.
license: MIT
metadata:
  author: Antigravity Agent
  version: "1.0.0"
---

# Extract Hex-Rays Context

This skill runs IDA Pro in headless mode to invoke the Hex-Rays decompiler for a specific memory address (EA) and returns the generated C pseudocode.

## When to use

Use this skill when you need to:
- Decompile a specific function to understand its logic
- Extract C pseudocode from a binary at a known address
- Analyze the structure and variables of decompiled code

## Prerequisites

- IDA Pro 9.2+ with Hex-Rays decompiler installed and licensed locally
- Python 3.12+ environment with `idapro` and `ida-domain` installed
- A valid `.i64` or `.idb` database file or binary

## Usage

Run the extraction script with the required parameters:

```powershell
python scripts/extract.py --ea "0x140001000" --db "sample_data/binary.i64"
```

Or via stdin (for agent integration):

```powershell
echo '{"ea_address": "0x140001000", "sample_database": "sample_data/binary.i64"}' | python scripts/extract.py
```

### Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `ea_address` | string | Yes | Memory address to decompile (hex like `0x140001000` or decimal) |
| `sample_database` | string | Yes | Path to the `.i64` database file |

### Output

Returns a JSON object:

```json
{
  "success": true,
  "ea_address": "0x140001000",
  "pseudocode": "int __fastcall sub_140001000(int a1) { ... }"
}
```

On error:

```json
{
  "success": false,
  "error": "Hex-Rays decompiler plugin could not be loaded."
}
```

## How it works

1. Creates a temporary IDAPython script bridging `idapro` and `ida_hexrays`
2. Launches the script natively using `sys.executable` via python subprocess
3. The temporary script waits for auto-analysis to stabilize
4. Extracts the decompiled pseudocode of the function at the target address to a temporary file
5. Collects the result, reads the code block, and cleans up temporary files

## Error handling

Common errors and solutions:

- **"Database not found"**: Verify the `sample_database` path exists
- **"Invalid EA address format"**: Ensure the address is valid hex or decimal
- **"Hex-Rays decompiler plugin could not be loaded"**: Check that Hex-Rays is installed and licensed
- **"Decompilation failed for this address"**: The address may not point to valid code
