/** JSON-RPC helpers and error codes used by the relay. */
export const RPC = {
  parseError: -32700,
  invalidRequest: -32600,
  methodNotFound: -32601,
  offline: -32001,
  timeout: -32002,
} as const;

export type JsonRpcId = string | number | null;

export function rpcError(id: JsonRpcId, code: number, message: string): Record<string, unknown> {
  return { jsonrpc: '2.0', id, error: { code, message } };
}

export function rpcResult(id: JsonRpcId, result: unknown): Record<string, unknown> {
  return { jsonrpc: '2.0', id, result };
}

export function json(body: unknown, status = 200, headers: Record<string, string> = {}): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store', ...headers },
  });
}

export const OFFLINE_TEXT =
  'HealthTracker is offline: the phone is not connected to the relay. ' +
  'Ask the user to open the HealthTracker app (or set Claude → "Always" in the app) and try again.';
