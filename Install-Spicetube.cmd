@echo off
rem The Download button for Windows. It only fetches install.ps1 and runs it with windows, so it is small and never outdated.
title Install Spicetube
echo Spicetube is starting. Keep this window open until it is done.
if not defined SPICETUBE_INSTALL set "SPICETUBE_INSTALL=https://spicetube-website.vercel.app/install.ps1"
set SPICETUBE_GUI=1
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference = 'Stop'; [Net.ServicePointManager]::SecurityProtocol = 'Tls12'; irm $env:SPICETUBE_INSTALL -UseBasicParsing | iex"
if errorlevel 1 (echo Spicetube could not start. Check your internet connection and open this file again. & pause)
