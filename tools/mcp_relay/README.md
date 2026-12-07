# HealthTracker MCP relay

A tiny Cloudflare Worker that gives Claude a public HTTPS address for the MCP server inside the
HealthTracker app. It runs in **your own** Cloudflare account, keeps **no data** and has no database.

```
Claude ──HTTPS POST──▶ relay /mcp/<device>.<token> ──WebSocket──▶ phone (MCP server, checks the token)
```

- The phone keeps an outgoing WebSocket open (`/device/<device_id>`, `Authorization: Bearer <device_secret>`).
- `device_secret = HMAC-SHA256(RELAY_SECRET, device_id)`, so the relay can verify phones without storing anything.
- The **connector token** is checked on the phone. Rotating it in the app revokes the old connector URL at once.
- A Durable Object per phone holds the socket in memory and forwards requests. It stores nothing.
- When the phone is offline, tool calls get a readable "HealthTracker is offline …" result.

## Deploy

[![Deploy to Cloudflare](https://deploy.workers.cloudflare.com/button)](https://deploy.workers.cloudflare.com/?url=https://github.com/Avdiji/HealthTracker/tree/main/tools/mcp_relay)

Or from this folder:

```sh
npm install
npx wrangler login
npx wrangler secret put RELAY_SECRET   # any long random string, e.g. `openssl rand -base64 32`
npx wrangler secret put PAIR_KEY       # optional: required to pair a phone
npx wrangler deploy
```

Copy the `https://health-relay.<you>.workers.dev` URL into the app: **Me → Claude → Set up**.

Changing `RELAY_SECRET` unpairs every phone.

## Endpoints

| Path | Method | Purpose |
|---|---|---|
| `/health` | GET | `{"service":"healthtracker-relay"}` – used by the setup wizard |
| `/pair` | POST | Returns `{device_id, device_secret}`; needs `X-Pair-Key` if `PAIR_KEY` is set |
| `/device/<device_id>` | WebSocket | Phone connection. Closed with `4401` if the secret is wrong |
| `/mcp/<device_id>.<token>` | POST | MCP Streamable HTTP (JSON responses, stateless). `GET` → 405 |

### Wire format (relay ↔ phone)

```jsonc
// relay → phone
{"type":"mcp","rid":"…","token":"<connector token>","message":{ /* JSON-RPC */ }}
// phone → relay (message is null for notifications)
{"type":"mcp_result","rid":"…","message":{ /* JSON-RPC */ }}
// heartbeat, answered without waking the Durable Object
{"type":"ping"} → {"type":"pong"}
```

## Develop

```sh
npm test          # vitest: auth + MCP endpoint
npm run typecheck
npx wrangler dev
```
