@echo off
REM ============================================
REM FRAUD DETECTION SYSTEM - QUICK START
REM ============================================
REM Double-click this file to start everything
REM ============================================

echo.
echo ========================================
echo   FRAUD DETECTION SYSTEM - STARTING
echo ========================================
echo.

REM Check if PowerShell script exists
if not exist "START_PROJECT.ps1" (
    echo ERROR: START_PROJECT.ps1 not found!
    echo Please make sure you're in the project folder.
    pause
    exit /b 1
)

REM Run PowerShell script
powershell.exe -ExecutionPolicy Bypass -File "START_PROJECT.ps1"

pause

