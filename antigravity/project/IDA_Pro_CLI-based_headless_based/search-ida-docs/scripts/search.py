# /// script
# dependencies = [
#   "python-dotenv>=1.0.1",
#   "ruff>=0.3.0",
# ]
# requires-python = ">=3.12"
# ///
"""
Search IDA Documentation Script.

Searches local IDAPython stubs or documentation files via PowerShell.
"""

import argparse
import json
import logging
import os
import subprocess
import sys
from typing import Any

from dotenv import load_dotenv

load_dotenv()

DOCS_PATH: str = os.getenv("IDA_DOCS_PATH", "./assets/ida_stubs")

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s - %(name)s - %(levelname)s - %(message)s"
)
logger = logging.getLogger("SearchIDADocs")


def search_documentation(search_term: str, search_type: str = "exact") -> dict[str, Any]:
    """
    Search documentation files for the given term using PowerShell.

    Args:
        search_term: The term to search for (function name, etc.).
        search_type: 'exact' or 'contains'.

    Returns:
        Dictionary with search results or error message.
    """
    logger.info(f"Searching documentation for: '{search_term}' (Type: {search_type})")

    if not os.path.exists(DOCS_PATH):
        error_msg = f"Documentation path not found: {DOCS_PATH}. Ensure stubs/docs are present."
        logger.error(error_msg)
        return {"success": False, "error": error_msg}

    # For exact search, prepend "def " to find function definitions
    query_string = search_term if search_type == "contains" else f"def {search_term}("

    # PowerShell command to search files
    ps_command = (
        f"Get-ChildItem -Path '{DOCS_PATH}' -Recurse -Include *.py,*.html,*.md | "
        f"Select-String -Pattern '{query_string}' -SimpleMatch | "
        f"Select-Object Line, LineNumber, Path -First 50 | "
        f"ConvertTo-Json"
    )

    command = ["powershell.exe", "-NoProfile", "-Command", ps_command]

    logger.info("Executing PowerShell Select-String command...")

    try:
        result = subprocess.run(command, capture_output=True, text=True, check=False)  # noqa: S603

        if result.returncode != 0 and result.stderr:
            logger.warning(f"Search failed or returned error: {result.stderr}")
            return {"success": False, "error": result.stderr}

        if not result.stdout.strip():
            logger.info("No results found.")
            return {
                "success": True,
                "results": [],
                "message": "No documentation found for this term.",
            }

        # Parse PowerShell JSON output
        parsed_results = json.loads(result.stdout)

        # Ensure we always have a list (PS returns dict for single result)
        if isinstance(parsed_results, dict):
            parsed_results = [parsed_results]

        logger.info(f"Search successful: {len(parsed_results)} hits found.")

        return {"success": True, "hits": len(parsed_results), "results": parsed_results}

    except Exception as e:
        logger.error(f"Error during search execution: {str(e)}")
        return {"success": False, "error": str(e)}


def main() -> None:
    """Main entry point for CLI usage."""
    parser = argparse.ArgumentParser(description="Search IDA Pro documentation for API functions")
    parser.add_argument(
        "--term",
        "--search-term",
        required=True,
        help="Function name, class, or module to search for",
    )
    parser.add_argument(
        "--type",
        "--search-type",
        choices=["exact", "contains"],
        default="exact",
        help="Search type: exact (function definitions) or contains (anywhere in file)",
    )
    args = parser.parse_args()

    result = search_documentation(args.term, args.type)
    print(json.dumps(result, indent=2))
    sys.exit(0 if result["success"] else 1)


if __name__ == "__main__":
    # Check if running via stdin (agent mode) or CLI
    if not sys.stdin.isatty():
        try:
            input_data = sys.stdin.read()
            if input_data.strip():
                params: dict[str, Any] = json.loads(input_data)
                term = params.get("search_term")
                stype = params.get("search_type", "exact")

                if not term:
                    raise ValueError("Missing parameter: 'search_term' is required.")

                result = search_documentation(term, stype)
                print(json.dumps(result))
                sys.exit(0 if result["success"] else 1)
        except Exception as ex:
            logger.error(f"Fatal error in skill execution: {ex}")
            print(json.dumps({"success": False, "error": str(ex)}))
            sys.exit(1)
    else:
        main()
