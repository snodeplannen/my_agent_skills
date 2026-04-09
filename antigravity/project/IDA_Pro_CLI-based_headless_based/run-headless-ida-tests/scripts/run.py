# /// script
# dependencies = [
#   "python-dotenv>=1.0.1",
#   "ruff>=0.3.0",
# ]
# requires-python = ">=3.12"
# ///
"""
Run Headless IDA Tests Script.

Executes Python scripts or test suites within the IDA Pro 9.2+ environment
in batch/headless mode against a specific sample database.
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

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s - %(name)s - %(levelname)s - %(message)s"
)
logger = logging.getLogger("HeadlessIDASkill")


def run_headless_ida(script_path: str, sample_db: str) -> dict[str, Any]:
    """
    Run IDA Pro headless via native Python idalib subprocess.

    Args:
        script_path: Path to the IDAPython script to execute.
        sample_db: Path to the .i64 database or binary.

    Returns:
        Dictionary with return code and combined output.
    """
    logger.info(f"Preparing headless IDA execution. Script: {script_path}, Database: {sample_db}")

    # Convert paths to absolute to prevent CWD relative path issues when IDA changes directory
    abs_script = os.path.abspath(script_path)
    abs_db = os.path.abspath(sample_db)

    # We use idalib natively! The script will import idapro directly.
    ida_command = [
        sys.executable,
        abs_script,
        abs_db
    ]

    logger.info("Executing subprocess command (Headless IDA started)...")

    try:
        result = subprocess.run(ida_command, capture_output=True, text=True, check=False)  # noqa: S603

        success = result.returncode == 0

        if success:
            logger.info("Headless IDA execution completed successfully (Returncode 0).")
        else:
            logger.warning(f"Headless IDA execution failed with returncode {result.returncode}.")

        return {
            "success": success,
            "returncode": result.returncode,
            "stdout": result.stdout,
            "stderr": result.stderr,
        }

    except Exception as e:
        logger.error(f"Error calling subprocess: {str(e)}")
        return {"success": False, "error": str(e)}


def main() -> None:
    """Main entry point for CLI usage."""
    parser = argparse.ArgumentParser(
        description="Run IDAPython scripts in headless IDA Pro environment"
    )
    parser.add_argument(
        "--script", "--script-path", required=True, help="Path to the Python script to execute"
    )
    parser.add_argument(
        "--db", "--sample-database", required=True, help="Path to the .i64 database file"
    )
    args = parser.parse_args()

    result = run_headless_ida(args.script, args.db)
    print(json.dumps(result, indent=2))
    sys.exit(0 if result["success"] else 1)


if __name__ == "__main__":
    # Check if running via stdin (agent mode) or CLI
    if not sys.stdin.isatty():
        try:
            input_data = sys.stdin.read()
            if input_data.strip():
                params: dict[str, Any] = json.loads(input_data)
                script_p = params.get("script_path")
                sample_d = params.get("sample_database")

                if not script_p or not sample_d:
                    raise ValueError(
                        "Missing parameters: 'script_path' and 'sample_database' are required."
                    )

                result = run_headless_ida(script_p, sample_d)
                print(json.dumps(result))
                sys.exit(0 if result["success"] else 1)
        except Exception as ex:
            logger.error(f"Fatal error in skill execution: {ex}")
            print(json.dumps({"success": False, "error": str(ex)}))
            sys.exit(1)
    else:
        main()
