@echo off
cd /d "%~dp0"
python tests\run_checks.py
if errorlevel 1 (
  echo.
  echo Static checks failed or Python was not found.
  pause
  exit /b 1
)
pause
