@echo off
rem The Download button for Windows. The browser is in the name of this file: Install-Spicetube-chrome.cmd
title Install Spicetube
for %%b in (chrome edge brave vivaldi opera firefox) do echo %~n0| findstr /i "%%b" >nul && set "SPICETUBE_BROWSER=%%b"
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://spicetube-website.vercel.app/install.ps1 | iex"
pause
