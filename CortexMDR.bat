@echo off
title CortexMDR

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

powershell -window maximized -command ""

echo CortexMDR...

cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -File ".\CortexMDR.ps1"

echo.
pause
exit /b 0
