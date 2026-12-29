@echo off
setlocal
chcp 65001 >nul
title 클로드 올인원 스타터
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%~dp0setup\install.ps1" goto nofile
if defined CLAUDE_STARTER_SELF goto gui
if not "%~1"=="" goto text
if not exist "%~dp0setup\gui.ps1" goto text
rem Windows Terminal cannot be hidden, so reopen in the classic console
rem conhost drops quotes from its arguments, so keep them inside the variable
set CLAUDE_STARTER_SELF="%~f0"
start "" "%SystemRoot%\System32\conhost.exe" "%ComSpec%" /c @%%CLAUDE_STARTER_SELF%%
if not errorlevel 1 exit /b 0

:gui
echo.
echo  설치 창을 여는 중이에요. 잠시만 기다려 주세요.
echo  이 검은 창은 닫지 마세요. 설치 창이 뜨면 저절로 숨겨져요.
echo.
"%PS%" -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0setup\gui.ps1"
if not errorlevel 1 exit /b 0
echo.
echo  설치 창을 열지 못해서 글자 화면으로 이어서 할게요.
echo.
:text
"%PS%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup\install.ps1" %*
set "rc=%errorlevel%"
if "%rc%"=="0" exit /b 0
if "%rc%"=="10" exit /b 10
echo.
echo  설치를 시작하지 못했습니다. 이 창을 캡처해서 도와줄 사람에게 보내 주세요. (코드 %rc%)
pause
exit /b %rc%
:nofile
echo.
echo  압축을 먼저 풀어 주세요. zip 파일을 오른쪽 버튼으로 눌러 "압축 풀기"를 한 뒤 다시 실행하세요.
echo  Please extract the zip file first, then run this again.
echo.
pause
exit /b 1
