@echo off
setlocal
cd /d "%~dp0"
set "GODOT_EXE="

if defined GODOT_BIN if exist "%GODOT_BIN%" set "GODOT_EXE=%GODOT_BIN%"
if not defined GODOT_EXE (
  for %%G in (godot.exe godot4.exe Godot_v4.8-stable_win64.exe Godot_v4.8-stable_win64_console.exe) do (
    for /f "delims=" %%P in ('where %%G 2^>nul') do if not defined GODOT_EXE set "GODOT_EXE=%%P"
  )
)
if not defined GODOT_EXE if exist "%ProgramFiles%\Godot\Godot_v4.8-stable_win64.exe" set "GODOT_EXE=%ProgramFiles%\Godot\Godot_v4.8-stable_win64.exe"
if not defined GODOT_EXE if exist "%ProgramFiles%\Godot\Godot_v4.8-stable_win64_console.exe" set "GODOT_EXE=%ProgramFiles%\Godot\Godot_v4.8-stable_win64_console.exe"
if not defined GODOT_EXE if exist "%~dp0tools\Godot_v4.8-stable_win64.exe" set "GODOT_EXE=%~dp0tools\Godot_v4.8-stable_win64.exe"
if not defined GODOT_EXE if exist "%~dp0tools\Godot_v4.8-stable_win64_console.exe" set "GODOT_EXE=%~dp0tools\Godot_v4.8-stable_win64_console.exe"

if not defined GODOT_EXE (
  echo Godot 4.8 Standard was not found. Install Godot first.
  pause
  exit /b 1
)

if not exist "%~dp0build" mkdir "%~dp0build"
echo Importing project resources...
"%GODOT_EXE%" --headless --editor --path "%~dp0" --quit
if errorlevel 1 (
  echo Project import failed. Fix the errors above before exporting.
  pause
  exit /b 1
)
"%GODOT_EXE%" --headless --path "%~dp0" --export-release "Windows Desktop" "%~dp0build\T25_Simulator.exe"
if errorlevel 1 (
  echo Export failed. Confirm that Windows export templates for this Godot version are installed.
  pause
  exit /b 1
)
echo Build created: %~dp0build\T25_Simulator.exe
pause
endlocal
