@echo off
title Fury's Addon Checker
if not exist "%~dp0FurysAddonCheckerWindow.ps1" goto missing
if not exist "%~dp0FurysAddonCheckerEngine.ps1" goto missing
if not exist "%~dp0FurysAddonCheckerEngine.cs" goto missing
set FACMODE=-Launch
if not "%~1"=="" set FACMODE=
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0FurysAddonCheckerWindow.ps1" %FACMODE% %*
if "%errorlevel%"=="0" goto done
echo.
echo Fury's Addon Checker stopped with a problem, code %errorlevel%. The lines above say why.
pause
goto done
:missing
echo The helper's other files are not next to this file.
echo Unzip the whole folder first, then run this file from inside that folder.
pause
:done
