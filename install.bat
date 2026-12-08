@echo off
setlocal
title 591 Scraper - Installing

cd /d "%~dp0"

set PYTHON_EXE=

where python > nul 2>&1
if %errorlevel% equ 0 (
    for /f "delims=" %%i in ('where python') do (
        echo %%i | findstr /i "\\WindowsApps\\python.exe" > nul
        if errorlevel 1 (
            if not defined PYTHON_EXE set PYTHON_EXE=%%i
        )
    )
)

if defined PYTHON_EXE (
    "%PYTHON_EXE%" --version > nul 2>&1
    if %errorlevel% neq 0 set PYTHON_EXE=
)

if not defined PYTHON_EXE (
    if exist "%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe" (
        set PYTHON_EXE=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe
    )
)

echo.
echo ============================================
echo      591 Scraper -- Installation
echo ============================================
echo.

if not defined PYTHON_EXE (
    echo [ERROR] Python was not found.
    echo Please install Python 3.12 or newer, then run this file again.
    echo.
    pause
    exit /b 1
)

echo Python:
echo   %PYTHON_EXE%
echo.
echo This script will:
echo   1. Rebuild .venv
echo   2. Install Python packages
echo   3. Install Playwright Chromium
echo.
echo Press any key to continue...
pause > nul

echo [1/3] Rebuilding virtual environment...
"%PYTHON_EXE%" -m venv --clear .venv
if %errorlevel% neq 0 (
    echo [ERROR] Failed to create .venv.
    echo Close any open 591 Scraper / Installing / Running windows, then run this file again.
    echo If it still fails, restart Windows once and retry.
    pause
    exit /b 1
)

echo [2/3] Installing requirements...
".venv\Scripts\python.exe" -m pip install --upgrade pip
if %errorlevel% neq 0 (
    echo [ERROR] Failed to upgrade pip.
    pause
    exit /b 1
)

".venv\Scripts\python.exe" -m pip install -r requirements.txt
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install requirements.
    echo Check your internet connection and try again.
    pause
    exit /b 1
)

echo [3/3] Installing Playwright Chromium...
".venv\Scripts\python.exe" -m playwright install chromium
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install Playwright Chromium.
    echo Check your internet connection and try again.
    pause
    exit /b 1
)

echo.
echo ============================================
echo       Installation completed
echo ============================================
echo.
echo Next step: run_scraper.bat
echo.
pause
