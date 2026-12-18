@echo off
title Allow School Management System on LAN
echo Requesting administrator permission to allow TCP ports 3001-3010...
netsh advfirewall firewall delete rule name="Mabasi School Management System LAN" >nul 2>&1
netsh advfirewall firewall add rule name="Mabasi School Management System LAN" dir=in action=allow protocol=TCP localport=3001-3010 profile=private
if errorlevel 1 (
  echo.
  echo Could not create the firewall rule.
  echo Right-click this file and choose "Run as administrator".
) else (
  echo.
  echo LAN access is enabled for TCP ports 3001-3010 on Private networks.
)
echo.
pause
