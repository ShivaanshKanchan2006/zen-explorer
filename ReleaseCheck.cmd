@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tests\ReleaseCheck.ps1"
set "code=%errorlevel%"
if not "%code%"=="0" echo Release checks did not pass. Review the logs.
pause
exit /b %code%
