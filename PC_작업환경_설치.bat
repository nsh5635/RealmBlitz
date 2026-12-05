@echo off
chcp 65001 >nul
echo RealmBlitz 작업 환경을 설치합니다. 창을 닫지 말고 기다려 주세요.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup_this_pc.ps1"
echo.
pause
