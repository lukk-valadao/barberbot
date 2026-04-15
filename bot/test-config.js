// test-config.js
const ConfigLoader = require('./src/core/loader');

(async () => {
  const loader = new ConfigLoader();

  console.log('🔍 Testando carregamento...');

  const company = await loader.load('company');
  console.log('✅ Company:', company?.empresa?.nome);

  const menu = await loader.load('menu');
  console.log('✅ Menu itens:', menu?.principal?.length);

  // Testar renderização
  const template = "Olá, {nome}! Bem-vindo à {empresa.nome}!";
  const result = loader.render(template, {
    nome: 'Shadows',
    empresa: { nome: 'Noir Code Tech' }
  });
  console.log('🎨 Render:', result);

})();
