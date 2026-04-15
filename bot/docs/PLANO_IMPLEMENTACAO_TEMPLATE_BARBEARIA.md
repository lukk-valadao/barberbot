# Plano de Implementacao - Template Barbearia

## Objetivo

Este documento define as diretrizes para implementar um template de barbearia vendavel sobre a estrutura atual do projeto `lukk_barbershop`, aproveitando:

- configuracao dinamica via tabela `settings`
- persistencia de sessao via tabela `sessions`
- controle de status via `bot_status`
- captura de leads e requests
- painel administrativo ja existente

O objetivo do MVP e permitir:

- agendamento de horario pelo WhatsApp
- consulta de servicos e precos
- consulta de horarios disponiveis
- transferencia para atendimento humano
- exibicao de promocoes
- operacao basica pelo painel

---

## Estado Atual da Base

Hoje o sistema ja possui uma base boa para evolucao:

- `infra/init.sql`: cria `settings`, `leads`, `metrics`, `sessions`, `bot_status`
- `bot/src/handlers/messageHandler.js`: concentra menu, fluxo, fallback, estado e envio de mensagens
- `api/src/server.js`: expoe configuracoes, metricas, leads e controle do bot
- `frontend/src/pages`: ja possui dashboard, settings, flows, leads e database

Conclusao:

- a camada de template ja existe
- a camada de conversa ja existe
- a camada de operacao de agenda ainda nao existe de forma transacional

---

## Visao de Produto

O template de barbearia deve operar com o seguinte menu principal no WhatsApp:

1. Agendar horario
2. Ver servicos e precos
3. Horarios disponiveis
4. Falar com atendente
5. Promocoes

O diferencial do produto sera:

- template configuravel por cliente
- agenda com controle de disponibilidade
- painel simples para operacao
- base preparada para evoluir para SaaS multi-template

---

## Principios de Implementacao

1. Nao reescrever o sistema do zero.
2. Reaproveitar `settings` como camada de configuracao do template.
3. Separar configuracao de negocio de dados transacionais.
4. Nao usar `requests` como agenda oficial.
5. Persistir disponibilidade e agendamentos no banco.
6. Tirar a logica de agendamento de dentro de um unico arquivo monolitico.
7. Entregar por fases curtas, cada uma com valor funcional.

---

## Escopo do MVP

O MVP comercial deve entregar:

- menu principal de barbearia
- fluxo guiado de agendamento
- confirmacao de agendamento
- listagem de servicos e precos
- consulta de horarios livres
- atendimento humano
- promocoes configuraveis
- visualizacao de agendamentos no painel
- bloqueio manual de horarios

Fora do MVP inicial:

- integracao com Google Calendar
- pagamentos
- lembretes automatizados sofisticados
- multiunidade
- distribuicao automatica avancada entre barbeiros

---

## Arquitetura Alvo

### Camada de configuracao

Continuara em `settings`, com dados como:

- identidade da empresa
- menu
- mensagens
- servicos
- profissionais
- horarios de funcionamento
- regras de agendamento
- promocoes

### Camada transacional

Devera ser criada com tabelas novas para:

- profissionais
- agendamentos
- bloqueios de horario

### Camada de execucao

O bot sera responsavel por:

- conduzir o usuario no fluxo
- consultar disponibilidade
- criar agendamentos
- confirmar, cancelar ou transferir

### Camada administrativa

API e frontend passarao a permitir:

- consultar agenda
- bloquear horarios
- editar servicos
- editar promocoes
- ver proximos atendimentos

---

## Estrutura de Dados Recomendada

### 1. Extensoes em `settings`

Adicionar ou consolidar estas chaves:

- `services.lista`
- `company.staff`
- `company.business_hours`
- `company.booking_rules`
- `messages.promotions`
- `flows.booking`

Exemplo de direcao:

```json
{
  "services": {
    "lista": [
      { "id": "corte", "nome": "Corte", "valor": 40, "duracao_min": 30, "ativo": true },
      { "id": "barba", "nome": "Barba", "valor": 30, "duracao_min": 30, "ativo": true },
      { "id": "combo", "nome": "Corte + Barba", "valor": 65, "duracao_min": 60, "ativo": true }
    ]
  },
  "company": {
    "staff": [
      { "id": "joao", "nome": "Joao", "ativo": true },
      { "id": "marcos", "nome": "Marcos", "ativo": true }
    ],
    "business_hours": {
      "ter": ["09:00-19:00"],
      "qua": ["09:00-19:00"],
      "qui": ["09:00-19:00"],
      "sex": ["09:00-20:00"],
      "sab": ["08:00-18:00"]
    },
    "booking_rules": {
      "slot_interval_min": 30,
      "min_notice_hours": 1,
      "max_days_ahead": 30
    }
  }
}
```

### 2. Novas tabelas SQL

Criar uma migration dedicada para agenda:

- `professionals`
- `appointments`
- `blocked_slots`

Modelo recomendado:

```sql
CREATE TABLE professionals (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE appointments (
    id UUID PRIMARY KEY,
    phone_id VARCHAR(50) NOT NULL,
    customer_name VARCHAR(100),
    service_id VARCHAR(50) NOT NULL,
    professional_id VARCHAR(50),
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    duration_min INT NOT NULL,
    status VARCHAR(20) DEFAULT 'scheduled',
    notes JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE blocked_slots (
    id UUID PRIMARY KEY,
    professional_id VARCHAR(50),
    appointment_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    reason VARCHAR(100),
    created_at TIMESTAMP DEFAULT NOW()
);
```

---

## Etapas de Implementacao

## Etapa 1 - Consolidacao do Template Barbearia

### Objetivo

Transformar o preset atual de barbearia em um template configuravel e consistente.

### Entregas

- revisar o preset em `infra/init.sql`
- padronizar `menu.principal`
- enriquecer `services.lista` com duracao e status
- criar `company.staff`
- criar `company.business_hours`
- criar `company.booking_rules`
- criar `messages.promotions`
- criar `flows.booking`

### Criterio de pronto

- um novo cliente barbearia consegue nascer com configuracao minima completa
- o bot consegue montar menu e contexto sem hardcode adicional

### Riscos

- espalhar configuracao em muitos pontos
- misturar dados transacionais com dados de template

---

## Etapa 2 - Modelagem de Agenda no Banco

### Objetivo

Criar a base de dados oficial de agendamento.

### Entregas

- criar migration SQL especifica para agenda
- criar tabelas `professionals`, `appointments`, `blocked_slots`
- criar indices de busca por data, horario e profissional
- definir status de agendamento:
  - `scheduled`
  - `confirmed`
  - `cancelled`
  - `completed`
  - `no_show`

### Criterio de pronto

- o banco consegue armazenar agendamento real
- ja existe base para evitar overbooking

### Riscos

- usar `requests` como substituto de agenda
- nao considerar timezone e datas futuras corretamente

---

## Etapa 3 - Refatoracao do Bot para Fluxos de Agenda

### Objetivo

Separar a logica de agendamento do `messageHandler.js` para reduzir acoplamento.

### Entregas

- extrair responsabilidades do arquivo atual
- criar servicos/modulos:
  - `bot/src/services/BookingService.js`
  - `bot/src/services/AvailabilityService.js`
  - `bot/src/handlers/bookingHandler.js`
  - `bot/src/handlers/menuHandler.js`
- manter `messageHandler.js` como orquestrador

### Responsabilidades esperadas

- `AvailabilityService`: gerar slots livres
- `BookingService`: criar, cancelar e consultar agendamentos
- `bookingHandler`: conduzir o fluxo conversacional
- `menuHandler`: rotear opcoes do menu

### Criterio de pronto

- o fluxo de agendamento nao depende de logica espalhada
- ha separacao clara entre conversa e regra de negocio

### Riscos

- mexer demais no fluxo atual sem testes
- quebrar conversas existentes de outros templates

---

## Etapa 4 - Implementacao do Fluxo de Agendamento

### Objetivo

Entregar o fluxo core de barbearia no WhatsApp.

### Fluxo esperado

1. cliente escolhe `Agendar horario`
2. bot mostra servicos
3. bot pergunta profissional, se habilitado
4. bot mostra datas disponiveis
5. bot mostra horarios livres
6. bot resume o pedido
7. cliente confirma ou cancela
8. bot salva no banco e retorna confirmacao

### Dados que devem viver em `sessions.contexto`

- `servico_id`
- `servico_nome`
- `duracao_min`
- `profissional_id`
- `profissional_nome`
- `data_escolhida`
- `horario_escolhido`
- `booking_step`

### Criterio de pronto

- usuario consegue agendar do inicio ao fim pelo WhatsApp
- o agendamento fica persistido no banco

### Riscos

- confirmar slot sem revalidar disponibilidade
- nao limpar estado parcial ao cancelar

---

## Etapa 5 - Disponibilidade e Anti-Overbooking

### Objetivo

Garantir que os horarios exibidos sejam realmente reservaveis.

### Regras minimas

- nao mostrar horarios passados
- respeitar horario de funcionamento
- respeitar antecedencia minima
- considerar duracao do servico
- remover slots com conflito em `appointments`
- remover slots bloqueados em `blocked_slots`
- considerar profissional quando houver

### Criterio de pronto

- dois clientes nao conseguem fechar o mesmo horario indevidamente
- a lista de horarios exibidos bate com a operacao real

### Riscos

- corrida entre consulta e confirmacao
- slots inconsistentes por diferenca de timezone

### Observacao tecnica

Na confirmacao final, sempre recalcular disponibilidade antes de gravar.

---

## Etapa 6 - Endpoints da API

### Objetivo

Expor a operacao de agenda para o painel.

### Endpoints sugeridos

- `GET /api/appointments`
- `POST /api/appointments`
- `PATCH /api/appointments/:id`
- `GET /api/professionals`
- `POST /api/professionals`
- `PATCH /api/professionals/:id`
- `GET /api/blocked-slots`
- `POST /api/blocked-slots`
- `DELETE /api/blocked-slots/:id`
- `POST /api/availability/query`

### Requisitos

- manter autenticacao por `x-api-key`
- validar payloads
- filtrar por data
- permitir visao diaria e semanal

### Criterio de pronto

- o frontend consegue operar agenda sem acessar banco diretamente

---

## Etapa 7 - Painel Administrativo

### Objetivo

Dar ao cliente uma operacao simples e util.

### Telas prioritarias

- Agenda
- Servicos
- Profissionais
- Horarios e bloqueios
- Promocoes

### Funcionalidades minimas

- listar agendamentos do dia
- filtrar por barbeiro
- bloquear horario
- cancelar agendamento
- editar servicos e precos
- editar promocao da semana

### Criterio de pronto

- o dono da barbearia consegue operar o dia a dia sem depender de edicao manual no banco

### Riscos

- tentar construir um ERP cedo demais
- colocar excesso de opcoes na primeira versao

---

## Etapa 8 - Atendimento Humano e Promocoes

### Objetivo

Fechar os fluxos nao transacionais que fazem diferenca no uso real.

### Entregas

- opcao `Falar com atendente`
- mensagem configuravel de transferencia
- flag de atendimento humano no estado da conversa
- opcao `Promocoes`
- promocao configuravel por `settings`

### Criterio de pronto

- o usuario consegue sair do fluxo automatico com clareza
- o painel consegue manter a promocao atual sem editar codigo

---

## Etapa 9 - Mensagens Automaticas

### Objetivo

Adicionar automacoes de valor direto.

### Entregas recomendadas

- confirmacao imediata do agendamento
- lembrete 1 hora antes
- follow-up pos atendimento

### Dependencias

- job agendado
- consulta de agendamentos por faixa de horario
- templates de mensagem

### Criterio de pronto

- o sistema passa a reduzir faltas e aumentar recorrencia

---

## Etapa 10 - Evolucao para SaaS de Templates

### Objetivo

Preparar a base para replicar o mesmo modelo em outros nichos.

### Diretrizes

- manter template em `settings`
- manter operacao em tabelas proprias
- desacoplar texto, regras e layout de menu
- permitir presets por nicho

### Nichos futuros possiveis

- clinica estetica
- oficina
- pet shop
- consultorio
- assistencia tecnica

---

## Backlog Tecnico Prioritario

Ordem recomendada de execucao:

1. revisar e ampliar preset de barbearia em `infra/init.sql`
2. criar migration SQL de agenda
3. criar `AvailabilityService`
4. criar `BookingService`
5. refatorar `messageHandler.js`
6. implementar fluxo de agendamento completo
7. criar endpoints da API
8. criar tela de agenda no frontend
9. criar bloqueio manual de horarios
10. criar automacoes de confirmacao e lembrete

---

## Criterios de Aceite do MVP

O MVP sera considerado pronto quando:

- o cliente consegue iniciar conversa e ver o menu de barbearia
- o cliente consegue consultar servicos e precos
- o cliente consegue consultar horarios disponiveis
- o cliente consegue agendar um horario do inicio ao fim
- o agendamento fica salvo no banco
- o painel mostra os agendamentos
- o operador consegue bloquear um horario
- existe opcao de atendimento humano
- existe promocao configuravel

---

## Decisoes Tecnicas Recomendadas

### O que manter

- `settings` como centro de configuracao
- `sessions` como persistencia de estado
- `api` como backend administrativo
- `frontend` como painel operacional

### O que mudar

- parar de centralizar regra no `messageHandler.js`
- criar camada de agenda transacional
- mover disponibilidade para servico dedicado
- criar endpoints especificos de agenda

### O que evitar

- hardcode de servicos e horarios no bot
- agenda apenas em memoria
- usar IA como mecanismo principal de agendamento
- permitir confirmacao sem revalidar slot

---

## Proximo Passo Recomendado

Comecar pela Etapa 1 e Etapa 2 juntas:

- consolidar o template de barbearia em `settings`
- criar a migration de agenda

Essas duas etapas criam a base correta para que o restante da implementacao aconteca sem retrabalho.
