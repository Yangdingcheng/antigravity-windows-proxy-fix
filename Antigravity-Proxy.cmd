@echo off
setlocal
set "HTTPS_PROXY=http://127.0.0.1:7897"
set "HTTP_PROXY=%HTTPS_PROXY%"
set "NO_PROXY=localhost,127.0.0.1,::1"
start "" "%LOCALAPPDATA%\Programs\antigravity\Antigravity.exe" --proxy-server=http://127.0.0.1:7897
