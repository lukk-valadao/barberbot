const MessageHandler = require('./handlers/messageHandler');
const db = require('./services/DatabaseService');

async function test() {
    console.log('--- Verificação Final: Estado da Área do Cliente (Identificado mas não Cadastrado) ---');
    
    const mockConfigs = {
        menu: { principal: [{ id: 7, acao: 'area_cliente', titulo: 'Área do Cliente' }] },
        messages: {
            greetings: { 
                boas_vindas: ["Olá! BarbaBot..."],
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

    const testPhone = '5511666666666@c.us';
    const createMsg = (body) => ({ from: testPhone, body, timestamp: Date.now() });

    try {
        await db.pool.query('DELETE FROM sessions WHERE phone_id = $1', [testPhone]);
        await db.pool.query('DELETE FROM customers WHERE phone_id = $1', [testPhone]);

        // 1. Identificar com nome "João"
        console.log('\n[USER]: Oi');
        await handler.process(createMsg('Oi'), client);
        await new Promise(r => setTimeout(r, 12000));

        console.log('\n[USER]: João');
        await handler.process(createMsg('João'), client);
        await new Promise(r => setTimeout(r, 12000));

        // 2. Entrar na Área do Cliente
        console.log('\n[USER]: 7 (Área do Cliente)');
        await handler.process(createMsg('7'), client);
        await new Promise(r => setTimeout(r, 12000));

        // 3. Ver Meus Dados (Deve falhar mas não vazar estado)
        console.log('\n[USER]: 1 (Meus Dados)');
        await handler.process(createMsg('1'), client);
        await new Promise(r => setTimeout(r, 12000));

        // 4. Ver Meus Agendamentos (Deve funcionar ou mostrar lista vazia, NO "Alterar WhatsApp")
        console.log('\n[USER]: 2 (Meus Agendamentos)');
        await handler.process(createMsg('2'), client);
        await new Promise(r => setTimeout(r, 12000));

    } catch (e) { console.error(e); } finally { process.exit(); }
}

test();
