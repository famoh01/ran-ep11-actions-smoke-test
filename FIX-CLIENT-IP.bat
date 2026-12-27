@echo off
cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -NoProfile -File "%~dp0FIX-CLIENT-IP.ps1"
pause
