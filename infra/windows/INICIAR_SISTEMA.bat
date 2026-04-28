@echo off
TITLE WhataBotz - Painel de Controle
SETLOCAL EnableDelayedExpansion

:: Verifica se o PowerShell está disponível
where powershell >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERRO] PowerShell não encontrado. Por favor, instale o Windows Management Framework.
    pause
    exit /b
)

:: Executa o script PowerShell de gestão
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0gestao_windows.ps1"

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [AVISO] Ocorreu um problema ao executar o script.
    pause
)
