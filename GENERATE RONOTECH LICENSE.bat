@echo off
setlocal
cd /d "%~dp0RonoTech_Control_Center"
where node >nul 2>&1
if errorlevel 1 (
  echo.
  echo Node.js is required to run the RonoTech License Generator.
  echo Install Node.js LTS, then run this file again.
  echo.
  pause
  exit /b 1
)
if not exist node_modules (
  echo Installing License Generator dependencies...
  call npm install
  if errorlevel 1 (
    echo.
    echo Dependency installation failed.
    pause
    exit /b 1
  )
)
echo.
echo Starting RonoTech Commercial Control Center...
echo Open http://127.0.0.1:3030 in your browser.
start "RonoTech Commercial Control Center" cmd /k "cd /d "%~dp0RonoTech_Control_Center" && npm start"
timeout /t 3 /nobreak >nul
start "" "http://127.0.0.1:3030"
endlocal
