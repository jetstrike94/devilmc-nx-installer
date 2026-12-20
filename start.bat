@echo off
rem devilmc-nx-installer: opens the installer page on this PC. Nothing to install: it uses Windows' own PowerShell.
title devilmc-nx installer
if not exist "%~dp0tools\start.ps1" (
  echo Extract the whole ZIP to a folder first, then start this file from there.
  pause
  exit /b 1
)
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\start.ps1" %*
if errorlevel 1 pause
