#!/bin/bash

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RESET='\033[0m'

BASE_DIR=$(cd "$(dirname "$0")" && pwd)
EXPORTS_DIR="$BASE_DIR/exports"
COMPOSE_SOURCE="$BASE_DIR/docker-compose.windows.yml"

if [ ! -f "$COMPOSE_SOURCE" ]; then
    COMPOSE_SOURCE="$BASE_DIR/docker-compose.yml"
fi

clear
echo -e "${BLUE}=========================================================="
echo -e "      WHATA-BOTZ: GERADOR DE PACOTE (WINDOWS)"
echo -e "          v1.1 - Win-Friendly Deployment"
echo -e "==========================================================${RESET}\n"

echo -e "${YELLOW}[1/5] Identificacao do Cliente${RESET}"
read -r -p "  -> Nome do projeto (ex: barbearia_silva): " PROJECT_INPUT

if [ -z "$PROJECT_INPUT" ]; then
    echo -e "${RED}  x Erro: O nome nao pode ser vazio.${RESET}"
    exit 1
fi

if [ ! -f "$BASE_DIR/.env" ]; then
    echo -e "${RED}  x Erro: arquivo .env nao encontrado na raiz do projeto.${RESET}"
    exit 1
fi

if [ ! -f "$COMPOSE_SOURCE" ]; then
    echo -e "${RED}  x Erro: nenhum arquivo docker-compose foi encontrado.${RESET}"
    exit 1
fi

if [ ! -f "$BASE_DIR/infra/windows/INICIAR_SISTEMA.bat" ] || [ ! -f "$BASE_DIR/infra/windows/gestao_windows.ps1" ]; then
    echo -e "${RED}  x Erro: scripts Windows obrigatorios nao encontrados em infra/windows.${RESET}"
    exit 1
fi

NEW_NAME=$(echo "$PROJECT_INPUT" | sed 's/[^a-zA-Z0-9_]/_/g' | tr '[:upper:]' '[:lower:]')
NEW_DB_NAME="whatabotz_${NEW_NAME}"
EXPORT_DIR="$EXPORTS_DIR/${NEW_NAME}_windows"
ZIP_NAME="WHATA_${NEW_NAME}_WINDOWS_$(date +%Y%m%d).zip"

echo -e "  ${GREEN}OK Projeto: ${NEW_NAME}${RESET}"
echo -e "  ${GREEN}OK Banco:   ${NEW_DB_NAME}${RESET}\n"

read -r -p "  -> Porta do painel web [padrao: 3000]: " PORT_FRONTEND
read -r -p "  -> Porta da API [padrao: 3001]: " PORT_API
PORT_FRONTEND="${PORT_FRONTEND:-3000}"
PORT_API="${PORT_API:-3001}"

rm -rf "$EXPORT_DIR"
mkdir -p "$EXPORT_DIR"

echo -e "${YELLOW}[2/5] Processando banco de dados para o cliente...${RESET}"

DB_USER=$(grep "^DB_USER=" "$BASE_DIR/.env" | cut -d '=' -f2)
DB_REAL_NAME=$(grep "^DB_NAME=" "$BASE_DIR/.env" | cut -d '=' -f2)
DB_CONTAINER=$(docker ps --filter "name=db" --format "{{.Names}}" | head -n 1 || true)

mkdir -p "$EXPORT_DIR/infra"

if [ -n "$DB_CONTAINER" ]; then
    docker exec "$DB_CONTAINER" pg_dump \
        -U "$DB_USER" \
        --no-owner \
        --no-privileges \
        --column-inserts \
        "$DB_REAL_NAME" > "$EXPORT_DIR/infra/init.sql"

    sed -i '/^\\/d; /^--/d; /^SET /d; /^SELECT pg_catalog.set_config/d; /^COMMENT ON EXTENSION/d' "$EXPORT_DIR/infra/init.sql"
    echo -e "  ${GREEN}OK Dump completo do banco gerado.${RESET}"
else
    echo -e "  ${YELLOW}! Docker offline. Copiando init.sql padrao...${RESET}"
    cp "$BASE_DIR/infra/init.sql" "$EXPORT_DIR/infra/init.sql"
fi

echo -e "${YELLOW}[3/5] Organizando arquivos e ferramentas de gestao...${RESET}"

for dir in api bot frontend; do
    mkdir -p "$EXPORT_DIR/$dir"
    rsync -a --quiet \
        --exclude='node_modules/' \
        --exclude='.wwebjs_auth/' \
        --exclude='.wwebjs_cache/' \
        --exclude='dist/' \
        --exclude='*.log' \
        "$BASE_DIR/$dir/" "$EXPORT_DIR/$dir/"
    echo -e "  ${CYAN}OK $dir/${RESET}"
done

mkdir -p "$EXPORT_DIR/bot/.wwebjs_auth"
mkdir -p "$EXPORT_DIR/keygen"

cp "$COMPOSE_SOURCE" "$EXPORT_DIR/docker-compose.yml"
cp "$BASE_DIR/infra/windows/INICIAR_SISTEMA.bat" "$EXPORT_DIR/"
cp "$BASE_DIR/infra/windows/gestao_windows.ps1" "$EXPORT_DIR/"
echo -e "  ${GREEN}OK Compose e scripts Windows incluidos.${RESET}"

echo -e "${YELLOW}[4/5] Finalizando configuracoes...${RESET}"

NEW_JWT=$(openssl rand -hex 24 2>/dev/null || echo "jwt_secret_$(date +%s)")
NEW_ADMIN_KEY=$(openssl rand -hex 16 2>/dev/null || echo "admin_key_$(date +%s)")
NEW_DB_PASS=$(openssl rand -hex 12 2>/dev/null || echo "dbpass_$(date +%s)")

cat > "$EXPORT_DIR/.env" <<EOF
PROJECT_NAME=${NEW_NAME}
HOST_PORT_FRONTEND=${PORT_FRONTEND}
HOST_PORT_API=${PORT_API}
DB_USER=whatabotz
DB_PASSWORD=${NEW_DB_PASS}
DB_NAME=${NEW_DB_NAME}
DB_HOST=db
ADMIN_API_KEY=${NEW_ADMIN_KEY}
JWT_SECRET=${NEW_JWT}
OPENROUTER_API_KEY=
VITE_API_KEY=${NEW_ADMIN_KEY}
EOF

cat > "$EXPORT_DIR/LEIA-ME_WINDOWS.md" <<EOF
# WhataBotz - Guia Windows

## Como iniciar
1. Extraia este ZIP.
2. Abra o Docker Desktop e aguarde ficar pronto.
3. Edite o arquivo \`.env\` e preencha \`OPENROUTER_API_KEY\`.
4. Clique duas vezes em \`INICIAR_SISTEMA.bat\`.

## Portas deste pacote
- Painel: http://localhost:${PORT_FRONTEND}
- API: http://localhost:${PORT_API}

## Observacoes
- O pacote ja leva o compose preparado para Windows.
- A pasta \`bot/.wwebjs_auth\` vai vazia para a nova maquina conectar um novo WhatsApp.
EOF

echo -e "${YELLOW}[5/5] Gerando ZIP final...${RESET}"
mkdir -p "$EXPORTS_DIR"
cd "$EXPORTS_DIR"
zip -r -q "$ZIP_NAME" "${NEW_NAME}_windows/"
rm -rf "${NEW_NAME}_windows"

echo -e "\n${GREEN}Pacote Windows pronto: exports/$ZIP_NAME${RESET}"
