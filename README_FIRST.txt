AQUASWEEP — FLOATING WATER-CLEANING DRONE
========================================

WINDOWS 10/11 64-BIT LAPTOPS
1. Extract the ZIP to Desktop or another writable folder.
2. Double-click SETUP_AND_LAUNCH.bat (not from inside the ZIP).
3. Keep internet connected for the first installation (Python, dependencies and AI weights).
4. Allow permission if Windows security or browser prompts. Use software only from trusted source.
5. Dashboard opens at http://127.0.0.1:5000.
6. Subsequent launches: RUN_DASHBOARD.bat.

If AI failed due to downloads/system incompatibility, double-click INSTALL_AI.bat and restart RUN_DASHBOARD.bat.

WHAT IS INCLUDED
- Browser-native webcam preview (no slow Flask MJPEG stream)
- Optional YOLOv8n object recognizer (80 standard COCO categories)
- Cinematic canvas mission demo, stop control, logs, simulated telemetry
- Mission reports written to reports/ folder
- Automatic detection/installation of compatible Python 3.10–3.12 or Python 3.11.9
- Per-project .venv and dependencies on the first setup

LIMITATIONS
- Windows 10/11 x64 only. Not Mac, Linux, ARM, or every possible laptop.
- Internet is needed for first-time setup, including Python/AI downloads.
- An older or low-spec laptop may run YOLO slowly. Camera display remains independent.
- COCO model is NOT custom-trained for water-specific litter such as wrappers and leaves.
- Simulation does not physically control the drone, E88 Pro motors, or telemetry.
- Source code is included; Python/AI binaries and weights are downloaded during setup.
- Bootstrap is included via CDN as a cosmetic dependency only; internet needed for its styles, but local UI remains functional.

TROUBLESHOOTING
- Browser: Chrome/Edge on localhost (camera permission required).
- Close Zoom, Meet, OBS, or Camera app if camera is unavailable.
- Run setup from an extracted directory, not directly inside ZIP.
- If Python installation is blocked by group policy, ask the laptop administrator.
- For error messages, run SETUP_AND_LAUNCH.bat in a visible terminal.
- If port 5000 is already in use, close the earlier app.py terminal.
