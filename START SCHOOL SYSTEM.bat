@echo off
cd /d "%~dp0"
title RonoTech School Management System
set "ROOT=%~dp0"
echo ==============================================
echo   RONOTECH SCHOOL MANAGEMENT SYSTEM
 echo ==============================================
echo.
if not exist "%ROOT%package.json" (
  echo ERROR: package.json was not found in:
  echo %ROOT%
  pause
  exit /b 1
)
if not exist "%ROOT%node_modules\express" (
  echo Required packages are missing. Installing...
  call npm install
  if errorlevel 1 (
    echo.
    echo npm install failed. Please check your internet connection and Node.js installation.
    pause
    exit /b 1
  )
)
if not exist "%ROOT%node_modules\better-sqlite3\build\Release\better_sqlite3.node" (
  echo SQLite native module is missing. Rebuilding...
  call npm rebuild better-sqlite3
  if errorlevel 1 (
    echo.
    echo Failed to rebuild better-sqlite3.
    pause
    exit /b 1
  )
)
if exist "%ROOT%server.port" del /q "%ROOT%server.port" >nul 2>&1
if exist "%ROOT%server.pid" del /q "%ROOT%server.pid" >nul 2>&1
if exist "%ROOT%server.out.log" del /q "%ROOT%server.out.log" >nul 2>&1
if exist "%ROOT%server.err.log" del /q "%ROOT%server.err.log" >nul 2>&1
echo Starting school management server...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p=Start-Process -FilePath 'node.exe' -ArgumentList 'server.js' -WorkingDirectory '%ROOT%' -RedirectStandardOutput '%ROOT%server.out.log' -RedirectStandardError '%ROOT%server.err.log' -WindowStyle Hidden -PassThru; Set-Content -Path '%ROOT%server.pid' -Value $p.Id"
for /l %%N in (1,1,20) do (
  if exist "%ROOT%server.port" goto READY
  timeout /t 1 /nobreak >nul
)
echo.
echo ERROR: Server did not start within 20 seconds.
echo Check server.err.log and server.out.log for details.
if exist "%ROOT%server.err.log" type "%ROOT%server.err.log"
pause
exit /b 1
:READY
set "SCHEME=http"
if exist "%ROOT%tls\server.pfx" if exist "%ROOT%tls\server-passphrase.txt" set "SCHEME=https"
if exist "%ROOT%tls\server-cert.pem" if exist "%ROOT%tls\server-key.pem" set "SCHEME=https"
set /p PORT=<"%ROOT%server.port"
echo.
echo Server is running in the background.
echo Local: %SCHEME%://localhost:%PORT%
echo LAN addresses:
for /f "tokens=2 delims=:" %%A in ('ipconfig ^| findstr /R /C:"IPv4 Address"') do echo %SCHEME%://%%A:%PORT%
echo.
start "" "%SCHEME%://localhost:%PORT%"
echo You may close this window; the school system will continue running.
echo.
exit /b 0
