@echo off
title InternPulse Backend Server
cd /d "%~dp0"

echo ==================================================
echo [InternPulse] Memulai Backend Server...
echo ==================================================

echo [InternPulse] Membersihkan proses php.exe lama (jika ada)...
taskkill /F /IM php.exe >nul 2>&1

set "PHP_BIN=php"
for /f "delims=" %%i in ('where php 2^>nul') do set "PHP_BIN=%%i"
for /r "C:\WinNMP\bin\PHP" %%i in (php.exe) do if exist "%%i" set "PHP_BIN=%%i"
for /r "D:\WinNMP\bin\PHP" %%i in (php.exe) do if exist "%%i" set "PHP_BIN=%%i"

echo [InternPulse] Menggunakan PHP: %PHP_BIN%
echo [InternPulse] Menjalankan server Laravel di http://127.0.0.1:8000 ...
"%PHP_BIN%" -d disable_functions="" artisan serve --host=127.0.0.1 --port=8000

pause