// The Worker on this computer, with node:sqlite standing in for D1 and plain objects for Durable Objects and WebSockets: `node server/local.mjs [port] [file]`. Only for tests.
import http from "node:http"; import fs from "node:fs"; import path from "node:path"; import { createHash } from "node:crypto"; import { DatabaseSync } from "node:sqlite"; import { pathToFileURL } from "node:url";
const dir = import.meta.dirname;
export function d1(file = ":memory:") {
  const db = new DatabaseSync(file); db.exec(fs.readFileSync(path.join(dir, "schema.sql"), "utf8"));
  const exec = (s) => { const q = db.prepare(s.sql), rows = q.columns().length ? q.all(...s.args) : null, c = rows ? 0 : Number(q.run(...s.args).changes); return { results: (rows || []).map((r) => ({ ...r })), success: true, meta: { changes: rows ? rows.length : c } }; };
  const st = (sql, args = []) => ({ sql, args, bind: (...a) => st(sql, a), all: async () => exec({ sql, args }), run: async () => exec({ sql, args }), first: async () => exec({ sql, args }).results[0] ?? null });
  return { raw: db, prepare: (sql) => st(sql), batch: async (a) => { db.exec("BEGIN"); try { const r = a.map(exec); db.exec("COMMIT"); return r; } catch (e) { db.exec("ROLLBACK"); throw e; } } };
}
// two ends of a WebSocket. What one end sends the other one gets in `got`, or in onmessage
class End { constructor() { this.got = []; this.open = true; } send(m) { if (!this.open) throw new Error("closed"); const o = this.peer; if (o.onmessage) o.onmessage(m); else o.got.push(m); } close(code = 1000, why = "") { if (!this.open) return; this.open = false; const o = this.peer; if (o.open) { o.open = false; o.code = code; o.onclose?.(code, why); } } serializeAttachment(v) { this.att = JSON.stringify(v); } deserializeAttachment() { return this.att === undefined ? null : JSON.parse(this.att); } }
globalThis.WebSocketPair = class { constructor() { this[0] = new End(); this[1] = new End(); this[0].peer = this[1]; this[1].peer = this[0]; } };
globalThis.WebSocketRequestResponsePair = class { constructor(a, b) { this.a = a; this.b = b; } };
const Plain = globalThis.Response; globalThis.Response = class extends Plain { constructor(b, i = {}) { super(i.status === 101 ? null : b, i.status === 101 ? { ...i, status: 200 } : i); if (i.status === 101) { Object.defineProperty(this, "status", { value: 101 }); this.webSocket = i.webSocket; } } };
export function rooms(Room) {
  const all = new Map(); const make = () => { const l = []; let auto; const ctx = { getWebSockets: () => l.filter((w) => w.open), setWebSocketAutoResponse: (p) => { auto = p; }, acceptWebSocket: (w) => { l.push(w); w.onmessage = (m) => { if (auto && m === auto.a) return w.send(auto.b); room.webSocketMessage(w, m); }; w.onclose = (c, r) => room.webSocketClose(w, c, r); } }; const room = new Room(ctx, {}); return room; };
  return { idFromName: (n) => n, get: (n) => { if (!all.has(n)) all.set(n, make()); return { fetch: (u, i) => all.get(n).fetch(new Request(u, i)) }; } };
}
export async function load() { return import("data:text/javascript;base64," + Buffer.from(fs.readFileSync(path.join(dir, "worker.js"))).toString("base64")); }
function wire(sock, end) { // RFC 6455, just enough for text frames
  const put = (op, b) => { const n = b.length, h = n < 126 ? Buffer.from([0x80 | op, n]) : n < 65536 ? Buffer.from([0x80 | op, 126, n >> 8, n & 255]) : Buffer.concat([Buffer.from([0x80 | op, 127]), (() => { const x = Buffer.alloc(8); x.writeBigUInt64BE(BigInt(n)); return x; })()]); if (!sock.destroyed) sock.write(Buffer.concat([h, b])); };
  end.onmessage = (m) => put(1, Buffer.from(m)); end.onclose = (c, why) => { put(8, Buffer.concat([Buffer.from([c >> 8, c & 255]), Buffer.from(why)])); sock.end(); }; for (const m of end.got.splice(0)) end.onmessage(m);
  let buf = Buffer.alloc(0), part = []; const bye = () => end.close(1006, "gone"); sock.on("close", bye); sock.on("error", bye);
  sock.on("data", (d) => { buf = Buffer.concat([buf, d]); for (;;) { if (buf.length < 2) return; const fin = buf[0] & 128, op = buf[0] & 15; let n = buf[1] & 127, o = 2; if (n === 126) { if (buf.length < 4) return; n = buf.readUInt16BE(2); o = 4; } else if (n === 127) { if (buf.length < 10) return; n = Number(buf.readBigUInt64BE(2)); o = 10; } if (buf.length < o + 4 + n) return; const k = buf.subarray(o, o + 4), b = Buffer.from(buf.subarray(o + 4, o + 4 + n)); for (let i = 0; i < n; i++) b[i] ^= k[i & 3]; buf = buf.subarray(o + 4 + n); if (op === 8) { bye(); sock.end(); return; } if (op === 9) { put(10, b); continue; } if (op > 2) continue; part.push(b); if (fin) { const m = Buffer.concat(part).toString(); part = []; if (end.open) end.send(m); } } });
}
if (process.argv[1] && import.meta.url === pathToFileURL(fs.realpathSync(process.argv[1])).href) {
  const mod = await load(), w = mod.default, env = { DB: d1(process.argv[3]), NEWS_CODE: "LOCALTEST", ROOM: rooms(mod.Room) }, port = Number(process.argv[2] || 8787); let down = false, lose = false; const socks = new Set();
  const srv = http.createServer((q, s) => {
    const a = []; q.on("data", (c) => a.push(c)); q.on("end", async () => {
      if (q.url === "/local/down" || q.url === "/local/up") { down = q.url.endsWith("down"); if (down) for (const x of socks) x.destroy(); s.end("{}"); return; } // pretend the network is gone
      if (q.url === "/local/lose") { lose = true; s.end("{}"); return; } // the next upload arrives, its answer does not
      if (q.url === "/local/week") { env.DB.raw.exec("UPDATE weeks SET week = week - 1"); s.end("{}"); return; } // the next request is the first one after Sunday 20:00
      if (q.url.startsWith("/local/seed")) { for (let i = 1; i <= 24; i++) env.DB.raw.exec(`INSERT OR IGNORE INTO players (name, nkey, salt, psalt, pass, created, seen, money, ring, lv, fish, turns, now_lv) VALUES ('玩家${i}', '玩家${i}', '', '', '', 0, 0, ${Math.floor(9e7 / i ** 2.2)}, ${900 - i * 31}, ${5200 - i * 205}, ${4000 - i * 143}, ${Math.max(0, 5 - Math.floor(i / 5))}, ${(i * 37) % 190 + 1})`); s.end("{}"); return; }
      if (down) { q.socket.destroy(); return; }
      const body = Buffer.concat(a), r = await w.fetch(new Request(`http://127.0.0.1:${port}${q.url}`, { method: q.method, headers: q.headers, body: body.length ? body : undefined }), env); if (lose && q.url === "/v1/sync") { lose = false; await r.text(); q.socket.destroy(); return; }
      s.writeHead(r.status, Object.fromEntries(r.headers)); s.end(await r.text());
    });
  });
  srv.on("upgrade", async (q, sock) => {
    if (down) { sock.destroy(); return; } socks.add(sock); sock.on("close", () => socks.delete(sock)); const r = await w.fetch(new Request(`http://127.0.0.1:${port}${q.url}`, { headers: q.headers }), env);
    if (r.status !== 101) { const t = await r.text(); sock.end(`HTTP/1.1 ${r.status} No\r\ncontent-type: application/json\r\ncontent-length: ${Buffer.byteLength(t)}\r\nconnection: close\r\n\r\n${t}`); return; }
    sock.write(`HTTP/1.1 101 Switching Protocols\r\nupgrade: websocket\r\nconnection: Upgrade\r\nsec-websocket-accept: ${createHash("sha1").update(q.headers["sec-websocket-key"] + "258EAFA5-E914-47DA-95CA-C5AB0DC85B11").digest("base64")}\r\n\r\n`); sock.setNoDelay(true); wire(sock, r.webSocket);
  });
  srv.listen(port, "127.0.0.1", () => console.log("server on " + port));
}
