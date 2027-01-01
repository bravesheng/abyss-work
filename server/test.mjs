// `node server/test.mjs`: the rules of the online part, without network and without Cloudflare.
import { d1, load } from "./local.mjs";
const w = await load(), env = { DB: d1(), NEWS_CODE: "LOCALTEST" }; let fails = 0, n = 0, ip = "1.1.1.1";
const ok = (name, v) => { n++; if (!v) fails++; console.log(v ? "TEST PASS" : "TEST FAIL", name); };
const call = async (m, p, d, token) => { const r = await w.fetch(new Request("http://x" + p, { method: m, headers: { ...(token ? { authorization: "Bearer " + token } : {}), "cf-connecting-ip": ip }, body: d === undefined ? undefined : typeof d === "string" ? d : JSON.stringify(d) }), env); return { s: r.status, ...(await r.json()) }; };
const S = "ab".repeat(16), K = (c) => c.repeat(64), sync = (t, rev, o = {}) => call("POST", "/v1/sync", { rev, save: '{"v":6}', now: { lv: 1, turns: 0 }, peak: {}, got: [], ...o }, t);
const reg = async (name, c = "a") => call("POST", "/v1/register", { name, salt: S, key: K(c) });

ok("no news yet", (await call("GET", "/v1/news")).text === "");
ok("wrong code", (await call("POST", "/v1/news", { code: "nope" })).s === 403); ok("right code", (await call("POST", "/v1/news", { code: " localtest " })).ok);
ok("news changes", (await call("POST", "/v1/news", { code: "LOCALTEST", text: "新年快樂\n祝大家" })).s === 200 && (await call("GET", "/v1/news")).text === "新年快樂\n祝大家");
ok("empty or long news", (await call("POST", "/v1/news", { code: "LOCALTEST", text: "  " })).s === 400 && (await call("POST", "/v1/news", { code: "LOCALTEST", text: "啊".repeat(301) })).s === 400);
for (let i = 0; i < 6; i++) await call("POST", "/v1/news", { code: "x" + i }); ok("guessing the code is stopped", (await call("POST", "/v1/news", { code: "LOCALTEST" })).s === 429); ip = "2.2.2.2"; ok("but only there", (await call("POST", "/v1/news", { code: "LOCALTEST" })).ok);

const a = await reg("屁恩"); ok("register", a.s === 200 && a.token.length === 64 && a.name === "屁恩"); ok("name taken", (await reg("屁恩")).s === 409 && (await reg(" 屁恩 ")).s === 409);
ok("bad names", (await Promise.all(["", "   ", "一二三四五六七八九十一", "a\u202eb", "<b>", "！！", 5].map((x) => reg(x)))).every((r) => r.s === 400)); const b = await reg("Hoper", "b"); ok("case does not make a new name", (await reg("hOPER")).s === 409 && (await reg("Ｈｏｐｅｒ")).s === 409);
ok("salt", (await call("POST", "/v1/salt", { name: "屁恩" })).salt === S && (await call("POST", "/v1/salt", { name: "沒有人" })).s === 404);
ok("nothing readable is stored", !JSON.stringify(env.DB.raw.prepare("SELECT * FROM players").all()).includes(K("a")) && !JSON.stringify(env.DB.raw.prepare("SELECT * FROM tokens").all()).includes(a.token));
ok("no token, wrong token", (await sync(undefined, 0)).s === 401 && (await sync(K("0"), 0)).s === 401);

let r = await sync(a.token, 0, { save: '{"v":6,"money":1}', peak: { money: 500, ring: 47, lv: 365, fish: 12 }, now: { lv: 365, turns: 0 } }); ok("first save", r.s === 200 && r.rev === 1 && r.badge === 0 && r.prizes.length === 0);
r = await sync(a.token, 1, { save: '{"v":6,"money":2}', peak: { money: 300 } }); ok("peaks never fall", r.rev === 2 && env.DB.raw.prepare("SELECT money FROM players WHERE id = ?").get(a.id).money === 500);
const a2 = await call("POST", "/v1/login", { name: "屁恩", key: K("a") }); ok("log in elsewhere brings the save", a2.s === 200 && a2.save === '{"v":6,"money":2}' && a2.rev === 2 && a2.token !== a.token);
r = await sync(a2.token, 2, { save: '{"v":6,"money":3}' }); ok("second tablet goes on", r.rev === 3); r = await sync(a.token, 2, { save: '{"v":6,"money":9}' }); ok("first tablet hears about it", r.s === 409 && r.rev === 3 && r.save === '{"v":6,"money":3}');
r = await sync(a.token, 3, { save: '{"v":6,"money":9}' }); ok("and may insist", r.rev === 4);
ok("silly numbers", (await sync(a.token, 4, { peak: { money: -5, ring: 1e300, lv: "x", fish: null } })).s === 200 && env.DB.raw.prepare("SELECT ring FROM players WHERE id = ?").get(a.id).ring === 1e9); env.DB.raw.exec("UPDATE players SET ring = 47 WHERE id = " + a.id);
ok("bad bodies", (await call("POST", "/v1/sync", "nope", a.token)).s === 400 && (await sync(a.token, 5, { save: 5 })).s === 400 && (await sync(a.token, 5, { save: "x".repeat(400001) })).s === 400 && (await call("POST", "/v1/sync", "x".repeat(1000001), a.token)).s === 413 && (await call("GET", "/")).s === 404);

ip = "3.3.3.3"; for (let i = 0; i < 10; i++) await call("POST", "/v1/login", { name: "Hoper", key: K("c") }); ok("guessing a password is stopped", (await call("POST", "/v1/login", { name: "Hoper", key: K("b") })).s === 429); ok("the owner keeps playing", (await sync(b.token, 0)).s === 200);
ok("password", (await call("POST", "/v1/password", { salt: "cd".repeat(16), key: K("d") }, a.token)).ok && (await sync(a2.token, 5)).s === 401 && (await sync(a.token, 5)).s === 200 && (await call("POST", "/v1/login", { name: "屁恩", key: K("a") })).s === 403 && (await call("POST", "/v1/login", { name: "屁恩", key: K("d") })).s === 200);
ok("rename", (await call("POST", "/v1/rename", { name: "hoper" }, a.token)).s === 409 && (await call("POST", "/v1/rename", { name: "屁恩二世" }, a.token)).name === "屁恩二世" && (await reg("屁恩")).s === 200);

const c = await reg("丙"), d = await reg("丁"), e = await reg("戊"); const t1 = { now: { lv: 1, turns: 1 } };
ok("badges go to the first three", (await sync(b.token, 1, { ...t1, peak: { lv: 2000, money: 900 } })).badge === 1 && (await sync(c.token, 0, { ...t1, peak: { lv: 4000, money: 10 } })).badge === 2 && (await sync(d.token, 0, { ...t1, peak: { lv: 1000 } })).badge === 3 && (await sync(e.token, 0, { ...t1, peak: { lv: 1000 } })).badge === 0); ok("and stay", (await sync(b.token, 2, t1)).badge === 1 && (await sync(b.token, 3, { now: { lv: 1, turns: 2 } })).badge === 1);
r = await call("GET", "/v1/board?k=lv", undefined, a.token); ok("4000 LV, 2 轉, 365 LV", r.top.slice(0, 2).map((x) => x.v).join() === "4000,2000" && r.top.at(-1).v === 365 && r.me.rank === 5 && r.me.v === 365 && r.top[1].badge === 1 && r.last.length === 0);
ok("no secrets on the board", !/salt|pass|token|nkey/.test(JSON.stringify(r))); ok("board without a name", (await call("GET", "/v1/board?k=money")).me === null && (await call("GET", "/v1/board?k=pass")).s === 400);
const nx = new Date(r.next * 1000); ok("Sunday 20:00 in Taipei", nx.getUTCDay() === 0 && nx.getUTCHours() === 12 && nx.getUTCMinutes() === 0 && r.next > r.now && r.next - r.now <= 604800);

env.DB.raw.exec("UPDATE weeks SET week = week - 1"); await Promise.all([1, 2, 3, 4].map(() => call("GET", "/v1/board?k=lv"))); const z = env.DB.raw.prepare("SELECT board, place, xp, money FROM prizes ORDER BY id").all();
ok("settled once", z.length === 3 + 3 + 1 + 1 && z.filter((x) => x.board === "lv").map((x) => `${x.place}:${x.xp}:${x.money}`).join() === "1:10000:50000,2:9000:40000,3:8000:30000");
r = await sync(c.token, 1, t1); ok("prizes wait for the winner", r.prizes.length === 2 && r.prizes.some((x) => x.board === "lv" && x.place === 1)); const ids = r.prizes.map((x) => x.id);
ok("others cannot take them", (await sync(d.token, 1, { ...t1, got: ids })).s === 200 && (await sync(c.token, 2, t1)).prizes.length === 2); ok("taken once", (await sync(c.token, 3, { ...t1, got: ids })).prizes.length === 0 && (await sync(c.token, 4, t1)).prizes.length === 0);
ok("last week on the board", (await call("GET", "/v1/board?k=lv")).last.map((x) => x.name).join() === "丙,Hoper,丁"); ok("log out", (await call("POST", "/v1/logout", {}, c.token)).ok && (await sync(c.token, 5)).s === 401);
console.log(`${n} tests, ${fails} failed`); process.exit(fails ? 1 : 0);
