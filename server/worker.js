// 深淵作業 online part, a Cloudflare Worker with one D1 database (binding DB, tables in schema.sql).
// Secret: NEWS_CODE, what has to be typed in to change the 公告. It is set in Cloudflare and never belongs in this repository.
// The game never sends a password: it sends a key stretched from it on the tablet, which is hashed here once more.
const BOARDS = ["money", "ring", "lv", "fish"];
const WEEK = 604800, SUNDAY = 302400; // the 排行榜 is settled on Sundays at 20:00 in Taipei (12:00 UTC)
const SAVE_MAX = 400000, BODY_MAX = 1000000, NEWS_MAX = 300;
const now = () => Math.floor(Date.now() / 1000);
const week = (t) => Math.floor((t - SUNDAY) / WEEK);
const enc = new TextEncoder();
const hex = (b) => [...new Uint8Array(b)].map((x) => x.toString(16).padStart(2, "0")).join("");
const sha = async (s) => hex(await crypto.subtle.digest("SHA-256", enc.encode(s)));
const rnd = (n) => hex(crypto.getRandomValues(new Uint8Array(n)));
const int = (v, max) => (Number.isFinite(v) ? Math.min(max, Math.max(0, Math.floor(v))) : 0);
class Fail extends Error { constructor(status, why, more = {}) { super(why); this.status = status; this.more = more; } }

async function same(a, b) { // compares digests, so the time taken says nothing about the secret
  const [x, y] = await Promise.all([sha(a), sha(b)]); let d = 0;
  for (let i = 0; i < x.length; i++) d |= x.charCodeAt(i) ^ y.charCodeAt(i);
  return d === 0;
}
async function stretch(key, salt) {
  const k = await crypto.subtle.importKey("raw", enc.encode(key), "PBKDF2", false, ["deriveBits"]);
  return hex(await crypto.subtle.deriveBits({ name: "PBKDF2", hash: "SHA-256", salt: enc.encode(salt), iterations: 10000 }, k, 256));
}
function cleanName(v) {
  if (typeof v !== "string") throw new Fail(400, "name");
  const n = v.normalize("NFKC").replace(/\s+/g, " ").trim(), len = [...n].length;
  if (len < 1 || len > 10 || /[\p{C}\p{Zl}\p{Zp}<>]/u.test(n) || !/[\p{L}\p{N}]/u.test(n)) throw new Fail(400, "name");
  return n;
}
const isHex = (v, n) => typeof v === "string" && v.length === n && /^[0-9a-f]+$/.test(v);

async function body(req) {
  if (Number(req.headers.get("content-length") || 0) > BODY_MAX) throw new Fail(413, "big");
  const t = await req.text(); if (t.length > BODY_MAX) throw new Fail(413, "big");
  try { const d = JSON.parse(t); if (d && typeof d === "object" && !Array.isArray(d)) return d; } catch {}
  throw new Fail(400, "json");
}
// too many wrong tries: k is counted until `until`, then it starts again
async function blocked(env, k, max) { const r = await env.DB.prepare("SELECT n, until FROM tries WHERE k = ?").bind(k).first(); if (r && r.until > now() && r.n >= max) throw new Fail(429, "wait", { wait: r.until - now() }); }
async function count(env, k, sec) {
  const t = now(); if (Math.random() < 0.05) await env.DB.prepare("DELETE FROM tries WHERE until < ?").bind(t - 86400).run();
  await env.DB.prepare("INSERT INTO tries (k, n, until) VALUES (?1, 1, ?2) ON CONFLICT (k) DO UPDATE SET n = CASE WHEN until > ?3 THEN n + 1 ELSE 1 END, until = CASE WHEN until > ?3 THEN until ELSE ?2 END").bind(k, t + sec, t).run();
}
const where = async (req) => (await sha("ip " + (req.headers.get("cf-connecting-ip") || "local"))).slice(0, 24);

async function who(req, env) {
  const m = /^Bearer ([0-9a-f]{64})$/.exec(req.headers.get("authorization") || ""); if (!m) throw new Fail(401, "token");
  const p = await env.DB.prepare("SELECT p.*, b.place AS badge FROM tokens t JOIN players p ON p.id = t.player_id LEFT JOIN badges b ON b.player_id = p.id WHERE t.hash = ?").bind(await sha(m[1])).first();
  if (!p) throw new Fail(401, "token");
  p.token = m[1]; return p;
}
async function newToken(env, id) { const t = rnd(32); await env.DB.prepare("INSERT INTO tokens (hash, player_id, created) VALUES (?, ?, ?)").bind(await sha(t), id, now()).run(); return t; }

// Settled by the first request after Sunday 20:00. Nothing can change in between without a request, so no timer is needed.
async function settle(env) {
  const w = week(now()), last = await env.DB.prepare("SELECT MAX(week) AS w FROM weeks").first();
  if (last.w !== null && last.w >= w) return;
  const q = [env.DB.prepare("INSERT INTO weeks (week, at) VALUES (?, ?)").bind(w, now())]; // a second request at the same time fails here, and its whole batch with it
  if (last.w !== null) for (const b of BOARDS) q.push(env.DB.prepare(`INSERT INTO prizes (week, board, place, player_id, value, xp, money) SELECT ?1, ?2, r, id, v, 11000 - 1000 * r, 60000 - 10000 * r FROM (SELECT id, ${b} AS v, ROW_NUMBER() OVER (ORDER BY ${b} DESC, id) AS r FROM players WHERE ${b} > 0 ORDER BY ${b} DESC, id LIMIT 3)`).bind(w, b));
  try { await env.DB.batch(q); } catch (e) { const again = await env.DB.prepare("SELECT MAX(week) AS w FROM weeks").first(); if (again.w !== w) throw e; }
}

const R = {
  async "GET /v1/news"(req, env) { return (await env.DB.prepare("SELECT text, at FROM news WHERE id = 1").first()) || { text: "", at: 0 }; },
  async "POST /v1/news"(req, env) { // {code} checks the code, {code, text} changes the 公告 for everybody
    const d = await body(req), ip = "news " + (await where(req)); await blocked(env, ip, 6);
    if (!env.NEWS_CODE || typeof d.code !== "string" || !(await same(d.code.trim().toUpperCase(), env.NEWS_CODE))) { await count(env, ip, 3600); throw new Fail(403, "code"); }
    if (d.text === undefined) return { ok: true };
    const text = String(d.text).replace(/\r/g, "").replace(/[^\P{C}\n]/gu, "").trim(); if (!text || [...text].length > NEWS_MAX) throw new Fail(400, "text");
    const at = now(); await env.DB.prepare("INSERT INTO news (id, text, at) VALUES (1, ?1, ?2) ON CONFLICT (id) DO UPDATE SET text = ?1, at = ?2").bind(text, at).run(); return { text, at };
  },
  async "POST /v1/salt"(req, env) { // needed to turn a password into its key on another tablet
    const d = await body(req), p = await env.DB.prepare("SELECT salt FROM players WHERE nkey = ?").bind(cleanName(d.name).toLowerCase()).first();
    if (!p) throw new Fail(404, "nobody"); return { salt: p.salt };
  },
  async "POST /v1/register"(req, env) {
    const d = await body(req), name = cleanName(d.name); if (!isHex(d.salt, 32) || !isHex(d.key, 64)) throw new Fail(400, "key");
    const ip = "new " + (await where(req)); await blocked(env, ip, 40); const ps = rnd(16), t = now(); let r;
    try { r = await env.DB.prepare("INSERT INTO players (name, nkey, salt, psalt, pass, created, seen) VALUES (?, ?, ?, ?, ?, ?, ?) RETURNING id").bind(name, name.toLowerCase(), d.salt, ps, await stretch(d.key, ps), t, t).first(); }
    catch (e) { if (/UNIQUE/i.test(String(e))) throw new Fail(409, "taken"); throw e; }
    await count(env, ip, 3600); return { id: r.id, name, token: await newToken(env, r.id), rev: 0, badge: 0 };
  },
  async "POST /v1/login"(req, env) {
    const d = await body(req), name = cleanName(d.name); if (!isHex(d.key, 64)) throw new Fail(400, "key");
    const p = await env.DB.prepare("SELECT p.id, p.name, p.psalt, p.pass, b.place AS badge FROM players p LEFT JOIN badges b ON b.player_id = p.id WHERE p.nkey = ?").bind(name.toLowerCase()).first(); if (!p) throw new Fail(404, "nobody");
    const a = "pw " + p.id, ip = "ip " + (await where(req)); await blocked(env, a, 10); await blocked(env, ip, 40);
    if (!(await same(await stretch(d.key, p.psalt), p.pass))) { await count(env, a, 900); await count(env, ip, 900); throw new Fail(403, "password"); }
    const s = await env.DB.prepare("SELECT rev, stamp, data FROM saves WHERE player_id = ?").bind(p.id).first();
    return { id: p.id, name: p.name, token: await newToken(env, p.id), badge: p.badge || 0, rev: s ? s.rev : 0, save: s ? s.data : "" };
  },
  // {rev, save, now: {lv, turns}, peak: {money, ring, lv, fish}, got: [prize ids]}. rev is the cloud save this one was built on: if another tablet has written since, nothing is stored and that save comes back.
  async "POST /v1/sync"(req, env) {
    const d = await body(req), p = await who(req, env); if (typeof d.save !== "string" || d.save.length < 2 || d.save.length > SAVE_MAX) throw new Fail(400, "save");
    const cur = await env.DB.prepare("SELECT rev, stamp FROM saves WHERE player_id = ?").bind(p.id).first(), rev = cur ? cur.rev : 0;
    if (int(d.rev, 1e12) !== rev) { const s = await env.DB.prepare("SELECT data FROM saves WHERE player_id = ?").bind(p.id).first(); throw new Fail(409, "other", { rev, save: s ? s.data : "" }); }
    const t = now(), k = d.peak || {}, n = d.now || {}, turns = int(n.turns, 100000), v = { money: int(k.money, 9e15), ring: int(k.ring, 1e9), lv: int(k.lv, 1e9), fish: int(k.fish, 1e9) };
    const q = [
      env.DB.prepare("INSERT INTO saves (player_id, rev, stamp, data) VALUES (?1, ?2, ?3, ?4) ON CONFLICT (player_id) DO UPDATE SET rev = ?2, stamp = ?3, data = ?4 WHERE rev = ?2 - 1").bind(p.id, rev + 1, t, d.save),
      env.DB.prepare("UPDATE players SET seen = ?2, turns = ?3, now_lv = ?4 WHERE id = ?1").bind(p.id, t, turns, int(n.lv, 1e9))];
    for (const b of BOARDS) if (v[b] > p[b]) q.push(env.DB.prepare(`UPDATE players SET ${b} = ?2 WHERE id = ?1 AND ${b} < ?2`).bind(p.id, v[b]));
    if (turns > 0 && !p.badge) q.push(env.DB.prepare("INSERT OR IGNORE INTO badges (place, player_id, at) SELECT c + 1, ?1, ?2 FROM (SELECT COUNT(*) AS c FROM badges) WHERE c < 3 AND NOT EXISTS (SELECT 1 FROM badges WHERE player_id = ?1)").bind(p.id, t));
    for (const g of (Array.isArray(d.got) ? d.got : []).slice(0, 60)) if (Number.isInteger(g)) q.push(env.DB.prepare("UPDATE prizes SET got = ?3 WHERE id = ?1 AND player_id = ?2 AND got = 0").bind(g, p.id, t));
    const r = await env.DB.batch(q); if (r[0].meta.changes === 0) throw new Fail(503, "busy"); // two at the same moment: the next try sees the new rev
    const b = p.badge || (turns > 0 ? (await env.DB.prepare("SELECT place FROM badges WHERE player_id = ?").bind(p.id).first())?.place : 0) || 0;
    const z = await env.DB.prepare("SELECT id, week, board, place, xp, money FROM prizes WHERE player_id = ? AND got = 0 ORDER BY id LIMIT 50").bind(p.id).all();
    return { rev: rev + 1, name: p.name, badge: b, prizes: z.results };
  },
  async "POST /v1/rename"(req, env) {
    const d = await body(req), p = await who(req, env), name = cleanName(d.name);
    try { await env.DB.prepare("UPDATE players SET name = ?, nkey = ? WHERE id = ?").bind(name, name.toLowerCase(), p.id).run(); } catch (e) { if (/UNIQUE/i.test(String(e))) throw new Fail(409, "taken"); throw e; }
    return { name };
  },
  async "POST /v1/password"(req, env) { // every other tablet has to log in again
    const d = await body(req), p = await who(req, env); if (!isHex(d.salt, 32) || !isHex(d.key, 64)) throw new Fail(400, "key");
    const ps = rnd(16), h = await stretch(d.key, ps);
    await env.DB.batch([env.DB.prepare("UPDATE players SET salt = ?, psalt = ?, pass = ? WHERE id = ?").bind(d.salt, ps, h, p.id), env.DB.prepare("DELETE FROM tokens WHERE player_id = ? AND hash <> ?").bind(p.id, await sha(p.token))]);
    return { ok: true };
  },
  async "POST /v1/logout"(req, env) { const p = await who(req, env); await env.DB.prepare("DELETE FROM tokens WHERE hash = ?").bind(await sha(p.token)).run(); return { ok: true }; },
  async "GET /v1/board"(req, env, url) {
    const k = url.searchParams.get("k"); if (!BOARDS.includes(k)) throw new Fail(400, "board");
    let me = null; if (req.headers.get("authorization")) { try { const p = await who(req, env); if (p[k] > 0) me = { id: p.id, v: p[k] }; } catch (e) { if (!(e instanceof Fail)) throw e; } }
    const q = [env.DB.prepare(`SELECT p.id, p.name, p.${k} AS v, p.turns, p.now_lv AS lv, b.place AS badge FROM players p LEFT JOIN badges b ON b.player_id = p.id WHERE p.${k} > 0 ORDER BY p.${k} DESC, p.id LIMIT 100`),
      env.DB.prepare("SELECT z.place, z.value AS v, p.name FROM prizes z JOIN players p ON p.id = z.player_id WHERE z.board = ?1 AND z.week = (SELECT MAX(week) FROM prizes WHERE board = ?1) ORDER BY z.place").bind(k)];
    if (me) q.push(env.DB.prepare(`SELECT COUNT(*) + 1 AS n FROM players WHERE ${k} > ?1 OR (${k} = ?1 AND id < ?2)`).bind(me.v, me.id));
    const r = await env.DB.batch(q); if (me) me.rank = r[2].results[0].n;
    return { k, top: r[0].results.map((x) => ({ ...x, badge: x.badge || 0 })), last: r[1].results, me, next: (week(now()) + 1) * WEEK + SUNDAY, now: now() };
  },
};

export default {
  async fetch(req, env) {
    const url = new URL(req.url), h = { "content-type": "application/json; charset=utf-8", "cache-control": "no-store", "x-content-type-options": "nosniff" };
    const out = (s, d) => new Response(JSON.stringify(d), { status: s, headers: h });
    try {
      const f = R[`${req.method} ${url.pathname}`]; if (!f) return out(404, { error: "path" });
      await settle(env); return out(200, await f(req, env, url));
    } catch (e) {
      if (e instanceof Fail) return out(e.status, { error: e.message, ...e.more });
      console.error(JSON.stringify({ path: url.pathname, error: String((e && e.message) || e) })); return out(500, { error: "server" });
    }
  },
};
