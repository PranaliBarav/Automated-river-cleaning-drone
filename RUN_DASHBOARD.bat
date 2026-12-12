@echo off
setlocal
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (echo First run SETUP_AND_LAUNCH.bat & pause & exit /b 1)
echo Starting AquaSweep dashboard...
start "" "http://127.0.0.1:5000"
".venv\Scripts\python.exe" app.py
if errorlevel 1 (echo Backend exited with an error. & pause)
