@echo off
setlocal
chcp 65001 >nul
title Claude Starter
if not exist "%~dp0setup\install.ps1" goto nofile
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup\install.ps1" %*
exit /b %errorlevel%
:nofile
echo.
echo  압축을 먼저 풀어 주세요. zip 파일을 오른쪽 버튼으로 눌러 "압축 풀기"를 한 뒤 다시 실행하세요.
echo  Please extract the zip file first, then run this again.
echo.
pause
exit /b 1
