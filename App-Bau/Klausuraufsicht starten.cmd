@echo off
rem Startet die Klausuraufsicht als eigenes Fenster (Microsoft Edge im App-Modus, ohne Adressleiste).
set "DATEI=%~dp0index.html"
set "DATEI=%DATEI:\=/%"
start "" msedge --app="file:///%DATEI%" --start-maximized
if errorlevel 1 start "" "%~dp0index.html"
