@echo off
title Build APK Android - Kopi Asik
cls
echo =======================================================
echo        BUILD APK ANDROID (DEBUG) - KOPI ASIK
echo =======================================================
echo.
echo Sedang mengompilasi APK untuk HP Android...
cd /d C:\asesmen_akhir\frontend
flutter build apk --debug
echo.
echo =======================================================
if exist "build\app\outputs\flutter-apk\app-debug.apk" (
    echo [SUKSES] APK berhasil dibuat di:
    echo C:\asesmen_akhir\frontend\build\app\outputs\flutter-apk\app-debug.apk
    echo.
    echo Silakan kirim file app-debug.apk tersebut ke HP Anda
    echo (bisa lewat WhatsApp Web, Google Drive, atau Kabel USB)
    echo lalu install di HP!
) else (
    echo [INFO] Cek pesan di atas jika ada kendala saat kompilasi.
)
echo =======================================================
pause
