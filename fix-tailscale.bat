@echo off
cd /d "%~dp0"
echo Looking for Tailscale...
set TS=
if exist "C:\Program Files\Tailscale\tailscale.exe" set TS="C:\Program Files\Tailscale\tailscale.exe"
if exist "C:\Program Files (x86)\Tailscale\tailscale.exe" set TS="C:\Program Files (x86)\Tailscale\tailscale.exe"
if defined TS goto found
for /f "delims=" %%i in ('where tailscale 2^>nul') do set TS="%%i"
if not defined TS goto notfound
:found
echo Found: %TS%
echo.
echo Step 1: logging in to Tailscale. A browser may open - log in with the same account you used for Muse.
%TS% up
echo.
echo Step 2: exposing the control server on your private network.
%TS% serve --bg --https=443 http://127.0.0.1:8000
echo.
echo Step 3: your machine name is below. Send ONLY this name back.
%TS% status
echo.
echo Done. Take a screenshot of this window.
pause
exit /b 0
:notfound
echo Tailscale exe was not found in the usual places.
echo Open Start, search Tailscale, open the app, and take a screenshot of what it shows.
pause
