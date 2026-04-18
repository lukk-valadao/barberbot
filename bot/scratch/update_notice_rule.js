
const db = require('../src/services/DatabaseService');

async function updateNoticeRule() {
  try {
    const configs = await db.getSettings();
    const bookingRules = configs.company?.booking_rules || {};
    
    console.log('--- ATUALIZANDO REGRA DE ANTECEDÊNCIA ---');
    console.log('Valor atual:', bookingRules.min_notice_hours);
    
    bookingRules.min_notice_hours = 0.5;
    
    const query = `
      UPDATE settings 
      SET value = $1, updated_at = CURRENT_TIMESTAMP 
      WHERE category = 'company' AND key = 'booking_rules'
    `;
    
    await db.pool.query(query, [JSON.stringify(bookingRules)]);
    
    console.log('✅ Regra atualizada para 0.5 (30 minutos).');
    process.exit(0);
  } catch (err) {
    console.error('❌ Erro ao atualizar regra:', err.message);
    process.exit(1);
  }
}

updateNoticeRule();
