# Estrutura do Projeto

Documento gerado com base na estrutura atual do repositório em `c:\Projetos\lukk_barber`.

Observacoes:
- A arvore abaixo foi resumida para destacar o que eh util para manutencao e deploy.
- Foram omitidos diretórios volumosos ou gerados automaticamente, como `node_modules`, `.git`, `dist`, `build` e `bot/.wwebjs_auth`.

```text
lukk_barber/
|-- .dockerignore
|-- .env.example
|-- .gitignore
|-- .rsyncignore
|-- docker-compose.yml
|-- docker-compose.windows.yml
|-- exportar_cliente.sh
|-- exportar_cliente_windows.sh
|-- exportar_cliente_windows.bat
|-- util.sh
|-- util.bat
|
|-- .agent/
|   |-- ANTIGRAVITY.md
|   |-- package.json
|   |-- docs/
|   |   |-- false-positive-guidelines.md
|   |   |-- framework-coverage.md
|   |   |-- llm-audit-checks.md
|   |   |-- report-pattern.md
|   |   `-- severity-rubric.md
|   |-- examples/
|   |   `-- agent-prompts.md
|   |-- scripts/
|   |   |-- render-report.js
|   |   `-- security-audit.js
|   `-- templates/
|       `-- security-report.md
|
|-- .claude/
|   |-- settings.json
|   `-- settings.local.json
|
|-- api/
|   |-- Dockerfile
|   |-- package.json
|   |-- package-lock.json
|   `-- src/
|       |-- server.js
|       `-- services/
|           `-- NotificationService.js
|
|-- bot/
|   |-- Dockerfile
|   |-- index.js
|   |-- package.json
|   |-- package-lock.json
|   |-- test-ai.js
|   |-- test-config.js
|   |-- test_db.js
|   |-- test_keywords.js
|   |
|   |-- assets/
|   |   |-- logo1.png
|   |   |-- logo2.png
|   |   |-- logo-barbabot.png
|   |   |-- audio/
|   |   |   |-- agendamentos.mp3
|   |   |   |-- mensagens.mp3
|   |   |   `-- mensagens1.mp3
|   |   |-- cortes/
|   |   |   |-- corte_1776313261092_jy0cp.jpg
|   |   |   |-- corte_1776313323945_6dw2d.jpg
|   |   |   |-- corte_1776313350093_mv6fn.jpg
|   |   |   |-- corte_1776313390346_vhb7u.jpg
|   |   |   `-- corte_1776313416726_6993p.jpg
|   |   `-- logo/
|   |       |-- logo_1776459418391.png
|   |       `-- logo_1776478373087.png
|   |
|   |-- docs/
|   |   |-- CONFIG_GUIDE.md
|   |   |-- PLANO_IMPLEMENTACAO_TEMPLATE_BARBEARIA.md
|   |   `-- README.md
|   |
|   |-- scratch/
|   |   |-- test_db.js
|   |   |-- test_delays.js
|   |   `-- update_notice_rule.js
|   |
|   `-- src/
|       |-- diagnostico_disponibilidade.js
|       |-- core/
|       |   `-- loader.js
|       |-- handlers/
|       |   `-- messageHandler.js
|       |-- scripts/
|       |   `-- migrate_configs.js
|       |-- security/
|       |   |-- hwid.js
|       |   |-- license.js
|       |   `-- public.pem
|       `-- services/
|           |-- AIService.js
|           |-- AvailabilityService.js
|           |-- BookingService.js
|           `-- DatabaseService.js
|
|-- docs/
|   |-- exemplo_prompt_ia.md
|   `-- ESTRUTURA_PROJETO.md
|
|-- frontend/
|   |-- Dockerfile
|   |-- index.html
|   |-- package.json
|   |-- package-lock.json
|   |-- vite.config.js
|   |
|   |-- public/
|   |   |-- logo-full.png
|   |   |-- logo-icon.png
|   |   `-- cortes/
|   |       |-- img1.jpg
|   |       |-- img2.jpg
|   |       |-- img3.jpg
|   |       |-- img4.jpg
|   |       `-- img5.jpg
|   |
|   `-- src/
|       |-- api.js
|       |-- App.jsx
|       |-- index.css
|       |-- main.jsx
|       |-- components/
|       |   |-- Sidebar.jsx
|       |   `-- SoundNotification.jsx
|       `-- pages/
|           |-- Appointments.jsx
|           |-- Dashboard.jsx
|           |-- Database.jsx
|           |-- Finance.jsx
|           |-- Flows.jsx
|           |-- Gallery.jsx
|           |-- Leads.jsx
|           |-- Login.jsx
|           `-- Settings.jsx
|
|-- infra/
|   |-- init.sql
|   |-- init.sql.tmp
|   |-- migration_appointments.sql
|   |-- migration_auth_multiunit_v1.sql
|   |-- migration_barbershop_settings.sql
|   |-- migration_feedback_loop.sql
|   |-- migration_products.sql
|   `-- windows/
|       |-- gestao_windows.ps1
|       `-- INICIAR_SISTEMA.bat
|
|-- keygen/
|   |-- generate.js
|   |-- package.json
|   |-- package-lock.json
|   |-- private.pem
|   `-- public.pem
|
`-- scratch/
    `-- dump_settings.js
```

## Resumo por area

- `api/`: backend Node.js que expoe as rotas e integra com banco, assets e automacoes.
- `bot/`: motor do atendimento, fluxo de mensagens, licenciamento e servicos de agendamento.
- `frontend/`: painel web em React/Vite.
- `infra/`: bootstrap e migracoes do banco, alem dos scripts auxiliares para Windows.
- `keygen/`: geracao e suporte de licencas.
- `docs/`: documentacao de apoio do projeto.
- `scratch/` e `bot/scratch/`: scripts auxiliares e testes ad hoc.
