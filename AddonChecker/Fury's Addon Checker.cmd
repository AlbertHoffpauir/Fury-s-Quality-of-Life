@echo off
title Fury's QoL Addon Toolset
if not exist "%~dp0FurysAddonCheckerWindow.ps1" goto missing
if not exist "%~dp0FurysAddonCheckerEngine.ps1" goto missing
if not exist "%~dp0FurysAddonCheckerEngine.cs" goto missing
rem Start the window without a console window. A problem while it starts shows in a message box.
start "" /min powershell -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp0FurysAddonCheckerWindow.ps1" %*
goto done
:missing
echo The helper's other files are not next to this file.
echo Unzip the whole folder first, then run this file from inside that folder.
pause
:done
