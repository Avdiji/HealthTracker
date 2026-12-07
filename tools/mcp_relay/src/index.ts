import { deviceSecret, isValidDeviceId, parseConnectorPath, randomId, verifyDevice } from './auth';
import { DeviceSession } from './device_session';
import { json } from './errors';
import { handleMcp } from './mcp_endpoint';

export { DeviceSession };

export interface Env {
  DEVICE: DurableObjectNamespace<DeviceSession>;
  RELAY_SECRET: string;
  PAIR_KEY?: string;
}

const VERSION = '0.1.0';

export default {
  async fetch(req: Request, env: Env): Promise<Response> {
    const url = new URL(req.url);
    const path = url.pathname;

    if (!env.RELAY_SECRET || env.RELAY_SECRET.length < 16) {
      return json({ error: 'RELAY_SECRET is not set (at least 16 characters).' }, 500);
    }

    // Health check used by the app's setup wizard.
    if (path === '/health' || path === '/') {
      return json({ service: 'healthtracker-relay', version: VERSION, pair_key_required: !!env.PAIR_KEY });
    }

    // Pairing: a new device id and its derived secret. Nothing is stored.
    if (path === '/pair') {
      if (req.method !== 'POST') return new Response('Method Not Allowed', { status: 405 });
      if (env.PAIR_KEY && req.headers.get('x-pair-key') !== env.PAIR_KEY) return json({ error: 'pair key required' }, 401);
      const id = randomId(16);
      return json({ device_id: id, device_secret: await deviceSecret(env.RELAY_SECRET, id) });
    }

    // Phone ↔ relay WebSocket.
    const dev = /^\/device\/([A-Za-z0-9_-]+)$/.exec(path);
    if (dev) {
      if (req.headers.get('upgrade')?.toLowerCase() !== 'websocket') return new Response('Expected WebSocket', { status: 426 });
      const id = dev[1];
      const auth = req.headers.get('authorization')?.replace(/^Bearer\s+/i, '') ?? null;
      if (!(await verifyDevice(env.RELAY_SECRET, id, auth))) return rejectSocket();
      const stub = env.DEVICE.get(env.DEVICE.idFromName(id));
      return stub.fetch(new Request('https://do/connect', { headers: req.headers }));
    }

    // Claude → relay → phone. The phone checks the connector token itself.
    const conn = parseConnectorPath(path);
    if (conn) {
      const [id, token] = conn;
      if (!isValidDeviceId(id)) return new Response('Not found', { status: 404 });
      const stub = env.DEVICE.get(env.DEVICE.idFromName(id));
      return handleMcp(req, async (message) => {
        const r = await stub.fetch('https://do/forward', { method: 'POST', body: JSON.stringify({ token, message }) });
        const out = (await r.json()) as { status: 'ok' | 'offline' | 'timeout'; message?: Record<string, unknown> | null };
        return out.status === 'ok' ? (out.message ?? null) : out.status;
      });
    }

    return new Response('Not found', { status: 404 });
  },
} satisfies ExportedHandler<Env>;

/** Accepts the socket and closes it with 4401 so the app can tell "rejected" from "network error". */
function rejectSocket(): Response {
  const pair = new WebSocketPair();
  const [client, server] = Object.values(pair);
  server.accept();
  server.close(4401, 'unauthorized');
  return new Response(null, { status: 101, webSocket: client });
}
