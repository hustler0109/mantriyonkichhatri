@echo off
cd /d "%~dp0"
echo Starting the website at http://127.0.0.1:8000  (keep this window open)
start "" http://127.0.0.1:8000/index.html
py -m http.server 8000 --bind 127.0.0.1 || python -m http.server 8000 --bind 127.0.0.1
pause
