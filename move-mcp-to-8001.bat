@echo off
cd /d "%~dp0"
echo Port 8000 is already used by ComfyUI, so moving the control server to 8001.
echo Do not close this window.
py -3.13 -m agentic_windows_mcp install --transport streamable-http --host 0.0.0.0 --port 8001 --force
echo.
echo Waiting 3 seconds, then checking port 8001:
timeout /t 3 /nobreak >nul
netstat -ano | findstr ":8001"
echo.
echo Looking for Tailscale...
set TS=
if exist "C:\Program Files\Tailscale\tailscale.exe" set TS="C:\Program Files\Tailscale\tailscale.exe"
if exist "C:\Program Files (x86)\Tailscale\tailscale.exe" set TS="C:\Program Files (x86)\Tailscale\tailscale.exe"
if defined TS goto found
for /f "delims=" %%i in ('where tailscale 2^>nul') do set TS="%%i"
if not defined TS goto notfound
:found
echo Found: %TS%
echo Exposing port 8001 on your private network:
%TS% serve --bg --https=443 http://127.0.0.1:8001
echo.
%TS% status
echo.
echo Done. Take a screenshot of this window.
pause
exit /b 0
:notfound
echo Tailscale exe was not found. Put this file in the same folder as tailscale.exe and run it again.
pause
