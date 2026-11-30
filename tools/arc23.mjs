// Minimal MCP client for the local ARC-1 (2023) HTTP server.
// Usage: node arc23.mjs <ToolName> '<json-args>'        e.g. node arc23.mjs SAPRead '{"type":"CLAS","name":"ZCL_X","method":"*"}'
//        node arc23.mjs <ToolName> @file.json           (args from file; useful for large sources)
//        node arc23.mjs --list                          (tool names)
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const URL = process.env.ARC23_URL || 'http://127.0.0.1:2323/mcp';
const SID_FILE = path.join(os.tmpdir(), 'arc23.session');

async function post(body, sid) {
  const headers = { 'content-type': 'application/json', accept: 'application/json, text/event-stream' };
  if (sid) headers['mcp-session-id'] = sid;
  const res = await fetch(URL, { method: 'POST', headers, body: JSON.stringify(body) });
  const text = await res.text();
  const newSid = res.headers.get('mcp-session-id');
  let msg = null;
  if ((res.headers.get('content-type') || '').includes('text/event-stream')) {
    for (const line of text.split(/\r?\n/)) if (line.startsWith('data:')) { try { const m = JSON.parse(line.slice(5)); if (m.id === body.id) msg = m; } catch {} }
  } else if (text) { try { msg = JSON.parse(text); } catch { msg = { raw: text }; } }
  return { status: res.status, sid: newSid, msg };
}

async function session(force) {
  if (!force && fs.existsSync(SID_FILE)) return fs.readFileSync(SID_FILE, 'utf8').trim();
  const r = await post({ jsonrpc: '2.0', id: 1, method: 'initialize', params: { protocolVersion: '2025-03-26', capabilities: {}, clientInfo: { name: 'arc23-cli', version: '1' } } });
  if (!r.msg?.result) throw new Error('initialize failed: ' + JSON.stringify(r.msg));
  if (!r.sid) { fs.writeFileSync(SID_FILE, ''); return ''; } // stateless server
  await fetch(URL, { method: 'POST', headers: { 'content-type': 'application/json', accept: 'application/json, text/event-stream', 'mcp-session-id': r.sid }, body: JSON.stringify({ jsonrpc: '2.0', method: 'notifications/initialized' }) });
  fs.writeFileSync(SID_FILE, r.sid);
  return r.sid;
}

async function call(method, params) {
  let sid = await session(false);
  let r = await post({ jsonrpc: '2.0', id: 2, method, params }, sid);
  if (r.status === 404 || r.status === 400 && /session/i.test(JSON.stringify(r.msg))) { sid = await session(true); r = await post({ jsonrpc: '2.0', id: 2, method, params }, sid); }
  return r.msg;
}

const [, , tool, argRaw] = process.argv;
if (!tool) { console.error('usage: node arc23.mjs <Tool> <json|@file>'); process.exit(2); }
if (tool === '--list') { const m = await call('tools/list', {}); console.log((m.result?.tools || []).map(t => t.name).join('\n')); process.exit(0); }
let args = {};
if (argRaw) args = JSON.parse(argRaw.startsWith('@') ? fs.readFileSync(argRaw.slice(1), 'utf8') : argRaw);
const m = await call('tools/call', { name: tool, arguments: args });
if (m?.error) { console.log('ERROR ' + JSON.stringify(m.error)); process.exit(1); }
const content = m?.result?.content || [];
for (const c of content) console.log(c.type === 'text' ? c.text : JSON.stringify(c));
if (m?.result?.isError) process.exit(1);
