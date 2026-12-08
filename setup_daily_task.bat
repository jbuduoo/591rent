@echo off
setlocal

cd /d "%~dp0"

set TASK_NAME=591 Daily Scraper
set RUN_TIME=10:00
set SCRIPT_PATH=%~dp0run_scheduled.bat

echo.
echo This will create or update this Windows scheduled task:
echo   %TASK_NAME%
echo.
echo Schedule:
echo   Every day at %RUN_TIME%
echo.
echo Script:
echo   %SCRIPT_PATH%
echo.
echo Press any key to continue, or close this window to cancel.
pause > nul

schtasks /Create /TN "%TASK_NAME%" /TR "\"%SCRIPT_PATH%\"" /SC DAILY /ST %RUN_TIME% /F

if %errorlevel% neq 0 (
    echo.
    echo [ERROR] Failed to create the scheduled task.
    echo Try running this file as Administrator.
    echo.
    pause
    exit /b 1
)

echo.
echo [OK] Scheduled task is ready.
echo It will run every day at %RUN_TIME%.
echo.
pause
