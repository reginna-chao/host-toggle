@echo off
REM Batch file to launch PowerShell script for environment toggle
REM Pass all arguments to the PowerShell script

powershell -ExecutionPolicy Bypass -File "%~dp0toggle-env.ps1" %*
pause
