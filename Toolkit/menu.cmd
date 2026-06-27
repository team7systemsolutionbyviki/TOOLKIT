@echo off
title TEAM 7 SYSTEM SOLUTION - Toolkit Loader
color 0B

:: Elevate to Administrator
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting Administrator privileges...
    powershell -Command "Start-Process cmd -ArgumentList '/c \"%~dpnx0\"' -Verb RunAs"
    exit /b
)

echo Loading Graphical User Interface...
:: Launch PowerShell GUI script and bypass execution policy
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Scripts\gui_login.ps1"
