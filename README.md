# 591 Scraper Project

This project crawls rental and sales data from 591.com.tw and syncs it to Google Sheets.

## Main entry points

- `run_scraper.bat`: Manual run. Double-click this when you want to start the scraper yourself.
- `run_scheduled.bat`: Windows Task Scheduler entry point. This runs without waiting for keyboard input.
- `setup_daily_task.bat`: Creates or updates the daily Windows scheduled task.
- `install.bat`: Rebuilds the Python virtual environment and installs dependencies.
- `run_all.py`: Runs the full 4-step scraper pipeline.

## Current scraper files

- `1_rent.py`: Collect rental listing URLs.
- `2_rent.py`: Extract rental details.
- `3_sale.py`: Collect sale listing URLs.
- `4_sale.py`: Extract sale details.
- `sheets_helper.py`: Google Sheets authentication and sync helper.

## Folders

- `docs/`: Notes and setup guides.
- `data/`: Local data exports or old local backups.
- `logs/`: Local run logs. These are not committed to Git.
- `scratch/`: Debug scripts and temporary investigation files.
- `archive/`: Old or disabled workflows kept for reference.

## Local setup

1. Install Python and make sure it is available in PATH.
2. Put `credentials.json` in this folder.
3. Run `install.bat`.
4. Run `run_scraper.bat` for a manual test.
5. Run `setup_daily_task.bat` to schedule the scraper every day.

## Data storage

- Google Sheets data is saved to tabs named `Rent` and `Sale`.
- `pending_urls.csv` and `pending_sale_urls.csv` are active working files used by the scraper and should stay in the project root for now.
