@echo off
setlocal EnableExtensions EnableDelayedExpansion

set "BASE_DIR=%~dp0"
if "%BASE_DIR:~-1%"=="\" set "BASE_DIR=%BASE_DIR:~0,-1%"
set "EXPORTS_DIR=%BASE_DIR%\exports"
set "COMPOSE_SOURCE=%BASE_DIR%\docker-compose.windows.yml"

if not exist "%COMPOSE_SOURCE%" set "COMPOSE_SOURCE=%BASE_DIR%\docker-compose.yml"

cls
echo ==========================================================
echo       WHATA-BOTZ: GERADOR DE PACOTE (WINDOWS)
echo           v1.0 - Win-Friendly Deployment
echo ==========================================================
echo.

echo [1/5] Identificacao do Cliente
set "PROJECT_INPUT="
set /p "PROJECT_INPUT=  -> Nome do projeto (ex: barbearia_silva): "

if "%PROJECT_INPUT%"=="" (
    echo   x Erro: o nome nao pode ser vazio.
    exit /b 1
)

if not exist "%BASE_DIR%\.env" (
    echo   x Erro: arquivo .env nao encontrado na raiz do projeto.
    exit /b 1
)

if not exist "%COMPOSE_SOURCE%" (
    echo   x Erro: nenhum arquivo docker-compose foi encontrado.
    exit /b 1
)

if not exist "%BASE_DIR%\infra\windows\INICIAR_SISTEMA.bat" (
    echo   x Erro: INICIAR_SISTEMA.bat nao encontrado em infra\windows.
    exit /b 1
)

if not exist "%BASE_DIR%\infra\windows\gestao_windows.ps1" (
    echo   x Erro: gestao_windows.ps1 nao encontrado em infra\windows.
    exit /b 1
)

for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "$v=$env:PROJECT_INPUT; ($v -replace '[^a-zA-Z0-9_]', '_').ToLowerInvariant()"`) do set "NEW_NAME=%%I"
set "NEW_DB_NAME=whatabotz_%NEW_NAME%"
set "EXPORT_DIR=%EXPORTS_DIR%\%NEW_NAME%_windows"
for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format ''yyyyMMdd''"') do set "DATE_TAG=%%I"
set "ZIP_NAME=WHATA_%NEW_NAME%_WINDOWS_%DATE_TAG%.zip"

echo   OK Projeto: %NEW_NAME%
echo   OK Banco:   %NEW_DB_NAME%
echo.

set "PORT_FRONTEND="
set "PORT_API="
set /p "PORT_FRONTEND=  -> Porta do painel web [padrao: 3000]: "
set /p "PORT_API=  -> Porta da API [padrao: 3001]: "
if "%PORT_FRONTEND%"=="" set "PORT_FRONTEND=3000"
if "%PORT_API%"=="" set "PORT_API=3001"

if exist "%EXPORT_DIR%" rmdir /S /Q "%EXPORT_DIR%"
mkdir "%EXPORT_DIR%" >nul 2>nul
mkdir "%EXPORT_DIR%\infra" >nul 2>nul

echo [2/5] Processando banco de dados para o cliente...
call :read_env_value DB_USER
set "DB_USER=%ENV_VALUE%"
call :read_env_value DB_NAME
set "DB_REAL_NAME=%ENV_VALUE%"

set "DB_CONTAINER="
for /f "usebackq delims=" %%I in (`docker ps --filter "name=db" --format "{{.Names}}"`) do (
    if not defined DB_CONTAINER set "DB_CONTAINER=%%I"
)

if defined DB_CONTAINER (
    docker exec "%DB_CONTAINER%" pg_dump -U "%DB_USER%" --no-owner --no-privileges --column-inserts "%DB_REAL_NAME%" > "%EXPORT_DIR%\infra\init.sql"
    if errorlevel 1 (
        echo   x Erro ao gerar dump do banco.
        exit /b 1
    )
    powershell -NoProfile -Command "$p='%EXPORT_DIR%\infra\init.sql'; $c=Get-Content -Raw $p; $c=[regex]::Replace($c,'(?m)^(--.*|SET .*|SELECT pg_catalog\.set_config.*|COMMENT ON EXTENSION.*|\\.*)\r?\n?',''); Set-Content -Encoding UTF8 $p $c"
    echo   OK Dump completo do banco gerado.
) else (
    echo   ! Docker offline. Copiando init.sql padrao...
    copy /Y "%BASE_DIR%\infra\init.sql" "%EXPORT_DIR%\infra\init.sql" >nul
)

echo [3/5] Organizando arquivos e ferramentas de gestao...
call :copy_dir "%BASE_DIR%\api" "%EXPORT_DIR%\api" "node_modules .wwebjs_auth .wwebjs_cache dist"
if errorlevel 1 exit /b 1
echo   OK api\

call :copy_dir "%BASE_DIR%\bot" "%EXPORT_DIR%\bot" "node_modules .wwebjs_auth .wwebjs_cache dist"
if errorlevel 1 exit /b 1
echo   OK bot\

call :copy_dir "%BASE_DIR%\frontend" "%EXPORT_DIR%\frontend" "node_modules .wwebjs_auth .wwebjs_cache dist"
if errorlevel 1 exit /b 1
echo   OK frontend\

mkdir "%EXPORT_DIR%\bot\.wwebjs_auth" >nul 2>nul
mkdir "%EXPORT_DIR%\keygen" >nul 2>nul

copy /Y "%COMPOSE_SOURCE%" "%EXPORT_DIR%\docker-compose.yml" >nul
copy /Y "%BASE_DIR%\infra\windows\INICIAR_SISTEMA.bat" "%EXPORT_DIR%\" >nul
copy /Y "%BASE_DIR%\infra\windows\gestao_windows.ps1" "%EXPORT_DIR%\" >nul
echo   OK Compose e scripts Windows incluidos.

echo [4/5] Finalizando configuracoes...
for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "$b=New-Object byte[] 24; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b); (($b | ForEach-Object { $_.ToString('x2') }) -join '')"`) do set "NEW_JWT=%%I"
for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "$b=New-Object byte[] 16; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b); (($b | ForEach-Object { $_.ToString('x2') }) -join '')"`) do set "NEW_ADMIN_KEY=%%I"
for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "$b=New-Object byte[] 12; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b); (($b | ForEach-Object { $_.ToString('x2') }) -join '')"`) do set "NEW_DB_PASS=%%I"

(
echo PROJECT_NAME=%NEW_NAME%
echo HOST_PORT_FRONTEND=%PORT_FRONTEND%
echo HOST_PORT_API=%PORT_API%
echo DB_USER=whatabotz
echo DB_PASSWORD=%NEW_DB_PASS%
echo DB_NAME=%NEW_DB_NAME%
echo DB_HOST=db
echo ADMIN_API_KEY=%NEW_ADMIN_KEY%
echo JWT_SECRET=%NEW_JWT%
echo OPENROUTER_API_KEY=
echo VITE_API_KEY=%NEW_ADMIN_KEY%
) > "%EXPORT_DIR%\.env"

(
echo # WhataBotz - Guia Windows
echo.
echo ## Como iniciar
echo 1. Extraia este ZIP.
echo 2. Abra o Docker Desktop e aguarde ficar pronto.
echo 3. Edite o arquivo `.env` e preencha `OPENROUTER_API_KEY`.
echo 4. Clique duas vezes em `INICIAR_SISTEMA.bat`.
echo.
echo ## Portas deste pacote
echo - Painel: http://localhost:%PORT_FRONTEND%
echo - API: http://localhost:%PORT_API%
echo.
echo ## Observacoes
echo - O pacote ja leva o compose preparado para Windows.
echo - A pasta `bot/.wwebjs_auth` vai vazia para a nova maquina conectar um novo WhatsApp.
) > "%EXPORT_DIR%\LEIA-ME_WINDOWS.md"

echo [5/5] Gerando ZIP final...
if not exist "%EXPORTS_DIR%" mkdir "%EXPORTS_DIR%" >nul 2>nul
if exist "%EXPORTS_DIR%\%ZIP_NAME%" del /Q "%EXPORTS_DIR%\%ZIP_NAME%" >nul 2>nul
powershell -NoProfile -Command "Compress-Archive -Path '%EXPORT_DIR%' -DestinationPath '%EXPORTS_DIR%\%ZIP_NAME%' -Force"
if errorlevel 1 (
    echo   x Erro ao gerar ZIP final.
    exit /b 1
)

rmdir /S /Q "%EXPORT_DIR%"
echo.
echo Pacote Windows pronto: exports\%ZIP_NAME%
exit /b 0

:read_env_value
set "ENV_VALUE="
for /f "usebackq tokens=1,* delims==" %%A in ("%BASE_DIR%\.env") do (
    if /i "%%A"=="%~1" (
        set "ENV_VALUE=%%B"
        goto :eof
    )
)
goto :eof

:copy_dir
set "SRC=%~1"
set "DST=%~2"
set "EXCLUDED_DIRS=%~3"
if not exist "%DST%" mkdir "%DST%" >nul 2>nul
robocopy "%SRC%" "%DST%" /E /R:1 /W:1 /NFL /NDL /NJH /NJS /NP /XD %EXCLUDED_DIRS% /XF *.log >nul
if %errorlevel% GEQ 8 (
    echo   x Erro ao copiar "%SRC%".
    exit /b 1
)
exit /b 0
