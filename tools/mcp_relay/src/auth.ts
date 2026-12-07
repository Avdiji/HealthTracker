/** Stateless device auth: device_secret = base64url(HMAC-SHA256(RELAY_SECRET, device_id)). */

const enc = new TextEncoder();

export function base64url(bytes: ArrayBuffer | Uint8Array): string {
  const b = bytes instanceof Uint8Array ? bytes : new Uint8Array(bytes);
  let s = '';
  for (const x of b) s += String.fromCharCode(x);
  return btoa(s).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

export function randomId(bytes = 16): string {
  return base64url(crypto.getRandomValues(new Uint8Array(bytes)));
}

/** Device ids are base64url, 16 – 64 chars. */
export function isValidDeviceId(id: string): boolean {
  return /^[A-Za-z0-9_-]{16,64}$/.test(id);
}

export async function deviceSecret(relaySecret: string, deviceId: string): Promise<string> {
  const key = await crypto.subtle.importKey('raw', enc.encode(relaySecret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return base64url(await crypto.subtle.sign('HMAC', key, enc.encode(deviceId)));
}

export function constantTimeEqual(a: string, b: string): boolean {
  const x = enc.encode(a);
  const y = enc.encode(b);
  let diff = x.length ^ y.length;
  for (let i = 0; i < Math.max(x.length, y.length); i++) diff |= (x[i] ?? 0) ^ (y[i] ?? 0);
  return diff === 0;
}

export async function verifyDevice(relaySecret: string, deviceId: string, presented: string | null): Promise<boolean> {
  if (!presented || !isValidDeviceId(deviceId)) return false;
  return constantTimeEqual(await deviceSecret(relaySecret, deviceId), presented);
}

/** "/mcp/<deviceId>.<token>" → [deviceId, token] */
export function parseConnectorPath(path: string): [string, string] | null {
  const m = /^\/mcp\/([A-Za-z0-9_-]{16,64})\.([A-Za-z0-9_-]{16,128})\/?$/.exec(path);
  return m ? [m[1], m[2]] : null;
}
