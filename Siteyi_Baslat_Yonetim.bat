@echo off
chcp 65001 >nul
title SmartSearch - YONETIM MODU (dev)

echo ============================================================
echo   SmartSearch - YONETIM MODU baslatiliyor (dev)
echo   Yonetim ekrani ve CRUD islemleri bu modda ACIKTIR.
echo   Kapatmak icin bu pencereyi kapatin veya Ctrl+C yapin.
echo ============================================================
echo.

set "MVN_CMD="
where mvn >nul 2>nul
if %errorlevel%==0 (
    set "MVN_CMD=mvn"
) else (
    for /f "delims=" %%I in ('powershell -NoProfile -Command "(Get-ChildItem -Path 'C:\Program Files\JetBrains', \"$env:LOCALAPPDATA\Programs\" -Filter 'mvn.cmd' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName)"') do set "MVN_CMD=%%I"
)

if "%MVN_CMD%"=="" (
    echo [HATA] Maven bulunamadi. Lutfen Maven veya IntelliJ IDEA kurun.
    pause
    exit /b 1
)

start "" /min powershell -NoProfile -WindowStyle Hidden -Command "for ($i=0; $i -lt 60; $i++) { Start-Sleep -Seconds 1; try { $r = Invoke-WebRequest -Uri 'http://localhost:8080/index.html' -UseBasicParsing -TimeoutSec 2; if ($r.StatusCode -eq 200) { Start-Process 'http://localhost:8080/index.html'; break } } catch {} }"

call "%MVN_CMD%" -f "%~dp0backend\pom.xml" spring-boot:run "-Dspring-boot.run.profiles=dev"
pause
