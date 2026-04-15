// Mock do MessageHandler simplificado para teste de sanidade
class MockMessageHandler {
  constructor(configs) {
    this.configs = configs;
    this._defaultConversacional = {
      saudacoes: ['oi', 'ola'],
      despedidas: ['tchau'],
      agradecimentos: ['obrigado'],
      confirmacoes: ['ok'],
      atencao: ['hey'],
      meta: ['robo']
    };
  }

  _normalizar(txt) { return txt.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[^\w\s]/g, ' ').trim(); }

  _getConversationalDict() {
    const config = this.configs.messages?.conversational || {};
    return {
      saudacoes: Array.isArray(config.saudacoes_triggers) ? config.saudacoes_triggers : this._defaultConversacional.saudacoes,
      despedidas: Array.isArray(config.despedidas_triggers) ? config.despedidas_triggers : this._defaultConversacional.despedidas,
      agradecimentos: Array.isArray(config.agradecimentos_triggers) ? config.agradecimentos_triggers : this._defaultConversacional.agradecimentos,
      confirmacoes: Array.isArray(config.confirmacoes_triggers) ? config.confirmacoes_triggers : this._defaultConversacional.confirmacoes,
      atencao: Array.isArray(config.atencao_triggers) ? config.atencao_triggers : this._defaultConversacional.atencao,
      meta: Array.isArray(config.meta_triggers) ? config.meta_triggers : this._defaultConversacional.meta
    };
  }

  testMatch(texto, categoria) {
    const dict = this._getConversationalDict();
    const t = this._normalizar(texto);
    const list = dict[categoria];
    return list.some(p => {
      const regex = new RegExp(`\\b${this._normalizar(p)}\\b`, 'i');
      return regex.test(t);
    });
  }
}

// Configurações simuladas como viriam do Banco de Dados
const mockConfigs = {
  messages: {
    conversational: {
      saudacoes_triggers: ['salve', 'hola', 'hi'],
      despedidas_triggers: ['fui', 'hasta luego'],
      agradecimentos_triggers: ['gracias', 'vlw'],
    }
  }
};

const handler = new MockMessageHandler(mockConfigs);

const testCases = [
  { input: 'Hola mestre', cat: 'saudacoes', expected: true },
  { input: 'salve mano', cat: 'saudacoes', expected: true },
  { input: 'hi there', cat: 'saudacoes', expected: true },
  { input: 'hasta luego!', cat: 'despedidas', expected: true },
  { input: 'vlw dms', cat: 'agradecimentos', expected: true },
  { input: 'oi', cat: 'saudacoes', expected: false }, // 'oi' está no default, mas o mockConfig tem lista própria que substitui
  { input: 'robo?', cat: 'meta', expected: true } // 'robo' vem do default pois meta_triggers não está no mockConfigs
];

console.log('--- TESTE DE DICIONÁRIO DINÂMICO ---');
testCases.forEach(c => {
  const result = handler.testMatch(c.input, c.cat);
  console.log(`Input: "${c.input}" (${c.cat}) -> Result: ${result === c.expected ? '✅' : '❌'}`);
});
