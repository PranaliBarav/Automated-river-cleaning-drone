@echo off
setlocal
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
  echo Run SETUP_AND_LAUNCH.bat first.
  pause
  exit /b 1
)
echo Installing AI engine. This may download PyTorch and YOLO weights.
".venv\Scripts\python.exe" -m pip install -r requirements-ai.txt
if errorlevel 1 (echo AI install failed. Check internet, disk, and errors above. & pause & exit /b 1)
".venv\Scripts\python.exe" -c "from ultralytics import YOLO; YOLO('yolov8n.pt')"
if errorlevel 1 (echo AI model download failed. Try again with internet. & pause & exit /b 1)
echo AI setup completed. Restart the dashboard backend to enable detection.
pause
