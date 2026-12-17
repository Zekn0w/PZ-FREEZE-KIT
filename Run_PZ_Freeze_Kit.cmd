@echo off
rem PZ Freeze Kit launcher
rem Runs PZ_Freeze_Kit.ps1 (in this same folder) with PowerShell.
rem Read PZ_Freeze_Kit.ps1 in Notepad to see exactly what it does.
if not exist "%~dp0PZ_Freeze_Kit.ps1" (
    echo PZ_Freeze_Kit.ps1 was not found next to this file.
    echo Unzip the whole kit into a folder first, then run this again.
    pause
    exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0PZ_Freeze_Kit.ps1"
