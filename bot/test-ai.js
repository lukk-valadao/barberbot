const aiService = require('./src/services/AIService');
const path = require('path');

// Mock das variáveis de ambiente se necessário (ou use export OPENROUTER_API_KEY=...)
const apiKey = process.env.OPENROUTER_API_KEY;

if (!apiKey || apiKey === 'sua_chave_aqui') {
    console.error('❌ Falha: OPENROUTER_API_KEY não encontrada nas variáveis de ambiente.');
    console.log('Dica: Execute com: OPENROUTER_API_KEY=sua_chave node bot/test-ai.js');
    process.exit(1);
}

const mockParams = {
    message: 'Quem é você e o que você faz?',
    history: [
        { autor: 'cliente', mensagem: 'Olá' },
        { autor: 'bot', mensagem: 'Oi! Como posso ajudar?' }
    ],
    systemPrompt: 'Você é o WhataBotz, o assistente virtual carinhoso da Noir Code Tech.',
    config: {
        model: 'openai/gpt-4o-mini',
        temperature: 0.7
    }
};

async function runTest() {
    console.log('🚀 Iniciando teste de integração com OpenRouter...');
    console.log(`📡 Usando modelo: ${mockParams.config.model}`);
    console.log(`💬 Mensagem de teste: "${mockParams.message}"`);
    
    const startTime = Date.now();
    const response = await aiService.askAI(mockParams);
    const duration = Date.now() - startTime;

    if (response) {
        console.log('\n✅ Sucesso! Resposta da IA:');
        console.log('-----------------------------------');
        console.log(response);
        console.log('-----------------------------------');
        console.log(`⏱️ Tempo de resposta: ${duration}ms`);
    } else {
        console.error('\n❌ Falha: Não foi possível obter resposta da IA. Verifique os logs do serviço.');
    }
}

runTest();
