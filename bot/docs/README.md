# 🤖 WhataBotz Pro — Smart Modular Edition

> **A plataforma de atendimento inteligente que transforma seu WhatsApp em um CRM de alta performance.**
> Desenvolvido por **Noir Code Tech** • Versão 1.1.0 💙

![Status](https://img.shields.io/badge/status-ativo-brightgreen)
![Docker](https://img.shields.io/badge/docker-ready-blue)
![Database](https://img.shields.io/badge/db-postgresql-blue)
![License](https://img.shields.io/badge/licença-MIT-green)

---

## ✨ O que mudou? (Nova Arquitetura)

O **WhataBotz** evoluiu de um script simples para um ecossistema completo e modular:

- 🧠 **Smart Onboarding**: Fluxo humanizado que prioriza a coleta do nome antes de exibir opções, gerando uma experiência acolhedora.
- 🏗️ **Arquitetura Modular**: Camadas separadas para **Bot** (WWebJS), **API** (FastAPI) e **Frontend** (React/Vite).
- 🗄️ **Persistência SQL**: Configurações, Leads e Métricas agora residem em **PostgreSQL**, permitindo edição dinâmica via Dashboard sem tocar em arquivos.
- 🐳 **Docker-First**: Orquestração completa via Docker Compose para deploy simplificado em qualquer ambiente (Linux/Windows).
- 🔗 **Protocolos Inteligentes**: Geração de protocolos únicos para cada solicitação, facilitando o rastreio no CRM.

---

## 🚀 Funcionalidades Premium

- 🗣️ **Núcleo Conversacional**: Responde naturalmente a saudações, agradecimentos e despedidas.
- 🎭 **Simulação de Digitação**: Atrasos aleatórios e indicadores de "digitando..." para evitar bloqueios e converter mais.
- 🔐 **Smart Pre-fill**: Lembra os dados do cliente (telefone/e-mail) em solicitações futuras, pedindo apenas confirmação (S/N).
- 📋 **Validações Rigorosas**: Filtros inteligentes para nomes inválidos (bloqueia "bot", "ajuda", etc.) e validação real de e-mail/telefone.
- 📊 **Dashboard em Tempo Real**: Visualize leads e métricas de conversão através da interface administrativa.

---

## 🛠️ Configuração Técnica

### 1️⃣ Inicialização (Docker)
A forma recomendada de rodar o WhataBotz é via Docker Compose.

```bash
# Na raiz do projeto
docker compose up -d --build
```

### 2️⃣ Estrutura de Pastas
```text
whatabotz-modular/
├── 📁 api/             # Backend FastAPI (Gestão de Dados)
├── 📁 bot/             # Engine do WhatsApp (Node.js)
│   ├── 📁 config/      # Fallback JSON (sincronizado com DB)
│   └── 📁 src/         # Lógica de processamento e handlers
├── 📁 frontend/        # Painel Administrativo (React)
└── 📄 docker-compose.yml
```

### 3️⃣ Sincronização de Configurações
O Bot utiliza um sistema híbrido:
1. Carrega as configurações dos arquivos `.json` em `bot/config/`.
2. Mescla e prioriza as configurações vindas da tabela `settings` do banco de dados.
3. Isso permite que você edite o menu e as mensagens em tempo real via Dashboard.

---

## ⚡ Comandos de Emergência (Admin)

- `docker compose restart bot`: Aplica mudanças de código no robô imediatamente.
- `docker logs whatabotz_bot --tail 50`: Visualiza o que o robô está processando em tempo real.
- `/metricas`: (No WhatsApp) Resumo rápido de performance.

---

## 📞 Suporte & Comunidade

- 🌐 **Site**: [www.noircode.com.br](https://www.noircode.com.br)
- 📧 **E-mail**: [noircode@proton.me](mailto:noircode@proton.me)
- 📜 **Licença**: MIT — "Tecnologia com carinho, soluções com alma."

---
*Noir Code Tech © 2026*
