// The Worker on this computer, with node:sqlite standing in for D1: `node server/local.mjs [port] [file]`. Only for tests.
import http from "node:http"; import fs from "node:fs"; import path from "node:path"; import { DatabaseSync } from "node:sqlite"; import { pathToFileURL } from "node:url";
const dir = import.meta.dirname;
export function d1(file = ":memory:") {
  const db = new DatabaseSync(file); db.exec(fs.readFileSync(path.join(dir, "schema.sql"), "utf8"));
  const exec = (s) => { const q = db.prepare(s.sql), rows = q.columns().length ? q.all(...s.args) : null, c = rows ? 0 : Number(q.run(...s.args).changes); return { results: (rows || []).map((r) => ({ ...r })), success: true, meta: { changes: rows ? rows.length : c } }; };
  const st = (sql, args = []) => ({ sql, args, bind: (...a) => st(sql, a), all: async () => exec({ sql, args }), run: async () => exec({ sql, args }), first: async () => exec({ sql, args }).results[0] ?? null });
  return { raw: db, prepare: (sql) => st(sql), batch: async (a) => { db.exec("BEGIN"); try { const r = a.map(exec); db.exec("COMMIT"); return r; } catch (e) { db.exec("ROLLBACK"); throw e; } } };
}
export async function load() { return (await import("data:text/javascript;base64," + Buffer.from(fs.readFileSync(path.join(dir, "worker.js"))).toString("base64"))).default; }
if (process.argv[1] && import.meta.url === pathToFileURL(fs.realpathSync(process.argv[1])).href) {
  const w = await load(), env = { DB: d1(process.argv[3]), NEWS_CODE: "LOCALTEST" }, port = Number(process.argv[2] || 8787); let down = false, lose = false;
  http.createServer((q, s) => {
    const a = []; q.on("data", (c) => a.push(c)); q.on("end", async () => {
      if (q.url === "/local/down" || q.url === "/local/up") { down = q.url.endsWith("down"); s.end("{}"); return; } // pretend the network is gone
      if (q.url === "/local/lose") { lose = true; s.end("{}"); return; } // the next upload arrives, its answer does not
      if (q.url === "/local/week") { env.DB.raw.exec("UPDATE weeks SET week = week - 1"); s.end("{}"); return; } // the next request is the first one after Sunday 20:00
      if (q.url.startsWith("/local/seed")) { for (let i = 1; i <= 24; i++) env.DB.raw.exec(`INSERT OR IGNORE INTO players (name, nkey, salt, psalt, pass, created, seen, money, ring, lv, fish, turns, now_lv) VALUES ('玩家${i}', '玩家${i}', '', '', '', 0, 0, ${Math.floor(9e7 / i ** 2.2)}, ${900 - i * 31}, ${5200 - i * 205}, ${4000 - i * 143}, ${Math.max(0, 5 - Math.floor(i / 5))}, ${(i * 37) % 190 + 1})`); s.end("{}"); return; }
      if (down) { q.socket.destroy(); return; }
      const body = Buffer.concat(a), r = await w.fetch(new Request(`http://127.0.0.1:${port}${q.url}`, { method: q.method, headers: q.headers, body: body.length ? body : undefined }), env); if (lose && q.url === "/v1/sync") { lose = false; await r.text(); q.socket.destroy(); return; }
      s.writeHead(r.status, Object.fromEntries(r.headers)); s.end(await r.text());
    });
  }).listen(port, "127.0.0.1", () => console.log("server on " + port));
}
