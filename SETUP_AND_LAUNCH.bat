@echo off
setlocal
cd /d "%~dp0"
title AquaSweep - One Click Setup
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1"
if errorlevel 1 (echo. & echo Setup failed. Review the error above. & pause & exit /b 1)
