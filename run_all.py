import argparse
import os
import subprocess
import sys
import time
from pathlib import Path


ROOT_DIR = Path(__file__).resolve().parent
SCRIPTS = [
    ("1_rent.py", "Step 1/4: 591 Rent URL Collection"),
    ("2_rent.py", "Step 2/4: 591 Rent Details Extraction"),
    ("3_sale.py", "Step 3/4: 591 Sale URL Collection"),
    ("4_sale.py", "Step 4/4: 591 Sale Details Extraction"),
]


def configure_console():
    if sys.platform == "win32":
        try:
            sys.stdout.reconfigure(encoding="utf-8")
            sys.stderr.reconfigure(encoding="utf-8")
        except AttributeError:
            pass


def should_pause(args):
    if args.no_pause:
        return False
    if os.getenv("GITHUB_ACTIONS") or os.getenv("SCHEDULED_RUN"):
        return False
    return sys.stdin.isatty()


def pause_if_needed(args, message="\nPress Enter to close..."):
    if should_pause(args):
        input(message)


def print_section(title):
    print(f"\n{'=' * 52}")
    print(f"  {title}")
    print(f"{'=' * 52}\n")


def run_script(script_name, description):
    print_section(f">>> {description}")

    env = os.environ.copy()
    env["PYTHONIOENCODING"] = "utf-8"
    env["PYTHONUTF8"] = "1"

    result = subprocess.run(
        [sys.executable, str(ROOT_DIR / script_name)],
        check=False,
        cwd=str(ROOT_DIR),
        env=env,
    )

    if result.returncode == 0:
        print(f"\n  [OK] {description} - Done.")
        return

    print(f"\n  [ERROR] {description} - Failed. Exit code: {result.returncode}")
    raise SystemExit(result.returncode)


def verify_sheets_auth(attempts=6, delay_seconds=600):
    from sheets_helper import SheetsHelper

    print_section("[*] Testing Google Sheets authentication")

    for attempt in range(1, attempts + 1):
        if attempt > 1:
            print(f"  [*] Retry {attempt}/{attempts} after waiting for network...")

        sheets = SheetsHelper()
        if sheets.authenticated:
            print("  [OK] Google Sheets authentication succeeded.")
            return

        if attempt < attempts:
            print(f"  [!] Google Sheets authentication failed. Waiting {delay_seconds} seconds...")
            time.sleep(delay_seconds)

    print("  [ERROR] Google Sheets authentication failed.")
    print("  Check credentials.json, Google access, and whether the network is ready.")
    raise SystemExit(1)


def parse_args():
    parser = argparse.ArgumentParser(description="Run the 591 scraper pipeline.")
    parser.add_argument(
        "--no-pause",
        action="store_true",
        help="Do not wait for Enter after completion or failure.",
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Only test startup and Google Sheets authentication; do not scrape.",
    )
    return parser.parse_args()


def main():
    configure_console()
    args = parse_args()
    os.chdir(ROOT_DIR)

    try:
        verify_sheets_auth()

        if args.check:
            print("\n  [OK] Startup check completed. Scraper steps were not run.")
            return 0

        for script_name, description in SCRIPTS:
            run_script(script_name, description)

        print_section("[Finished] All tasks completed")
        print("  Data synced to Google Sheets:")
        print("    - Worksheet: Rent")
        print("    - Worksheet: Sale")
        return 0

    except KeyboardInterrupt:
        print("\n\n  [CANCELLED] Run interrupted by user.")
        return 130
    except SystemExit as exc:
        return int(exc.code or 0)
    except Exception as exc:
        print(f"\n  [ERROR] Unexpected failure: {exc}")
        return 1
    finally:
        pause_if_needed(args)


if __name__ == "__main__":
    raise SystemExit(main())
