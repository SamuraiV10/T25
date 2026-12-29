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
  echo Godot 4.8 was not found. Use Run_Static_Tests.bat for the offline checks.
  pause
  exit /b 1
)

"%GODOT_EXE%" --headless --editor --path "%~dp0" --quit
if errorlevel 1 (
  echo Godot import or script parsing reported an error.
  pause
  exit /b 1
)
"%GODOT_EXE%" --headless --path "%~dp0" --script res://tests/godot_smoke_test.gd
if errorlevel 1 (
  echo Godot runtime smoke tests failed. See the messages above.
  pause
  exit /b 1
)
echo Godot runtime tests passed.
pause
endlocal
