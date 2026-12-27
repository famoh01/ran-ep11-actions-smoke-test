@echo off
cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -NoProfile -File "%~dp0CHECK-BEFORE-START.ps1"
pause
