import { describe, expect, it } from 'vitest';
import { constantTimeEqual, deviceSecret, isValidDeviceId, parseConnectorPath, randomId, verifyDevice } from '../src/auth';

describe('auth', () => {
  const secret = 'a-long-relay-secret-for-tests';

  it('derives a stable secret per device and verifies it', async () => {
    const id = randomId(16);
    expect(isValidDeviceId(id)).toBe(true);
    const s = await deviceSecret(secret, id);
    expect(await deviceSecret(secret, id)).toBe(s);
    expect(await verifyDevice(secret, id, s)).toBe(true);
    expect(await verifyDevice(secret, id, s + 'x')).toBe(false);
    expect(await verifyDevice('another-relay-secret-123', id, s)).toBe(false);
    expect(await verifyDevice(secret, id, null)).toBe(false);
  });

  it('compares in constant time', () => {
    expect(constantTimeEqual('abc', 'abc')).toBe(true);
    expect(constantTimeEqual('abc', 'abd')).toBe(false);
    expect(constantTimeEqual('abc', 'abcd')).toBe(false);
  });

  it('parses connector paths', () => {
    const id = 'AbCdEfGhIjKlMnOpQrSt12';
    const token = 'tok_TOKEN-1234567890abcd';
    expect(parseConnectorPath(`/mcp/${id}.${token}`)).toEqual([id, token]);
    expect(parseConnectorPath(`/mcp/${id}`)).toBeNull();
    expect(parseConnectorPath(`/mcp/${id}.short`)).toBeNull();
    expect(parseConnectorPath('/mcp/../etc.passwdpasswdpasswd')).toBeNull();
  });
});
