@echo off
setlocal EnableExtensions EnableDelayedExpansion

rem ==========================================================
rem   WhataBotz - Developer Utility for Windows
rem   Version 1.0 - Windows 10 / Docker Desktop
rem ==========================================================

set "BASE_DIR=%~dp0"
if "%BASE_DIR:~-1%"=="\" set "BASE_DIR=%BASE_DIR:~0,-1%"
set "SCRIPT_ARG=%~1"

set "DB_USER=whatabotz"
set "DB_NAME=whatabotz_data"
set "PROJECT_NAME=whatabotz_project"
set "HOST_PORT_API=3001"
set "HOST_PORT_FRONTEND=3000"
set "DOCKER_CMD=docker"
set "GIT_CMD=git"
set "NPM_CMD=npm"
set "COMPOSE_FILE="

call :load_env
call :resolve_tools

if not "%SCRIPT_ARG%"=="" (
    call :handle_choice "%SCRIPT_ARG%"
    exit /b %errorlevel%
)

:menu_loop
call :show_menu
set "opt="
set /p "opt=Escolha uma opcao: "
call :handle_choice "%opt%"
goto :menu_loop

:load_env
if not exist "%BASE_DIR%\.env" goto :eof
for /f "usebackq tokens=1,* delims==" %%A in ("%BASE_DIR%\.env") do (
    if /i "%%A"=="DB_USER" set "DB_USER=%%B"
    if /i "%%A"=="DB_NAME" set "DB_NAME=%%B"
    if /i "%%A"=="PROJECT_NAME" set "PROJECT_NAME=%%B"
    if /i "%%A"=="HOST_PORT_API" set "HOST_PORT_API=%%B"
    if /i "%%A"=="HOST_PORT_FRONTEND" set "HOST_PORT_FRONTEND=%%B"
)
goto :eof

:resolve_tools
where docker >nul 2>nul
if errorlevel 1 (
    if exist "C:\Program Files\Docker\Docker\resources\bin\docker.exe" set "DOCKER_CMD=C:\Program Files\Docker\Docker\resources\bin\docker.exe"
)
where git >nul 2>nul
if errorlevel 1 (
    if exist "C:\Program Files\Git\cmd\git.exe" set "GIT_CMD=C:\Program Files\Git\cmd\git.exe"
)
where npm >nul 2>nul
if errorlevel 1 (
    if exist "C:\Program Files\nodejs\npm.cmd" set "NPM_CMD=C:\Program Files\nodejs\npm.cmd"
)
if exist "%BASE_DIR%\docker-compose.windows.yml" set "COMPOSE_FILE=%BASE_DIR%\docker-compose.windows.yml"
goto :eof

:show_menu
cls
echo ==========================================================
echo   WHATABOTZ TOOLKIT MASTER - WINDOWS
echo ==========================================================
echo 1. Iniciar sistema (Docker Build)
echo 2. Desligar sistema
echo 3. Reiniciar containers
echo 4. Ver estado dos containers
echo ----------------------------------------------------------
echo 5. Backup parcial (somente banco)
echo 6. Backup completo (banco + arquivos + assets)
echo 7. Checkpoint Git
echo 8. Gerar arquivo de instalacao
echo ----------------------------------------------------------
echo 9. Executar agente de auditoria
echo 10. Limpar dados
echo ----------------------------------------------------------
echo 11. Git status
echo 12. Git history
echo 13. Git commit customizado
echo 0. Sair
echo ==========================================================
goto :eof

:handle_choice
set "choice=%~1"
if "%choice%"=="1" call :start_system & goto :eof
if /i "%choice%"=="start" call :start_system & goto :eof
if /i "%choice%"=="up" call :start_system & goto :eof
if "%choice%"=="2" call :stop_system & goto :eof
if /i "%choice%"=="stop" call :stop_system & goto :eof
if /i "%choice%"=="down" call :stop_system & goto :eof
if "%choice%"=="3" call :restart_system & goto :eof
if /i "%choice%"=="restart" call :restart_system & goto :eof
if "%choice%"=="4" call :check_status & goto :eof
if /i "%choice%"=="status" call :check_status & goto :eof
if "%choice%"=="5" call :backup_parcial & goto :eof
if "%choice%"=="6" call :backup_completo & goto :eof
if "%choice%"=="7" call :git_checkpoint & goto :eof
if "%choice%"=="8" call :gerar_instalador & goto :eof
if /i "%choice%"=="export" call :gerar_instalador & goto :eof
if "%choice%"=="9" call :executar_agente & goto :eof
if "%choice%"=="10" call :wipe_data & goto :eof
if /i "%choice%"=="wipe" call :wipe_data & goto :eof
if "%choice%"=="11" call :git_status & goto :eof
if "%choice%"=="12" call :git_log & goto :eof
if "%choice%"=="13" call :git_commit_custom & goto :eof
if "%choice%"=="0" (
    echo Saindo...
    exit /b 0
)
echo Opcao invalida.
timeout /t 1 >nul
goto :eof

:check_port_conflicts
set "CONFLICT_PORTS="
call :port_in_use "%HOST_PORT_API%"
if not errorlevel 1 set "CONFLICT_PORTS=%HOST_PORT_API%"
call :port_in_use "%HOST_PORT_FRONTEND%"
if not errorlevel 1 (
    if defined CONFLICT_PORTS (
        set "CONFLICT_PORTS=%CONFLICT_PORTS% %HOST_PORT_FRONTEND%"
    ) else (
        set "CONFLICT_PORTS=%HOST_PORT_FRONTEND%"
    )
)

if not defined CONFLICT_PORTS exit /b 0

echo.
echo CONFLITO DE PORTA DETECTADO.
echo Portas em uso: %CONFLICT_PORTS%
echo.
choice /c SN /n /m "Deseja executar 'docker compose down --remove-orphans' para limpar? [S/N]: "
if errorlevel 2 exit /b 1
call :compose down --remove-orphans
exit /b 0

:port_in_use
netstat -ano | findstr /R /C:":%~1 .*LISTENING" >nul
exit /b %errorlevel%

:ensure_docker
"%DOCKER_CMD%" version >nul 2>nul
if errorlevel 1 (
    echo Docker Desktop nao esta acessivel.
    echo Abra o Docker Desktop e confirme que o engine Linux esta em execucao.
    exit /b 1
)
exit /b 0

:compose
if defined COMPOSE_FILE (
    "%DOCKER_CMD%" compose -f "%COMPOSE_FILE%" %*
) else (
    "%DOCKER_CMD%" compose %*
)
exit /b %errorlevel%

:start_system
echo Iniciando core...
echo.
call :ensure_docker
if errorlevel 1 (
    call :pause_if_needed
    goto :eof
)
call :check_port_conflicts
if errorlevel 1 (
    echo Start cancelado. Libere as portas e tente novamente.
    call :pause_if_needed
    goto :eof
)
call :compose up -d --build
echo Online.
call :pause_if_needed
goto :eof

:stop_system
echo Parando core...
call :ensure_docker
if errorlevel 1 (
    call :pause_if_needed
    goto :eof
)
call :compose down
echo Recursos liberados.
call :pause_if_needed
goto :eof

:restart_system
echo Reiniciando containers...
call :ensure_docker
if errorlevel 1 (
    call :pause_if_needed
    goto :eof
)
call :compose restart
call :pause_if_needed
goto :eof

:check_status
echo Verificando estado dos containers...
call :ensure_docker
if errorlevel 1 (
    call :pause_if_needed
    goto :eof
)
call :compose ps
call :pause_if_needed
goto :eof

:backup_parcial
echo Iniciando backup parcial...
call :ensure_docker
if errorlevel 1 (
    call :pause_if_needed
    goto :eof
)
if not exist "%BASE_DIR%\backups" mkdir "%BASE_DIR%\backups"
for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format ''yyyyMMdd_HHmmss''"') do set "TIMESTAMP=%%I"
set "DUMP_FILE=%BASE_DIR%\backups\db_backup_%PROJECT_NAME%_%TIMESTAMP%.sql"
call :compose exec -T db pg_dump -U "%DB_USER%" "%DB_NAME%" > "%DUMP_FILE%" 2>nul
if errorlevel 1 (
    echo Erro ao realizar dump. Verifique se o container "db" esta rodando.
) else (
    echo Dump concluido em: %DUMP_FILE%
)
call :pause_if_needed
goto :eof

:backup_completo
echo Iniciando backup completo...
call :ensure_docker
if errorlevel 1 (
    call :pause_if_needed
    goto :eof
)
if not exist "%BASE_DIR%\backups" mkdir "%BASE_DIR%\backups"
for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format ''yyyyMMdd_HHmmss''"') do set "TIMESTAMP=%%I"
set "TEMP_DIR=%BASE_DIR%\backups\temp_%TIMESTAMP%"
set "ZIP_FILE=%BASE_DIR%\backups\FULL_BACKUP_%PROJECT_NAME%_%TIMESTAMP%.zip"
mkdir "%TEMP_DIR%" >nul 2>nul

call :compose exec -T db pg_dump -U "%DB_USER%" "%DB_NAME%" > "%TEMP_DIR%\db.sql" 2>nul
if exist "%BASE_DIR%\.env" copy /Y "%BASE_DIR%\.env" "%TEMP_DIR%\" >nul
if exist "%BASE_DIR%\bot\.wwebjs_auth" xcopy "%BASE_DIR%\bot\.wwebjs_auth" "%TEMP_DIR%\.wwebjs_auth\" /E /I /Q /Y >nul
if exist "%BASE_DIR%\bot\assets" xcopy "%BASE_DIR%\bot\assets" "%TEMP_DIR%\assets\" /E /I /Q /Y >nul

pushd "%TEMP_DIR%"
tar -a -cf "%ZIP_FILE%" * >nul 2>nul
popd

if exist "%ZIP_FILE%" (
    rmdir /S /Q "%TEMP_DIR%"
    echo Backup completo finalizado: %ZIP_FILE%
) else (
    echo Erro ao compactar o backup.
)
call :pause_if_needed
goto :eof

:git_checkpoint
echo Iniciando checkpoint Git...
if not exist "%BASE_DIR%\.git" (
    echo Repositorio Git nao encontrado.
    choice /c SN /n /m "Deseja inicializar um novo repositorio? [S/N]: "
    if errorlevel 2 (
        call :pause_if_needed
        goto :eof
    )
    "%GIT_CMD%" init
)

set "HAS_CHANGES="
for /f %%I in ('"%GIT_CMD%" status --porcelain') do (
    set "HAS_CHANGES=1"
    goto :git_checkpoint_commit
)
echo Nada para commitar. A arvore de trabalho esta limpa.
call :pause_if_needed
goto :eof

:git_checkpoint_commit
for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format ''MM-dd HH:mm:ss''"') do set "TIMESTAMP=%%I"
"%GIT_CMD%" add .
"%GIT_CMD%" commit -m "Checkpoint: %TIMESTAMP%"
call :pause_if_needed
goto :eof

:git_status
"%GIT_CMD%" status
call :pause_if_needed
goto :eof

:git_log
"%GIT_CMD%" log --oneline --graph --decorate -n 15
call :pause_if_needed
goto :eof

:git_commit_custom
set "HAS_CHANGES="
for /f %%I in ('"%GIT_CMD%" status --porcelain') do (
    set "HAS_CHANGES=1"
    goto :git_commit_prompt
)
echo Nada para commitar. A arvore de trabalho esta limpa.
call :pause_if_needed
goto :eof

:git_commit_prompt
set "msg="
set /p "msg=Digite a mensagem do commit: "
if "%msg%"=="" (
    echo Mensagem nao pode ser vazia.
    call :pause_if_needed
    goto :eof
)
"%GIT_CMD%" add .
"%GIT_CMD%" commit -m "%msg%"
call :pause_if_needed
goto :eof

:gerar_instalador
echo Gerando arquivo de exportacao para cliente...
if not exist "%BASE_DIR%\exports" mkdir "%BASE_DIR%\exports"
for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format ''yyyyMMdd''"') do set "TIMESTAMP=%%I"
set "ZIP_FILE=%BASE_DIR%\exports\INSTALL_WHATA_%PROJECT_NAME%_%TIMESTAMP%.zip"

pushd "%BASE_DIR%"
if exist "%ZIP_FILE%" del /Q "%ZIP_FILE%" >nul 2>nul
tar -a -cf "%ZIP_FILE%" ^
    --exclude=.git ^
    --exclude=.agent ^
    --exclude=.super/checkpoints ^
    --exclude=backups ^
    --exclude=exports ^
    --exclude=bot/.wwebjs_auth ^
    --exclude=.env ^
    --exclude=*.zip ^
    --exclude=*.sql ^
    --exclude=*/node_modules ^
    .
popd

if exist "%ZIP_FILE%" (
    echo Instalador limpo gerado em: %ZIP_FILE%
    echo Lembre-se de fornecer um arquivo .env.example para o cliente.
) else (
    echo Erro ao gerar o instalador.
)
call :pause_if_needed
goto :eof

:executar_agente
echo Iniciando agente de auditoria...
pushd "%BASE_DIR%\.agent"
if not exist "node_modules" (
    echo Instalando dependencias do agente...
    call "%NPM_CMD%" install --quiet
)
echo Rodando auditoria de seguranca...
call "%NPM_CMD%" run security:audit:report
popd
call :pause_if_needed
goto :eof

:wipe_data
echo Limpando dados de teste...
call :ensure_docker
if errorlevel 1 (
    call :pause_if_needed
    goto :eof
)
call :compose exec -T db psql -U "%DB_USER%" -d "%DB_NAME%" -c "TRUNCATE leads, sessions, appointments CASCADE;" 2>nul
echo Dados removidos.
call :pause_if_needed
goto :eof

:pause_if_needed
if not "%SCRIPT_ARG%"=="" goto :eof
pause
goto :eof
