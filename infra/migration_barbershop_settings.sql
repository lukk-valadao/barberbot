-- WhataBotz: Migration - Barbershop Template Settings
-- Objetivo: atualizar a tabela settings de uma base existente com o preset estendido da barbearia
--
-- Execucao sugerida:
-- docker compose exec -T db psql -U whatabotz -d whatabotz_lukk_barbershop < infra/migration_barbershop_settings.sql

-- 1. Perfil da Empresa (Identidade + Operacao)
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
    "max_active_bookings_per_phone": 2,
    "cancel_notice_hours": 2
}'::jsonb)
ON CONFLICT (category, key) DO UPDATE SET
    value = EXCLUDED.value,
    updated_at = CURRENT_TIMESTAMP;

-- 2. Menu Principal
INSERT INTO settings (category, key, value) VALUES
('menu', 'principal', '[
    {"id": 1, "titulo": "Agendar Horário", "acao": "iniciar_agendamento", "node": "agendamento", "resposta": "Boa! Vamos agendar seu horário. Me diz qual serviço você quer fazer."},
    {"id": 2, "titulo": "Ver Serviços e Preços", "acao": "exibir_informativo", "node": "precos", "resposta": "💈 *Nossos serviços*\n\n✂️ Corte - R$ 40\n🧔 Barba - R$ 30\n🔥 Corte + Barba - R$ 65\n✨ Sobrancelha - R$ 15\n\nSe quiser, já posso seguir para o agendamento."},
    {"id": 3, "titulo": "Horários Disponíveis", "acao": "consultar_horarios", "node": "horarios", "resposta": "Beleza! Vou te mostrar os próximos horários livres."},
    {"id": 4, "titulo": "Falar com Atendente", "acao": "transferir_humano", "node": "humano", "resposta": "Beleza, vou te conectar com um atendente 👊\nAguarde um momento..."},
    {"id": 5, "titulo": "Promoções", "acao": "exibir_informativo", "node": "promocoes", "resposta": "🔥 *Promo da semana*\n\nCorte + Barba por R$ 55 até sexta.\n\nQuer aproveitar e já reservar um horário?"}
]'::jsonb)
ON CONFLICT (category, key) DO UPDATE SET
    value = EXCLUDED.value,
    updated_at = CURRENT_TIMESTAMP;

-- 3. Servicos
INSERT INTO settings (category, key, value) VALUES
('services', 'lista', '[
    {"id": "corte", "nome": "Corte", "valor": 40.00, "duracao_min": 30, "descricao": "Corte degradê ou social com acabamento na máquina e tesoura.", "ativo": true, "professionals": ["joao", "marcos"]},
    {"id": "barba", "nome": "Barba", "valor": 30.00, "duracao_min": 30, "descricao": "Barba feita com toalha quente, toalha quente e finalização com óleo.", "ativo": true, "professionals": ["joao", "marcos"]},
    {"id": "combo", "nome": "Corte + Barba", "valor": 65.00, "duracao_min": 60, "descricao": "Pacote completo para alinhar corte e barba no mesmo atendimento.", "ativo": true, "professionals": ["joao", "marcos"]},
    {"id": "sobrancelha", "nome": "Sobrancelha", "valor": 15.00, "duracao_min": 15, "descricao": "Acabamento rápido para alinhar o visual.", "ativo": true, "professionals": ["marcos"]}
]'::jsonb)
ON CONFLICT (category, key) DO UPDATE SET
    value = EXCLUDED.value,
    updated_at = CURRENT_TIMESTAMP;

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
ON CONFLICT (category, key) DO UPDATE SET
    value = EXCLUDED.value,
    updated_at = CURRENT_TIMESTAMP;

-- 5. IA Especialista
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
ON CONFLICT (category, key) DO UPDATE SET
    value = EXCLUDED.value,
    updated_at = CURRENT_TIMESTAMP;

-- 6. Mensagens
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
    "quem_sou_eu": ["Sou o *BarbaBot*, o mestre digital da {empresa.nome}! 🤖"]
}'::jsonb)
ON CONFLICT (category, key) DO UPDATE SET
    value = EXCLUDED.value,
    updated_at = CURRENT_TIMESTAMP;
