@echo off
cd /d "%~dp0"
title RonoTech School Management System
if not exist node_modules\express (call npm install)
node server.js
pause
