@echo off
cd /d "%~dp0"
tasklist /FI "IMAGENAME eq InkCanvasForClass.exe" 2>nul | find /I "InkCanvasForClass.exe" >nul
if not errorlevel 1 (
  echo ICC-CE is already running. Please exit it before starting this test build.
  echo The test build is a single-instance app and will exit if another instance exists.
  pause
  exit /b 1
)
start "" "InkCanvasForClass.exe" --show
