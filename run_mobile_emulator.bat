@echo off
title Frontend Flutter - Kopi Asik (Emulator)
cd /d C:\asesmen_akhir\frontend
echo ==============================================
echo   MENJALANKAN FLUTTER DI ANDROID EMULATOR
echo ==============================================
echo.
echo Meluncurkan emulator Pixel 9a...
flutter emulators --launch Pixel_9a
echo Menunggu emulator siap (10 detik)...
timeout /t 10 /nobreak >nul
echo Menjalankan aplikasi ke emulator Pixel 9a...
flutter run -d Pixel_9a --device-timeout 60
pause
