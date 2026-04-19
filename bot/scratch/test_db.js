const { Pool } = require('pg');
const pool = new Pool({
  user: 'whatabotz',
  host: 'db',
  database: 'whatabotz_data',
  password: 'WBotz#Secure!2026',
  port: 5432,
});

pool.query("SELECT * FROM settings WHERE category='messages'", (err, res) => {
  if (err) console.error(err.message);
  else {
    const greetings = res.rows.find(r => r.key === 'greetings');
    if (greetings) {
       console.log('BOAS VINDAS:', greetings.value.boas_vindas);
       console.log('PEDIDO NOME:', greetings.value.pedido_nome);
    } else {
       console.log('No greetings found in DB');
    }
  }
  pool.end();
});
