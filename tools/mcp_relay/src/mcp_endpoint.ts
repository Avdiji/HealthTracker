import { JsonRpcId, OFFLINE_TEXT, RPC, json, rpcError, rpcResult } from './errors';

export const MAX_BODY = 1_000_000;

export type Forward = (message: Record<string, unknown>) => Promise<Record<string, unknown> | null | 'offline' | 'timeout'>;

/** Parses the POST body. Returns the JSON-RPC message or an error response. */
export async function readMessage(req: Request): Promise<Record<string, unknown> | Response> {
  const len = Number(req.headers.get('content-length') ?? '0');
  if (len > MAX_BODY) return json(rpcError(null, RPC.invalidRequest, 'Request too large'), 413);
  let body: unknown;
  try {
    const text = await req.text();
    if (text.length > MAX_BODY) return json(rpcError(null, RPC.invalidRequest, 'Request too large'), 413);
    body = JSON.parse(text);
  } catch {
    return json(rpcError(null, RPC.parseError, 'Parse error'), 400);
  }
  if (Array.isArray(body)) return json(rpcError(null, RPC.invalidRequest, 'Batching is not supported'), 400);
  if (!body || typeof body !== 'object') return json(rpcError(null, RPC.invalidRequest, 'Invalid request'), 400);
  return body as Record<string, unknown>;
}

/**
 * Streamable HTTP (stateless, JSON responses only). The phone answers everything;
 * the relay only answers itself when the phone is offline, so Claude gets a clear message.
 */
export async function handleMcp(req: Request, forward: Forward): Promise<Response> {
  if (req.method === 'GET' || req.method === 'DELETE') {
    return new Response('Method Not Allowed', { status: 405, headers: { allow: 'POST' } });
  }
  if (req.method !== 'POST') return new Response('Method Not Allowed', { status: 405, headers: { allow: 'POST' } });

  const msg = await readMessage(req);
  if (msg instanceof Response) return msg;
  const id = (msg.id ?? null) as JsonRpcId;
  const method = typeof msg.method === 'string' ? msg.method : null;
  const isNotificationOrResponse = !('id' in msg) || method === null;

  const answer = await forward(msg);
  if (answer === 'offline' || answer === 'timeout') {
    if (isNotificationOrResponse) return new Response(null, { status: 202 });
    return json(offlineAnswer(id, method, answer));
  }
  if (answer === null || isNotificationOrResponse) return new Response(null, { status: 202 });
  return json(answer);
}

export function offlineAnswer(id: JsonRpcId, method: string | null, why: 'offline' | 'timeout'): Record<string, unknown> {
  const text = why === 'timeout' ? 'HealthTracker did not answer in time. Try again in a moment.' : OFFLINE_TEXT;
  switch (method) {
    case 'ping':
      return rpcResult(id, {});
    case 'tools/call':
      // A tool result (not a protocol error) so Claude can tell the user what to do.
      return rpcResult(id, { content: [{ type: 'text', text }], isError: true });
    default:
      return rpcError(id, why === 'timeout' ? RPC.timeout : RPC.offline, text);
  }
}
