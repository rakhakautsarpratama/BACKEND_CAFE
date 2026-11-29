@echo off
title Kopi Asik - Akses dari HP (Wi-Fi)
cls
echo =======================================================
echo     KOPI ASIK - SERVER AKSES HP VIA WI-FI
echo =======================================================
echo.
echo Pastikan HP dan Laptop terhubung ke Wi-Fi yang SAMA!
echo.
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /i "IPv4" ^| findstr "10."') do set IP=%%a
if "%IP%"=="" (
    for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /i "IPv4"') do (
        if not defined IP set IP=%%a
    )
)
set IP=%IP: =%
echo -------------------------------------------------------
echo  ALAMAT YANG DIBUKA DI BROWSER HP:
echo.
echo     http://%IP%:8080
echo -------------------------------------------------------
echo.
echo Menjalankan Flutter Web Server pada host 0.0.0.0:8080...
echo.
cd /d C:\asesmen_akhir\frontend
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8080 --web-renderer html
pause
