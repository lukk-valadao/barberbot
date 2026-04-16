-- Tabela de Configurações Dinâmicas (Substitui os arquivos .json da pasta config/)
CREATE TABLE IF NOT EXISTS settings (
    id SERIAL PRIMARY KEY,
    category VARCHAR(50) NOT NULL,
    key VARCHAR(50) NOT NULL,
    value JSONB NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (category, key)
);

CREATE TABLE IF NOT EXISTS professionals (
    id            VARCHAR(50) PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    role          VARCHAR(50) DEFAULT 'barbeiro',
    specialties   JSONB NOT NULL DEFAULT '[]'::jsonb,
    working_hours JSONB NOT NULL DEFAULT '{}'::jsonb,
    active        BOOLEAN DEFAULT true,
    metadata      JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS services (
    id            SERIAL PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    description   TEXT,
    price         NUMERIC(10,2) DEFAULT 0.0,
    duration_min  INT DEFAULT 30,
    category      VARCHAR(50) DEFAULT 'serviço',
    active        BOOLEAN DEFAULT true,
    metadata      JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de Leads (Substitui reports/leads_*.json)
CREATE TABLE IF NOT EXISTS leads (
    id VARCHAR(50) PRIMARY KEY,
    nome VARCHAR(100),
    telefone VARCHAR(20),
    email VARCHAR(100),
    tipo_fluxo VARCHAR(50),
    protocolo VARCHAR(20),
    detalhes JSONB, 
    historico_resumo JSONB,
    salvo_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    oculto BOOLEAN DEFAULT false
);

-- Tabela de Requests (Historico de demandas por lead)
CREATE TABLE IF NOT EXISTS requests (
    id SERIAL PRIMARY KEY,
    lead_id VARCHAR(50) NOT NULL REFERENCES leads(id) ON DELETE CASCADE,
    tipo_fluxo VARCHAR(50),
    protocolo VARCHAR(20),
    detalhes JSONB DEFAULT '{}'::jsonb,
    historico_resumo JSONB DEFAULT '[]'::jsonb,
    status VARCHAR(30) DEFAULT 'novo',
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_requests_lead_id
    ON requests(lead_id, criado_em DESC);

-- Tabela de Métricas (Substitui reports/metricas_*.json)
CREATE TABLE IF NOT EXISTS metrics (
    id SERIAL PRIMARY KEY,
    date DATE UNIQUE NOT NULL,
    total_mensagens INT DEFAULT 0,
    respostas_corretas INT DEFAULT 0,
    fallbacks_acionados INT DEFAULT 0,
    fluxos_concluidos INT DEFAULT 0,
    comandos_globais INT DEFAULT 0,
    ia_requests INT DEFAULT 0,
    intencoes_nao_mapeadas JSONB DEFAULT '[]'::jsonb,
    ultima_coleta TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de Sessões (Mantém o estado da conversa mesmo se o bot reiniciar)
CREATE TABLE IF NOT EXISTS sessions (
    phone_id VARCHAR(50) PRIMARY KEY,
    nome VARCHAR(100),
    etapa VARCHAR(50) DEFAULT 'inicio',
    fluxo_atual VARCHAR(50),
    passo_atual INT DEFAULT 0,
    contexto JSONB DEFAULT '{}'::jsonb,
    aguardando_validacao VARCHAR(50),
    contador_fallback INT DEFAULT 0,
    servico_selecionado VARCHAR(50),
    protocolo_atual VARCHAR(20),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de Status do Bot
CREATE TABLE IF NOT EXISTS bot_status (
    id SERIAL PRIMARY KEY,
    status TEXT DEFAULT 'offline', -- offline, waiting_qr, online
    qr_code TEXT,                 -- Base64 da imagem do QR
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Inicializa o status
INSERT INTO bot_status (id, status) VALUES (1, 'offline') 
ON CONFLICT (id) DO NOTHING;

-- Tabela de destinatarios para exportacao por e-mail
CREATE TABLE IF NOT EXISTS export_recipients (
    id SERIAL PRIMARY KEY,
    email VARCHAR(100) NOT NULL UNIQUE,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- INTELIGÊNCIA: FEEDBACK LOOP E EVOLUÇÃO (AI EVOLUTION)
-- =====================================================

-- Tabela de Fallbacks (Fila de não entendimento)
CREATE TABLE IF NOT EXISTS fallback_logs (
    id SERIAL PRIMARY KEY,
    phone_id VARCHAR(50) NOT NULL,
    nome VARCHAR(100),
    message TEXT NOT NULL,
    intent_guess VARCHAR(50),
    nivel INT DEFAULT 1,
    context JSONB DEFAULT '{}'::jsonb,
    resolved BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de Sugestões da IA (Resultado da análise)
CREATE TABLE IF NOT EXISTS ai_suggestions (
    id SERIAL PRIMARY KEY,
    fallback_ids INT[] NOT NULL,
    suggestion_type VARCHAR(20) DEFAULT 'keyword', -- keyword, intent, ignore
    target_intent VARCHAR(50),
    suggestion TEXT,
    payload JSONB DEFAULT '{}'::jsonb,
    confidence NUMERIC(4,3) DEFAULT 0.0,
    approved BOOLEAN DEFAULT false,
    applied BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- === INSERTS DE CONFIGURAÇÃO PADRÃO (Garante funcionamento do Dashboard) ===

-- 1. Perfil Empresa
INSERT INTO settings (category, key, value) VALUES 
('company', 'empresa', '{
    "nome": "Minha Empresa",
    "segmento": "Geral",
    "telefone_atendimento": "5500000000000",
    "site": "www.empresa.com.br",
    "email": "contato@empresa.com.br",
    "endereco_completo": "Rua Exemplo, 123",
    "maps_link": "",
    "horario_funcionamento": "Seg-Sex 08:00-18:00",
    "horario_suporte": "Seg-Sex 09:00-17:00",
    "formas_pagamento": ["Pix", "Cartão", "Boleto"],
    "instagram": "",
    "linkedin": "",
    "github": "",
    "tempo_resposta": "Imediato"
}'::jsonb),
('company', 'bot', '{
    "nome": "WhataBot",
    "tom_de_voz": "Profissional e Acolhedor",
    "usar_emojis": true
}'::jsonb)
ON CONFLICT (category, key) DO NOTHING;

-- 2. Menu Principal
INSERT INTO settings (category, key, value) VALUES 
('menu', 'principal', '[
    {"id": 1, "titulo": "Cotação / Orçamento", "acao": "iniciar_orcamento", "resposta": "Ótimo! Para começar a sua cotação, por favor me informe o seu nome."},
    {"id": 2, "titulo": "Nossos Serviços", "acao": "exibir_informativo", "resposta": "Oferecemos soluções completas em automação e atendimento inteligente."},
    {"id": 3, "titulo": "Falar com Consultor", "acao": "exibir_informativo", "resposta": "Vou te passar o contato do nosso consultor: {empresa.telefone_atendimento}"},
    {"id": 4, "titulo": "Formas de Pagamento", "acao": "exibir_informativo", "resposta": "Aceitamos as seguintes formas: {empresa.formas_pagamento}"},
    {"id": 5, "titulo": "Onde Estamos / Horários", "acao": "exibir_informativo", "node": "localizacao", "resposta": "Estamos localizados em: {empresa.endereco_completo}\n\nHorário: {empresa.horario_funcionamento}"}
]'::jsonb)
ON CONFLICT (category, key) DO NOTHING;

-- 3. Fluxos (Budget)
INSERT INTO settings (category, key, value) VALUES 
('flows', 'budget', '{
    "passos": [
        {"key": "nome", "pergunta": "Como posso te chamar?"},
        {"key": "demanda", "pergunta": "Conte um pouco sobre o que você precisa."}
    ],
    "validacao_contato": {
        "telefone": {"pergunta": "Qual o seu WhatsApp com DDD?", "mensagem_erro": "Formato inválido. Ex: 11999999999"},
        "email": {"pergunta": "E qual o seu melhor e-mail?", "mensagem_erro": "E-mail inválido. Ex: nome@empresa.com"}
    }
}'::jsonb)
ON CONFLICT (category, key) DO NOTHING;

-- 4. IA (Fallback)
INSERT INTO settings (category, key, value) VALUES 
('ai', 'config', '{
    "enabled": true,
    "mode": "fallback",
    "model": "openai/gpt-4o-mini",
    "temperature": 0.7,
    "max_tokens": 500,
    "business_prompt": "Você é um assistente virtual gentil da {empresa.nome}. Seu objetivo é ajudar o cliente e levá-lo para uma cotação ou falar com um humano.",
    "limits": {"max_messages_per_user_day": 20}
}'::jsonb),
('ai', 'provider_config', '{
    "provider": "openrouter",
    "apiUrl": "https://openrouter.ai/api/v1/chat/completions",
    "apiKey": "sk-or-v1-YOUR_KEY_HERE",
    "model": "openai/gpt-4o-mini"
}'::jsonb)
ON CONFLICT (category, key) DO NOTHING;

-- 5. Mensagens Centralizadas (Variantes e Sistema)
INSERT INTO settings (category, key, value) VALUES 
('messages', 'greetings', '{
    "boas_vindas": [
        "👋 Olá! Eu sou o *WhataBotz* — automação inteligente para WhatsApp.\n\nAntes de começarmos, me diz uma coisa… *como posso te chamar?*",
        "Olá! 🤖 Boas-vindas ao *WhataBotz*!\\n\\nSou a IA que vai organizar seu atendimento e te ajudar a vender mais. ✨\\n\\nPra começar, *qual o seu nome?*"
    ],
    "pedido_nome": "😊 Antes de prosseguirmos! Como posso te chamar?",
    "menu_principal": "Perfeito, *{nome}*! 👋 Me diz uma coisa…\\n\\n👉 *Você quer:*\n\n{menu}\\n\\n{dica}",
    "pos_fluxo": "😊 Estou à disposição, *{nome}*! Digite \"menu\" para ver as opções."
}'::jsonb),
('messages', 'fallbacks', '{
    "nivel1": "🤔 Hum... não entendi muito bem, *{nome}* 😅\\n\\nPosso te ajudar com:\\n{menu}\\n💡 *Dica:* Digite o número ou descreva o que precisa! 😉",
    "nivel2": "🤔 Parece que estou com dificuldade, *{nome}* 😅\\n\\nVamos tentar de outro jeito?\\n1️⃣ Voltar ao menu\\n2️⃣ Ver nossos canais\\n3️⃣ Falar com um humano"
}'::jsonb),
('messages', 'flow_control', '{
    "confirmacao_dados": "Perfeito, {nome}! 😊\\n\\nVi que já tenho seus dados:\\n{dados}\\n\\nEstão corretos? (S/N)\\n→ Digite *N* para alterar ou *S* para prosseguir com o pedido.",
    "protocolo": "📋 *Seu protocolo:* {protocolo}\\nGuarde este número!",
    "cancelamento": "Cancelado 👍\\n\\nDigite \"menu\" para voltar às opções.",
    "contratacao": "Perfeito! 🎉\\n*Qual serviço você deseja contratar?*\\n\\nDescreva ou digite o nome."
}'::jsonb),
('messages', 'conversational', '{
    "saudacao_respostas": ["Olá! 😊 Como posso te ajudar?", "Oie! 🤗 Em que posso ser útil?", "Oi! 💙 Estou aqui pra te atender. O que precisa?"],
    "despedida_respostas": ["Até mais! 👋 Foi um prazer!", "Tchau! 😊 Volte sempre!", "Até a próxima! 🤗"],
    "agradecimento_respostas": ["Imagina! 😊 Estou aqui pra isso!", "Por nada! 🤗 Foi um prazer.", "Que bom que pude ajudar! 💙"],
    "confirmacao_respostas": ["Beleza! ✅ Seguimos em frente."],
    "atencao_respostas": ["Oie! 👋 Estou aqui sim!"],
    "quem_sou_eu": ["Sou o *WhataBotz*, seu assistente virtual! 🤖"]
}'::jsonb),
('messages', 'system', '{
    "licenca_sucesso": "✅ *Licença Ativada com Sucesso!* 🚀\\n\\nOlá, *{nome}*!\\nAqui está o seu arquivo de licença.",
    "licenca_erro_chave": "❌ *Chave Inválida:* O código informado não existe em nossa base.",
    "licenca_erro_uso": "⚠️ *Chave em Uso:* Este código de ativação já foi utilizado anteriormente.",
    "licenca_erro_geral": "❌ *Erro interno:* Ocorreu um problema ao gerar sua licença.",
    "licenca_erro_arquivo": "⚠️ O arquivo de licença não foi localizado no servidor."
}'::jsonb)
ON CONFLICT (category, key) DO NOTHING;

-- --- PRESET AUTOMÁTICO DE NICHO (barbearia) ---
-- ==========================================
-- PRESET: BARBEARIA (BarbaBot)
-- ==========================================

-- 1. Perfil da Empresa (Identidade)
INSERT INTO settings (category, key, value) VALUES 
('company', 'empresa', '{
    "nome": "Barbearia Estilo & Navalha",
    "segmento": "Barbearia",
    "telefone_atendimento": "5511999998888",
    "site": "www.estiloenavalha.com.br",
    "email": "contato@estiloenavalha.com.br",
    "endereco_completo": "Av. Principal, 450 - Centro",
    "maps_link": "https://maps.google.com/?q=-23.5505,-46.6333",
    "horario_funcionamento": "Ter-Sáb 09:00-20:00",
    "horario_suporte": "Ter-Sáb 10:00-18:00",
    "formas_pagamento": ["Pix", "Dinheiro", "Cartão de Débito/Crédito"],
    "instagram": "@estiloenavalha",
    "linkedin": "",
    "github": "",
    "tempo_resposta": "Geralmente em 5 min"
}'::jsonb),
('company', 'bot', '{
    "nome": "BarbaBot",
    "tom_de_voz": "Descontraído, Masculino e Ágil",
    "usar_emojis": true
}'::jsonb),
('company', 'staff', '[
    {
        "id": "joao",
        "nome": "João",
        "cargo": "Barbeiro",
        "especialidades": ["degrade", "social", "barba"],
        "ativo": true
    },
    {
        "id": "marcos",
        "nome": "Marcos",
        "cargo": "Barbeiro",
        "especialidades": ["navalhado", "combo", "sobrancelha"],
        "ativo": true
    }
]'::jsonb),
('company', 'business_hours', '{
    "timezone": "America/Sao_Paulo",
    "intervalos": {
        "ter": ["09:00-19:00"],
        "qua": ["09:00-19:00"],
        "qui": ["09:00-19:00"],
        "sex": ["09:00-20:00"],
        "sab": ["08:00-18:00"]
    }
}'::jsonb),
('company', 'booking_rules', '{
    "slot_interval_min": 30,
    "min_notice_hours": 1,
    "max_days_ahead": 30,
    "allow_professional_choice": true,
    "max_active_bookings_per_phone": 7,
    "cancel_notice_hours": 2
}'::jsonb)
ON CONFLICT (category, key) DO UPDATE SET value = EXCLUDED.value;

-- 2. Menu Principal (Focado em Agendamento)
INSERT INTO settings (category, key, value) VALUES 
('menu', 'principal', '[
    {"id": 1, "titulo": "Agendar Horário", "acao": "iniciar_agendamento", "node": "agendamento", "resposta": "Boa! Vamos agendar seu horário. Me diz qual serviço você quer fazer."},
    {"id": 2, "titulo": "Ver Serviços e Preços", "acao": "exibir_informativo", "node": "precos", "resposta": "💈 *Nossos serviços*\n\n✂️ Corte - R$ 40\n🧔 Barba - R$ 30\n🔥 Corte + Barba - R$ 65\n✨ Sobrancelha - R$ 15\n\nSe quiser, já posso seguir para o agendamento."},
    {"id": 3, "titulo": "Horários Disponíveis", "acao": "consultar_horarios", "node": "horarios", "resposta": "Beleza! Vou te mostrar os próximos horários livres."},
    {"id": 4, "titulo": "Falar com Atendente", "acao": "transferir_humano", "node": "humano", "resposta": "Beleza, vou te conectar com um atendente 👊\nAguarde um momento..."},
    {"id": 5, "titulo": "Promoções", "acao": "exibir_informativo", "node": "promocoes", "resposta": "🔥 *Promo da semana*\n\nCorte + Barba por R$ 55 até sexta.\n\nQuer aproveitar e já reservar um horário?"}
]'::jsonb)
ON CONFLICT (category, key) DO UPDATE SET value = EXCLUDED.value;

-- 3. Serviços (Demo Data)
INSERT INTO settings (category, key, value) VALUES 
('services', 'lista', '[
    {"id": "corte", "nome": "Corte", "valor": 40.00, "duracao_min": 30, "descricao": "Corte degradê ou social com acabamento na máquina e tesoura.", "ativo": true, "professionals": ["joao", "marcos"]},
    {"id": "barba", "nome": "Barba", "valor": 30.00, "duracao_min": 30, "descricao": "Barba feita com toalha quente, toalha quente e finalização com óleo.", "ativo": true, "professionals": ["joao", "marcos"]},
    {"id": "combo", "nome": "Corte + Barba", "valor": 65.00, "duracao_min": 60, "descricao": "Pacote completo para alinhar corte e barba no mesmo atendimento.", "ativo": true, "professionals": ["joao", "marcos"]},
    {"id": "sobrancelha", "nome": "Sobrancelha", "valor": 15.00, "duracao_min": 15, "descricao": "Acabamento rápido para alinhar o visual.", "ativo": true, "professionals": ["marcos"]}
]'::jsonb)
ON CONFLICT (category, key) DO UPDATE SET value = EXCLUDED.value;

-- 4. Fluxo-base de Agendamento
INSERT INTO settings (category, key, value) VALUES 
('flows', 'booking', '{
    "enabled": true,
    "steps": [
        {"key": "service", "label": "Escolha do serviço"},
        {"key": "professional", "label": "Escolha do profissional", "optional": true},
        {"key": "date", "label": "Escolha da data"},
        {"key": "time", "label": "Escolha do horário"},
        {"key": "confirm", "label": "Confirmação final"}
    ],
    "confirmation_template": "Confirmar agendamento?\n\nServiço: {servico}\nProfissional: {profissional}\nData: {data}\nHora: {hora}\n\n1 - Confirmar\n2 - Cancelar",
    "empty_slots_message": "No momento não encontrei horários livres para essa opção. Quer tentar outra data ou outro profissional?"
}'::jsonb)
ON CONFLICT (category, key) DO UPDATE SET value = EXCLUDED.value;

-- 5. IA (Configuração de Especialista)
INSERT INTO settings (category, key, value) VALUES 
('ai', 'config', '{
    "enabled": true,
    "mode": "active",
    "model": "openai/gpt-4o-mini",
    "temperature": 0.6,
    "max_tokens": 400,
    "business_prompt": "Você é o BarbaBot, o assistente virtual da {empresa.nome}. Sua missão é ser um parceiro dos clientes, ajudando-os a escolher o melhor corte e agendar o horário.\n\nRegras de Ouro:\n1. Use gírias leves do universo masculino (ex: Tapa no visual, mestre, parceiro, navalha).\n2. Se o cliente perguntar sobre cortes, sugira o Degradê ou Undercut que estão em alta.\n3. Sempre tente levar o cliente para a opção 1 do menu (Agendamento).\n4. Seja rápido e direto.",
    "limits": {"max_messages_per_user_day": 30}
}'::jsonb)
ON CONFLICT (category, key) DO UPDATE SET value = EXCLUDED.value;

-- 6. Mensagens Personalizadas (Branding)
INSERT INTO settings (category, key, value) VALUES 
('messages', 'greetings', '{
    "boas_vindas": [
        "👋 E aí, parceiro! Aqui é o *BarbaBot* da {empresa.nome}. Pronto pra dar aquele tapa no visual?\n\nPra gente começar, qual o seu nome?",
        "Opa! 🧔 Seja bem-vindo à {empresa.nome}. Sou o assistente virtual que vai agilizar seu atendimento.\n\nComo posso te chamar?"
    ],
    "pedido_nome": "😊 Antes de escolher o serviço, me diz seu nome!",
    "menu_principal": "Valeu, *{nome}*! 👊\n\nEscolha uma opção pra gente seguir:\n\n{menu}",
    "pos_fluxo": "Ficou top! 🔥 Digite \"menu\" se precisar de mais alguma coisa, *{nome}*."
}'::jsonb),
('messages', 'flow_control', '{
    "booking_start": "Fechou! Vamos montar seu agendamento 👊",
    "booking_service_prompt": "Qual serviço você deseja?\n\n1 - Corte\n2 - Barba\n3 - Corte + Barba\n4 - Sobrancelha",
    "booking_professional_prompt": "Quer escolher um profissional?\n\n1 - João\n2 - Marcos\n3 - Tanto faz",
    "booking_date_prompt": "Escolha uma data para o atendimento:",
    "booking_time_prompt": "Estes são os horários disponíveis:",
    "booking_confirmed": "✅ Agendamento confirmado com sucesso!\n\nServiço: {servico}\nProfissional: {profissional}\nData: {data}\nHora: {hora}",
    "booking_cancelled": "Tudo certo! Cancelamos essa solicitação. Se quiser, digite \"menu\" para começar de novo.",
    "handoff_human": "Beleza, vou te conectar com um atendente 👊\nAguarde um momento..."
}'::jsonb),
('messages', 'promotions', '{
    "highlight": "🔥 *Promo da semana*\n\nCorte + Barba por *R$ 55* até sexta.",
    "cta": "Se quiser aproveitar, posso seguir com o agendamento agora."
}'::jsonb),
('messages', 'conversational', '{
    "saudacao_respostas": ["Opa! 👊 Tranquilo?", "E aí! Em que posso ajudar?", "Fala mestre! 🧔"],
    "despedida_respostas": ["Valeu, mestre! Te vejo na cadeira! ✂️", "Até mais, parceiro! 👋", "Fica na paz! 👊"],
    "agradecimento_respostas": ["Tamo junto! 👊", "Que isso, mestre! Precisando é só chamar.", "É nóis! 🧔"],
    "confirmacao_respostas": ["Beleza! ✅ Seguimos em frente."],
    "atencao_respostas": ["Oie, *{nome}*! 👋 Estou aqui sim!"],
    "quem_sou_eu": ["Sou o *BarbaBot*, o mestre digital da {empresa.nome}! 🤖"],
    "saudacoes_triggers": ["oi", "ola", "olá", "eae", "eai", "oie", "salve", "bom dia", "boa tarde", "boa noite", "hey", "hello", "hi", "hola", "buenas", "que tal", "opa", "alô", "alo", "ol", "oii", "oiii", "oiiii", "oieee", "fala", "opa mestre", "boa", "bom", "opa parceiro", "turu bom", "tudo joia", "tudo firme", "suave"],
    "despedidas_triggers": ["tchau", "adeus", "até logo", "ate logo", "flw", "falou", "bye", "goodbye", "see ya", "até mais", "ate mais", "encerrar", "fim", "finalizar", "fui", "vou indo", "tamo junto", "abraço", "abracos", "vlw flw", "ate a proxima", "fui mestre", "hasta luego", "chau"],
    "agradecimentos_triggers": ["obrigado", "obrigada", "valeu", "vlw", "thanks", "thank you", "gracias", "merci", "grato", "grata", "agradeço", "agradece", "brigado", "brigada", "obrig", "vlwzao", "tamo junto", "obg"],
    "confirmacoes_triggers": ["ok", "beleza", "entendi", "certo", "correto", "show", "joia", "blz", "tá bom", "ta bom", "combinado", "pode", "ss", "sim", "bora", "fechado", "fechou", "dale", "top"],
    "atencao_triggers": ["tem alguém", "tem alguem", "ei", "opa", "alô", "alo", "tá aí", "ta ai", "me ouviu", "me escuta", "cade", "sumiu"],
    "meta_triggers": ["voce e um robo", "voce e robo", "e um robo", "e robo", "voce e bot", "voce e ia", "voce e humana", "voce e humano", "falo com quem", "quem fala", "quem esta falando", "quem e voce", "quem e vc", "identidade", "voce e real", "humano ou robo"]
}'::jsonb),
('intents', 'agendar_horario', '{
    "acao": "iniciar_agendamento",
    "ativo": true,
    "gatilhos": ["marcar", "agendar", "corte", "horario", "vaga", "serviço", "faz barba", "corta", "reserva"],
    "respostas": ["Boa! Vamos agendar seu horário. Me diz qual serviço você quer fazer."]
}'::jsonb),
('intents', 'ver_servicos', '{
    "acao": "exibir_informativo",
    "ativo": true,
    "gatilhos": ["preço", "valor", "serviços", "quanto custa", "tabela", "preços", "cardápio", "custo"],
    "respostas": ["💈 *Nossos serviços*\n\n✂️ Corte - R$ 40\n🧔 Barba - R$ 30\n🔥 Corte + Barba - R$ 65\n✨ Sobrancelha - R$ 15\n\nSe quiser, já posso seguir para o agendamento."]
}'::jsonb),
('intents', 'localizacao', '{
    "acao": "exibir_informativo",
    "ativo": true,
    "gatilhos": ["onde fica", "endereço", "localização", "como chegar", "maps", "onde vcs estao", "endereco"],
    "respostas": ["Estamos localizados na *{endereco}* 📍\n\nComo chegar: {maps}\n\nTe esperamos lá! 🧔"]
}'::jsonb),
('intents', 'atendente', '{
    "acao": "transferir_humano",
    "ativo": true,
    "gatilhos": ["humano", "atendente", "pessoa", "falar com alguem", "ajuda", "suporte", "quero falar com uma pessoa"],
    "respostas": ["Beleza, vou te conectar com um atendente 👊\nAguarde um momento..."]
}'::jsonb)
ON CONFLICT (category, key) DO UPDATE SET value = EXCLUDED.value;
