@echo off
cd /d "%~dp0"
echo Stopping Mabasi School Management System...
if exist server.pid (
  for /f "usebackq delims=" %%P in ("server.pid") do taskkill /F /PID %%P >nul 2>&1
  del /q server.pid >nul 2>&1
)
echo Done.
pause
