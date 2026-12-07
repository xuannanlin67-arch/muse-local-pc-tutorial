@echo off
echo Opening the key file in Notepad.
echo Find the line with auth_key, copy only the text inside the quotes.
echo Do NOT paste the key into chat. Paste it into the secure form Muse sent you.
notepad "%USERPROFILE%\.agentic-windows-mcp\config.toml"
pause
