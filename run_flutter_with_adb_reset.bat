@echo off
setlocal

set "ADB=adb"
set "FLUTTER=flutter"

where %ADB% >nul 2>&1
if errorlevel 1 (
  echo [ERROR] No se encontro adb en el PATH.
  exit /b 1
)

where %FLUTTER% >nul 2>&1
if errorlevel 1 (
  echo [ERROR] No se encontro flutter en el PATH.
  exit /b 1
)

echo [1/3] Reiniciando servidor ADB...
%ADB% kill-server
%ADB% start-server

echo [2/3] Dispositivos detectados:
%ADB% devices -l

if "%~1"=="" (
  set "FLUTTER_CMD=run"
) else (
  set "FLUTTER_CMD=%*"
)

echo [3/3] Ejecutando: flutter %FLUTTER_CMD%
%FLUTTER% %FLUTTER_CMD%
set "EXIT_CODE=%ERRORLEVEL%"

endlocal & exit /b %EXIT_CODE%
