Set-Location $PSScriptRoot
$Host.UI.RawUI.WindowTitle = "WhataBotz - Gestao de Sistema"

$frontendPort = "3000"
$dbPass = "whatabotz"

if (Test-Path ".env") {
    foreach ($line in Get-Content ".env") {
        if ($line -match "^HOST_PORT_FRONTEND=(.*)") {
            $frontendPort = $matches[1].Trim()
        }
        if ($line -match "^DB_PASSWORD=(.*)") {
            $dbPass = $matches[1].Trim()
        }
    }
}

function Invoke-Compose {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Args
    )

    & docker compose @Args
}

function Show-Menu {
    Clear-Host
    Write-Host "==========================================================" -ForegroundColor Cyan
    Write-Host "      WHATA-BOTZ: GESTAO DE SISTEMA (WINDOWS)" -ForegroundColor Cyan
    Write-Host "==========================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "1. Iniciar Sistema (Docker Up)" -ForegroundColor Green
    Write-Host "2. Desligar Sistema (Docker Down)" -ForegroundColor Yellow
    Write-Host "3. Ver Logs (Acompanhar Bot)" -ForegroundColor Cyan
    Write-Host "4. Reparar Credenciais (Sincronizar Senhas)" -ForegroundColor White
    Write-Host "0. Sair" -ForegroundColor Red
    Write-Host ""
    Write-Host "=========================================================="
}

function Check-Docker {
    Write-Host "Verificando Docker..." -ForegroundColor Gray
    & docker version >$null 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERRO: Docker nao encontrado." -ForegroundColor Red
        Write-Host "Instale o Docker Desktop: https://www.docker.com/products/docker-desktop" -ForegroundColor Yellow
        Pause
        return $false
    }

    & docker info >$null 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "AVISO: Docker esta instalado, mas nao parece estar rodando." -ForegroundColor Yellow
        Write-Host "Abra o Docker Desktop e aguarde ele ficar Ready antes de continuar." -ForegroundColor White
        Pause
        return $false
    }

    return $true
}

function Start-System {
    if (-not (Check-Docker)) { return }

    Write-Host "Iniciando containers... (isso pode demorar na primeira vez)" -ForegroundColor Green
    Invoke-Compose up -d --build

    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "Sistema online." -ForegroundColor Green
        Write-Host "Painel Web: http://localhost:$frontendPort" -ForegroundColor Cyan
        Write-Host "Aguarde cerca de 30 segundos para que tudo carregue." -ForegroundColor Gray
        Start-Sleep -Seconds 3
    } else {
        Write-Host "Ocorreu um erro ao subir os containers." -ForegroundColor Red
    }

    Pause
}

function Stop-System {
    Write-Host "Desligando recursos..." -ForegroundColor Yellow
    Invoke-Compose down
    Write-Host "Sistema desligado." -ForegroundColor Green
    Pause
}

function View-Logs {
    Write-Host "Mostrando logs do bot (Ctrl+C para sair)..." -ForegroundColor Cyan
    Invoke-Compose logs -f bot
}

function Sync-Password {
    Write-Host "Sincronizando senhas do Banco de Dados..." -ForegroundColor Cyan

    $dbContainer = docker compose ps -q db
    if (-not $dbContainer) {
        Write-Host "Erro: container de banco de dados nao esta rodando." -ForegroundColor Red
        Pause
        return
    }

    Write-Host "Aguardando banco..." -ForegroundColor Gray
    & docker exec $dbContainer pg_isready -U whatabotz >$null 2>&1

    Write-Host "Atualizando credenciais..." -ForegroundColor Gray
    & docker exec -u postgres $dbContainer psql -c "ALTER USER whatabotz WITH PASSWORD '$dbPass';" >$null 2>&1

    if ($LASTEXITCODE -eq 0) {
        Write-Host "Senha sincronizada com sucesso." -ForegroundColor Green
    } else {
        Write-Host "Falha ao sincronizar. Tente novamente em alguns segundos." -ForegroundColor Yellow
    }

    Pause
}

do {
    Show-Menu
    $choice = Read-Host "Escolha uma opcao"

    switch ($choice) {
        "1" { Start-System }
        "2" { Stop-System }
        "3" { View-Logs }
        "4" { Sync-Password }
        "0" { exit }
        default { Write-Host "Opcao invalida." -ForegroundColor Red; Start-Sleep -Seconds 1 }
    }
} while ($true)
