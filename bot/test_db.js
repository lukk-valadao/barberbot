const { Pool } = require('pg');
const pool = new Pool({
    user: process.env.DB_USER || 'whatabotz',
    host: process.env.DB_HOST || 'localhost',
    database: process.env.DB_NAME || 'whatabotz_data',
    password: process.env.DB_PASSWORD || 'WBotz#Secure!2026',
    port: process.env.DB_PORT || 5432,
});

async function run() {
    try {
        const res = await pool.query("SELECT value FROM settings WHERE category = 'menu' AND key = 'principal'");
        console.log(JSON.stringify(res.rows[0].value, null, 2));
    } catch (e) {
        console.error(e);
    } finally {
        pool.end();
    }
}
run();
