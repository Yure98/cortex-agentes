@echo off
setlocal
chcp 65001 >nul
title Cortex 2.3 - Yure Digital
cd /d "%~dp0"
echo Cortex 2.3 - Yure Digital
echo Primeiro a configuracao do escritorio, depois a instalacao.
echo Uso exclusivo de clientes autorizados. Compartilhamento sem autorizacao proibido.
if not exist "%~dp0instalador\instalar.ps1" (
  echo.
  echo Este arquivo foi aberto dentro do ZIP ou o pacote esta incompleto.
  echo Clique no ZIP com o botao direito, escolha Extrair Tudo e abra de novo.
  echo.
  pause
  exit /b 1
)
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0instalador\instalar.ps1" %*
set "CORTEX_RESULTADO=%ERRORLEVEL%"
echo.
if not "%CORTEX_RESULTADO%"=="0" echo A instalacao nao terminou. Leia a orientacao acima.
if not defined CORTEX_SEM_PAUSA pause
exit /b %CORTEX_RESULTADO%
