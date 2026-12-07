import { describe, expect, it } from 'vitest';
import { handleMcp } from '../src/mcp_endpoint';

const post = (body: unknown) =>
  new Request('https://relay/mcp/x.y', { method: 'POST', body: JSON.stringify(body), headers: { 'content-type': 'application/json' } });

describe('MCP endpoint', () => {
  it('forwards requests and returns the phone answer', async () => {
    const r = await handleMcp(post({ jsonrpc: '2.0', id: 1, method: 'tools/list' }), async (m) => ({ jsonrpc: '2.0', id: m.id, result: { tools: [] } }));
    expect(r.status).toBe(200);
    expect(await r.json()).toEqual({ jsonrpc: '2.0', id: 1, result: { tools: [] } });
  });

  it('answers 202 for notifications', async () => {
    const r = await handleMcp(post({ jsonrpc: '2.0', method: 'notifications/initialized' }), async () => null);
    expect(r.status).toBe(202);
  });

  it('turns an offline phone into a readable tool error', async () => {
    const r = await handleMcp(post({ jsonrpc: '2.0', id: 7, method: 'tools/call', params: { name: 'get_profile' } }), async () => 'offline');
    const body = (await r.json()) as { result: { isError: boolean; content: { text: string }[] } };
    expect(body.result.isError).toBe(true);
    expect(body.result.content[0].text).toMatch(/offline/);
  });

  it('rejects GET, batches and bad JSON', async () => {
    expect((await handleMcp(new Request('https://relay/mcp/x.y'), async () => null)).status).toBe(405);
    expect((await handleMcp(post([{ jsonrpc: '2.0', id: 1, method: 'ping' }]), async () => null)).status).toBe(400);
    const bad = new Request('https://relay/mcp/x.y', { method: 'POST', body: '{nope' });
    expect((await handleMcp(bad, async () => null)).status).toBe(400);
  });
});
