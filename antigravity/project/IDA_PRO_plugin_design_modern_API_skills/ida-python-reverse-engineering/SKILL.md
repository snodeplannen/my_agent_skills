---
name: ida-python-reverse-engineering
description: Apply advanced reverse engineering techniques using IDAPython including static analysis, control flow graphs, call graph construction, type reconstruction, and cross-reference analysis. Use when analyzing binary structures in IDA Pro, implementing automated malware analysis, reconstructing function prototypes, or building call graphs.
compatibility: IDA Pro 9.2+, ida-domain>=0.4.0, understanding of assembly and binary formats.
---

# IDAPython Reverse Engineering Techniques

Domain-specific workflows for binary analysis.

## Control Flow Analysis

**Flowchart Construction:**
```python
from ida_domain import functions

func = functions.at(0x401000)
cfg = func.get_flowchart()

for block in cfg.blocks:
    print(f"Block {block.id}: {block.start_ea:#x}-{block.end_ea:#x}")
    for succ in block.successors:
        print(f"  -> {succ.start_ea:#x}")
    for pred in block.predecessors:
        print(f"  <- {pred.start_ea:#x}")
```

**Dominator Tree Analysis:**
Use `flowchart.DominatorTree` for loop detection and region-based analysis.

## Call Graph Construction

**Building Call Graphs:**
```python
from ida_domain import functions, xrefs

class CallGraphBuilder:
    def build(self, target_funcs: list[functions.Function]) -> "CallGraph":
        graph = CallGraph()
        for func in target_funcs:
            graph.add_node(func.start_ea, func.name)
            for xref in func.xrefs_to:
                if xref.type.is_call:
                    caller = functions.containing(xref.from_ea)
                    if caller:
                        graph.add_edge(caller.start_ea, func.start_ea)
        return graph
```

**Indirect Call Analysis:**
```python
def find_indirect_calls(func: functions.Function, max_depth: int = 5) -> list["IndirectCall"]:
    """Detect indirect calls (call [reg], call [mem], call reg).
    
    Critical for vtables, callbacks, dynamic dispatch.
    """
    results = []
    cfg = func.get_flowchart()
    
    for block in cfg.blocks:
        for insn in block.instructions:
            if insn.is_call and insn.operands[0].type.is_memory:
                results.append(IndirectCall(insn.ea, "MEMORY_INDIRECT"))
            elif insn.is_call and insn.operands[0].type.is_register:
                results.append(IndirectCall(insn.ea, "REGISTER_INDIRECT"))
    return results
```

## Type Reconstruction

**Structure Recovery:**
```python
from ida_domain import types

# Access type library
tlib = TypeLibrary.current()

# Define new structure
struct = types.Struct.create("MyStructure")
struct.add_member("field1", types.Builtin.int32)
struct.add_member("field2", types.Builtin.pointer(types.Builtin.char))

# Apply to address
types.apply_at(0x405000, struct)
```

**Function Prototype Analysis:**
```python
func = functions.at(0x401000)
proto = func.prototype
print(f"Return: {proto.return_type}")
for arg in proto.arguments:
    print(f"  Arg: {arg.name} : {arg.type}")
```

## Cross-Reference Analysis

**Reference Patterns:**
```python
from ida_domain import xrefs

# Who references this address?
target = 0x405000
for xref in xrefs.to(target):
    print(f"Ref from {xref.from_ea:#x}, type={xref.type.name}")
    if xref.type.is_data:
        print("  Data reference")
    elif xref.type.is_code:
        print("  Code reference")

# What does this function reference?
func = functions.at(0x401000)
for xref in func.xrefs_from:
    print(f"References {xref.to_ea:#x}")
```

## String Analysis

**String Extraction:**
```python
from ida_domain import strings

finder = strings.Finder()
for string in finder.find_all():
    print(f"{string.ea:#x}: {string.text!r} ({string.encoding.name})")
    for xref in string.xrefs:
        print(f"  Referenced by {xref.from_ea:#x}")
```

## Instruction-Level Analysis

**Opcode Analysis:**
```python
from ida_domain import instructions

addr = 0x401000
while addr < 0x402000:
    insn = instructions.at(addr)
    print(f"{addr:#x}: {insn.mnemonic} {insn.operands}")
    
    # Analyze operands
    for op in insn.operands:
        if op.is_register:
            print(f"  Register: {op.reg.name}")
        elif op.is_immediate:
            print(f"  Immediate: {op.value:#x}")
        elif op.is_memory:
            print(f"  Memory ref: disp={op.displacement:#x}")
    
    addr += insn.size
```

## Advanced Techniques

**Difference Analysis:**
Compare two database states to identify patching locations.

**Signature Scanning:**
Use `bytes` module for pattern matching in sparse data.

**FLIRT Integration:**
Leverage `signature_files` for library function identification.

**Debugging Integration:**
Combine with `ida_dbg` module for dynamic analysis correlation.
