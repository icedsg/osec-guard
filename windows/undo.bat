@echo off
setlocal EnableDelayedExpansion
if /i "%~1"=="-h" goto usage
if /i "%~1"=="--help" goto usage
net session >nul 2>&1
if errorlevel 1 (
  echo This script needs an elevated Administrator prompt.
  exit /b 1
)
set "BACKUP_DIR=%ProgramData%\osec-guard"
for /f "delims=" %%B in ('dir /b /a-d /o-d "%BACKUP_DIR%\backup-*.wfw" 2^>nul') do if not defined BACKUP set "BACKUP=%BACKUP_DIR%\%%B"
if defined BACKUP (
  echo Restoring !BACKUP!
  netsh advfirewall import "%BACKUP%"
)
netsh advfirewall firewall delete rule name=osec-guard-*
echo Removed osec-guard rules. Existing sessions were not deliberately terminated.
exit /b 0

:usage
echo Usage: undo.bat
echo Restores the newest osec-guard backup, then removes osec-guard rules.
exit /b 0
