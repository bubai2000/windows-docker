@echo off
title Initial Setup Wizard

:: Check for administrative privileges
fltmc >nul 2>&1 || (
    echo [INFO] Script not running as administrator. Attempting to relaunch with elevation...
    powershell -Command "Start-Process '%~f0' -Verb runAs"
    exit /b
)

echo ============================================
echo             Initial Setup Wizard
echo ============================================
echo.
echo [INFO] Starting setup...

:: Enable location at system level through registry
echo [INFO] Importing "EnableLocation.reg"...
if exist "%~dp0EnableLocation.reg" (
    reg import "%~dp0EnableLocation.reg" >nul 2>&1
    if %ERRORLEVEL% equ 0 (
        echo [SUCCESS] Imported "EnableLocation.reg".
    ) else (
        echo [ERROR] Failed to import "EnableLocation.reg".
    )
) else (
    echo [ERROR] "EnableLocation.reg" not found. Skipping...
)

:: Enable auto-time sync scheduler
echo [INFO] Setting up Time Sync Scheduled Task...
powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0timesync.ps1"
if %errorlevel% neq 0 (
    echo [WARNING] Time sync task setup failed.
) else (
    echo [OK] Time sync task created.
)