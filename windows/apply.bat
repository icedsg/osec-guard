@echo off
setlocal EnableExtensions EnableDelayedExpansion
if /i "%~1"=="-h" goto usage
if /i "%~1"=="--help" goto usage
if "%~1"=="" goto usage
net session >nul 2>&1
if errorlevel 1 (
  echo This script needs an elevated Administrator prompt.
  exit /b 1
)
set "BACKUP_DIR=%ProgramData%\osec-guard"
if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"
for /f "tokens=2 delims==" %%A in ('wmic os get LocalDateTime /value 2^>nul ^| find "="') do if not defined STAMP set "STAMP=%%A"
if not defined STAMP set "STAMP=%date:/=-%-%time::=-%"
set "BACKUP=%BACKUP_DIR%\backup-!STAMP:~0,14!.wfw"
echo Saving the current firewall policy to !BACKUP!
netsh advfirewall export "!BACKUP!" >nul
if errorlevel 1 exit /b 1
netsh advfirewall set allprofiles state on
netsh advfirewall set allprofiles firewallpolicy blockinbound,allowoutbound
netsh advfirewall set allprofiles logging droppedconnections enable
for %%P in (%*) do (
  if not "%%~P"=="-h" if not "%%~P"=="--help" (
    netsh advfirewall firewall add rule name="osec-guard-allow-%%~P" dir=in action=allow protocol=TCP localport=%%~P >nul
    echo Allowed TCP port %%~P
  )
)
netstat -ano | findstr /r /c:":3389 .*LISTENING" >nul
if not errorlevel 1 (
  netsh advfirewall firewall add rule name="osec-guard-allow-3389" dir=in action=allow protocol=TCP localport=3389 >nul
  echo RDP is listening; kept TCP port 3389 open.
)
>"%BACKUP_DIR%\undo.bat" echo @echo off
>>"%BACKUP_DIR%\undo.bat" echo netsh advfirewall firewall delete rule name=osec-guard-*
echo Applied. Backup: !BACKUP!
echo Undo helper: %BACKUP_DIR%\undo.bat
exit /b 0

:usage
echo Usage: apply.bat PORT [PORT ...]
echo Requires an elevated Administrator prompt. Saves a .wfw backup before changes.
exit /b 0
