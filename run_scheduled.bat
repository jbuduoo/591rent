@echo off
setlocal EnableDelayedExpansion

cd /d "%~dp0"

if not exist logs mkdir logs

for /f "usebackq delims=" %%i in (`powershell -NoProfile -Command "Get-Date -Format 'yyyy-MM-dd HH:mm:ss'"`) do set RUN_TIMESTAMP=%%i

echo.>> logs\scheduled_run.log
echo ============================================================>> logs\scheduled_run.log
echo Scheduled run started: %RUN_TIMESTAMP%>> logs\scheduled_run.log
echo ============================================================>> logs\scheduled_run.log

if not exist ".venv\Scripts\python.exe" (
    echo [ERROR] .venv\Scripts\python.exe was not found. Run install.bat first.>> logs\scheduled_run.log
    exit /b 1
)

".venv\Scripts\python.exe" --version >> logs\scheduled_run.log 2>&1
if errorlevel 1 (
    echo [ERROR] The virtual environment exists, but Python cannot start.>> logs\scheduled_run.log
    echo [ERROR] Rebuild it by deleting .venv and running install.bat again.>> logs\scheduled_run.log
    exit /b 1
)

set SCHEDULED_RUN=1
set PYTHONUTF8=1
set PYTHONIOENCODING=utf-8

".venv\Scripts\python.exe" run_all.py --no-pause >> logs\scheduled_run.log 2>&1
set "EXIT_CODE=0"
if errorlevel 1 set "EXIT_CODE=1"

for /f "usebackq delims=" %%i in (`powershell -NoProfile -Command "Get-Date -Format 'yyyy-MM-dd HH:mm:ss'"`) do set RUN_TIMESTAMP=%%i

echo.>> logs\scheduled_run.log
echo Scheduled run finished: %RUN_TIMESTAMP% Exit code: !EXIT_CODE!>> logs\scheduled_run.log
echo.>> logs\scheduled_run.log

exit /b !EXIT_CODE!
