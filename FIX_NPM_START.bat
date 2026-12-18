@echo off
cd /d "%~dp0"
echo Checking package.json...
if not exist package.json (echo ERROR: package.json missing & pause & exit /b 1)
node -e "const p=require('./package.json'); console.log('Package:',p.name); console.log('Start script:',p.scripts&&p.scripts.start||'(missing)')"
echo.
echo If Start script is shown as node server.js, use START SCHOOL SYSTEM.bat instead of npm start.
pause
