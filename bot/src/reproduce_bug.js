const MessageHandler = require('./handlers/messageHandler');
const db = require('./services/DatabaseService');

async function test() {
    console.log('--- Simulação de Bug: Saudação e Área do Cliente ---');
    
    const mockConfigs = {
        menu: { principal: [{ id: 7, acao: 'area_cliente', titulo: 'Área do Cliente' }] },
        messages: {
            greetings: { 
                boas_vindas: ["Olá! BarbaBot em ação. Digite menu para opções!"],
                pedido_nome: "Como posso te chamar?" 
            }
        }
    };
    
    const mockLoader = { loadAll: () => Promise.resolve(mockConfigs) };
    const handler = new MessageHandler(mockLoader, mockConfigs);
    
    const client = {
        getChatById: () => Promise.resolve({ sendStateTyping: () => Promise.resolve() }),
        sendMessage: (to, msg) => console.log(`\n[BOT -> ${to}]:\n${msg}`)
    };

    const testPhone = '5511777777777@c.us';
    const createMsg = (body) => ({ from: testPhone, body, timestamp: Date.now() });

    try {
        // 1. Bug da Saudação: Enviar "Oi" e depois "menu"
        console.log('\n--- Testando fluxo de saudação para novo usuário ---');
        await db.pool.query('DELETE FROM sessions WHERE phone_id = $1', [testPhone]);
        await db.pool.query('DELETE FROM customers WHERE phone_id = $1', [testPhone]);
        
        console.log('\n[USER]: Oi');
        await handler.process(createMsg('Oi'), client);
        await new Promise(r => setTimeout(r, 12000)); // Espera delay

        console.log('\n[USER]: menu');
        await handler.process(createMsg('menu'), client);
        await new Promise(r => setTimeout(r, 12000));

        // 2. Bug da Área do Cliente: Transição de estado errada
        console.log('\n--- Testando vazamento de estado na Área do Cliente ---');
        console.log('\n[USER]: 7');
        await handler.process(createMsg('7'), client);
        await new Promise(r => setTimeout(r, 12000));

        console.log('\n[USER]: 1 (Meus Dados)');
        await handler.process(createMsg('1'), client);
        await new Promise(r => setTimeout(r, 12000));

        console.log('\n[USER]: 2 (Esperado: Agendamentos, Real: Edit Phone)');
        await handler.process(createMsg('2'), client);
        await new Promise(r => setTimeout(r, 12000));

    } catch (e) { console.error(e); } finally { process.exit(); }
}

test();
