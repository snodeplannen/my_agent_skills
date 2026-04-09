---
name: scaffold-worker-task
description: Scaffold async worker task files with proper structure for background processing. Use this skill when you need to create new async worker implementations with queue handling, error recovery, and logging.
license: MIT
metadata:
  author: Antigravity Agent
  version: "1.0.0"
---

# Scaffold Worker Task

This skill generates async worker task files with proper structure for background processing, including queue handling, error recovery, and comprehensive logging.

## When to use

Use this skill when you need to:
- Create new async worker implementations
- Set up background task processing with queue handling
- Implement error recovery mechanisms for async tasks
- Generate boilerplate for concurrent task execution

## Prerequisites

- Python 3.12+
- asyncio support (built-in)

## Usage

Generate a worker task file:

```powershell
python scripts/generate.py --name "data_processor" --output "src/workers/data_processor.py"
```

Or via stdin:

```powershell
echo '{"worker_name": "data_processor", "output_path": "src/workers/data_processor.py"}' | python scripts/generate.py
```

### Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `worker_name` | string | Yes | Name of the worker (used in class/function names) |
| `output_path` | string | Yes | Path where the worker file should be created |

### Output

Returns a JSON object:

```json
{
  "success": true,
  "worker_path": "src/workers/data_processor.py",
  "class_name": "DataProcessorWorker",
  "message": "Worker file generated successfully"
}
```

## Generated Worker Structure

The generated worker includes:

1. **AsyncWorker Class**: Base class with queue management
2. **Task Processing**: Handle single tasks with proper error handling
3. **Error Recovery**: Retry logic with exponential backoff
4. **Logging**: Comprehensive logging at all stages
5. **Graceful Shutdown**: Stop processing cleanly

## Example Generated Worker

```python
import asyncio
import logging
from typing import Any

logger = logging.getLogger("DataProcessorWorker")

class DataProcessorWorker:
    """Async worker for data processing tasks."""
    
    def __init__(self, max_retries: int = 3):
        self.queue = asyncio.Queue()
        self.max_retries = max_retries
        self._running = False
    
    async def start(self):
        """Start the worker."""
        self._running = True
        while self._running:
            try:
                task = await asyncio.wait_for(
                    self.queue.get(), 
                    timeout=1.0
                )
                await self._process_task(task)
            except asyncio.TimeoutError:
                continue
    
    async def _process_task(self, task: Any):
        """Process a single task."""
        for attempt in range(self.max_retries):
            try:
                # Task processing logic here
                pass
            except Exception as e:
                logger.error(f"Attempt {attempt + 1} failed: {e}")
                if attempt == self.max_retries - 1:
                    raise
                await asyncio.sleep(2 ** attempt)  # Exponential backoff
```

## Best Practices

- Always handle exceptions in async tasks
- Use exponential backoff for retries
- Log at INFO level before starting work, and at completion
- Implement graceful shutdown to finish current tasks
