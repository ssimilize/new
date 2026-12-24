// ── Game ── one beat after the other
const { FIGHTS, Fight, COST, top } = Rules, WINS = Rules.WIN;
const query = new URLSearchParams(location.search), SPEED = Number(query.get('speed')) || 1;
const canvas = document.getElementById('stage'), g = canvas.getContext('2d', { alpha: false });
const MAMA = 'staticat';
let W = 0, H = 0, U = 0, LAD = 0, now = 0, seenReal = performance.now(), touch = matchMedia('(pointer: coarse)').matches;
const G = { mode: 'load', at: 0, index: 0, me: null, foe: null, fight: null, beat: null, show: null, friends: [], extra: 0, tries: 0, flights: [], hits: [], cam: { hy: 0.62, lc: 0, zoom: 1, vz: 0, shake: 0, roll: 0, vr: 0 }, plate: { now: 0, old: 0, u: 1 }, foeSeen: 0, vamp: 0, stars: { me: 0, foe: 0, meAt: -9, foeAt: -9 }, slot: [0, 0, 0, 0], nope: [0, 0, 0, 0], press: 0, best: 0 };

function resize() {
	W = Math.max(320, window.innerWidth); H = Math.max(200, window.innerHeight);
	const ratio = Math.min(window.devicePixelRatio || 1, 2, Math.sqrt((2560 * 1440) / (W * H)));
	canvas.width = Math.round(W * ratio); canvas.height = Math.round(H * ratio); canvas.ratio = ratio;
	LAD = clamp(H * 0.2, 70, 148); U = W - LAD * 0.85;
	document.getElementById('help').style.right = H < 420 ? `${LAD + 4}px` : ''; // on a small screen my stars stand in that corner
}
window.addEventListener('resize', resize); resize();
const X = (x) => x * U, feet = (lk, Y) => (G.cam.hy + (Math.exp(G.cam.lc) - Y) * Math.exp(lk)) * H;
const exact = () => now + Math.min(0.1, (performance.now() - seenReal) / 1000) * SPEED;
const home = () => layout(G.me.size, G.foe.hidden ? G.foeSeen : G.foe.size);
const other = (b) => (b === G.me ? G.foe : G.me);
const headOf = (b) => [X(b.x), feet(b.lk, b.h * 0.8)], sizeOf = (b) => b.h * Math.exp(b.lk) * H;

// ── Log ── every fight, kept here and, where there is one, in the database of the page
const Log = {
	db: null,
	async wake() { try { this.db = window.claude?.use ? await window.claude.use('db') : null; } catch { this.db = null; } },
	keep(entry) {
		try { const list = JSON.parse(localStorage.getItem('webring.log') || '[]'); list.push(entry); localStorage.setItem('webring.log', JSON.stringify(list.slice(-200))); } catch { /* a frame without storage */ }
		(window.webringLog ||= []).push(entry);
		try { this.db?.doc(`plays/${entry.time}`).set(entry)?.catch?.(() => {}); } catch { /* the page works without it */ }
	},
	fight(result) {
		if (!G.fight || G.logged) return; G.logged = true;
		const f = G.fight;
		this.keep({ time: `${Date.now()}`, kind: 'fight', fight: f.def.id, try: G.tries + 1, result, beaten: f.def.endless ? f.foes : undefined, extra: G.extra, friend: G.hadFriend || undefined, likes: f.fav >= 0 ? f.fav : undefined, hearts: f.fav >= 0 ? f.loved : undefined, hugs: f.hugs || undefined, seconds: +(now - G.began).toFixed(1), screen: `${W}x${H}`, touch, speed: SPEED === 1 ? undefined : SPEED, beats: f.log });
	},
	get done() { try { return JSON.parse(localStorage.getItem('webring.done') || '{}'); } catch { return {}; } },
	set done(v) { try { localStorage.setItem('webring.done', JSON.stringify(v)); } catch { /* */ } },
};

const timers = [];
const later = (seconds, fn) => timers.push({ at: now + seconds, fn });

// ── Changing size ──
function pop(b, size, o = {}) {
	const from = b.size, x = X(b.x), y = feet(b.lk, 0), was = sizeOf(b);
	b.size = size; b.mood = null; b.lights = 0;
	b.vs += from < size ? 9 : -9; b.squash = from < size ? 0.28 : -0.22;
	if (o.frame !== '') b.show(o.frame || 'yell', o.hold ?? 0.36, now);
	if (o.quiet) return;
	const S = clamp(Math.max(was, (TALL[size] / TALL[from]) * was * 0.8), H * 0.2, H * 0.8);
	Bits.add({ kind: 'ring', x, y, r: S * 0.15, r2: S * 0.85, w: S * 0.09, c: '#fff6c8', d: 0.34, back: true });
	Bits.add({ kind: 'flash', x, y: y - S * 0.4, r: S * 0.4, r2: S * 1.0, d: 0.18, back: true });
	Bits.dust(x, y, S * 0.42, size >= 2 ? 10 : 6);
	Bits.sparks(x, y - S * 0.4, S * 0.5, 10, '#fff1a8');
	if (size > from || o.loud) { G.cam.shake = Math.max(G.cam.shake, [0, 0.003, 0.009, 0.022][size]); }
	if (!o.mute) Sound.pop(from, size);
}
function fly(from, to, n, start = 0) { // lights from one to the other, one after the other
	for (let i = 0; i < n; i++) G.flights.push({ from, to, t0: now + start + i * Math.min(0.09, 0.6 / n), d: 0.55, i, side: (i % 2 ? 1 : -1) * (0.3 + Math.random() * 0.5) });
}

// ── A fight ──
const rung = (i) => { const gap = H * 0.014, s = Math.min(LAD - 12, (H - gap * 5 - H * 0.12) / 4); return { x: W - s - Math.max(8, H * 0.016), y: H - (s + gap) * (i + 1), s, gap }; };
const tag = () => { const s = clamp(H * 0.085, 34, 62); return { x: H * 0.03, y: H * 0.03, s, w: s * 4.35, h: s * 1.85 }; };
const favSpot = () => { const r = rung(Math.max(0, G.fight.fav)); return [r.x + r.s * 0.84, r.y + r.s * 0.14]; }, heartSpot = (i) => { const t = tag(); return [t.x + t.s * (0.55 + i * 0.85), t.y + t.h + t.s * 0.52]; };
function glide(from, to, d, done) { G.glides.push({ from, to, t0: now, d, done }); } // a heart on its way, from a place to a place
function wish() { // it looks at you, and one of your shapes gets a heart: that is how it would love to be beaten
	const f = G.fight; G.wish = 0; G.hearts = { n: f.fav >= 0 ? f.who.pool : 0, at: [] };
	if (f.fav >= 0) later(0.4, () => glide(headOf(G.foe), favSpot, 0.6, () => { G.wish = now; Sound.ding(3); }));
}
function heartFlies(got) { // it has popped smaller: did it get its wish?
	const i = G.hearts.at.length, mine = { got, t: got ? 1e9 : now }; G.hearts.at.push(mine);
	if (got) glide(headOf(G.foe), () => headOf(G.me), 0.55, () => { G.me.vs += 5; glide(headOf(G.me), () => heartSpot(i), 0.5, () => { mine.t = now; G.loved++; Sound.heart(); }); });
	else G.missed = now;
}
function hug() { // all its hearts: it jumps into your arms, and off they roll
	const { me, foe } = G; G.show.meFree = G.show.foeFree = true; if (me.size) pop(me, 0, { frame: 'shock', hold: 0.2 }); G.foeSeen = 0; foe.size = 0; me.mood = foe.mood = 'glad';
	G.hug = { t0: now + 0.12 }; Sound.whoosh(0, 0.3);
	later(HUG.leap + 0.12, () => { Sound.boing(0, 1.3); Sound.giggle(0, 14, 0.05); Sound.heart(); G.cam.vz += 0.8; Bits.dust(X(0.68), H * 0.88, H * 0.25, 10); });
	for (let i = 0; i < 22; i++) later(0.6 + i * 0.1, () => Bits.add({ kind: 'heart', x: X(0.5 + (Math.random() - 0.5) * 0.3), y: H * (0.5 + Math.random() * 0.2), vy: -H * 0.32, vx: (Math.random() - 0.5) * H * 0.2, r: H * 0.015, r2: H * (0.025 + Math.random() * 0.03), d: 1.1 }));
	later(HUG.leap + HUG.roll, () => Sound.heart());
}
function letGo() { if (G.hug) for (const b of [G.me, G.foe]) { b.x = pose(b).x; b.mood = null; } G.hug = null; }
function enter(index, again) {
	const def = FIGHTS[index];
	if (!again) G.tries = 0;
	Object.assign(G, { index, at: now, logged: false, show: null, beat: null, flights: [], began: now, hadFriend: G.friends.length > 0, comet: null, cloud: null });
	Object.assign(G, { glides: [], hug: null, wish: 0, missed: -9, loved: 0, thought: null, hearts: { n: 0, at: [] } });
	Bits.list.length = 0; timers.length = 0;
	G.fight = new Fight(def, { extra: def.mine >= 8 ? 0 : G.extra, friend: G.friends.length > 0, tries: G.tries });
	G.me = new Body('me', MAMA, 0); G.foe = new Body('foe', G.fight.line, G.fight.pool); G.foeSeen = G.foe.size;
	const h = home(); G.me.x = h.me.x; G.me.lk = Math.log(h.me.k); G.foe.x = h.foe.x; G.foe.lk = Math.log(h.foe.k); G.cam.hy = h.hy; G.cam.lc = Math.log(h.c);
	G.plate = { now: h.lo, old: h.lo, u: 1 };
	Object.assign(G.stars, { me: 0, foe: 0 }); document.body.className = 'fight';
	Pics.line(G.fight.line); Pics.meadows(index); later(2.5, ahead);
}
function ahead() { // fetches who comes next, lets go of who is done: all six at once would be too much for a phone
	const f = G.fight, E = Rules.ENDLESS, next = f.def.endless ? E[(f.foes + 1) % E.length].line : FIGHTS[Math.min(4, G.index + 1)].line || E[0].line;
	Pics.forget([`${MAMA}_`, `${f.line}_`, `${next}_`, 'prop_', ...[1, 2, 3, 4].map((n) => `meadow_${n}${HOUR[G.index]}`), ...FACES.map((l) => `${l}_1_`)]);
	Pics.line(next); if (!f.def.endless) Pics.meadows(Math.min(4, G.index + 1));
}
function begin() { // the bow
	G.mode = 'intro'; G.at = now; G.began = now; G.vamp = 0;
	G.foe.show('yell', 0.7, now); G.foe.vs = 10; G.me.show('win1', 0.25, now); G.me.vs = 6;
	Sound.growl(G.foe.size); G.cam.shake = 0.006 * G.foe.size;
	Bits.dust(X(G.foe.x), feet(G.foe.lk, 0), sizeOf(G.foe) * 0.4, 8);
	wish();
}
function beat(start) {
	const p = G.fight.plan(), q = p.T / 4;
	G.mode = 'beat';
	G.beat = { start, p, q, T: p.waits ? Infinity : p.T, popped: 0, open: false, closed: false, answer: null, tapAt: null, taps: 0, nextQ: 0 };
	if (p.comet) { G.comet = { t0: start + 0.12 * p.T, t1: start + p.T }; Sound.whistle(p.T * 0.85 / SPEED); }
	G.friendHop = 0;
}
function foePops(i) {
	const b = G.beat, p = b.p, one = p.pops[i], foe = G.foe;
	b.popped = i + 1; b.lastPop = b.start + one.at * p.T; b.open = true;
	if (G.show) G.show.foeFree = true;
	const last = i === p.pops.length - 1;
	if (p.cloud && last) {
		G.foeSeen = foe.size; foe.hidden = true; G.cloud = { t0: now, t1: b.start + p.T * 0.84 };
		foe.size = one.body; foe.lh = Math.log(TALL[one.body]); foe.vh = 0; foe.mood = null; Sound.puff(); Sound.growl(one.body);
		return;
	}
	if (one.same) { foe.mood = null; foe.vs += 7; foe.show(p.frozen ? 'shock' : 'yell', 0.4, now); Sound.growl(foe.size, 0.8); return; }
	pop(foe, one.body, { frame: one.bluff ? 'sneak' : 'yell', hold: one.bluff ? 9 : 0.42, loud: true, mute: false });
	G.foeSeen = one.body;
	Sound.growl(one.body, one.bluff ? 0.35 : 1);
}
function uncloud() { const foe = G.foe; G.cloud = null; foe.hidden = false; G.foeSeen = foe.size; foe.show('yell', 0.3, now); foe.vs = 9; const S = H * 0.5; for (let i = 0; i < 9; i++) { const a = (i / 9) * TAU; Bits.add({ kind: 'fog', x: X(foe.x) + Math.cos(a) * S * 0.2, y: H * 0.55 + Math.sin(a) * S * 0.2, vx: Math.cos(a) * S * 1.6, vy: Math.sin(a) * S * 1.1, drag: 3, r: S * 0.24, r2: S * 0.36, d: 0.45 }); } }

function choose(size) { // a tap on the ladder
	const b = G.beat;
	Sound.wake();
	if (G.mode !== 'beat' || !b || b.closed) return;
	if (!b.open || !G.fight.can(size)) { G.nope[size] = now; Sound.no(); return; }
	if (b.answer === size) return;
	const t = exact() - b.start;
	b.answer = size; b.tapAt = t; b.taps++; G.slot[size] = now;
	if (G.show) G.show.meFree = true;
	if (b.p.waits && b.T === Infinity) b.T = Math.ceil((t + 0.72) / b.q) * b.q;
	const sharp = b.T - t < 0.32; b.sharp = sharp;
	pop(G.me, size, { frame: 'yell', hold: 0.22 });
	Sound.tick(size, sharp);
	if (sharp) Bits.sparks(X(G.me.x), feet(G.me.lk, G.me.h * 0.5), H * 0.3, 14, '#5ff0ff');
}
function strike() { // the bolt
	const b = G.beat, foe = G.foe;
	Sound.wake();
	if (G.mode !== 'beat' || !b || b.closed || !b.open || foe.hidden) return;
	if (!G.fight.bolt(foe.size)) { G.press = now; Sound.no(); return; }
	b.popped = b.p.pops.length; foe.charged = now + 9; foe.show('shock', 0.5, now); foe.vs = 12; G.boltAt = now; G.cam.shake = 0.012; Sound.zap();
	Bits.sparks(...headOf(foe), sizeOf(foe) * 0.6, 26, '#5ff0ff');
}
function close() {
	const b = G.beat, me = G.me, foe = G.foe;
	b.closed = true;
	if (foe.hidden) uncloud();
	const early = b.answer === null ? 9 : Math.max(0, b.T - b.tapAt);
	const out = G.fight.clash(b.answer, early, { ms: b.answer === null ? null : Math.round((b.tapAt - b.p.final.at * b.p.T) * 1000), taps: b.taps });
	if (out.slept) { if (G.show) G.show.meFree = true; pop(me, out.answer, { frame: 'shock', hold: 0.4 }); }
	const win = out.res > 0 ? me : foe;
	G.show = { start: b.start + b.T, kind: kindOf(win.size, other(win).size, G.fight.beat), win, lose: other(win), out, hit: false, end: b.start + b.T + 1.25 };
	G.turn = (G.turn || 0) + 1;
}
function impact() { // the beat itself
	const s = G.show, { win, lose, out, kind } = s, x = X(lose.x), y = feet(lose.lk, lose.h * 0.35), S = Math.max(sizeOf(lose), H * 0.22), big = Math.max(win.size, lose.size);
	s.hit = true; s.at = kind === 'bump' ? [(X(win.x) + x) / 2, y] : kind === 'ear' ? [x + X(0.02), feet(lose.lk, lose.h * 0.74)] : [x, y];
	G.cam.vz += [0.7, 0.9, 1.3, 1.9][big]; G.cam.shake = Math.max(G.cam.shake, [0.006, 0.011, 0.02, 0.034][big] * (kind === 'under' || kind === 'ear' ? 0.6 : 1)); G.cam.vr += (win === G.me ? -1 : 1) * 0.12 * (big + 1);
	Sound.thump(big);
	if (kind === 'under' || kind === 'ear') { Sound.boing(0.02, kind === 'ear' ? 0.7 : 1); Sound.giggle(lose.size, 9, 0.12); if (lose.size === 3) later(0.33, () => { G.cam.shake = 0.03; Sound.thump(3); Bits.dust(X(lose.x), feet(lose.lk, 0), sizeOf(lose) * 0.7, 14); }); }
	else if (kind === 'catch') { Sound.whoosh(0, 0.3); Sound.giggle(0, 5, 0.3); }
	else { Sound.boing(0.05, [1.4, 1.1, 0.8, 0.55][lose.size]); if (kind === 'cork') Sound.whoosh(0.1, 0.3); }
	if (kind === 'bump' && s.win) Bits.sparks(...s.at, H * 0.5, 16, '#5ff0ff');
	const base = feet(lose.lk, 0);
	Bits.dust(x, base, S * 0.6, 8 + big * 3); Bits.sparks(...s.at, S * 0.7, 16);
	Bits.add({ kind: 'ring', x, y: base, r: S * 0.2, r2: S * 1.5, w: S * 0.08, c: '#ffffff', d: 0.4, back: true });
	// stars
	const who = win === G.me ? 'foe' : 'me', hx = X(lose.x), hy = clamp(feet(lose.lk, lose.h * 0.9), H * 0.12, H * 0.9);
	for (let i = 0; i < out.worth; i++) { Bits.add({ kind: 'star', x: hx, y: hy, vx: (i - (out.worth - 1) / 2) * H * 0.5, vy: -H * 0.9, g: H * 2.2, r: H * 0.02, r2: H * 0.055, d: 0.6, vr: 9, hold: 0.7 }); }
	G.stars[`${who}At`] = now;
	if (who === 'foe') { Sound.star(Math.min(5, G.stars.foe)); G.stars.foe += out.worth; Bits.confetti(hx, hy, H * 0.55, 12); } else { G.stars.me = Math.min(3, G.stars.me + out.worth); }
	if (out.saved) { G.friendHop = now; Sound.heart(); G.stars.me = 2; for (let i = 0; i < 6; i++) Bits.add({ kind: 'heart', x: X(G.me.x) + (Math.random() - 0.5) * H * 0.3, y: feet(G.me.lk, 0) - H * 0.1, vy: -H * 0.35, r: H * 0.02, r2: H * 0.035, d: 1, t: -i * 0.06 }); }
	G.comet = null; G.foe.charged = Math.min(G.foe.charged, G.fight.frozen ? 9e9 : 0);
	const T = s.start;
	if (out.over === 'won') { G.mode = 'sit'; G.at = T; G.step = 0; Log.fight('won'); const d = Log.done; d[G.fight.def.id] = 1; Log.done = d; }
	else if (out.over === 'lost') { G.mode = 'lost'; G.at = T; G.step = 0; if (G.fight.def.endless) G.best = Math.max(G.best, G.fight.foes); Log.fight('lost'); }
	else if (out.next) { G.mode = 'swap'; G.at = T; G.step = 0; }
	else if (out.shrunk) { G.mode = 'breath'; G.at = T; G.step = 0; }
	else beat(T);
}

// ── Every frame ──
function vamp(q, calm = true) { // music while nothing is counted
	if (G.vamp === 0 || G.vamp < now - 1) { G.vamp = now + 0.05; G.vn = 0; }
	while (G.vamp < now + 0.12) { Sound.quarter({ t: (G.vamp - now) / SPEED, q: q / SPEED, n: G.vn % 4, beat: Math.floor(G.vn / 4), id: FIGHTS[G.index].id, calm, small: 0, quiet: true }); G.vamp += q; G.vn++; }
}
function update(dt) {
	for (let i = timers.length - 1; i >= 0; i--) if (now >= timers[i].at) timers.splice(i, 1)[0].fn();
	const { me, foe, cam } = G, b = G.beat, f = G.fight; let since = now - G.at;
	if (G.mode === 'title') { foe.mood = null; if (Sound.on && G.woke) vamp(0.62); }
	if (G.mode === 'intro') { const q = f.def.slow * 0.55; vamp(q, false); if (since > q * 2) beat(G.at + q * 2); }
	if (G.mode === 'beat' && b) {
		const t = now - b.start;
		while (b.start + b.nextQ * b.q < now + 0.1 && b.nextQ * b.q < b.T - 0.03) {
			const n = b.nextQ++, at = b.start + n * b.q;
			Sound.quarter({ t: (at - now) / SPEED, q: b.q / SPEED, n, beat: f.beat, id: f.def.id, roll: (n + 1) * b.q > b.T - 0.03 && b.T < Infinity, calm: n >= 4 && b.T === Infinity, small: (2 - f.pool) * (f.def.endless ? 1 : 0) });
		}
		const p = b.p;
		if (!p.struck && b.popped < p.pops.length && t >= p.pops[b.popped].at * p.T) foePops(b.popped);
		if (G.cloud && now > G.cloud.t1) uncloud();
		if (!b.closed && t >= b.T - 0.045) close();
		if (b.closed && now >= G.show.start && !G.show.hit) { impact(); since = now - G.at; } // a new scene has begun: its own time, not that of the last one
	}
	if (f.def.think) { const c = G.beat, v = G.mode === 'beat' && c && f.pool > 0 ? (c.open ? f.next : c.p.final.body) : -1; if (!G.thought || G.thought.v !== v) G.thought = { v, t: now }; }
	if (G.mode === 'breath') {
		vamp(0.3, false);
		if (G.step === 0 && since > 0.62) { G.step = 1; const was = foe.size, got = COST[f.pool + 1] - COST[f.pool]; G.show.foeFree = true; fly(foe, me, got); pop(foe, Math.min(was, f.pool), { frame: 'shock', hold: 0.7, loud: true }); G.foeSeen = foe.size; G.stars.foe = 0; foe.charged = 0; if (G.show.out.heart !== undefined) heartFlies(G.show.out.heart); }
		if (since > 1.5) { G.vamp = 0; beat(now); }
	}
	if (G.mode === 'sit') {
		if (G.step === 0 && since > 0.72) { G.step = 1; G.show.foeFree = true; const got = f.log.length && f.def.sits ? COST[f.def.pool] : 0; if (got) fly(foe, me, got); if (foe.size !== 0) pop(foe, 0, { frame: 'shock', hold: 0.3 }); foe.mood = 'giggle'; G.foeSeen = 0; Sound.giggle(0, 8, 0.2); }
		if (G.step === 1 && since > 1.05) { G.step = 2; G.show.meFree = true; me.mood = 'glad'; Sound.win(); G.stars.foe = 0; Bits.confetti(X(0.5), H * 0.75, H * 0.8, 46); }
		if (G.step === 2 && G.show?.out.hug && !G.hug && since > 1.1) hug();
		if (G.step === 2 && since > (G.hug ? 4.1 : 2.35)) { G.mode = 'choice'; G.at = now; G.vamp = 0; }
	}
	if (G.mode === 'choice') vamp(0.62);
	if (G.mode === 'gift') { vamp(0.3, false); if (since > (G.gave ? 2.3 : 1.5)) { const next = Math.min(4, G.index + 1); enter(next); begin(); } }
	if (G.mode === 'swap') {
		vamp(0.3, false);
		if (G.step === 0 && since > 0.7) { G.step = 1; G.show.foeFree = true; G.show.meFree = true; foe.mood = 'giggle'; me.mood = 'glad'; Sound.giggle(0, 6); Sound.star(4); Bits.confetti(X(foe.x), H * 0.6, H * 0.6, 26); G.stars.me = f.mine; G.stars.foe = 0; Pics.line(f.line); }
		if (G.step === 1 && G.show.out.hug && !G.hug && since > 1.1) hug();
		const longer = G.hugged || G.hug ? 2.5 : 0;
		if (G.step === 1 && since > 1.5 + longer) { G.step = 2; G.hugged = !!G.hug; letGo(); G.leave = now; Sound.whoosh(); }
		if (G.step === 2 && since > 1.85 + longer) { G.step = 3; const old = G.foe; G.foe = new Body('foe', f.line, f.pool); G.foe.x = -0.5; G.foe.lk = old.lk; G.foeSeen = f.pool; G.stars.foe = 0; G.leave = 0; G.show = null; me.mood = null; G.foe.show('yell', 0.8, now); later(0.8, ahead); Sound.growl(f.pool); G.cam.shake = 0.006 * f.pool; wish(); }
		if (since > 2.7 + longer) { G.hugged = false; G.vamp = 0; beat(now); }
	}
	if (G.mode === 'lost') {
		if (G.step === 0 && since > 0.7) { G.step = 1; G.show.foeFree = G.show.meFree = true; me.mood = 'giggle'; foe.mood = 'glad'; Sound.lose(); }
		if (G.step === 1 && since > 1.5 && f.def.endless) { G.step = 2; ask(true); }
		if (since > 1.4) vamp(0.62);
	}
	if (b && b.answer === null && b.p.waits && b.p.hint < 0 && b.open && now - b.lastPop > 2.6) b.p.hint = b.p.right.length ? b.p.right[0] : b.p.final.body;
	const h = home(), u = 1 - Math.exp(-dt * 12);
	me.step(dt, h.me, now); foe.step(dt, G.leave ? { x: -0.6, k: h.foe.k } : h.foe, now);
	cam.hy = mix(cam.hy, h.hy, u); cam.lc = mix(cam.lc, Math.log(h.c), u);
	const near = b && G.mode === 'beat' && b.T < Infinity ? clamp((now - b.start - b.T + b.q) / b.q) : 0;
	cam.vz += ((1 + 0.035 * near - cam.zoom) * 210 - cam.vz * 21) * dt; cam.zoom = clamp(cam.zoom + cam.vz * dt, 0.97, 1.16);
	cam.vr += (-cam.roll * 260 - cam.vr * 15) * dt; cam.roll += cam.vr * dt; cam.shake *= Math.exp(-dt * 6.5);
	const plate = G.plate; if (plate.now !== h.lo) { plate.old = plate.now; plate.now = h.lo; plate.u = 0; } plate.u = Math.min(1, plate.u + dt / 0.3);
	for (const l of G.flights) if (!l.done && now > l.t0 + l.d) { l.done = true; Sound.ding(l.i); l.to.vs += 1.4; const [x, y] = headOf(l.to); Bits.sparks(x, y, H * 0.14, 5, GOLD); }
	G.flights = G.flights.filter((l) => !l.done);
	for (const l of G.glides.filter((l) => now >= l.t0 + l.d)) { G.glides.splice(G.glides.indexOf(l), 1); l.done?.(); }
	Bits.step(dt);
}

// ── After a fight ──
function decide(give) {
	if (G.mode !== 'choice') return;
	const { me, foe, fight: f } = G, got = f.lights - f.def.mine - (f.def.mine >= 8 ? 0 : G.extra);
	Log.keep({ time: `${Date.now()}c`, kind: 'choice', fight: f.def.id, give });
	letGo(); G.mode = 'gift'; G.at = now; G.vamp = 0; G.gave = give; me.mood = 'glad';
	if (give) {
		fly(me, foe, COST[f.def.pool], 0.05); pop(me, 0, { frame: 'win2', hold: 0.8 });
		later(0.62, () => { pop(foe, f.def.pool, { frame: 'win1', hold: 0.4, loud: true }); foe.mood = 'glad'; G.foeSeen = foe.size; Sound.heart(); Sound.growl(foe.size, 0.4); for (let i = 0; i < 16; i++) Bits.add({ kind: 'heart', t: -i * 0.05, x: X(0.5) + (Math.random() - 0.5) * H * 0.8, y: H * (0.45 + Math.random() * 0.4), vy: -H * 0.32, vx: (Math.random() - 0.5) * H * 0.1, r: H * 0.015, r2: H * (0.03 + Math.random() * 0.03), d: 1.2 }); });
		if (!G.friends.includes(foe.line)) G.friends.push(foe.line);
	} else {
		G.extra = Math.min(8, G.extra + Math.max(0, got)); foe.mood = 'shy';
		const best = top(f.lights); pop(me, best === me.size ? Math.max(0, best - 1) : best, { frame: 'win1', hold: 0.5, loud: true }); Sound.growl(me.size, 0.7);
	}
}
function again() { G.tries++; const { index } = G; ask(false); enter(index, true); begin(); }
async function open(index) { // from the first picture or the row of faces
	if (G.opening) return; G.opening = true; // a second tap while it loads
	Sound.wake(); G.woke = true; ask(false); enter(index); const line = FIGHTS[index].line || Rules.ENDLESS[0].line; await Pics.line(line);
	for (let n = 0; n < 40 && Pics.waiting([MAMA, line]); n++) await new Promise(requestAnimationFrame);
	G.opening = false; begin();
}
