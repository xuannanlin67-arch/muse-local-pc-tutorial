@echo off
echo Checking port 8001:
netstat -ano | findstr ":8001"
echo.
echo Checking Python processes:
tasklist | findstr /i python
echo.
echo Server log, last lines:
powershell -NoProfile -Command "Get-Content $env:USERPROFILE\.agentic-windows-mcp\server.log -Tail 60"
echo.
echo Done. Take a screenshot of this window.
pause
