
---

## 📄 `CONFIG_GUIDE.md` (Guia de Personalização)

```markdown
# 🎨 Guia de Configuração - WhataBotz Pro

> **Personalize seu bot sem tocar em código!**
> Edite apenas os arquivos JSON na pasta `config/` e reinicie o bot. 🚀

---

## 🗂️ Visão Geral

config/
├── company.json ← Dados da sua empresa (OBRIGATÓRIO)
├── menu.json ← Menu principal (opcional)
├── services.json ← Serviços que você oferece (opcional)
├── intents.json ← Intenções e respostas (avançado)
├── flows/ ← Fluxos de conversa (avançado)
└── messages/ ← Textos e mensagens (opcional)


> 💡 **Dica:** Comece editando apenas `company.json`. O resto já vem pronto!

---

## 🏢 `config/company.json` (Obrigatório)

Este arquivo define a **identidade da sua empresa** no bot.

```json
{
  "empresa": {
    "nome": "Sua Empresa Ltda",
    "segmento": "saúde | jurídico | educação | tecnologia | etc",
    "telefone_atendimento": "5541999999999",
    "endereco": "Cidade - UF",
    "endereco_completo": "Rua Exemplo, 123\nCentro, Cidade - UF",
    "horario_funcionamento": "Segunda a Sexta, 09h às 18h",
    "horario_suporte": "Suporte emergencial: 24/7 via WhatsApp",
    "formas_pagamento": ["Pix", "Transferência", "Cartão", "Boleto"],
    "maps_link": "https://maps.google.com/?q=Sua+Cidade",
    "instagram": "@suaempresa",
    "github": "https://github.com/seu-usuario",
    "email": "contato@suaempresa.com.br",
    "site": "www.suaempresa.com.br",
    "linkedin": "linkedin.com/company/suaempresa",
    "tempo_resposta": "24h úteis"
  },
  "bot": {
    "nome": "SeuBot",
    "tom_de_voz": "carinhoso | formal | descontraído",
    "usar_emojis": true,
    "idioma": "pt-BR"
  }
}

🔑 Campos Essenciais (não pule!)

🔑 Campos Essenciais (não pule!)
Campo___________________Exemplo_______________Por que é importante?

nome                    "Clínica Sorriso"     Aparece em TODAS as mensagens
segmento                "saúde"               Personaliza a linguagem do bot
telefone_atendimento    "5511999998888"       Formato: 55 + DDD + número (sem símbolos)
tempo_resposta          "2h"                  Gerencia expectativa do cliente
bot.nome                "Sora"                Nome do assistente virtual

⚠️ Cuidado com:
❌ Não use aspas simples ' → use sempre aspas duplas "
❌ Não esqueça vírgulas entre itens de lista
✅ Use jsonlint.com para validar antes de salvar

⚠️ Cuidado com:
❌ Não use aspas simples ' → use sempre aspas duplas "
❌ Não esqueça vírgulas entre itens de lista
✅ Use jsonlint.com para validar antes de salvar

📋 config/menu.json (Opcional)
Define os itens do menu principal que o usuário vê após informar o nome.

{
  "principal": [
    {
      "id": "1",
      "titulo": "Serviços / Produtos",
      "acao": "mostrar_servicos",
      "icone": "⚙️"
    },
    {
      "id": "2",
      "titulo": "Preços / Orçamento",
      "acao": "iniciar_orcamento",
      "icone": "💰"
    },
    {
      "id": "3",
      "titulo": "Agendar / Contratar",
      "acao": "iniciar_contratacao",
      "icone": "📅"
    },
    {
      "id": "4",
      "titulo": "Endereço / Horário",
      "acao": "mostrar_localizacao",
      "icone": "📍"
    },
    {
      "id": "5",
      "titulo": "Nossos Canais",
      "acao": "mostrar_contato",
      "icone": "📱"
    }
  ],
  "dica": "💡 *Dica:* Digite o número da opção ou descreva o que precisa! 😉"
}

✏️ Como personalizar:
Altere titulo para refletir seus serviços
Mude icone para emojis que combinem com sua marca
Ajuste dica para o tom da sua comunicação
Não altere id (1-5) nem acao (a menos que saiba o que está fazendo)
⚙️ config/services.json (Opcional)
Catálogo dos serviços que você oferece. O bot usa isso para:
Mostrar detalhes quando o usuário pergunta
Direcionar para o fluxo de contratação correto

{
  "bot": {
    "ativo": true,
    "nome": "Bot para WhatsApp",
    "icone": "🤖",
    "descricao": "Atendimento 24/7 automático com respostas inteligentes, coleta de leads e integração com seus sistemas.",
    "ideal_para": "Empresas que desejam escalar o atendimento sem aumentar a equipe.",
    "gatilhos": ["bot", "whatsapp", "chatbot", "atendente virtual", "robô"],
    "fluxo_contratacao": "flows/hiring/bot.json"
  },
  "consultoria": {
    "ativo": true,
    "nome": "Consultoria Técnica",
    "icone": "💡",
    "descricao": "Análise de necessidades e planejamento de soluções sob medida para seu negócio.",
    "ideal_para": "Projetos complexos que exigem expertise especializada.",
    "gatilhos": ["consultoria", "assessoria", "planejamento", "arquitetura"],
    "fluxo_contratacao": "flows/hiring/consultoria.json"
  }
}

✏️ Como adicionar um novo serviço:
Copie um bloco existente ("bot": { ... })
Mude a chave para um nome único (ex: "treinamento")
Preencha os campos com seus dados
Adicione palavras-chave em gatilhos para o bot reconhecer
Defina ativo: true para aparecer no menu
💬 config/messages/greetings.json (Opcional)
Mensagens de saudação e boas-vindas. Suporta variações aleatórias para parecer mais natural!

{
  "boas_vindas": [
    "{saudacao}, {nome}! 🌻\n\nSeja muito bem-vindo(a) à *{empresa}*!\n\nSomos especialistas em *{segmento}*...\n\nPara começarmos, me conta: *como você gostaria de ser chamado(a)?* 😊",
    "Oie, {nome}! ✨ Que alegria ter você aqui na *{empresa}*!\n\nTrabalhamos com *{segmento}*...\n\nEu sou o *{bot_nome}* e vou te guiar nessa conversa. Me diz: *qual é o seu nome?* 😄"
  ],
  "menu_principal": "Perfeito, *{nome}*! 😊\n\nComo posso te ajudar hoje?\n\n{menu}\n\n{dica}",
  "pos_fluxo": "😊 Estou à disposição, *{nome}*!\n\nPosso te ajudar com:\n• Acompanhar seu pedido (digite \"protocolo\")\n• Solicitar novo orçamento (digite \"2\")\n\nOu digite *menu* para voltar ao início!"
}

🎲 Como funciona o array de boas-vindas:
O bot escolhe aleatoriamente uma das mensagens a cada novo usuário
Quer só uma mensagem fixa? Transforme o array em string:

"boas_vindas": "Sua mensagem fixa aqui..."

🧩 Placeholders disponíveis:

Placeholder       Substituído por                    Exemplo
{saudacao}        Bom dia / Boa tarde / Boa noite    Boa tarde
{nome}            Nome do usuário                    Lukk
{empresa}         company.empresa.nome               Noir Code Tech
{segmento}        company.empresa.segmento           tecnologia
{bot_nome}        company.bot.nome                   WhataBotz
{menu}            Menu gerado dinamicamente          1️⃣ Serviços...
{dica}            menu.dica                          💡 Dica: Digite o número...

🔄 config/flows/budget.json (Avançado)
Fluxo de coleta de informações para orçamento.

{
  "nome": "Fluxo de Orçamento",
  "passos": [
    {
      "key": "tipo_servico",
      "pergunta": "Perfeito, {nome}! 😊\n\n*Qual tipo de serviço você precisa?*\n\n• 🤖 Bot WhatsApp\n• ⚡ Automação\n\n💡 *Dica:* Seja específico!",
      "validacao": null,
      "proximo": "dor"
    },
    {
      "key": "dor",
      "pergunta": "Entendido! 😊\n\n*Qual é a principal dor que você quer resolver?*",
      "validacao": null,
      "proximo": "resultado"
    }
  ],
  "validacao_contato": {
    "telefone": {
      "pergunta": "Me envie seu *WhatsApp com DDD* para enviarmos o orçamento:",
      "regex": "^\\d{10,11}$",
      "mensagem_erro": "Hmm... número inválido 😅 Pode enviar com DDD?"
    },
    "email": {
      "pergunta": "Agora me passe seu *e-mail*:",
      "regex": "^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$",
      "mensagem_erro": "Esse e-mail parece inválido 😅 Tente novamente."
    }
  }
}

✏️ Como ajustar:
Adicione/remova objetos no array passos para mudar o número de perguntas
Use {nome} e outros placeholders para personalização
Ajuste regex se precisar de validações diferentes
Mantenha a estrutura validacao_contato para coletar telefone/e-mail corretamente
🧪 Teste Suas Configurações
Antes de reiniciar o bot, valide seus JSONs:

# Teste rápido (se criou o arquivo test-config.js)
node test-config.js

# Ou valide online
# → https://jsonlint.com

✅ Se aparecer ✅ Company: Sua Empresa e ✅ Menu itens: 5, está tudo certo!
🔄 Após Editar: Reinicie o Bot
Sempre que alterar qualquer arquivo em config/:

# Se estiver rodando, pare com Ctrl+C
# Depois inicie novamente:
npm start
# ou
node index.js

💡 Dica Pro: Use npm run dev (se configurado) para recarregar automaticamente ao salvar!
🆘 Precisa de Ajuda?
📖 Releia este guia: CONFIG_GUIDE.md
🔍 Valide seus JSONs: jsonlint.com
💬 Fale conosco: noircode@proton.me
🐛 Reporte bugs: GitHub Issues
"Configurar deve ser simples. Conversar, incrível." 💙


---

## 🎁 BÔNUS: Script de Deploy Opcional

Crie `deploy.sh` na raiz para facilitar a instalação do cliente:

```bash
#!/bin/bash
# 🚀 deploy.sh - Instalação rápida do WhataBotz Pro

echo "🤖 WhataBotz Pro - Instalador"
echo "=============================="

# Verifica Node
if ! command -v node &> /dev/null; then
  echo "❌ Node.js não encontrado. Instale em: https://nodejs.org"
  exit 1
fi

# Instala dependências
echo "📦 Instalando dependências..."
npm install --production

# Valida configs
echo "🔍 Validando configurações..."
if [ -f "test-config.js" ]; then
  node test-config.js || echo "⚠️ Atenção: Verifique seus JSONs em config/"
fi

# Instruções finais
echo ""
echo "✅ Instalação concluída!"
echo "📲 Para iniciar: npm start"
echo "📖 Leia CONFIG_GUIDE.md para personalizar"
echo ""
echo "💙 Noir Code Tech - Tecnologia com carinho"

Dê permissão de execução:

chmod +x deploy.sh

