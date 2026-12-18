@echo off
title CortexMDR
powershell -NoProfile -NoLogo -WindowStyle Minimized -Command ""
fltmc >nul 2>&1
if errorlevel 1 (
    echo Elevating...
    powershell.exe -NoProfile -Command "try { Start-Process -FilePath '%~f0' -Verb RunAs -ErrorAction Stop } catch { exit 1 }"
    if errorlevel 1 exit /b 1
    exit /b 0
)
echo Launching CortexMDR...
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\CortexMDR.ps1"
echo.
pause
exit /b 0
