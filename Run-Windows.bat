@echo off
rem Double-click to install (first run only) and start M.I.P.S. on Windows.
setlocal
cd /d "%~dp0"

set "JDK_DIR=.jdk"
set "VERSION=zulu8.98.0.201-ca-fx-jdk8.0.514-win_x64"

if not exist "%JDK_DIR%\%VERSION%\bin\java.exe" (
  echo Downloading Java 8 with JavaFX ^(one-time, ~100MB^)...
  if not exist "%JDK_DIR%" mkdir "%JDK_DIR%"
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol='Tls12'; Invoke-WebRequest -Uri 'https://cdn.azul.com/zulu/bin/%VERSION%.zip' -OutFile '%JDK_DIR%\jdk.zip'; Expand-Archive -Path '%JDK_DIR%\jdk.zip' -DestinationPath '%JDK_DIR%' -Force; Remove-Item '%JDK_DIR%\jdk.zip'"
  if errorlevel 1 (
    echo Download failed. Check your internet connection and try again.
    pause
    exit /b 1
  )
)

set "JAVA_HOME=%CD%\%JDK_DIR%\%VERSION%"
set "JDK_JAVA_OPTIONS="
set "JAVA_TOOL_OPTIONS="

echo Starting M.I.P.S. ^(first run also downloads Gradle and libraries^)...
call gradlew.bat run
if errorlevel 1 pause
