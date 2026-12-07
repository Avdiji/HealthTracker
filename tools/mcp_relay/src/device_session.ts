import { DurableObject } from 'cloudflare:workers';
import { randomId } from './auth';
import type { Env } from './index';

const PHONE_TIMEOUT_MS = 30_000;

interface Pending {
  resolve: (m: Record<string, unknown> | null | 'timeout') => void;
  timer: ReturnType<typeof setTimeout>;
}

/**
 * One instance per paired phone. Holds the phone's WebSocket in memory only and forwards
 * MCP requests to it. Stores nothing. Uses WebSocket hibernation, so an idle connection costs nothing.
 */
export class DeviceSession extends DurableObject<Env> {
  private pending = new Map<string, Pending>();

  constructor(ctx: DurableObjectState, env: Env) {
    super(ctx, env);
    // Heartbeats are answered without waking the object.
    ctx.setWebSocketAutoResponse(new WebSocketRequestResponsePair('{"type":"ping"}', '{"type":"pong"}'));
  }

  /** Called by the Worker after it verified the device secret. */
  async fetch(req: Request): Promise<Response> {
    const url = new URL(req.url);
    if (url.pathname === '/connect') return this.openSocket();
    if (url.pathname === '/forward') return this.forward(req);
    return new Response('Not found', { status: 404 });
  }

  private openSocket(): Response {
    // Only one phone connection per device: the newest wins.
    for (const old of this.ctx.getWebSockets()) {
      try {
        old.close(4000, 'replaced by a newer connection');
      } catch {
        /* already closed */
      }
    }
    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);
    this.ctx.acceptWebSocket(server);
    server.send(JSON.stringify({ type: 'hello' }));
    return new Response(null, { status: 101, webSocket: client });
  }

  private async forward(req: Request): Promise<Response> {
    const { token, message } = (await req.json()) as { token: string; message: Record<string, unknown> };
    const ws = this.ctx.getWebSockets()[0];
    if (!ws) return Response.json({ status: 'offline' });
    const rid = randomId(12);
    const result = await new Promise<Record<string, unknown> | null | 'timeout'>((resolve) => {
      const timer = setTimeout(() => {
        this.pending.delete(rid);
        resolve('timeout');
      }, PHONE_TIMEOUT_MS);
      this.pending.set(rid, { resolve, timer });
      try {
        ws.send(JSON.stringify({ type: 'mcp', rid, token, message }));
      } catch {
        clearTimeout(timer);
        this.pending.delete(rid);
        resolve('timeout');
      }
    });
    if (result === 'timeout') return Response.json({ status: 'timeout' });
    return Response.json({ status: 'ok', message: result });
  }

  async webSocketMessage(_ws: WebSocket, data: string | ArrayBuffer): Promise<void> {
    if (typeof data !== 'string' || data.length > 5_000_000) return;
    let msg: { type?: string; rid?: string; message?: Record<string, unknown> | null };
    try {
      msg = JSON.parse(data);
    } catch {
      return;
    }
    if (msg.type !== 'mcp_result' || typeof msg.rid !== 'string') return;
    const p = this.pending.get(msg.rid);
    if (!p) return;
    clearTimeout(p.timer);
    this.pending.delete(msg.rid);
    p.resolve(msg.message ?? null);
  }

  async webSocketClose(ws: WebSocket, code: number): Promise<void> {
    try {
      ws.close(code === 1005 ? 1000 : code, 'closed');
    } catch {
      /* already closed */
    }
  }
}
