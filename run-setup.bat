@echo off
cd /d "%~dp0"
echo Installing, please wait. Do not close this window.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup-new-pc.ps1"
echo.
echo Done. If there are red errors above, take a screenshot.
echo If you see a machine name, send only that name.
pause
