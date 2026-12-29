@echo off
setlocal
chcp 65001 >nul
title 클로드 올인원 스타터
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "URL=https://github.com/UmBongPal/claude-starter/archive/refs/heads/main.zip"
set "ROOT=%~dp0"
set "DL="
if defined CLAUDE_STARTER_SELF goto prepare
if not "%~1"=="" goto prepare
rem Windows Terminal cannot be hidden, so reopen in the classic console
rem conhost drops quotes from its arguments, so keep them inside the variable
set CLAUDE_STARTER_SELF="%~f0"
start "" "%SystemRoot%\System32\conhost.exe" "%ComSpec%" /c @%%CLAUDE_STARTER_SELF%%
if not errorlevel 1 exit /b 0

:prepare
echo.
echo  클로드 올인원 스타터를 준비하고 있어요. 이 검은 창은 닫지 마세요.
echo  설치 창이 뜨면 저절로 숨겨져요.
echo.
rem 이 파일 옆에 설치 폴더가 있으면 그것을 쓰고, 없으면 깃허브에서 받는다.
if exist "%ROOT%setup\packages.json" if exist "%ROOT%setup\install.ps1" goto run
echo  설치 파일을 내려받는 중이에요. 약 6MB라 보통 1분 안에 끝나요...
set "DL=%TEMP%\claude-starter-dl-%RANDOM%%RANDOM%"
"%PS%" -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'; try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072; $z = Join-Path $env:DL 'starter.zip'; New-Item -ItemType Directory -Force -Path $env:DL | Out-Null; Invoke-WebRequest -UseBasicParsing -Uri $env:URL -OutFile $z; Expand-Archive -LiteralPath $z -DestinationPath $env:DL } catch { Write-Host (' ' + $_.Exception.Message); exit 1 }"
if errorlevel 1 goto dlfail
set "ROOT=%DL%\claude-starter-main\"
if not exist "%ROOT%setup\install.ps1" goto dlfail

:run
if not "%~1"=="" goto text
"%PS%" -NoProfile -ExecutionPolicy Bypass -STA -File "%ROOT%setup\gui.ps1"
set "rc=%errorlevel%"
if "%rc%"=="0" goto done
echo.
echo  설치 창을 열지 못해서 글자 화면으로 이어서 할게요.
echo.
:text
"%PS%" -NoProfile -ExecutionPolicy Bypass -File "%ROOT%setup\install.ps1" %*
set "rc=%errorlevel%"
if "%rc%"=="0" goto done
if "%rc%"=="10" goto done
echo.
echo  설치를 시작하지 못했습니다. 이 창을 캡처해서 도와줄 사람에게 보내 주세요. (코드 %rc%)
pause
goto done

:dlfail
set "rc=1"
echo.
echo  설치 파일을 내려받지 못했어요. 인터넷 연결을 확인하고 다시 실행해 주세요.
echo  계속 안 되면 이 창을 캡처해서 도와줄 사람에게 보내 주세요.
echo.
pause

:done
rem 내려받은 임시 파일만 치운다.
if defined DL if exist "%DL%" rd /s /q "%DL%"
exit /b %rc%
