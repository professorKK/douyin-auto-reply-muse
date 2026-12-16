@echo off
set DOUYIN_DIR=%~dp0
powershell -ExecutionPolicy Bypass -STA -File "%~dp0douyin-gui.ps1"
if errorlevel 1 (
  echo.
  echo Trigger exited with error %errorlevel%. See error.log in this folder.
  pause
)
