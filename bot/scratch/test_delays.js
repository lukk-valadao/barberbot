
const messages = [
  { name: 'Curta (Oi)', text: 'Oi!' },
  { name: 'Média (Dúvida)', text: 'Gostaria de saber o preço do corte degrade por favor.' },
  { name: 'Longa (Menu)', text: 'Olá! Seja bem-vindo à nossa barbearia. Temos diversos serviços como Corte (R$ 45), Barba (R$ 30), Sobrancelha (R$ 15) e também combo de Corte + Barba (R$ 65). Como posso te ajudar hoje?' }
];

async function simulateThinkingAndTyping(message) {
  const len = message.length;
  
  // FASE 1: PENSAMENTO (Silencioso)
  const thinkMin = 5000;
  const thinkMax = 10000;
  
  // FASE 2: DIGITAÇÃO (Nova lógica)
  const typingBase = 4500; // Aumentado em 2s
  const perChar = 25;
  const variationRange = 0.3; // +/- 15%
  
  console.log(`\n--- Testando: "${message.substring(0, 30)}..." (${len} chars) ---`);
  
  let totalEndToEnd = 0;
  for (let i = 0; i < 5; i++) {
    // Simula Thinking
    const thinkTime = Math.floor(Math.random() * (thinkMax - thinkMin + 1)) + thinkMin;
    
    // Simula Typing
    const variation = (Math.random() * variationRange) - (variationRange / 2);
    let typingDuration = (typingBase + (len * perChar)) * (1 + variation);
    const typingDelay = Math.min(Math.max(typingDuration, 5000), 10000); // Novos limites 5-10s
    
    const endToEnd = thinkTime + typingDelay;
    totalEndToEnd += endToEnd;
    
    console.log(`  Tentativa ${i+1}:`);
    console.log(`    - Pensando: ${(thinkTime / 1000).toFixed(2)}s`);
    console.log(`    - Digitando: ${(typingDelay / 1000).toFixed(2)}s`);
    console.log(`    => TOTAL: ${(endToEnd / 1000).toFixed(2)}s`);
  }
  
  const avg = (totalEndToEnd / 5 / 1000).toFixed(2);
  console.log(`  >> MÉDIA FINAL END-TO-END: ${avg}s`);
}

async function runTests() {
  console.log('--- INICIANDO SIMULAÇÃO FASE 2: LEITURA + DIGITAÇÃO EXTENDIDA ---');
  for (const m of messages) {
    await simulateThinkingAndTyping(m.text);
  }
  console.log('\n--- FIM DOS TESTES ---');
}

runTests();
