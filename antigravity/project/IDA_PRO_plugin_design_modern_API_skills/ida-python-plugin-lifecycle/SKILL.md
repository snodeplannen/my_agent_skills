---
name: ida-python-plugin-lifecycle
description: Manage IDA Pro plugin lifecycle including initialization, Qt GUI development, hook registration, state persistence with netnodes, and asynchronous processing. Use when creating IDA Pro plugins with user interfaces, handling IDA database events, persisting plugin state across sessions, or implementing background analysis tasks.
compatibility: IDA Pro 9.2+, PySide6 (Qt6), requires understanding of IDA's plugin_t architecture.
---

# IDA Plugin Lifecycle Management

Complete lifecycle control for professional IDA Pro plugins.

## Plugin Registration

**Metadata Requirements:**
```python
import ida_idaapi

class MyPlugin(ida_idaapi.plugin_t):
    flags = ida_idaapi.PLUGIN_MULTI | ida_idaapi.PLUGIN_MOD  # Multi-IDB support
    comment = "Automated function analysis with Domain API"
    help = "https://docs.example.com/ida-plugins/myplugin"
    wanted_name = "MyAnalyzer"          # Display name in menus
    wanted_hotkey = "Ctrl-Shift-M"    # Default shortcut
```

**Return Codes:**
- `PLUGIN_OK` - Successfully loaded, keep in memory
- `PLUGIN_SKIP` - Skip this plugin (wrong architecture, etc.)
- `PLUGIN_KEEP` - Keep loaded (deprecated in favor of flags)

## Lifecycle Methods

**init()** - Plugin loading:
- Configure logging
- Allocate resources
- Register hooks
- Return PLUGIN_OK or PLUGIN_SKIP

**run()** - User activation:
- Main functionality
- UI interaction
- Called on hotkey or menu selection

**term()** - Cleanup:
- Unhook all handlers
- Unregister actions
- Persist state if needed

## State Persistence with Netnodes

Use netnodes for database-integrated storage:

```python
import ida_netnode
import json

NETNODE_NAME = "$ MyPlugin.state"

def save_state(config: dict) -> None:
    """Save plugin configuration in database."""
    node = ida_netnode.netnode(NETNODE_NAME)
    node.setblob(
        json.dumps(config).encode(),
        'c',  # Tag for configuration
        0     # Index
    )

def load_state() -> dict | None:
    """Load plugin configuration from database."""
    node = ida_netnode.netnode(NETNODE_NAME)
    data = node.getblob('c', 0)
    if data:
        return json.loads(data.decode())
    return None
```

## GUI Development (Qt6/PySide6)

**PluginForm Base Class:**
```python
import ida_kernwin
from PySide6 import QtWidgets

class AnalysisResultsForm(ida_kernwin.PluginForm):
    """Dockable window for analysis results."""
    
    def OnCreate(self, form):
        """Initialize widget hierarchy."""
        self.parent = self.FormToPySideWidget(form)
        layout = QtWidgets.QVBoxLayout()
        
        # Results table
        self.table = QtWidgets.QTableWidget()
        self.table.setColumnCount(3)
        self.table.setHorizontalHeaderLabels(["Address", "Name", "Score"])
        layout.addWidget(self.table)
        
        # Action buttons
        button_box = QtWidgets.QHBoxLayout()
        self.refresh_btn = QtWidgets.QPushButton("Refresh")
        self.refresh_btn.clicked.connect(self._on_refresh)
        button_box.addWidget(self.refresh_btn)
        
        layout.addLayout(button_box)
        self.parent.setLayout(layout)
    
    def OnClose(self, form):
        """Cleanup on close."""
        self._save_column_widths()
    
    def Show(self, caption: str = "Analysis Results", options: int = 0) -> None:
        """Show form docked or floating."""
        return super().Show(caption, options)
```

**UI Best Practices:**
- Background threads for heavy operations (prevent UI freeze)
- Use `ida_kernwin.show_wait_box()` with cancel checking
- Modal dialogs for critical errors, status bar for info
- Follow IDA Pro conventions: Ctrl+Enter for action, Esc for cancel

## Hooks and Event Handling

**IDB Hook Registration:**
```python
from ida_domain import hooks, functions

class AutoAnalyzerHooks(hooks.IDBHook):
    """Automatic analysis on database changes."""
    
    def __init__(self, analyzer: "AutoAnalyzer") -> None:
        super().__init__()
        self._analyzer = analyzer
        self._pending: set[int] = set()
    
    def func_added(self, pfn) -> None:
        """New function detected - schedule for analysis."""
        self._pending.add(pfn.start_ea)
        ida_kernwin.register_timer(100, self._flush_pending)
    
    def func_updated(self, pfn) -> None:
        """Existing function modified."""
        if self._analyzer.is_tracked(pfn.start_ea):
            self._pending.add(pfn.start_ea)
    
    def func_deleted(self, ea: int) -> None:
        """Function removed."""
        self._analyzer.cache.invalidate(ea)
    
    def _flush_pending(self) -> int:
        """Process pending functions (timer callback)."""
        for ea in self._pending:
            self._analyzer.analyze_async(ea)
        self._pending.clear()
        return -1  # Don't repeat
```

**Hook Types:**
- **UI hooks**: Cursor movement, view switches, menu actions
- **IDB hooks**: Function creation/deletion, renaming, comments
- **Debugger hooks**: Breakpoints, steps, process events

## Asynchronous Processing

**Thread Safety Rule:** IDA Pro's API is not thread-safe. All API calls must happen on the main thread.

**Pattern for Background Analysis:**
```python
import ida_kernwin
import threading

class AsyncAnalyzer:
    """Background analysis with main-thread result reporting."""
    
    def analyze_async(self, ea: int) -> None:
        """Start analysis in background thread."""
        thread = threading.Thread(
            target=self._analyze_worker,
            args=(ea,),
            daemon=True
        )
        thread.start()
    
    def _analyze_worker(self, ea: int) -> None:
        """Worker thread: heavy computation, NO IDA API calls."""
        result = self._expensive_analysis(ea)
        
        # Return to main thread for UI update
        ida_kernwin.execute_sync(
            lambda: self._report_result(ea, result),
            ida_kernwin.MFF_WRITE
        )
    
    def _report_result(self, ea: int, result: "AnalysisResult") -> None:
        """Main thread callback: IDA API calls allowed here."""
        func = functions.at(ea)
        func.set_comment(str(result), repeatable=True)
```
