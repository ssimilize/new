// ── Game ── what the rules say becomes what one sees; and the hands
const store = { get(k, or) { try { return JSON.parse(localStorage.getItem(k)) ?? or; } catch { return or; } }, set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch { /* private window */ } } };
const query = new URLSearchParams(location.search);
const G = { mode: 'load', night: 1, r: null, t: 0, clock: 0, men: new Map(), rollers: [], orbs: [], things: [], drag: null, pick: null, chain: 0, chainAt: -9, shake: 0, stop: 0, day: 0, small: 1, bell: null, trophies: [], nose: null, hum: 0, flood: null, seen: null };
const spring = (x, k = 190, z = 12) => ({ x, v: 0, to: x, k, z }), swing = (s, dt) => { for (let left = dt; left > 0; left -= 0.012) { const h = Math.min(left, 0.012); s.v += ((s.to - s.x) * s.k - s.v * s.z) * h; s.x += s.v * h; } };

const Log = { // what a player does; for us
	row: null, db: null, plays: store.get('webnight.log', []), first: null,
	async wake() { try { if (window.claude && window.claude.use) this.db = await window.claude.use('db'); } catch { this.db = null; } },
	begin(night, again) { this.row = { time: Date.now(), night, again, moves: 0, bumps: 0, first: null, screen: `${innerWidth}x${innerHeight}`, touch: G.touch || false }; },
	did(what) { const l = this.row; if (!l) return; if (l.first === null) l.first = +G.clock.toFixed(1); l[what]++; },
	end(how) { const l = this.row; if (!l) return; this.row = null; Object.assign(l, { how, seconds: Math.round(G.clock), kept: +((G.r.kept ?? 0)).toFixed(2), laughs: G.r.laughs, wave: G.r.waves, aMinute: +((l.moves / Math.max(1, G.clock)) * 60).toFixed(1) }); this.plays.push(l); if (this.plays.length > 200) this.plays.shift(); store.set('webnight.log', this.plays); this.send(l); },
	send(l) { try { this.db?.doc(`plays/${l.time}`).set(l)?.catch?.(() => {}); } catch { /* the toy goes on */ } },
};

function open(night, again = false, o = {}) {
	G.night = night; G.r = new Rules.Night(night, o); G.mode = 'play'; G.clock = 0; G.men.clear(); G.rollers.length = 0; G.orbs.length = 0; G.drag = null; G.pick = null; G.tap = null; G.chain = 0; G.day = again || night > 1 ? 1 : 0; G.dawn = 0; G.lose = 0; G.nose = null; G.flood = null; G.seen = null; G.bow = null; G.hint = { on: 0, did: 0 }; G.lanterns = [];
	G.things = G.r.things.map((t, i) => ({ t, x: PLACE[i][0], z: PLACE[i][1], size: spring(WIDE[t.size]), fat: spring(0, 260, 9), lean: spring(0, 120, 9), open: t.lights ? 1 : 0, act: -9, tug: 0, p: {}, was: t.size, wave: 0 }));
	G.cat = { x: NEST.x, z: NEST.z, y: 0, size: spring(CATS[0], 260, 14), fat: spring(0, 260, 9), flip: false, form: 0, jump: null, pose: 'stand', until: 0, p: {}, spin: 0 };
	for (const a of [...G.things, G.cat]) spot(a.x, a.z, 0, a.p);
	Bits.list.length = 0; Log.begin(night, again); Sound.dong(); store.set('webnight.night', night);
}
const thing = (t) => G.things[t.id];
function hearts() { return G.r.crowd; }

// ── where somebody of the crowd is seen ──
const tmp = {}, tmp2 = {};
function man(m) {
	let v = G.men.get(m);
	if (!v) { v = { m, d: m.d, way: m.way, x: 0, z: 0, y: 0, size: spring(m.child ? 1 : TALL[m.size], 230, 11), fat: spring(0, 300, 10), stride: Math.random() * 6, flip: false, hop: null, face: '', until: -9, seed: Math.random(), p: {}, bag: spring(0, 200, 9), tint: 0, side: (m.id % 3 - 1) * 0.55, shift: 0, bed: null }; G.men.set(m, v); const at = way(m.way, m.d); v.x = at.x; v.z = at.z; spot(v.x, v.z, 0, v.p); }
	return v;
}
function seeMen(dt) {
	const r = G.r;
	for (const m of r.crowd) man(m);
	for (const [m, v] of G.men) {
		if (!r.crowd.includes(m)) { G.men.delete(m); continue; }
		if (v.way !== m.way) { v.way = m.way; v.d = m.d; }
		const at = way(m.way, m.d, tmp), side = v.side * (1 + m.size * 0.3), len = Math.hypot(at.dx, at.dz) || 1, gx = at.x - (at.dz / len) * side, gz = at.z + (at.dx / len) * side;
		if (v.hop) { const u = clamp((G.t - v.hop.t) / v.hop.d); v.x = mix(v.hop.x, gx, ease.out(u) * 0.35 + u * 0.65); v.z = mix(v.hop.z, gz, ease.out(u) * 0.35 + u * 0.65); v.y = ease.hop(u) * v.hop.h; v.turn = v.hop.spin * u * TAU; if (u >= 1) { if (v.hop.h > 1.5) { v.fat.v -= 5; land(v); } v.hop = null; v.y = 0; v.turn = 0; } }
		else { const k = 1 - Math.exp(-dt * 9); v.x += (gx - v.x) * k; v.z += (gz - v.z) * k; v.turn = 0; }
		const dir = m.out || m.back ? -at.dx : at.dx; if (Math.abs(dir) > 0.02) v.flip = dir > 0;
		if (m.goal) v.flip = thing(m.goal).x > v.x;
		v.size.to = TALL[m.size]; swing(v.size, dt); swing(v.fat, dt); v.bag.to = m.sack ? 1 + 0.32 * Math.sqrt(m.sack) : 0; swing(v.bag, dt);
		const going = m.hold <= r.now && !m.goal; v.stride += dt * (going ? 9.5 * (1 + 0.25 * (Rules.KINDS[m.kind][1] - 1)) / Math.sqrt(0.6 + m.size * 0.45) * (m.slow > r.now ? 0.6 : 1) * r.fast : 0);
		if (m.goal && Math.random() < dt * 9) { const a = thing(m.goal); spot(a.x, a.z, 2, tmp2); Bits.add({ kind: 'line', x: tmp2.x, y: tmp2.y, vx: (v.p.x - tmp2.x) * 2.4, vy: (v.p.y - v.size.x * v.p.k * 0.3 - tmp2.y) * 2.4, r: View.unit * 0.8, w: 2.5, c: '#fff2b0', d: 0.36 }); }
		spot(v.x, v.z, v.y, v.p);
	}
}
function land(v) { spot(v.x, v.z, 0, tmp2); Bits.dust(tmp2.x, tmp2.y, v.size.x * tmp2.k * 0.25, 5); }

// ── what happened ──
const FLIGHT = { bounce: [0.85, 7, 1], slide: [0.6, 0.6, 0], wet: [0.4, 1.4, 0], ring: [0.36, 2.6, 0], throw: [1.0, 11, 2], light: [0.3, 1, 0], room: [0.7, 5, 1], music: [0.4, 1.4, 0], cat: [0.45, 2.4, 0], bowl: [0.7, 8, 2] };
function hopAway(v, act, size) { const f = FLIGHT[act] || FLIGHT.cat; v.hop = { t: G.t, x: v.x, z: v.z, d: f[0], h: f[1] * (0.8 + size * 0.25) * (v.m.size === 3 ? 0.4 : 1), spin: f[2] * (v.flip ? 1 : -1) }; }
function jolly(v, seconds, face = 'laugh') { v.face = face; v.until = G.t + seconds; }
const Hear = {
	come(e) { const v = man(e.m); if (e.m.child) { v.hop = { t: G.t, x: v.x, z: v.z, d: 0.6, h: 5, spin: 1 }; Sound.giggle(0, 2); } },
	wave(e) { Sound.wave(e.n); G.lanterns.push(G.t); },
	fly(e) {
		const n = Math.min(e.n, 8); for (let i = 0; i < n; i++) G.orbs.push({ from: e.from === 'cat' ? 'cat' : e.from, to: e.to, t: G.t, d: e.at - G.r.now, i, n, sx: null, sy: null });
		if (e.from !== 'cat') { const a = thing(e.from); a.fat.v -= 4; Sound.shrink(); }
		Sound.fly(e.n);
	},
	land(e) {
		if (e.to === 'cat') { G.cat.fat.v += 3; return; }
		const a = thing(e.to), up = e.to.size > e.was; a.fat.v += up ? 7 : 3; spot(a.x, a.z, 0, tmp);
		if (up) { Sound.pop(e.to.size); Sound.yawn(e.to.size); a.act = G.t; a.wake = G.t; Bits.add({ kind: 'ring', x: tmp.x, y: tmp.y, r: View.unit * 2, r2: View.unit * WIDE[e.to.size] * 0.9, w: 7, c: '#ffe27a', d: 0.45 }); Bits.sparks(tmp.x, tmp.y - View.unit * 3, View.unit * (1 + e.to.size), 8); if (e.to.size === 3) { G.shake = 1; Bits.dust(tmp.x, tmp.y, View.unit * 7, 14); } }
	},
	fresh(e) { const a = thing(e.t); a.fat.v += 3.5; if (e.t.lights) { spot(a.x, a.z, 0, tmp); Bits.add({ kind: 'ring', x: tmp.x, y: tmp.y, r: a.size.x * tmp.k * 0.4, r2: a.size.x * tmp.k * 0.75, w: 4, c: '#fff2b0', d: 0.35 }); } },
	joke(e) {
		const a = thing(e.t), act = e.t.act, s = e.size; a.act = G.t; a.fat.v -= 9; a.lean.v += (Math.random() < 0.5 ? -1 : 1) * 3; a.hit = e.hit.map((m) => man(m)); a.big = s;
		Sound[act](s); spot(a.x, a.z, 0, tmp); const u = View.unit, x = tmp.x, y = tmp.y, k = a.size.x * tmp.k;
		G.shake = Math.max(G.shake, [0, 0.08, 0.35, 1][s]);
		if (act === 'bounce') { Bits.add({ kind: 'ring', x, y, r: k * 0.3, r2: k * 1.3, w: 6, c: '#fff', d: 0.4 }); Bits.some('star', x, y - k * 0.6, k * 0.3, 3 + s * 2); }
		if (act === 'throw') { Bits.dust(x, y - k * 0.7, k * 0.35, 8); Bits.confetti(x, y - k * 0.7, k * 0.3, 8 + s * 6); for (let i = 0; i < 2 + s * 2; i++) Bits.add({ kind: 'hat', i, x, y: y - k * 0.8, vx: (Math.random() - 0.5) * k * 4, vy: -k * (3 + Math.random() * 2), g: k * 9, r: u * 0.8, d: 1.2, vr: 6, hold: 0.8, floor: y + k * 0.3 }); }
		if (act === 'ring') for (let i = 0; i < 3 + s; i++) Bits.add({ kind: 'ring', x, y: y - k * 0.3, r: k * 0.2, r2: k * (1 + i * 0.55), w: 6, c: ['#ffe27a', '#ff9d1c', '#fff'][i % 3], d: 0.5 + i * 0.1, t: -i * 0.09, flat: 0.55 });
		if (act === 'music') Bits.some('note', x, y - k * 0.6, k * 0.4, 5 + s * 3, 0.7);
		if (act === 'room') Bits.some('feather', x, y - k * 0.4, k * 0.35, 6 + s * 5, 0.7);
		if (act === 'wet') { a.jet = G.t; if (s === 3) G.flood = { t: G.t }; }
		if (act === 'light') a.beam = G.t;
		if (act === 'slide') a.tongue = G.t;
		for (const m of e.hit) { const v = man(m); hopAway(v, act, s); if (act === 'wet') { v.tint = G.t; spot(v.x, v.z, 2, tmp2); Bits.some('drop', tmp2.x, tmp2.y, u * 1.4, 5); } if (act === 'room') v.bed = { a, t: G.t }; }
		if (s === 3) hill(act);
	},
	laugh(e) { const v = G.men.get(e.m); if (!v) return; jolly(v, 1.1); if (!v.hop) hopAway(v, e.act, 0); Sound.giggle(e.m.size, 4, 0.15); },
	yawn(e) { const v = G.men.get(e.m); if (!v) return; jolly(v, 1.4, 'yawn'); Sound.aaw(); v.sigh = G.t; },
	polish(e) { const v = G.men.get(e.m); if (!v) return; jolly(v, e.cat ? 1 : 2, 'suck'); v.rub = G.t; Sound.polish(); if (e.cat) G.cat.fat.v -= 4; },
	roll(e) {
		const v = G.men.get(e.m) || man(e.m), f = FLIGHT[e.act] || FLIGHT.cat;
		G.men.delete(e.m); G.rollers.push({ m: e.m, kind: e.m.kind, x: v.x, z: v.z, d: v.hop ? Math.max(4, e.m.d - Rules.ACTS[e.act]?.[0] || e.m.d) : e.m.d, way: e.m.way, t: G.t, y0: v.y, h: Math.max(3, f[1]) * (0.8 + e.size * 0.22), air: Math.max(0.55, f[0]), act: e.act, size: v.size.x, s: e.m.size, turn: 0, v: 9, flip: v.flip, p: {}, hat: false, from: { x: v.x, z: v.z } });
		const n = G.t - G.chainAt < 2.6 ? ++G.chain : (G.chain = 1); G.chainAt = G.t; Sound.chain(Math.min(n, 14)); Sound.giggle(e.m.size, 7, 0.1, n); Sound.roll(e.m.size);
		spot(v.x, v.z, v.size.x * 0.8, tmp); const k = v.size.x * tmp.k; Bits.sparks(tmp.x, tmp.y, k * 0.4, 7); Bits.confetti(tmp.x, tmp.y, k * 0.3 + n * 2, 7 + Math.min(18, n * 3));
		Bits.add({ kind: 'hat', i: e.m.id, x: tmp.x, y: tmp.y, vx: (Math.random() - 0.5) * k * 2, vy: -k * 3.4, g: k * 7, r: k * 0.24, d: 2, vr: 7, hold: 0.8, floor: tmp.y + k * 0.85 });
		if (n >= 3) G.stop = 0.05; if (n >= 4) G.shake = Math.max(G.shake, 0.3); G.cheer = G.t; if (G.cat.pose === 'stand' || G.cat.pose === 'win1') { G.cat.pose = 'win1'; G.cat.until = G.t + 0.8; }
	},
	burst(e) { const v = man(e.m); for (let i = 0; i < e.n; i++) G.orbs.push({ from: { x: v.x, z: v.z, y: v.size.x * 0.6 }, to: 'cat', t: G.t, d: 0.75 + i * 0.07, i, n: e.n, burst: true }); Sound.burst(e.n); spot(v.x, v.z, v.size.x * 0.6, tmp); Bits.add({ kind: 'flash', x: tmp.x, y: tmp.y, r: View.unit * 2, r2: View.unit * (5 + e.n), d: 0.3 }); },
	suck(e) { Sound.suck(1.6); const v = G.men.get(e.m); if (v && e.t.id !== undefined) v.pull = thing(e.t); },
	sucked(e) {
		const v = man(e.m), from = e.t === 'cat' ? 'cat' : e.t; G.orbs.push({ from, to: v, t: G.t, d: 0.3, i: 0, n: 1 }); Sound.gulp(e.m.size); if (e.t !== 'cat') thing(e.t).fat.v -= 5; else G.cat.fat.v -= 5; v.fat.v += 6;
	},
	grown(e) { const v = man(e.m); v.fat.v += 9; Sound.pop(e.m.size); spot(v.x, v.z, 0, tmp); Bits.add({ kind: 'ring', x: tmp.x, y: tmp.y, r: 6, r2: View.unit * TALL[e.m.size] * 0.7, w: 6, c: '#ff8fb8', d: 0.4 }); jolly(v, 0.7, 'fly'); },
	leap(e) { const c = G.cat, to = e.machine ? null : man(e.m); c.form = e.size; c.size.to = CATS[e.size]; c.jump = { t: G.t, x: c.x, z: c.z, to, machine: !!e.machine }; c.pose = 'air'; c.until = G.t + 0.32; Sound.leap(e.size); },
	carted(e) { if (e.n) Sound.carted(); const p = spot(CART.x, CART.z, 2, tmp); for (let i = 0; i < e.n; i++) G.orbs.push({ from: { x: way(e.m.way, 60, tmp2).x, z: 20, y: 3 }, to: 'cart', t: G.t, d: 0.5, i, n: e.n }); if (e.n) Bits.dust(p.x, p.y, View.unit * 2, 5); G.jolt = G.t; },
	machine(e) { G.nose = { id: e.id, t: G.t, x: spring(0, 60, 9), fat: spring(0, 200, 7), out: 0, of: G.r.machine.of }; Sound.machine(); G.shake = 0.6; },
	tickled(e) { const n = G.nose; if (!n) return; n.fat.v += 9; Sound.tickle(); Sound.giggle(3, 6, 0.1); Sound.giggle(2, 6, 0.2); G.shake = 0.45; for (const t of e.met) { const a = thing(t); a.act = G.t; a.fat.v -= 9; Sound[t.act](t.size); } const p = nosePlace(tmp); Bits.some('star', p.x, p.y, View.unit * 3, 8); n.tick = G.t; },
	grab(e) { G.orbs.push({ from: e.t, to: 'nose', t: G.t, d: 0.5, i: 0, n: 1 }); Sound.suck(0.5); Sound.gulp(3); if (G.nose) G.nose.fat.v += 5; },
	full() { if (G.nose) { G.nose.out = G.t; G.nose.burp = true; } Sound.gulp(3); },
	sneeze(e) {
		const n = G.nose; if (n) n.sneeze = G.t; Sound.sneeze(); const p = nosePlace(tmp); const x = p.x, y = p.y, u = View.unit;
		G.later = [[0.72, () => { G.shake = 1.4; G.stop = 0.06; Bits.add({ kind: 'flash', x, y, r: u * 5, r2: u * 30, d: 0.4 }); Bits.confetti(x, y, u * 6, 60); for (let i = 0; i < 9; i++) Bits.add({ kind: 'hat', i, x, y, vx: (Math.random() - 0.5) * u * 45, vy: -u * (18 + Math.random() * 18), g: u * 40, r: u * 1.1, d: 2.2, vr: 5, hold: 0.85, floor: y - u * 2 + Math.random() * u * 4 }); for (let i = 0; i < e.n; i++) G.orbs.push({ from: { sx: x, sy: y }, to: 'cat', t: G.t, d: 0.9 + i * 0.08, i, n: e.n, burst: true }); if (n) n.out = G.t; }]];
	},
	gone() { G.nose = null; },
	won() { G.mode = 'dawn'; G.dawn = 0; Log.end('won'); if (G.lastMachine && !G.trophies.includes(G.lastMachine)) G.trophies.push(G.lastMachine); store.set('webnight.toys', G.trophies); store.set('webnight.best', Math.max(store.get('webnight.best', 0), G.night)); Sound.won(); },
	lost() { G.mode = 'lost'; G.lose = 0; Log.end('lost'); Sound.lost(); },
};
function hill(act) { // the great scene: the whole yard takes part
	G.great = { act, t: G.t }; for (const v of G.men.values()) if (!v.hop && act !== 'light') hopAway(v, act, 1);
	if (act === 'bounce' || act === 'throw' || act === 'ring') for (const a of G.things) a.fat.v += 5;
}
function nosePlace(into) { return spot(0, 15.5, 4, into); }

// ── hands ──
const GRAB = 22, SNAP = 34;
function ringOf(a) { return Math.max(GRAB + 4, a.size.x * a.p.k * 0.5); }
function middle(a) { return a.p.y - Math.min(a.size.x * a.p.k * 0.34, 60); }
function thingAt(x, y, more, may) { let best = null, far = 1e9; for (const a of G.things) { if (may && !may(a)) continue; const d = Math.hypot(x - a.p.x, (y - middle(a)) * 1.05) - ringOf(a); let v = d - (G.r.crowd.some((m) => m.way === a.t.way && Rules.beats(a.t.size, m.size)) ? 6 : 0); if (a.t.ready > G.r.now && !a.t.lights) v += 8; if (d < more && v < far) { far = v; best = a; } } return best; }
function lightAt(x, y) { for (const a of G.things) if (a.t.lights && a.up && Math.hypot(x - a.up.x, y - a.up.y) < Math.max(24, a.up.r * 1.6)) return a; return null; }
function manAt(x, y) { let best = null, far = 1e9; for (const v of G.men.values()) { const h = v.size.x * v.p.k, d = Math.hypot(x - v.p.x, y - (v.p.y - h * 0.45)) - Math.max(20, h * 0.5); if (d < 8 && d < far) { far = d; best = v; } } return best; }
const catAt = (x, y) => { const c = G.cat, h = c.size.x * c.p.k; return Math.hypot(x - c.p.x, y - (c.p.y - h * 0.5)) < Math.max(30, h * 0.6); };
function leapOn(v) { if (G.r.bump(v.m)) { Log.did('bumps'); G.hint.bumped = true; G.tap = null; return true; } if (!G.tap) { v.fat.v += 2; Sound.no(); } G.tap = { v, until: G.t + 1.1 }; return false; } // a tap that comes too early is kept for a moment
function noseAt(x, y) { const n = G.nose; if (!n || !n.spot) return false; return Math.hypot(x - n.spot.x, y - n.spot.y) < Math.max(34, n.spot.r * 1.5); }
function down(x, y) {
	if (G.mode === 'dawn' || G.mode === 'lost') { if ((G.mode === 'dawn' ? G.dawn : G.lose) > 1.6) again(); return; }
	if (G.mode !== 'play') return;
	if (noseAt(x, y)) { if (G.r.poke()) Log.did('bumps'); else G.tap = { until: G.t + 1.6 }; return; }
	const lit = lightAt(x, y), v = manAt(x, y), a = lit || thingAt(x, y, 6, (b) => b.t.lights > 0), c = catAt(x, y);
	if (v && !lit && (!a || Math.hypot(x - v.p.x, y - v.p.y + v.size.x * v.p.k * 0.45) < Math.hypot(x - a.p.x, y - middle(a)) * 0.8)) { G.drag = { v, x, y, x0: x, y0: y, t: G.t, from: null }; v.fat.v -= 3; if (!a) { leapOn(v); G.drag = null; } else G.drag.from = a; return; }
	if (G.pick) { const to = thingAt(x, y, 14); const from = G.pick; G.pick = null; if (to && to !== from) { send(from, to, 1); return; } }
	const from = a || (c && (G.r.hand > 0 || true) ? 'cat' : null);
	if (from) { G.drag = { from, x, y, x0: x, y0: y, t: G.t, to: null, since: 0, n: 0, steps: 0, wob: spring(0, 140, 7) }; if (from !== 'cat') { from.fat.v -= 4; Sound.grab(from.t.lights); } else G.cat.fat.v -= 3; return; }
	const any = thingAt(x, y, 8); if (any) { any.fat.v -= 3; Sound.no(); any.wave = G.t; } else { const p = spot(ground(x, y).x, ground(x, y).z, 0, tmp); Bits.dust(p.x, p.y, View.unit * 0.7, 3); }
}
function move(x, y) { const d = G.drag; if (!d) return; d.wob && (d.wob.v += (x - d.x) * 0.2); d.x = x; d.y = y; if (!d.far && Math.hypot(x - d.x0, y - d.y0) > 9) { d.far = true; if (d.v) { d.v = null; d.to = null; d.since = 0; d.n = 0; d.steps = 0; d.wob = spring(0, 140, 7); } Sound.stretch(0.5); } }
function plan(d) { // how many lights go along if one lets go now
	const has = d.from === 'cat' ? G.r.hand : d.from.t.lights; if (!d.to || d.to === 'cat') return { n: has, size: 0 };
	const t = d.to.t, coming = G.r.air.reduce((n, a) => n + (a.to === t ? a.n : 0), 0), now = t.lights + coming, all = has + (d.from === 'cat' ? 0 : G.r.hand); let size = Rules.sizeOf(now); const start = size;
	for (let i = 0; i < d.steps && size < 3; i++) if (i === 0 || Rules.COST[size + 1] - now <= all) size++;
	const want = Math.max(0, Rules.COST[size] - now); return { n: Math.min(has, want), extra: Math.min(G.r.hand, Math.max(0, want - has)) * (d.from === 'cat' ? 0 : 1), size: Rules.sizeOf(now + Math.min(all, want)), start };
}
function holdOn(dt) { // the bow snaps to rings; staying there gives one size more
	const d = G.drag; if (!d || !d.far || !d.from) return; swing(d.wob, dt);
	const to = thingAt(d.x, d.y, SNAP - 14, (a) => a !== d.from) || (d.from !== 'cat' && catAt(d.x, d.y) ? 'cat' : null);
	if (d.from !== 'cat' && !d.from.t.lights) { G.drag = null; return; }
	if (to !== d.to) { d.to = to; d.since = G.t; d.steps = to && to !== 'cat' ? 1 : 0; if (to) { Sound.snap(0); if (to !== 'cat') to.fat.v += 2.5; } }
	else if (to && to !== 'cat' && G.t - d.since > 0.42 * d.steps && d.steps < 3) { const was = plan(d); d.steps++; const p = plan(d); if (p.size > was.size) { Sound.snap(d.steps); to.fat.v += 3; } else { d.steps--; d.since = G.t + 99; } }
}
function send(from, to, steps) {
	const d = { from, to, steps }, p = plan(d), f = from === 'cat' ? 'cat' : from.t, t = to === 'cat' ? 'cat' : to.t; let n = G.r.draw(f, t, p.n); if (t !== 'cat' && p.extra) n += G.r.draw('cat', t, p.extra);
	if (n) { Log.did('moves'); G.hint.did++; } else Sound.no(); return n;
}
function up() {
	const d = G.drag; G.drag = null; if (!d) return;
	if (d.v) { leapOn(d.v); return; }
	if (!d.far) { if (d.from === 'cat') { G.cat.pose = 'giggle'; G.cat.until = G.t + 0.7; Sound.giggle(0, 3); } else if (d.from) { G.pick = d.from; Sound.call(); } return; }
	if (d.from === 'cat' && (!G.r.hand || !d.to)) { const v = manAt(d.x, d.y); if (v) leapOn(v); else { const p = ground(d.x, d.y); if (!G.cat.jump) { G.cat.jump = { t: G.t, x: G.cat.x, z: G.cat.z, at: { x: clamp(p.x, -30, 30), z: clamp(p.z, -18, 17) } }; G.cat.pose = 'air'; G.cat.until = G.t + 0.32; Sound.leap(0); } } return; }
	const t = d.to ? null : manAt(d.x, d.y); if (t && d.from === 'cat') { leapOn(t); return; }
	send(d.from, d.to || 'cat', d.steps);
}
function again() { const won = G.mode === 'dawn'; Sound.dong(); open(won ? G.night + 1 : G.night, true); }

// ── every frame ──
function update(dt) {
	if (G.stop > 0) { G.stop -= dt; dt *= 0.12; }
	G.t += dt; const r = G.r; if (!r) return;
	if (G.mode === 'play') {
		G.clock += dt; G.day = Math.max(0, G.day - dt * 0.9);
		r.step(dt); if (r.machine) G.lastMachine = r.machine.id;
		for (const e of r.events) Hear[e.type]?.(e); r.events.length = 0; holdOn(dt);
		if (G.tap) { const w = G.tap; if (G.t > w.until || (w.v && !r.crowd.includes(w.v.m))) G.tap = null; else if (r.cat.ready <= r.now) { if (w.v) { if (r.bump(w.v.m)) { Log.did('bumps'); G.hint.bumped = true; } G.tap = null; } else if (r.poke()) { Log.did('bumps'); G.tap = null; } } }
	} else if (G.mode === 'dawn') { G.dawn += dt; G.day = clamp((G.dawn - 0.5) / 1.2); }
	else if (G.mode === 'lost') { G.lose += dt; G.small = mix(1, 0.24, ease.io(clamp((G.lose - 0.9) / 1.1))); }
	if (G.mode !== 'lost') G.small += (1 - G.small) * (1 - Math.exp(-dt * 7));
	if (G.later) { G.later = G.later.map(([t, f]) => [t - dt, f]).filter(([t, f]) => (t <= 0 ? (f(), false) : true)); if (!G.later.length) G.later = null; }
	G.shake = Math.max(0, G.shake - dt * 2.4);
	for (const a of G.things) {
		const t = a.t, day = G.mode === 'dawn' && G.day > 0.5, panting = !day && t.ready > r.now && t.why === 'breath'; a.panting = panting; if (day && !a.day) { a.fat.v += 6; a.wake = G.t; } a.day = day; // in the morning everybody is awake
		a.size.to = (day ? Math.max(WIDE[1], WIDE[t.size]) : WIDE[t.size]) * (G.drag && G.drag.to === a ? 1.08 : 1); a.size.k = t.size > a.was ? 130 : 210; a.was = t.size; swing(a.size, dt); swing(a.fat, dt); swing(a.lean, dt); a.open += ((t.lights || panting || day ? 1 : 0) - a.open) * (1 - Math.exp(-dt * 8)); spot(a.x, a.z, 0, a.p);
		a.breath = panting ? clamp(1 - (t.ready - r.now) / (t.breath || 4)) : 1;
		if (panting && t.lights && G.mode === 'play') { a.pant = (a.pant || 0) - dt; if (a.pant <= 0) { a.pant = 0.42; Sound.pant(t.size); } a.calls = (a.calls ?? 1) - dt; if (a.calls <= 0) { a.calls = 2.2; Sound.call(); } } else a.calls = 0.5;
	}
	seeMen(dt);
	for (let i = 0; i < G.rollers.length; i++) { // up, down, and then like a cheese
		const o = G.rollers[i], u = (G.t - o.t) / o.air;
		if (u < 1) { const at = way(o.way, o.d, tmp); o.x = mix(o.from.x, at.x, u); o.z = mix(o.from.z, at.z, u); o.y = mix(o.y0, 0, u) + ease.hop(u) * o.h; o.turn += dt * 9 * (o.flip ? 1 : -1); }
		else { if (!o.down) { o.down = true; spot(o.x, o.z, 0, tmp); Bits.dust(tmp.x, tmp.y, o.size * tmp.k * 0.3, 6); } o.v = Math.min(46, o.v + dt * 42); o.d += o.v * dt; if (o.d < 59) { const at = way(o.way, o.d, tmp); o.x += (at.x - o.x) * 0.4; o.z += (at.z - o.z) * 0.4; } else o.z += o.v * dt; o.y = Math.abs(sin((G.t - o.t) * 9)) * o.size * 0.22 * clamp(1.6 - (G.t - o.t) * 0.4, 0.3, 1); o.turn += ((o.v * dt) / (o.size * 0.42)) * (o.x < 0 ? 1 : -1); if (Math.random() < dt * 7) { spot(o.x, o.z, 0, tmp); Bits.dust(tmp.x, tmp.y, o.size * tmp.k * 0.16, 2); } }
		spot(o.x, o.z, o.y, o.p); if (o.z > 34) G.rollers.splice(i--, 1);
	}
	const c = G.cat; swing(c.size, dt); swing(c.fat, dt);
	if (c.jump) { const j = c.jump, u = clamp((G.t - j.t) / 0.32), to = j.machine ? { x: G.nose?.sx ?? 0, z: G.nose?.sz ?? 14 } : j.at || { x: j.to.x + (c.x < j.to.x ? -1.6 : 1.6), z: j.to.z + 0.6 }; c.x = mix(j.x, to.x, u); c.z = mix(j.z, to.z, u); c.y = ease.hop(u) * 6; c.flip = to.x > j.x; if (u >= 1) { c.jump = null; c.y = 0; c.fat.v -= 6; if (!j.at) { c.pose = 'hit'; c.until = G.t + 0.35; } c.home = G.t + (j.at ? 6 : 0.9); } }
	else if (G.t > (c.home ?? 0) && Math.hypot(c.x - NEST.x, c.z - NEST.z) > 0.3) { const d = Math.hypot(NEST.x - c.x, NEST.z - c.z), v = Math.min(d, dt * 16); c.x += ((NEST.x - c.x) / d) * v; c.z += ((NEST.z - c.z) / d) * v; c.flip = NEST.x > c.x; c.y = Math.abs(sin(G.t * 11)) * 0.7; } else if (!c.jump) c.y *= 0.8;
	if (G.t > c.until) { c.pose = sin(G.t * 1.3) > 0.985 ? 'blink' : 'stand'; const rest = r.hand >= 8 ? 3 : r.hand >= 3 ? 2 : 0; if (!c.jump) { c.form = rest > 1 ? 1 : 0; c.size.to = CATS[c.form]; } }
	spot(c.x, c.z, c.y, c.p);
	if (G.nose) { const n = G.nose; n.x.to = n.out ? 0 : 1; swing(n.x, dt); swing(n.fat, dt); }
	if (G.mode === 'play' && r.crowd.length) { G.hum -= dt; if (G.hum <= 0) { G.hum = 0.5; Sound.hum(r.crowd.length, Math.max(...r.crowd.map((m) => m.size))); } }
	for (let i = 0; i < G.orbs.length; i++) if (G.t - G.orbs[i].t > G.orbs[i].d) G.orbs.splice(i--, 1);
	Bits.step(dt);
}
