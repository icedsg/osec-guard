@echo off
setlocal
if /i "%~1"=="-h" goto usage
if /i "%~1"=="--help" goto usage
net session >nul 2>&1
if errorlevel 1 (
  echo This script needs an elevated Administrator prompt.
  exit /b 1
)
set "SCRIPT=%~dp0ban-failed-logons.bat"
schtasks /create /tn osec-guard-ban /sc minute /mo 5 /ru SYSTEM /tr "\"%SCRIPT%\"" /f
exit /b %errorlevel%

:usage
echo Usage: install-ban-task.bat
echo Creates the SYSTEM scheduled task osec-guard-ban, running every five minutes.
exit /b 0
