// Salas do "Jogar junto": repassa as mensagens entre os dois celulares quando a ligação direta falha.
import { DurableObject } from 'cloudflare:workers';
const SITE = 'https://ericfr1tzenvalle.github.io';
const MAXIMO = 65536;      // tamanho de uma mensagem
const POR_SEGUNDO = 120;   // o jogo manda ~15 a 40
const RAJADA = 900;        // depois de uma engasgada chega tudo junto

export default {
  async fetch(req, env) {
    const url = new URL(req.url);
    if (url.pathname === '/') return new Response('salas ok');
    const m = url.pathname.match(/^\/sala\/([A-Za-z0-9]{3,12})$/);
    if (!m) return new Response('não achei', { status: 404 });
    if (req.headers.get('Upgrade') !== 'websocket') return new Response('precisa de websocket', { status: 426 });
    if (req.headers.get('Origin') !== SITE) return new Response('origem não permitida', { status: 403 });
    return env.SALA.getByName(m[1].toUpperCase()).fetch(req);
  },
};

export class Sala extends DurableObject {
  ritmo = new WeakMap();

  async fetch(req) {
    const url = new URL(req.url), papel = url.searchParams.get('papel') === 'dono' ? 'dono' : 'convidado';
    const id = (url.searchParams.get('id') || '').slice(0, 24);
    const [cliente, servidor] = Object.values(new WebSocketPair());
    const todos = this.ctx.getWebSockets().filter(w => w.readyState === 1);
    const mesmo = todos.find(w => w.deserializeAttachment().papel === papel);
    const outro = todos.find(w => w.deserializeAttachment().papel !== papel);
    const recusa = motivo => { servidor.accept(); servidor.close(4000, motivo); return new Response(null, { status: 101, webSocket: cliente }); };
    if (mesmo && mesmo.deserializeAttachment().id !== id) return recusa(papel === 'dono' ? 'em-uso' : 'cheia');
    if (papel === 'convidado' && !outro) return recusa('sem-sala');
    if (mesmo) { mesmo.serializeAttachment({ papel, id, velho: true }); mesmo.close(4001, 'trocou'); } // voltou depois de cair
    this.ctx.acceptWebSocket(servidor);
    servidor.serializeAttachment({ papel, id });
    if (outro) { outro.send('~par'); servidor.send('~par'); }
    return new Response(null, { status: 101, webSocket: cliente });
  }

  par(ws) {
    const eu = ws.deserializeAttachment().papel;
    return this.ctx.getWebSockets().find(w => w !== ws && w.readyState === 1 && w.deserializeAttachment().papel !== eu);
  }

  webSocketMessage(ws, dado) {
    if (typeof dado !== 'string' || dado.length > MAXIMO) return ws.close(1009, 'grande');
    const agora = Date.now(), r = this.ritmo.get(ws) || { t: agora, n: RAJADA };
    r.n = Math.min(RAJADA, r.n + (agora - r.t) * POR_SEGUNDO / 1000) - 1; r.t = agora; this.ritmo.set(ws, r);
    if (r.n < 0) return ws.close(1008, 'rapido');
    this.par(ws)?.send(dado);
  }

  webSocketClose(ws, codigo) {
    try { ws.close(1000); } catch (e) {}
    if (!ws.deserializeAttachment().velho) this.par(ws)?.send('~saiu');
  }
}
