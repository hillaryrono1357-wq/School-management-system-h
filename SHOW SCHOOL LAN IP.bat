@echo off
cd /d "%~dp0"
echo.
echo MABASI SCHOOL MANAGEMENT SYSTEM - LAN ADDRESS
echo ==============================================
set PORT=3001
if exist server.port set /p PORT=<server.port
echo.
echo Other devices on the same LAN can use:
for /f "tokens=2 delims=:" %%A in ('ipconfig ^| findstr /R /C:"IPv4 Address"') do echo http://%%A:%PORT%
echo.
pause
