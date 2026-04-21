const db = require('../bot/src/services/DatabaseService');

async function dumpSettings() {
    try {
        const settings = await db.getSettings();
        console.log(JSON.stringify(settings.menu, null, 2));
        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}

dumpSettings();
