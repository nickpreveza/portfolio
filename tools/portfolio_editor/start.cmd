@echo off
cd /d "%~dp0\..\.."
python tools\portfolio_editor\editor.py %*
if errorlevel 1 pause
