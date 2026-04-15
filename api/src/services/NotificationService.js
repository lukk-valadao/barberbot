// NotificationService.js - Gerencia conexões SSE (Server-Sent Events)
class NotificationService {
    constructor() {
        this.clients = [];
    }

    // Adiciona um novo cliente (aba do dashboard)
    addClient(req, res) {
        res.setHeader('Content-Type', 'text/event-stream');
        res.setHeader('Cache-Control', 'no-cache');
        res.setHeader('Connection', 'keep-alive');
        res.flushHeaders();

        const clientId = Date.now();
        const newClient = {
            id: clientId,
            res
        };

        this.clients.push(newClient);

        // Remove cliente ao desconectar
        req.on('close', () => {
            console.log(`[SSE] Client ${clientId} disconnected`);
            this.clients = this.clients.filter(c => c.id !== clientId);
        });

        console.log(`[SSE] Client ${clientId} connected. Total: ${this.clients.length}`);
        
        // Envia confirmação inicial
        this.sendToClient(newClient, { type: 'CONNECTED', message: 'SSE connection established' });
    }

    // Envia para um cliente específico
    sendToClient(client, data) {
        client.res.write(`data: ${JSON.stringify(data)}\n\n`);
    }

    // Envia para TODOS os clientes conectados
    broadcast(data) {
        this.clients.forEach(client => {
            try {
                this.sendToClient(client, data);
            } catch (err) {
                console.error('[SSE] Error sending to client:', err);
            }
        });
    }
}

module.exports = new NotificationService();
