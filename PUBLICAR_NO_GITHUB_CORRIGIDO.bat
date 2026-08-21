@echo off
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0PUBLICAR_NO_GITHUB_CORRIGIDO.ps1"
pause
