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
  echo Godot 4.8 Standard was not found.
  echo Download it from https://godotengine.org/download/windows/
  echo Or set GODOT_BIN to the full path of the Godot executable.
  pause
  exit /b 1
)

echo Importing Godot project resources...
"%GODOT_EXE%" --headless --editor --path "%~dp0" --quit
if errorlevel 1 (
  echo Godot import failed. Check the console output above.
  pause
  exit /b 1
)
echo Starting T-25 simulator...
start "T-25 Vladimirец" "%GODOT_EXE%" --path "%~dp0"
endlocal
