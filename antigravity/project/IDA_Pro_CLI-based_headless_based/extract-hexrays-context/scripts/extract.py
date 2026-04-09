# /// script
# dependencies = [
#   "python-dotenv>=1.0.1",
#   "ruff>=0.3.0",
# ]
# requires-python = ">=3.12"
# ///
"""
Extract Hex-Rays Context Script.

Runs IDA Pro headless to generate C pseudocode for a specific function.
To be executed within the IDA Pro environment.
"""

import argparse
import json
import logging
import os
import subprocess
import sys
import tempfile
from typing import Any

from dotenv import load_dotenv

load_dotenv()

logging.basicConfig(level=logging.INFO, format="%(asctime)s - %(levelname)s - %(message)s")
logger = logging.getLogger("HexRaysSkill")


def extract_pseudocode(ea_address: str, sample_db: str) -> dict[str, Any]:
    """Extract C pseudocode for the given EA from the database."""
    logger.info(f"Starting decompiler extraction for EA: {ea_address} in {sample_db}")

    if not os.path.exists(sample_db):
        return {"success": False, "error": f"Database not found: {sample_db}"}

    # Parse address as hex or decimal
    try:
        ea_int = int(ea_address, 16) if ea_address.startswith(("0x", "0X")) else int(ea_address)
    except ValueError:
        return {"success": False, "error": "Invalid EA address format."}

    # Create temporary files for script and output
    fd_script, script_path = tempfile.mkstemp(suffix=".py", text=True)
    fd_out, output_path = tempfile.mkstemp(suffix=".c", text=True)
    os.close(fd_script)
    os.close(fd_out)

    ida_script_content = f'''
import sys
import idapro
import idaapi
import ida_hexrays

def main():
    ea = {ea_int}
    idaapi.auto_wait()
    
    if not ida_hexrays.init_hexrays_mac():
        with open(r"{output_path}", "w") as f:
            f.write("ERROR: Hex-Rays decompiler plugin could not be loaded.")
        sys.exit(1)
        
    cfunc = ida_hexrays.decompile(ea)
    if cfunc:
        with open(r"{output_path}", "w") as f:
            f.write(str(cfunc))
        sys.exit(0)
    else:
        with open(r"{output_path}", "w") as f:
            f.write("ERROR: Decompilation failed for this address.")
        sys.exit(1)

if __name__ == '__main__':
    main()
'''
    with open(script_path, "w") as f:
        f.write(ida_script_content)

    # Build native Python idalib command
    ida_command = [
        sys.executable,
        script_path,
        os.path.abspath(sample_db)
    ]

    try:
        subprocess.run(ida_command, capture_output=True, text=True, check=False)  # noqa: S603

        with open(output_path) as f:
            c_code = f.read().strip()

        success = not c_code.startswith("ERROR:")

        return {"success": success, "ea_address": hex(ea_int), "pseudocode": c_code}
    except Exception as e:
        logger.error(f"Error during extraction: {e}")
        return {"success": False, "error": str(e)}
    finally:
        os.remove(script_path)
        os.remove(output_path)


def main() -> None:
    """Main entry point for CLI usage."""
    parser = argparse.ArgumentParser(
        description="Extract C pseudocode from IDA Pro using Hex-Rays decompiler"
    )
    parser.add_argument(
        "--ea", "--ea-address", required=True, help="Memory address to decompile (hex or decimal)"
    )
    parser.add_argument(
        "--db", "--sample-database", required=True, help="Path to the .i64 database file"
    )
    args = parser.parse_args()

    result = extract_pseudocode(args.ea, args.db)
    print(json.dumps(result, indent=2))
    sys.exit(0 if result["success"] else 1)


if __name__ == "__main__":
    # Check if running via stdin (agent mode) or CLI
    if not sys.stdin.isatty():
        try:
            input_data = sys.stdin.read()
            if input_data.strip():
                params: dict[str, Any] = json.loads(input_data)
                result = extract_pseudocode(params["ea_address"], params["sample_database"])
                print(json.dumps(result))
                sys.exit(0 if result["success"] else 1)
        except Exception as ex:
            print(json.dumps({"success": False, "error": str(ex)}))
            sys.exit(1)
    else:
        main()
