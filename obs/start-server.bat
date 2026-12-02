@echo off
REM Run the server manually (window stays open). Close the window to stop.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1"
pause
