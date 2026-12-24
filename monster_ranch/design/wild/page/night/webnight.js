// Written by make/build.py from make/parts: change it there.
(() => {
'use strict';
// ── Rules ── pure: no picture, no clock, no Math.random. Numbers are those of design/wild/home/night.py; what differs says so.
const Rules = (() => {
	const COST = [0, 1, 3, 8]; // lights: kitten, horse, house, hill
	const SPEED = [6.5, 5.0, 3.6, 2.2], BREATH = [4, 6, 9, 12], GROW = [0.2, 0.5, 1.0, 2.2], REACH = [6, 10, 17, 60], MOST = [1, 3, 6, 40], LAUGHS = [1, 1, 2, 3];
	const OLD = 12, SUCK = 1.8, GAP = 50, PAUSE = 5, LONG = 60, BUMP = 2.6, WISH = 14;
	// push back, hold (seconds), slow (seconds at half speed), extra reach, extra targets
	const ACTS = {
		bounce: [7, 0, 0, 0, 0], slide: [10, 0, 0, 0, -1], wet: [0, 0, 6, 0, 0], ring: [0, 1.5, 0, 3, 1], throw: [14, 0, 0, 0, -2], light: [0, 1, 0, 6, 0],
		room: [0, 6, 0, -2, -1], music: [0, 2.5, 0, 0, 1],
	};
	// natural size, speed, laughs twice at, never at, first night
	const KINDS = {
		Nib: [1, 1.0, 'bounce', 'hug', 1], Pip: [0, 1.0, 'slide', 'roll', 1], Tub: [2, 1.0, 'wet', 'spin', 2], Vroom: [1, 1.7, 'spin', 'music', 3],
		Snatch: [0, 1.3, 'throw', 'light', 4], Dusty: [1, 0.9, 'leaf', 'wet', 5], Drip: [0, 0.8, 'light', 'slide', 6], Coat: [2, 0.9, 'music', 'leaf', 7],
	};
	const MACHINES = [
		{ id: 'nose', asks: [[0], [0], [0]] }, { id: 'box', asks: [[0], [0], [2], [1]] }, { id: 'wash', asks: [[2, 2], [0]] }, { id: 'stork', asks: [[1, 1, 1, 1], [0]] },
	];
	// how many come is tuned here with the bots (night.py: fog 1, snow 0.7, riding boots 0.6; back door every third from 38)
	// speed, sight (seconds), breath, reach, growing, all of one size, from the cellar too, how many come
	const TRAITS = {
		fog: [0.85, 7, 1, 1, 1, null, 0, 0.9], snow: [0.75, 18, 1.3, 1, 1.5, null, 0, 0.95], 'no moon': [1, 10, 1, 0.8, 1, null, 0, 1], 'all kittens': [1, 18, 1, 1, 1, 0, 0, 1.2],
		'riding boots': [1, 18, 1, 1, 1, 1, 0, 0.8], 'tail wind': [1.35, 18, 1, 1, 1, null, 0, 0.9], 'sleepy yard': [0.85, 18, 1.5, 1, 1, null, 0, 1], 'back door': [0.9, 14, 1, 1, 1, null, 1, 1],
		'tough crowd': [0.9, 18, 1, 1, 1, null, 0, 0.6],
	};
	const YARD = [ // act, way, how far from the bell (60 = the cart)
		['bounce', 0, 46], ['slide', 1, 46], ['ring', 0, 35], ['music', 1, 35], ['throw', 0, 24], ['light', 1, 24], ['room', 0, 13], ['wet', 1, 13],
	];
	const beats = (a, b) => (a > b && !(b === 0 && a >= 2)) || (a === 0 && b >= 2);
	const sizeOf = (lights) => (lights >= 8 ? 3 : lights >= 3 ? 2 : lights >= 1 ? 1 : 0);
	function dice(seed) { // mulberry32
		let a = (seed * 2654435761) >>> 0;
		const next = () => { a = (a + 0x6d2b79f5) >>> 0; let t = a; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
		for (let i = 0; i < 4; i++) next();
		next.pick = (list) => list[Math.floor(next() * list.length)];
		next.span = (a, b) => a + next() * (b - a);
		next.sample = (list, n) => { const l = [...list]; const out = []; while (out.length < n && l.length) out.push(l.splice(Math.floor(next() * l.length), 1)[0]); return out; };
		return next;
	}
	function traits(night, most = 2) {
		const rng = dice(night * 7919 + 3), n = night < 5 ? 0 : night < 15 ? 1 : night < 50 ? 2 : most;
		let pool = Object.keys(TRAITS); const out = [];
		while (out.length < n) { const one = rng.pick(pool); out.push(one); pool = pool.filter((t) => t !== one && !(/kittens|boots/.test(one) && /kittens|boots/.test(t))); }
		return out;
	}
	// A wave out of rules: [{ at, way, kind, size, from }]
	function wave(w, night, rng, only, many, cellar, base0 = 2.6, slope = 1.5) {
		const step = (w - 1) % 5, known = Object.keys(KINDS).filter((k) => KINDS[k][4] <= night), out = [];
		let budget = (base0 + slope * Math.log2(1 + w / 5)) * (0.7 + 0.1 * step) * many, when = 0;
		const cast = rng.sample(known, Math.min(known.length, 2 + (night >= 8) + (night >= 25)));
		if (night <= 13 && !cast.includes(known[known.length - 1])) cast[0] = known[known.length - 1];
		const form = rng.pick(['row', 'pair', 'feint', 'crowd', 'ladder', 'late']), base = Math.floor(rng() * 2);
		while (budget > 0 && out.length < 40) {
			const kind = rng.pick(cast), n = out.length;
			let size = KINDS[kind][0];
			if (rng() < Math.min(0.6, w / 300)) size = rng.pick([0, 1, 1, 2]);
			if (only !== null) size = only;
			const way = { row: base, pair: base + n, crowd: Math.floor(rng() * 2), ladder: base + Math.floor(n / 3), feint: when < 8 ? base : base + 1, late: base + (n % 4 === 3 ? 1 : 0) }[form] % 2;
			out.push({ at: when, way, kind, size, from: cellar && n % 4 === 2 ? 42 : LONG });
			budget -= [only === null ? 0.55 : 0.8, 1.0, 1.4, 3][size];
			when += rng.span(0.3, 1.0) * 20 / (4 + budget);
		}
		return out;
	}

	class Night {
		// o: lights, seed (only for tests: another roll of the same night), endless
		constructor(night, o = {}) {
			this.night = night; this.first = night === 1 && !o.plain; this.now = 0; this.events = []; this.names = this.first ? [] : traits(night, o.traits);
			this.rng = dice(night * 31 + 5 + (o.seed || 0) * 1009);
			this.fast = 1; this.sight = 18; this.breath = 1; this.reach = 1; this.grow = 1; this.only = null; this.cellar = false; this.many = 1;
			for (const name of this.names) { const r = TRAITS[name]; this.fast *= r[0]; this.sight = Math.min(this.sight, r[1]); this.breath *= r[2]; this.reach *= r[3]; this.grow *= r[4]; if (r[5] !== null) this.only = r[5]; if (r[6]) this.cellar = true; this.many *= r[7]; }
			this.tough = this.names.includes('tough crowd') ? 1 : 0;
			this.w = 5 * (night - 1) + 1; this.o = o; this.fast *= 1 + Math.min(o.rush ?? 0.25, this.w / 900);
			this.things = YARD.map(([act, way, d], id) => ({ id, act, way, d, lights: 0, size: 0, ready: 0, why: '', joked: -99, hot: false }));
			this.lights = o.lights || (this.first ? 2 : 12 + Math.min(o.cap ?? 2, Math.floor(night / (o.every ?? 25)))); /* one more light from night 25, two from 50 (night.py: always 12) */ this.hand = 0; this.cart = 0; this.air = []; this.crowd = []; this.queue = []; this.used = {}; this.ids = 0;
			this.cat = { ready: 0, size: 0, busy: null }; this.machine = null; this.waves = 0; this.of = 5; this.next = 2; this.over = null; this.laughs = 0; this.moves = 0; this.quietSince = 0;
			this.gap = o.gap || GAP; this.bowls = o.bowls ?? true; this.joy = o.joy ?? 1; this.far = o.far ?? 1.5; this.brisk = o.brisk ?? 0.35; this.balls = [];
			if (this.first) this.script(); else this.table();
		}
		say(type, more) { this.events.push(Object.assign({ type }, more)); }
		set(t, lights) { t.lights = lights; t.size = sizeOf(lights); if (!t.size) t.hot = false; }
		table() { // everybody sets it the same: houses and horses over both ways, the middle first
			let left = this.lights;
			for (const want of [2, 1, 1, 2, 1, 1, 1, 1, 1, 1]) {
				const load = [0, 1].map((w) => this.things.reduce((n, t) => n + (t.way === w ? t.lights : 0), 0)), way = load[1] < load[0] ? 1 : 0;
				const free = this.things.filter((t) => t.way === way && t.lights === 0);
				if (COST[want] <= left && free.length) { this.set(free[Math.floor(free.length / 2)], COST[want]); left -= COST[want]; }
			}
			this.hand = left;
		}
		script() { // the first evening (NIGHT.md 3), here with two lights: the mushroom has one, the lamp the other
			this.set(this.things[0], 1); this.set(this.things[5], 1); this.of = 1; this.waves = 1; this.next = 1e9;
			const nib = (at, way, size, more) => this.queue.push(Object.assign({ at, way, kind: size ? 'Nib' : 'Pip', size, from: LONG, need: 1 }, more));
			nib(1.5, 0, 0); nib(9, 1, 0, { pace: 0.8 }); nib(10.2, 1, 0, { pace: 0.8 }); nib(19, 1, 1, { greedy: 3 });
			this.noseAt = 40;
		}

		// ── the hands ── from, to: a thing or 'cat'. Moves what is there, at most `most`; without it what the next size needs
		needs(to) { return to === 'cat' ? 1 : COST[Math.min(3, to.size + 1)] - to.lights - this.air.reduce((n, a) => n + (a.to === to ? a.n : 0), 0); }
		draw(from, to, most) {
			if (from === to || this.over) return 0;
			const has = from === 'cat' ? this.hand : from.lights;
			let n = Math.min(has, most ?? (to === 'cat' ? has : Math.max(0, this.needs(to))));
			if (to !== 'cat') n = Math.min(n, 8 - to.lights - this.air.reduce((k, a) => k + (a.to === to ? a.n : 0), 0));
			if (n <= 0) return 0;
			if (from === 'cat') this.hand -= n; else this.take(from, n);
			this.fly(from, to, n); this.moves++;
			return n;
		}
		// the lights that circle the monster come along when a light alone is not enough for the next size (not in night.py: there a player pulls from several)
		top(to) { const n = Math.min(this.hand, this.needs(to)); if (n > 0) { this.hand -= n; this.fly('cat', to, n); } return n; }
		take(t, n) { const was = t.size; this.set(t, t.lights - n); if (t.size < was && t.ready < this.now + GROW[t.size]) { if (t.ready <= this.now) t.why = 'grow'; t.ready = this.now + GROW[t.size]; } }
		fly(from, to, n) { const at = this.now + 0.5 + 0.12 * n; this.air.push({ from, to, n, at, start: this.now }); this.say('fly', { from, to, n, at }); }
		// the monster: kitten and horse for nothing, with three lights around it a house, with eight a hill. It picks what helps
		best(size) { const may = [0, 1, ...(this.hand >= 3 ? [2] : []), ...(this.hand >= 8 ? [3] : [])]; return may.find((s) => beats(s, size)); }
		bump(m) {
			if (this.over || this.cat.ready > this.now || !this.crowd.includes(m)) return false;
			const size = this.best(m.size); this.cat.size = size ?? 1; this.cat.ready = this.now + 0.32 + BUMP; this.cat.busy = { at: this.now + 0.32, m, size };
			this.say('leap', { m, size: this.cat.size }); return true;
		}
		poke() { // the monster tickles the machine: it answers one wish for a kitten, once
			const q = this.machine; if (!q || !q.asks.length || this.cat.ready > this.now || q.now < 0.6) return false;
			if (q.asks[0][0] !== 0) return false;
			this.cat.size = 0; this.cat.ready = this.now + 0.32 + 1.2; this.cat.busy = { at: this.now + 0.32, machine: true }; this.say('leap', { machine: true, size: 0 }); return true;
		}

		joke(m, points, act) { // true: he rolls down the hill
			if (act === m.last || points <= 0) return false;
			m.need -= points; m.last = act; m.jolly = this.now; return m.need <= 0;
		}
		burst(m) { if (m.sack) { this.hand += m.sack; this.say('burst', { m, n: m.sack }); m.sack = 0; } }
		roll(m, act, size, hot) {
			this.burst(m); this.crowd.splice(this.crowd.indexOf(m), 1); this.laughs++; this.say('roll', { m, act, size, hot });
			if (this.bowls && hot) this.balls.push({ way: m.way, d: ACTS[act] ? m.stood : m.d, size: m.size, at: this.now + 0.55, v: 9 });
			if (m.kind === 'Coat' && !m.child && this.only === null) for (let i = 0; i < 2; i++) this.come({ way: m.way, kind: 'Pip', size: 0, from: Math.min(56, m.d + 6 + i * 3), child: true }); // he was three
		}
		come(row) {
			const m = { id: ++this.ids, kind: row.kind, born: row.size, size: row.size, way: row.way, d: row.from, from: row.from, need: row.need || LAUGHS[row.size] + this.tough, last: null, sack: 0, hold: 0, slow: 0, at: 0, out: false, back: false, goal: null, met: {}, pace: row.pace || 1, greedy: row.greedy, child: row.child, jolly: -9 };
			if (row.child) m.hold = this.now + 0.7;
			this.crowd.push(m); this.say('come', { m }); return m;
		}
		seconds(m, t) { return (m.out || m.back ? t.d - m.d : m.d - t.d) / (SPEED[m.size] * KINDS[m.kind][1] * this.fast * m.pace); } // until he is there

		step(dt) {
			if (this.over) { this.now += dt; return; }
			this.now += dt; const now = this.now;
			// who comes
			const quiet = !this.crowd.length && !this.queue.length && !this.machine;
			if (!quiet) this.quietSince = now;
			if (this.waves < this.of && (now >= this.next || (this.waves > 0 && quiet && now - this.quietSince >= PAUSE))) { // the next wave does not wait when the yard is empty (night.py: always 50 s)
				const last = this.waves === this.of - 1;
				for (const row of wave(last ? Math.max(1, this.w >> 1) : this.w, this.night, this.rng, this.only, this.many, this.cellar, this.o.base, this.o.slope)) this.queue.push(Object.assign(row, { at: now + 0.5 + row.at * (last ? 1.4 : 1) }));
				if (last) this.call(dice(this.w * 77 + 1).pick(MACHINES.slice(0, Math.min(4, 1 + Math.floor(this.night / 2)))));
				this.waves++; this.w++; this.next = now + this.gap; this.say('wave', { n: this.waves, of: this.of });
			}
			if (this.first && this.noseAt && ((now > this.noseAt - 20 && quiet && now - this.quietSince > 2.5) || now > this.noseAt + 25)) { this.noseAt = 0; this.call(MACHINES[0]); }
			for (let i = 0; i < this.queue.length; i++) if (this.queue[i].at <= now && this.crowd.length < 40) this.come(this.queue.splice(i--, 1)[0]);
			for (let i = 0; i < this.air.length; i++) {
				const a = this.air[i]; if (a.at > now) continue;
				this.air.splice(i--, 1);
				if (a.to === 'cat') { this.hand += a.n; this.say('land', { to: 'cat', n: a.n }); continue; }
				const was = a.to.size; this.set(a.to, a.to.lights + a.n); if (a.to.size > was && (this.first || this.crowd.some((m) => m.way === a.to.way && beats(a.to.size, m.size) && m.last !== a.to.act && m.d - a.to.d < (this.o.see ?? 28) && m.d - a.to.d > -4))) a.to.hot = true; /* only when it wakes for somebody: blind drawing earns nothing */
				if (a.to.size > was && a.to.ready < now + GROW[a.to.size] * this.grow) { if (a.to.ready <= now) a.to.why = 'grow'; a.to.ready = now + GROW[a.to.size] * this.grow; }
				this.say('land', { to: a.to, n: a.n, was });
			}
			for (const t of this.things) if (t.ready <= now) { if (t.why) this.say('fresh', { t }); t.why = ''; this.act(t); }
			for (const act in this.used) this.used[act] = Math.max(0, this.used[act] - dt / OLD);
			this.bowl(dt); this.leap(); for (const m of [...this.crowd]) this.walk(m, dt);
			if (this.machine) this.ask(dt);
			const inside = this.crowd.reduce((n, m) => n + m.sack, 0), have = this.hand + this.things.reduce((n, t) => n + t.lights, 0) + this.air.reduce((n, a) => n + a.n, 0);
			this.home = have; if (have + inside + this.cart !== this.lights) throw new Error(`light is lost: ${have} ${inside} ${this.cart}`);
			if (have + inside === 0) { this.over = 'lost'; this.say('lost', {}); } else if (this.waves >= this.of && !this.noseAt && !this.queue.length && !this.crowd.length && !this.machine) { this.over = 'won'; this.kept = this.kept ?? have / this.lights; this.say('won', {}); }
		}
		act(t) { // what the yard does by itself
			if (this.first && !t.lights) return; // the first night the one who carries light is for the monster
			const [push, hold, slow, far, wide] = ACTS[t.act], reach = (REACH[t.size] + far) * this.reach * (t.hot ? this.far : 1), front = t.size === 3 || (t.hot && !this.first) ? 1 : this.first ? 0.5 : this.o.front ?? 0.6, now = this.now; // front: it lets him come close before it is funny, or nobody sees the joke (night.py: 1)
			const near = this.crowd.filter((m) => beats(t.size, m.size) && m.hold <= now + 3 && m.d - t.d <= (m.out ? reach : Math.max(4.8, reach * front)) && t.d - m.d <= reach && m.d < m.from - 1.5 && (m.way === t.way || t.size === 3 || (t.size === 2 && t.d < 22 && m.d < 26)) && t.act !== m.last && KINDS[m.kind][3] !== t.act);
			if (!near.length) return;
			near.sort((a, b) => a.d - b.d);
			const hit = near.slice(0, Math.max(1, MOST[t.size] + (t.size ? wide : 0) + (t.hot ? 1 : 0))), stale = this.used[t.act] || 0, old = stale >= 3 && !t.hot;
			this.say('joke', { t, size: t.size, hit, old, hot: t.hot });
			for (const m of hit) {
				m.stood = m.d; if (push) { m.d = Math.min(LONG - 2, m.d + push); m.shoved = now; }
				m.hold = Math.max(m.hold, now + hold); m.slow = Math.max(m.slow, now + slow); m.goal = null; m.at = 0;
				if (this.joke(m, old ? 0 : KINDS[m.kind][2] === t.act ? 2 : 1 + (t.hot ? this.joy : 0), t.act)) this.roll(m, t.act, t.size, t.hot); else this.say(old ? 'yawn' : 'laugh', { m, act: t.act });
			}
			this.used[t.act] = stale + 1; t.breath = BREATH[t.size] * this.breath * (t.hot ? this.brisk : 1); t.ready = now + t.breath; t.why = 'breath'; t.joked = now; t.hot = false;
		}
		bowl(dt) { // A thing that has just got its light by hand is beside itself: whom its next joke sends down the hill takes along everybody of his size and smaller. Not in night.py: it pays for the one gesture of the game
			for (let i = 0; i < this.balls.length; i++) {
				const b = this.balls[i]; if (b.at > this.now) continue;
				b.v = Math.min(46, b.v + 42 * dt); const from = b.d; b.d += b.v * dt;
				for (const m of [...this.crowd]) if (m.way === b.way && m.size <= b.size && m.d > from - 1.5 && m.d <= b.d + 1.5 && m.d < LONG - 1) this.roll(m, 'bowl', b.size);
				if (b.d > LONG) this.balls.splice(i--, 1);
			}
		}
		leap() {
			const b = this.cat.busy; if (!b || b.at > this.now) return;
			this.cat.busy = null;
			if (b.machine) { const q = this.machine; if (q && q.asks.length && q.asks[0][0] === 0) this.answer([]); return; }
			const m = b.m; if (!this.crowd.includes(m)) { this.cat.ready = this.now; return; }
			if (b.size === undefined || !beats(b.size, m.size)) { m.hold = Math.max(m.hold, this.now + 1); this.say('polish', { m, cat: true }); return; }
			m.goal = null; m.at = 0;
			if (m.last === 'cat') { m.hold = Math.max(m.hold, this.now + 0.8); this.say('yawn', { m, act: 'cat' }); return; }
			if (this.joke(m, 1, 'cat')) this.roll(m, 'cat', b.size); else { m.hold = Math.max(m.hold, this.now + 1); this.say('laugh', { m, act: 'cat' }); }
		}
		walk(m, dt) {
			const now = this.now; if (m.hold > now) return;
			const pace = SPEED[m.size] * KINDS[m.kind][1] * m.pace * this.fast * (m.slow > now ? 0.5 : 1) * dt;
			if (m.out) {
				m.d += pace * 1.2;
				if (this.first && m.sack && m.d > 57) { this.roll(m, 'trip', 0); return; } // the first night: he falls over the last step
				if (m.d >= LONG) { this.cart += m.sack; this.crowd.splice(this.crowd.indexOf(m), 1); this.say('carted', { m, n: m.sack }); }
				return;
			}
			const goal = this.things.find((t) => t.way === m.way && t.lights > 0 && Math.abs(t.d - m.d) <= 4);
			if (goal) {
				if (goal.size === m.size && !m.met[goal.id]) { m.met[goal.id] = true; m.hold = now + 2; this.say('polish', { m, t: goal }); return; } // as big as he: he polishes it first (NIGHT.md, not in night.py)
				if (m.goal !== goal) { m.goal = goal; m.at = 0; this.say('suck', { m, t: goal }); }
				m.at += dt;
				if (m.at >= SUCK) {
					m.at = 0; const was = goal.size; this.set(goal, goal.lights - 1); m.sack++; this.fill(m); this.say('sucked', { m, t: goal, was });
					if (m.sack >= (m.greedy || (m.born === 0 ? 1 : 2)) || (goal.lights === 0 && !m.greedy)) { m.out = true; m.goal = null; }
				}
				return;
			}
			m.goal = null;
			if (m.back) { m.d += pace; if (m.d > 52) { m.back = false; m.out = true; } return; } // nothing at the bell: he looks the other way down again
			m.d -= pace;
			if (m.d <= 2) {
				if (this.hand > 0) { this.hand--; m.sack++; this.fill(m); m.out = true; this.say('sucked', { m, t: 'cat' }); }
				else { m.way = 1 - m.way; m.back = true; m.d = 3; }
			}
		}
		fill(m) { const was = m.size; m.size = Math.max(m.born, this.first && m.born ? 2 : sizeOf(COST[m.born] + m.sack)); if (m.size > was) { m.need = Math.max(m.need, this.first ? 1 : LAUGHS[m.size]); this.say('grown', { m, was }); } }

		call(row) { this.machine = { id: row.id, asks: row.asks.map((a) => [...a]), of: row.asks.length, till: this.now + WISH + 3, now: -3, grabs: 0 }; this.say('machine', { id: row.id }); }
		ready(want) { // the things that answer a wish now
			const out = []; for (const size of want) { const t = this.things.find((t) => t.size === size && t.ready <= this.now && !out.includes(t)); if (t) out.push(t); } return out;
		}
		ask(dt) {
			const q = this.machine; q.now += dt;
			if (!q.asks.length) { if (q.now > 0) { this.machine = null; this.say('gone', {}); } return; }
			const want = q.asks[0], met = this.ready(want), small = want.length === 1 && want[0] === 0;
			if (met.length === want.length && q.now > (small ? 6 : 1.2)) return this.answer(met);
			if (this.now >= q.till) {
				const big = this.things.reduce((a, t) => (t.lights > a.lights ? t : a), this.things[0]);
				if (this.first) { q.till = this.now + 10; return; }
				if (big.lights) { const n = big.size === 3 ? 2 : 1; this.set(big, big.lights - n); this.cart += n; this.say('grab', { t: big, n }); }
				q.till = this.now + 10;
				if (++q.grabs === 4) { q.asks = []; q.now = -2; this.say('full', {}); }
			}
		}
		answer(met) {
			const q = this.machine; for (const t of met) { t.ready = this.now + BREATH[t.size] * this.breath; t.breath = BREATH[t.size] * this.breath; t.why = 'breath'; t.joked = this.now; }
			q.asks.shift(); q.till = this.now + WISH; q.now = 0; this.say('tickled', { met, left: q.asks.length, cat: !met.length });
			if (!q.asks.length) { q.now = -2.4; this.kept = (this.lights - this.cart) / this.lights; this.say('sneeze', { n: this.cart }); this.hand += this.cart; this.cart = 0; }
		}
	}
	return { Night, COST, SPEED, BREATH, GROW, REACH, MOST, LAUGHS, SUCK, LONG, ACTS, KINDS, MACHINES, TRAITS, YARD, beats, sizeOf, dice, traits, wave };
})();
if (typeof module !== 'undefined') module.exports = Rules;

// ── Sound ── everything is made here, no files. Times are seconds from now. (The two makers, tone and noise, come from labs/webring.)
const Sound = (() => {
	let ctx, out, fx, hiss, on = true, busy = 0;
	const midi = (n) => 440 * 2 ** ((n - 69) / 12), PENTA = [0, 2, 4, 7, 9], step = (i) => midi(64 + PENTA[((i % 5) + 5) % 5] + 12 * Math.floor(i / 5));
	function wake() {
		if (ctx) { if (ctx.state === 'suspended' && !document.hidden) ctx.resume(); return; }
		const Made = window.AudioContext || window.webkitAudioContext; if (!Made) return;
		ctx = new Made({ latencyHint: 'interactive' });
		const press = ctx.createDynamicsCompressor(); press.threshold.value = -18; press.ratio.value = 6; press.attack.value = 0.003; press.release.value = 0.14;
		out = ctx.createGain(); out.gain.value = on ? 0.85 : 0; fx = ctx.createGain(); fx.connect(press); press.connect(out); out.connect(ctx.destination);
		hiss = ctx.createBuffer(1, ctx.sampleRate, ctx.sampleRate); const data = hiss.getChannelData(0); for (let i = 0; i < data.length; i++) data[i] = Math.random() * 2 - 1;
	}
	function shape(gain, t, g, attack, d) { gain.setValueAtTime(0.0001, t); gain.linearRampToValueAtTime(g, t + attack); gain.exponentialRampToValueAtTime(0.0001, t + Math.max(attack + 0.01, d)); }
	function tone(o) {
		if (!ctx || !on || busy > 70) return;
		const t = ctx.currentTime + Math.max(0, o.t || 0), d = o.d || 0.2, osc = ctx.createOscillator(), g = ctx.createGain();
		osc.type = o.type || 'sine'; osc.frequency.setValueAtTime(o.f, t); if (o.to) osc.frequency.exponentialRampToValueAtTime(o.to, t + (o.glide || d));
		if (o.wave) { const lfo = ctx.createOscillator(), much = ctx.createGain(); lfo.frequency.value = o.wave[0]; much.gain.value = o.wave[1]; lfo.connect(much); much.connect(osc.frequency); lfo.start(t); lfo.stop(t + d + 0.05); }
		shape(g.gain, t, o.g ?? 0.2, o.a ?? 0.005, d); let last = osc;
		if (o.low) { const f = ctx.createBiquadFilter(); f.type = 'lowpass'; f.Q.value = o.q || 1; f.frequency.setValueAtTime(o.low, t); if (o.lowTo) f.frequency.exponentialRampToValueAtTime(o.lowTo, t + d); last.connect(f); last = f; }
		last.connect(g); g.connect(fx); osc.start(t); osc.stop(t + d + 0.05); busy++; osc.onended = () => busy--;
	}
	function noise(o) {
		if (!ctx || !on || busy > 70) return;
		const t = ctx.currentTime + Math.max(0, o.t || 0), d = o.d || 0.1, src = ctx.createBufferSource(), f = ctx.createBiquadFilter(), g = ctx.createGain();
		src.buffer = hiss; src.loop = true; f.type = o.type || 'bandpass'; f.Q.value = o.q || 1; f.frequency.setValueAtTime(o.f || 1000, t); if (o.to) f.frequency.exponentialRampToValueAtTime(o.to, t + d);
		if (o.rise) { g.gain.setValueAtTime(0.0001, t); g.gain.exponentialRampToValueAtTime(o.g ?? 0.2, t + d * 0.95); g.gain.linearRampToValueAtTime(0.0001, t + d); } else shape(g.gain, t, o.g ?? 0.2, o.a ?? 0.002, d);
		src.connect(f); f.connect(g); g.connect(fx); src.start(t, Math.random() * 0.8); src.stop(t + d + 0.05); busy++; src.onended = () => busy--;
	}
	const LOW = [1, 0.7, 0.46, 0.3]; // the larger, the deeper
	const S = {
		wake, get on() { return on; }, set on(yes) { on = yes; if (out) out.gain.value = on ? 0.85 : 0; }, hush(yes) { if (ctx) (yes ? ctx.suspend() : ctx.resume()); },
		grab(n) { tone({ f: 420, to: 760, d: 0.12, g: 0.2 }); tone({ t: 0.03, f: step(4 + n), d: 0.2, type: 'triangle', g: 0.12 }); },
		stretch(u) { tone({ f: 260 + 500 * u, d: 0.05, type: 'triangle', g: 0.035 }); },
		snap(i) { tone({ f: step(3 + i * 2), d: 0.16, type: 'triangle', g: 0.2 }); noise({ d: 0.03, f: 3200, g: 0.12 }); },
		no() { tone({ f: 200, to: 150, d: 0.1, type: 'triangle', g: 0.14 }); },
		fly(n) { noise({ d: 0.32, f: 700, to: 2600, q: 1.2, g: 0.12 }); for (let i = 0; i < Math.min(n, 5); i++) tone({ t: i * 0.05, f: step(5 + i), d: 0.16, g: 0.07 }); },
		pop(size) { const b = [900, 560, 340, 190][size]; tone({ f: b * 0.45, to: b * 1.5, d: 0.17, type: 'square', g: 0.09, low: 2600 }); tone({ f: b * 0.5, to: b * 1.6, d: 0.19, g: 0.32 }); noise({ d: 0.06, f: 2400, q: 0.6, g: 0.2 }); if (size === 3) tone({ f: 60, to: 34, d: 0.8, g: 0.6 }); },
		yawn(size) { const f = 420 * LOW[size]; tone({ t: 0.1, f, to: f * 1.5, glide: 0.25, d: 0.6, type: 'sawtooth', low: f * 3, g: 0.06, a: 0.1 }); },
		shrink() { tone({ f: 900, to: 330, d: 0.15, g: 0.2 }); },
		pant(size) { noise({ d: 0.1, f: 900 * LOW[size] + 300, q: 2, g: 0.045, a: 0.03 }); },
		call() { tone({ f: step(9), to: step(11), d: 0.09, g: 0.09 }); tone({ t: 0.09, f: step(11), d: 0.14, g: 0.08 }); },
		bounce(s) { const f = 210 * LOW[s]; tone({ f, to: f * 2.9, glide: 0.24, d: 0.4, type: 'triangle', g: 0.32, wave: [17, f * 0.4] }); tone({ f: f * 0.5, to: f, d: 0.2, g: 0.3 }); },
		slide(s) { const f = 1500 * LOW[s] ** 0.6; tone({ f, to: f * 0.28, d: 0.6, g: 0.15, a: 0.05 }); noise({ d: 0.6, f: 1800, to: 500, q: 0.8, g: 0.14, a: 0.05 }); },
		wet(s) { noise({ d: 0.5 + s * 0.15, f: 2600 * LOW[s] + 400, to: 500, q: 0.6, g: 0.3, a: 0.03 }); for (let i = 0; i < 5; i++) tone({ t: 0.08 + i * 0.06, f: 500 + Math.random() * 900, to: 1500, d: 0.06, g: 0.08 }); },
		ring(s) { const f = 620 * LOW[s]; for (const [k, g] of [[1, 0.24], [2.76, 0.1], [5.4, 0.05]]) tone({ f: f * k, d: 1.5 / Math.sqrt(k), g }); noise({ d: 0.04, f: 3000, g: 0.25 }); },
		throw(s) { tone({ f: 260 * LOW[s] + 40, to: 50, d: 0.32, g: 0.7 }); noise({ d: 0.3, f: 900 * LOW[s] + 200, to: 200, q: 0.5, g: 0.5 }); tone({ t: 0.08, f: 700, to: 1900, d: 0.4, g: 0.08 }); },
		light(s) { for (let i = 0; i < 4; i++) tone({ t: i * 0.05, f: step(7 + i * 2) * LOW[s] ** 0.4, d: 0.5, g: 0.09 }); noise({ d: 0.3, f: 5000, q: 0.5, g: 0.05, a: 0.05 }); },
		music(s) { [0, 2, 4, 2, 5, 4, 7].forEach((n, i) => { tone({ t: i * 0.16, f: step(n + 3) * LOW[s] ** 0.5, d: 0.3, type: 'triangle', g: 0.16 }); if (i % 2 === 0) tone({ t: i * 0.16, f: midi(40 + (i % 4) * 2), d: 0.2, g: 0.2 }); }); },
		room(s) { noise({ d: 0.25, f: 420, q: 0.5, g: 0.35 }); [4, 2, 0].forEach((n, i) => tone({ t: 0.15 + i * 0.22, f: step(n + 2), d: 0.4, g: 0.1 })); tone({ t: 0.7, f: 170 * LOW[s] ** 0.5, to: 110, d: 0.7, type: 'sawtooth', low: 380, g: 0.08, a: 0.3 }); },
		suck(d = 0.5) { noise({ d, f: 300, to: 2400, q: 3, g: 0.12, rise: true }); },
		gulp(size) { tone({ f: 700, to: 140, d: 0.16, g: 0.3 }); tone({ t: 0.12, f: 180, to: 520 - size * 90, d: 0.16, type: 'square', low: 1400, g: 0.1 }); },
		giggle(size, n = 5, t0 = 0, lift = 0) { const f = [880, 620, 400, 250][size] * (1 + lift * 0.05) * (0.92 + Math.random() * 0.16); for (let i = 0; i < n; i++) { const t = t0 + i * 0.09; tone({ t, f: f * (1.25 - i * 0.05 + (i % 2) * 0.12), to: f * (0.95 - i * 0.04), d: 0.08, type: 'sawtooth', g: 0.085, low: f * 3.2, q: 5 }); tone({ t, f: f * 1.2, to: f * 0.9, d: 0.075, g: 0.1 }); } },
		chain(n) { tone({ f: step(2 + n), d: 0.45, type: 'triangle', g: 0.17 }); tone({ f: step(2 + n) * 2, d: 0.2, g: 0.06 }); tone({ t: 0.06, f: step(4 + n), d: 0.4, type: 'triangle', g: 0.1 }); },
		roll(size) { for (let i = 0; i < 5; i++) tone({ t: 0.25 + i * (0.16 - i * 0.012), f: [320, 190, 120, 80][size], to: [160, 90, 55, 38][size], d: 0.1, g: 0.22 }); },
		aaw() { for (const f of [330, 392, 262]) tone({ f: f * 1.1, to: f * 0.72, d: 0.7, type: 'sawtooth', low: 900, g: 0.045, a: 0.08 }); },
		polish() { for (let i = 0; i < 4; i++) tone({ t: i * 0.13, f: 1500 + (i % 2) * 500, to: 1900 - (i % 2) * 300, d: 0.09, g: 0.05 }); },
		leap(size) { noise({ d: 0.2, f: 600, to: 2200, q: 1.2, g: 0.1 }); tone({ f: 500 * LOW[size], to: 900 * LOW[size], d: 0.16, type: 'triangle', g: 0.14 }); },
		tickle() { for (let i = 0; i < 7; i++) tone({ t: i * 0.045, f: 1200 + Math.random() * 900, d: 0.05, type: 'triangle', g: 0.09 }); },
		burst(n) { noise({ d: 0.12, f: 1400, q: 0.5, g: 0.4 }); for (let i = 0; i < Math.min(8, n + 3); i++) tone({ t: 0.03 + i * 0.05, f: step(5 + i), d: 0.3, type: 'triangle', g: 0.12 }); },
		carted() { tone({ f: 300, to: 120, d: 0.3, type: 'triangle', g: 0.3 }); tone({ t: 0.18, f: 1300, d: 0.2, g: 0.06 }); tone({ t: 0.3, f: 420, to: 260, d: 0.35, type: 'sawtooth', low: 700, g: 0.09 }); },
		dong() { for (const [k, g] of [[1, 0.36], [2.4, 0.14], [3.9, 0.07]]) tone({ f: 262 * k, d: 2 / Math.sqrt(k), g }); noise({ d: 0.03, f: 2500, g: 0.2 }); },
		wave(n) { for (let i = 0; i <= n; i++) tone({ t: i * 0.12, f: midi(52 + n), d: 0.16, type: 'sawtooth', low: 1100, g: 0.1 }); },
		machine() { tone({ f: 46, to: 62, d: 1.6, type: 'sawtooth', low: 260, g: 0.4, a: 0.3, wave: [9, 6] }); noise({ d: 1.6, f: 240, to: 700, q: 0.8, g: 0.18, a: 0.5 }); },
		sneeze() { noise({ d: 0.7, f: 500, to: 2400, q: 1, g: 0.2, rise: true }); noise({ t: 0.72, d: 0.9, f: 1600, to: 200, q: 0.4, g: 0.7 }); tone({ t: 0.72, f: 190, to: 40, d: 0.7, g: 0.7 }); for (let i = 0; i < 9; i++) tone({ t: 0.85 + i * 0.07, f: step(3 + i), d: 0.4, type: 'triangle', g: 0.12 }); },
		won() { [0, 2, 4, 5, 4, 5, 7, 9].forEach((n, i) => { tone({ t: i * 0.13, f: step(n + 3), d: 0.4, type: 'triangle', g: 0.2 }); tone({ t: i * 0.13, f: step(n - 2), d: 0.3, type: 'square', low: 1300, g: 0.05 }); }); },
		lost() { [7, 5, 4, 2, 0].forEach((n, i) => tone({ t: i * 0.17, f: step(n), to: step(n) * 0.94, d: 0.3, type: 'triangle', g: 0.18, wave: [6, 8] })); for (let i = 0; i < 8; i++) tone({ t: 0.2 + i * 0.13, f: 500 + i * 130, to: 900 + i * 200, d: 0.09, g: 0.2 }); },
		snore() { noise({ d: 1.2, f: 200, to: 420, q: 2, g: 0.2, a: 0.6 }); },
		hum(n, big) { for (let i = 0; i < Math.min(3, n); i++) tone({ t: i * 0.11, f: midi([55, 59, 62][i] - big * 7), d: 0.24, type: 'square', low: 600, g: 0.022, a: 0.03 }); },
	};
	return S;
})();

// ── Pictures ── loading, small drawings made in code, bits that fly
const FRAMES = {"cat":[["cat","4.air",0,0,520,648,266.1,646.7,400],["cat","4.giggle",523,0,560,618,307.2,613.9,400],["cat","4.stand",1086,0,457,611,261.1,597.8,400],["cat","4.hit",0,651,621,595,202.2,587.8,400],["cat","4.win1",624,651,583,567,338.9,553.9,400],["cat","4.blink",1210,651,448,566,245.6,553.3,400],["cat","3.hit",1661,651,356,462,104.1,455.2,300],["cat","3.air",0,1249,311,454,155.2,453.8,300],["cat","3.giggle",314,1249,294,440,138.3,429.8,300],["cat","3.blink",611,1249,239,409,119.5,398.0,300],["cat","3.stand",853,1249,248,395,128.0,383.9,300],["cat","3.win1",1104,1249,251,344,141.1,344.1,300],["cat","2.hit",1358,1249,195,274,38.9,270.3,210],["cat","2.air",1556,1249,184,266,98.0,265.6,210],["cat","2.giggle",1743,1249,152,266,69.2,257.4,210],["cat","2.blink",1898,1249,128,264,55.2,258.2,210],["cat","2.stand",0,1706,119,256,61.4,249.7,210],["cat","2.win1",122,1706,116,204,53.3,204.2,210],["cat","1.hit",241,1706,142,164,54.4,160.5,150],["cat","1.win1",386,1706,125,159,68.2,159.0,150],["cat","1.air",514,1706,118,151,60.8,150.4,150],["cat","1.stand",635,1706,102,146,56.2,141.4,150],["cat","1.blink",740,1706,111,146,46.5,140.6,150],["cat","1.giggle",854,1706,117,136,64.1,131.6,150]]};
const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v)), mix = (a, b, u) => a + (b - a) * u, TAU = Math.PI * 2, sin = Math.sin, cos = Math.cos;
const ease = { out: (u) => 1 - (1 - u) ** 3, in: (u) => u * u * u, io: (u) => (u < 0.5 ? 4 * u ** 3 : 1 - (2 - 2 * u) ** 3 / 2), back: (u) => 1 + 2.7 * (u - 1) ** 3 + 1.7 * (u - 1) ** 2, hop: (u) => 4 * u * (1 - u) };
const INK = '#2b1a4a', GOLD = '#ffc21f', PAPER = '#fff3d6';
const canvas = document.getElementById('stage'), c2d = canvas.getContext('2d', { alpha: false });
function made(w, h, fn) { const c = document.createElement('canvas'); c.width = Math.max(1, Math.ceil(w)); c.height = Math.max(1, Math.ceil(h)); fn(c.getContext('2d'), w, h); return c; }
function starPath(g, x, y, r, inner = 0.52, n = 5, turn = -Math.PI / 2) { g.beginPath(); for (let i = 0; i < n * 2; i++) { const a = turn + (i * Math.PI) / n, q = i % 2 ? r * inner : r; g.lineTo(x + cos(a) * q, y + sin(a) * q); } g.closePath(); }
function blob(g, x, y, rx, ry, fill, line = 0, turn = 0) { g.beginPath(); g.ellipse(x, y, rx, ry, turn, 0, TAU); if (fill) { g.fillStyle = fill; g.fill(); } if (line) { g.lineWidth = line; g.strokeStyle = INK; g.stroke(); } }

const Art = {
	glow: made(128, 128, (g) => { const a = g.createRadialGradient(64, 64, 2, 64, 64, 63); a.addColorStop(0, 'rgba(255,205,70,.95)'); a.addColorStop(0.3, 'rgba(255,165,20,.55)'); a.addColorStop(0.62, 'rgba(255,140,0,.16)'); a.addColorStop(1, 'rgba(255,130,0,0)'); g.fillStyle = a; g.fillRect(0, 0, 128, 128); }),
	pool: made(256, 256, (g) => { const a = g.createRadialGradient(128, 128, 4, 128, 128, 127); a.addColorStop(0, 'rgba(255,190,70,.75)'); a.addColorStop(0.45, 'rgba(235,150,40,.42)'); a.addColorStop(0.8, 'rgba(160,110,30,.12)'); a.addColorStop(1, 'rgba(120,90,20,0)'); g.fillStyle = a; g.fillRect(0, 0, 256, 256); }),
	// one light: a golden button with a face of its own, so that nobody takes it for a star
	light: made(96, 96, (g) => { blob(g, 48, 48, 33, 33, '#ffc21f', 7); g.save(); g.clip(); blob(g, 48, 62, 34, 26, '#ff9d1c'); blob(g, 47, 44, 31, 27, '#ffd23c'); g.restore(); blob(g, 38, 34, 10, 7, '#fff7cf', 0, -0.5); g.fillStyle = INK; blob(g, 38, 50, 3.6, 5.4, INK); blob(g, 58, 50, 3.6, 5.4, INK); g.beginPath(); g.arc(48, 56, 6, 0.25, Math.PI - 0.25); g.lineWidth = 3.4; g.lineCap = 'round'; g.strokeStyle = INK; g.stroke(); }),
	dot: made(48, 48, (g) => { blob(g, 24, 24, 17, 17, '#ffd23c', 5); blob(g, 19, 18, 5, 4, '#fff7cf'); }),
	hole: made(48, 48, (g) => { g.setLineDash([7, 5]); blob(g, 24, 24, 17, 17, 'rgba(43,26,74,.25)', 4); }),
	star: made(96, 96, (g) => { g.lineJoin = 'round'; starPath(g, 48, 50, 37); g.lineWidth = 12; g.strokeStyle = INK; g.stroke(); g.fillStyle = '#ffd42e'; g.fill(); starPath(g, 45, 47, 20); g.fillStyle = '#fff0a0'; g.fill(); }),
	puff: made(96, 96, (g) => { const b = [[34, 53, 22], [59, 56, 24], [47, 36, 24]]; for (const [x, y, r] of b) blob(g, x, y, r + 3, r + 3, '#8f7bc4'); for (const [x, y, r] of b) blob(g, x - 1, y - 2, r, r, '#e9defc'); }),
	drop: made(48, 48, (g) => { g.beginPath(); g.moveTo(24, 4); g.quadraticCurveTo(42, 28, 24, 42); g.quadraticCurveTo(6, 28, 24, 4); g.closePath(); g.fillStyle = '#5fd8ff'; g.lineWidth = 4; g.strokeStyle = INK; g.lineJoin = 'round'; g.fill(); g.stroke(); blob(g, 20, 27, 3, 5, '#fff'); }),
	note: made(64, 64, (g) => { g.lineWidth = 7; g.strokeStyle = INK; g.lineCap = 'round'; g.lineJoin = 'round'; g.beginPath(); g.moveTo(28, 46); g.lineTo(28, 12); g.quadraticCurveTo(46, 16, 48, 30); g.stroke(); blob(g, 20, 48, 11, 8, '#ff5fb0', 5, -0.4); }),
	feather: made(64, 64, (g) => { g.beginPath(); g.moveTo(10, 54); g.quadraticCurveTo(12, 14, 52, 8); g.quadraticCurveTo(54, 42, 18, 50); g.closePath(); g.fillStyle = '#fff'; g.lineWidth = 4; g.strokeStyle = INK; g.lineJoin = 'round'; g.fill(); g.stroke(); g.beginPath(); g.moveTo(8, 58); g.lineTo(42, 20); g.lineWidth = 3; g.stroke(); }),
	z: made(48, 48, (g) => { g.lineJoin = 'round'; g.lineCap = 'round'; const p = () => { g.beginPath(); g.moveTo(12, 12); g.lineTo(35, 12); g.lineTo(12, 36); g.lineTo(36, 36); g.stroke(); }; g.strokeStyle = INK; g.lineWidth = 13; p(); g.strokeStyle = '#b9c8ff'; g.lineWidth = 6; p(); }),
	hats: ['#ff5a5f', '#3fb4ff', '#ffc52e', '#8ce05a', '#ff9fd0', '#b58cff'].map((c, i) => made(96, 72, (g) => { g.lineJoin = 'round'; g.lineWidth = 6; g.strokeStyle = INK; g.fillStyle = c; if (i % 3 === 2) { g.beginPath(); g.moveTo(48, 6); g.lineTo(76, 58); g.quadraticCurveTo(48, 68, 20, 58); g.closePath(); g.fill(); g.stroke(); blob(g, 48, 9, 8, 8, '#fff', 5); } else { blob(g, 48, 54, 42, 12, c, 6); g.beginPath(); g.moveTo(24, 52); g.lineTo(i % 3 ? 28 : 22, 12); g.quadraticCurveTo(48, 4, i % 3 ? 68 : 74, 12); g.lineTo(72, 52); g.quadraticCurveTo(48, 60, 24, 52); g.closePath(); g.fill(); g.stroke(); g.beginPath(); g.moveTo(24, 46); g.quadraticCurveTo(48, 54, 72, 46); g.lineWidth = 8; g.strokeStyle = PAPER; g.stroke(); } })),
	flash: made(256, 256, (g) => { const a = g.createRadialGradient(128, 128, 0, 128, 128, 127); a.addColorStop(0, 'rgba(255,250,215,1)'); a.addColorStop(0.35, 'rgba(255,220,110,.8)'); a.addColorStop(0.7, 'rgba(255,180,30,.3)'); a.addColorStop(1, 'rgba(255,170,0,0)'); g.fillStyle = a; g.fillRect(0, 0, 256, 256); }),
	shadow: made(128, 64, (g) => { const a = g.createRadialGradient(64, 64, 4, 64, 64, 62); a.addColorStop(0, 'rgba(16,8,50,.55)'); a.addColorStop(0.7, 'rgba(16,8,50,.38)'); a.addColorStop(1, 'rgba(16,8,50,0)'); g.scale(1, 0.5); g.fillStyle = a; g.fillRect(0, 0, 128, 128); }),
};

// A picture with smaller copies of itself: { ax, ay } = where the feet are, unit = its pixels for one stud (or for one height)
function still(source, x, y, w, h, ax, ay, unit) {
	const s = { w, h, ax, ay, unit, steps: [made(w, h, (g) => g.drawImage(source, x, y, w, h, 0, 0, w, h))], dark: null };
	for (let k = 1; k < 4 && w >> k > 12; k++) s.steps.push(made(w / 2 ** k, h / 2 ** k, (g, a, b) => { g.imageSmoothingQuality = 'high'; g.drawImage(s.steps[k - 1], 0, 0, a, b); }));
	return s;
}
function shade(s, colour, much) { // the same picture in the dark
	return Object.assign({}, s, { steps: s.steps.map((c) => made(c.width, c.height, (g, w, h) => { g.drawImage(c, 0, 0); g.globalCompositeOperation = 'multiply'; g.fillStyle = colour; g.globalAlpha = much; g.fillRect(0, 0, w, h); g.globalAlpha = 1; g.globalCompositeOperation = 'destination-in'; g.drawImage(c, 0, 0); })) });
}
function stamp(g, s, x, y, scale, o) { // o: flip, turn, sx, sy, alpha
	const flip = o?.flip ? -1 : 1, sx = scale * (o?.sx ?? 1) * flip, sy = scale * (o?.sy ?? 1), real = Math.abs(sy) * View.dpr;
	const k = Math.min(s.steps.length - 1, real < 0.13 ? 3 : real < 0.3 ? 2 : real < 0.6 ? 1 : 0), image = s.steps[k];
	const a = o?.alpha ?? 1; if (a < 1) g.globalAlpha = a;
	g.save(); g.translate(x, y); if (o?.turn) { const up = (o.pivot ?? 0) * s.h * Math.abs(sy); g.translate(0, -up); g.rotate(o.turn); g.translate(0, up); }
	g.scale(sx, sy); g.drawImage(image, -s.ax, -s.ay, s.w, s.h); g.restore(); if (a < 1) g.globalAlpha = 1;
}

const Pics = {
	toys: {}, crew: {}, cat: {}, plates: {}, gear: {},
	load(name) { return new Promise((done) => { const i = new Image(); i.onload = () => (i.decode ? i.decode().catch(() => {}) : Promise.resolve()).then(() => done(i)); i.onerror = () => done(null); i.src = `pics/${name}.webp`; }); },
	async all() {
		const jobs = Object.entries(FRAMES).map(async ([sheet, rows]) => {
			const image = await this.load(sheet); if (!image) return;
			for (const [group, name, x, y, w, h, ax, ay, unit] of rows) { const s = still(image, x, y, w, h, ax, ay, unit); if (group === 'crew') { const [kind, pose] = name.split('.'); (this.crew[kind] ??= {})[pose] = s; } else if (group === 'cat') { const [form, pose] = name.split('.'); (this.cat[form] ??= {})[pose] = s; } else { this[group][name] = s; if (group === 'toys') s.dark = shade(s, '#3a49b8', 0.8); } }
		});
		for (const p of ['night', 'day']) jobs.push(this.load(`plate_${p}`).then((i) => { if (i) this.plates[p] = i; }));
		await Promise.all(jobs);
	},
};

const CONFETTI = ['#ff4d7e', '#ffc21f', '#35c8f5', '#7ddb3c', '#9a62f2', '#ff8a1f'];
const Bits = { // in points of the screen
	list: [], pool: [],
	add(o) { if (this.list.length > 240) return; const p = Object.assign(this.pool.pop() || {}, { t: 0, d: 0.6, vx: 0, vy: 0, g: 0, r: 10, r2: null, a: 1, rot: 0, vr: 0, drag: 0, kind: 'puff', c: '', flat: 0.5, w: 3, hold: 0, floor: null }, o); this.list.push(p); },
	step(dt) { const l = this.list; let n = 0; for (const p of l) { p.t += dt; if (p.t >= p.d) { this.pool.push(p); continue; } if (p.t > 0) { p.vy += p.g * dt; const k = Math.exp(-p.drag * dt); p.vx *= k; p.vy *= k; p.x += p.vx * dt; p.y += p.vy * dt; p.rot += p.vr * dt; if (p.floor !== null && p.y > p.floor && p.vy > 0) { p.y = p.floor; p.vy *= -0.45; p.vx *= 0.6; p.vr *= 0.4; } } l[n++] = p; } l.length = n; },
	draw(g) {
		for (const p of this.list) {
			if (p.t < 0) continue;
			const u = p.t / p.d, r = p.r2 === null ? p.r : mix(p.r, p.r2, ease.out(u)); g.globalAlpha = p.a * (p.hold ? clamp((1 - u) / (1 - p.hold)) : 1 - u * u);
			if (p.kind === 'ring') { g.lineWidth = Math.max(1, p.w * (1 - u)); g.strokeStyle = p.c; g.beginPath(); g.ellipse(p.x, p.y, r, r * p.flat, 0, 0, TAU); g.stroke(); }
			else if (p.kind === 'line') { const s = Math.hypot(p.vx, p.vy) || 1, l = p.r * (1 - u); g.lineWidth = p.w * (1 - u * 0.6); g.strokeStyle = p.c; g.lineCap = 'round'; g.beginPath(); g.moveTo(p.x, p.y); g.lineTo(p.x - (p.vx / s) * l, p.y - (p.vy / s) * l); g.stroke(); }
			else if (p.kind === 'chip') { g.save(); g.translate(p.x, p.y); g.rotate(p.rot); g.scale(1, cos(p.rot * 2.3)); g.fillStyle = p.c; g.fillRect(-r, -r * 0.6, r * 2, r * 1.2); g.restore(); }
			else { const image = p.kind === 'hat' ? Art.hats[p.i % 6] : Art[p.kind], h = r * image.height / image.width; g.save(); g.translate(p.x, p.y); if (p.rot) g.rotate(p.rot); g.drawImage(image, -r, -h, r * 2, h * 2); g.restore(); }
		}
		g.globalAlpha = 1;
	},
	dust(x, y, r, n = 7) { for (let i = 0; i < n; i++) { const a = (i / n) * TAU + Math.random(), s = r * (2 + Math.random() * 2); this.add({ x: x + cos(a) * r * 0.4, y, vx: cos(a) * s, vy: sin(a) * s * 0.4 - r, drag: 4, r: r * 0.2, r2: r * (0.4 + Math.random() * 0.25), d: 0.4 + Math.random() * 0.3 }); } },
	sparks(x, y, r, n, c) { for (let i = 0; i < n; i++) { const a = Math.random() * TAU, s = r * (4 + Math.random() * 6); this.add({ kind: 'line', x, y, vx: cos(a) * s, vy: sin(a) * s, r: r * 0.5, w: Math.max(2, r * 0.09), c: c || ['#fff', '#ffd42e', '#ff8a1f'][i % 3], d: 0.22 + Math.random() * 0.25, drag: 3 }); } },
	confetti(x, y, r, n) { for (let i = 0; i < n; i++) { const a = -Math.PI / 2 + (Math.random() - 0.5) * 2.4, s = r * (3 + Math.random() * 6); this.add({ kind: 'chip', x, y, vx: cos(a) * s, vy: sin(a) * s, g: r * 9, drag: 1.3, r: Math.max(2, r * (0.07 + Math.random() * 0.06)), c: CONFETTI[i % 6], d: 1 + Math.random() * 0.7, vr: 6 + Math.random() * 8, hold: 0.7 }); } },
	some(kind, x, y, r, n, up = 1) { for (let i = 0; i < n; i++) { const a = -Math.PI / 2 + (Math.random() - 0.5) * 2, s = r * (3 + Math.random() * 3) * up; this.add({ kind, x: x + (Math.random() - 0.5) * r, y, vx: cos(a) * s, vy: sin(a) * s, g: kind === 'drop' ? r * 14 : 0, drag: kind === 'drop' ? 0.5 : 1.6, r: r * (0.22 + Math.random() * 0.12), d: 0.7 + Math.random() * 0.6, vr: (Math.random() - 0.5) * 5, t: -Math.random() * 0.25, i }); } },
};

// ── Stage ── the yard as a place: camera (as in make/scenes/plate.luau), the two ways, where things stand
const View = { w: 1, h: 1, dpr: 1, s: 1, x: 0, y: 0, pw: 2200, ph: 1000 };
function fit() {
	const w = window.innerWidth, h = window.innerHeight; View.dpr = Math.min(window.devicePixelRatio || 1, 2, Math.sqrt(2.3e6 / (w * h)));
	canvas.width = Math.round(w * View.dpr); canvas.height = Math.round(h * View.dpr); View.w = w; View.h = h;
	View.s = Math.min(h / 1000, w / 1700); if (View.s * 2200 < w) View.s = Math.min(w / 2200, h / 880); View.x = w / 2; View.y = h / 2; View.unit = 26.4 * View.s; // points for a stud in the middle of the yard
}
const EYE = 76 * Math.SQRT1_2, FOCAL = 500 / Math.tan((14 * Math.PI) / 180);
function spot(x, z, y = 0, into = {}) { const a = y - EYE, b = z - EYE, deep = -(a + b) * Math.SQRT1_2, k = (FOCAL / deep) * View.s; into.x = View.x + x * k; into.y = View.y - (a - b) * Math.SQRT1_2 * k; into.k = k; return into; }
function ground(px, py) { // the other way round: which place on the grass lies under a finger
	const u = (px - View.x) / View.s / FOCAL, v = (View.y - py) / View.s / FOCAL, dy = (v - 1) * Math.SQRT1_2, dz = (-v - 1) * Math.SQRT1_2, t = -EYE / dy; return { x: u * t, z: EYE + dz * t };
}
const LEFT = [[-3.5, 20], [-12, 18.5], [-19, 13], [-20.5, 4], [-16, -4], [-9, -10], [-1.5, -17]];
const Line = (() => { // smooth line and how long it is
	const p = [], n = LEFT.length;
	for (let i = 0; i < n - 1; i++) { const [a, b, c, d] = [LEFT[Math.max(0, i - 1)], LEFT[i], LEFT[i + 1], LEFT[Math.min(n - 1, i + 2)]]; for (let k = 0; k < 12; k++) { const t = k / 12, f = (q) => 0.5 * (2 * b[q] + (c[q] - a[q]) * t + (2 * a[q] - 5 * b[q] + 4 * c[q] - d[q]) * t * t + (3 * b[q] - a[q] - 3 * c[q] + d[q]) * t ** 3); p.push([f(0), f(1), 0]); } }
	p.push([...LEFT[n - 1], 0]); for (let i = 1; i < p.length; i++) p[i][2] = p[i - 1][2] + Math.hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1]);
	return p;
})();
function way(w, d, into = {}) { // d: 60 at the cart, 0 at the bell
	const all = Line[Line.length - 1][2], s = clamp((1 - d / 60) * all, 0, all); let lo = 0, hi = Line.length - 1; while (hi - lo > 1) { const m = (lo + hi) >> 1; if (Line[m][2] <= s) lo = m; else hi = m; }
	const a = Line[lo], b = Line[hi], u = (s - a[2]) / (b[2] - a[2] || 1), side = w ? -1 : 1; into.x = side * mix(a[0], b[0], u); into.z = mix(a[1], b[1], u); into.dx = side * (b[0] - a[0]); into.dz = b[1] - a[1]; return into;
}
const PLACE = [[-9.3, 10.5], [9.3, 10.5], [-25.6, 8.2], [25.6, 8.2], [-8.3, -1.2], [8.3, -1.2], [-18.6, -12.6], [18.6, -12.6]]; // in the order of Rules.YARD
const BELL = { x: 0, z: -18.5 }, CART = { x: 0, z: 19.4 }, NEST = { x: 0, z: 4.5 };
const WIDE = [4.6, 8.4, 13, 23]; // how wide a thing is, in studs, by size
const TALL = [4.6, 7.6, 11.6, 17.5]; // how tall a Muchling is
const CATS = [5, 8.6, 13, 21];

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

// ── Paint ── one picture of the yard, back to front
const Back = { night: null, day: null };
const QUILT = ['#2a1f7c', '#35289a', '#241a6b', '#43309f', '#2c2b8d', '#51359c'];
const COAT = { bounce: ['#ff5a5f', '#fff1c9'], slide: ['#8a6bff', '#ff9fd0'], wet: ['#5ecb52', '#59d0e8'], ring: ['#ffc52e', '#ff8a1f'], throw: ['#3fb4ff', '#ff5a5f'], light: ['#ffe45e', '#7a3fd0'], music: ['#ff5a5f', '#ffffff'], room: ['#ff9fd0', '#ffffff'] };
// where the face is in a rendered toy: eyes (share of the picture), how far apart, how large, mouth, skin
const FACE = { bounce: [0.5, 0.62, 0.13, 0.075, 0.74, '#fff1c9'], slide: [0.5, 0.3, 0.13, 0.08, 0.44, '#8a6bff'], wet: [0.5, 0.42, 0.14, 0.08, 0.56, '#5ecb52'], ring: [0.5, 0.42, 0.13, 0.075, 0.55, '#ffc52e'], throw: [0.5, 0.55, 0.13, 0.075, 0.68, '#3fb4ff'], light: [0.5, 0.3, 0.13, 0.075, 0.42, '#ffe45e'], music: [0.5, 0.5, 0.13, 0.075, 0.62, '#ff5a5f'], room: [0.5, 0.5, 0.13, 0.075, 0.62, '#ff9fd0'] };

function quilt(g, w, h, size, dim = 1) { // a night quilt with sewn stars
	const rnd = Rules.dice(5); let i = 0;
	for (let y = -size * 0.4; y < h; y += size) for (let x = -size * 0.3; x < w; x += size) {
		g.fillStyle = QUILT[(i * 7 + Math.floor(y / size) * 3) % 6 | 0] || QUILT[0]; g.fillRect(x, y, size + 1, size + 1); i++;
		if (rnd() < 0.55) { const r = size * (0.13 + rnd() * 0.12), a = rnd() * 6, sx = x + size * (0.3 + rnd() * 0.4), sy = y + size * (0.3 + rnd() * 0.4); starPath(g, sx, sy, r, 0.5, 5, a); g.fillStyle = ['#ffd96a', '#ffc21f', '#fff0b8'][i % 3]; g.fill(); g.lineWidth = Math.max(1, r * 0.09); g.strokeStyle = 'rgba(43,26,74,.8)'; g.setLineDash([r * 0.22, r * 0.18]); starPath(g, sx, sy, r * 0.72, 0.5, 5, a); g.stroke(); g.setLineDash([]); }
	}
	g.strokeStyle = 'rgba(190,175,255,.55)'; g.lineWidth = Math.max(1, size * 0.018); g.setLineDash([size * 0.07, size * 0.055]); g.beginPath();
	for (const off of [-size * 0.045, size * 0.045]) { for (let x = -size * 0.3; x < w; x += size) { g.moveTo(x + off, 0); g.lineTo(x + off, h); } for (let y = -size * 0.4; y < h; y += size) { g.moveTo(0, y + off); g.lineTo(w, y + off); } }
	g.stroke(); g.setLineDash([]);
}
function lineOf(g, side, more = 0) { const p = {}; g.beginPath(); for (let d = 64; d >= 1; d -= 1.5) { const a = way(side, Math.min(60, d), {}); spot(a.x, d > 60 ? a.z + (d - 60) : a.z, 0, p); if (d === 64) g.moveTo(p.x, p.y); else g.lineTo(p.x, p.y); } }
function backs() { // both hours of the hill, once for each size of the window
	const w = View.w, h = View.h, u = View.unit;
	for (const hour of ['night', 'day']) Back[hour] = made(canvas.width, canvas.height, (g) => {
		g.scale(canvas.width / w, canvas.height / h);
		if (hour === 'night') quilt(g, w, h, Math.max(46, u * 5.2)); else { const s = g.createLinearGradient(0, 0, 0, h * 0.4); s.addColorStop(0, '#35b8f5'); s.addColorStop(1, '#ffe9a8'); g.fillStyle = s; g.fillRect(0, 0, w, h); blob(g, w * 0.78, h * 0.06, u * 3, u * 3, '#fff2a0'); }
		const p = Pics.plates[hour];
		if (p) g.drawImage(p, View.x - View.pw / 2 * View.s, View.y - View.ph / 2 * View.s, View.pw * View.s, View.ph * View.s);
		else {
			const top = spot(0, -25).y, side = spot(-52, 4), night = hour === 'night'; g.fillStyle = night ? '#17665f' : '#5cc94a'; g.beginPath(); g.moveTo(-10, h + 10); g.lineTo(-10, side.y); g.quadraticCurveTo(w * 0.22, top - u, w / 2, top); g.quadraticCurveTo(w * 0.78, top - u, w + 10, side.y); g.lineTo(w + 10, h + 10); g.closePath(); g.fill(); g.save(); g.clip();
			const rnd = Rules.dice(9); for (let i = 0; i < 26; i++) blob(g, rnd() * w, top + rnd() * (h - top), u * (3 + rnd() * 6), u * (1.4 + rnd() * 2.6), night ? ['#1c7a68', '#12564f'][i % 2] : ['#7ddb52', '#48b542'][i % 2], 0, -0.1);
			g.lineCap = 'round'; g.lineJoin = 'round'; for (const s of [0, 1]) { lineOf(g, s); g.lineWidth = u * 5; g.strokeStyle = night ? '#5a3f78' : '#d79a54'; g.stroke(); lineOf(g, s); g.lineWidth = u * 4; g.strokeStyle = night ? '#a5809a' : '#f7d791'; g.stroke(); }
			g.restore();
		}
		if (!p || hour === 'night') { g.lineCap = 'round'; for (const s of [0, 1]) { lineOf(g, s); g.setLineDash([u * 0.7, u * 0.75]); g.lineWidth = Math.max(1.5, u * 0.16); g.strokeStyle = hour === 'night' ? 'rgba(255,235,190,.5)' : 'rgba(160,100,40,.6)'; g.stroke(); g.setLineDash([]); } }
		if (hour === 'night') { const v = g.createRadialGradient(w / 2, h * 0.5, h * 0.4, w / 2, h * 0.5, Math.max(w, h) * 0.72); v.addColorStop(0, 'rgba(20,10,70,0)'); v.addColorStop(1, 'rgba(20,10,70,.55)'); g.fillStyle = v; g.fillRect(0, 0, w, h); }
	});
}

// ── placeholders in the same style, until a picture is rendered ──
function drawnToy(act) { return Pics.toys[act] || (Pics.toys[act] = (() => {
	const [a, b] = COAT[act], c = made(260, 240, (g) => { g.lineJoin = 'round'; g.lineCap = 'round'; g.strokeStyle = INK; g.lineWidth = 9;
		const box = (x, y, w, h, r, f) => { g.beginPath(); g.roundRect(x, y, w, h, r); g.fillStyle = f; g.fill(); g.stroke(); };
		if (act === 'bounce') { box(85, 110, 90, 120, 34, b); blob(g, 130, 88, 116, 66, a, 9); blob(g, 80, 74, 18, 14, '#fff'); blob(g, 150, 54, 22, 14, '#fff'); blob(g, 196, 92, 15, 12, '#fff'); }
		else if (act === 'slide') { blob(g, 130, 110, 84, 100, a, 9); g.beginPath(); g.moveTo(96, 128); g.quadraticCurveTo(90, 220, 60, 232); g.lineTo(200, 232); g.quadraticCurveTo(168, 220, 164, 128); g.closePath(); g.fillStyle = b; g.fill(); g.stroke(); }
		else if (act === 'wet') { blob(g, 130, 190, 120, 42, b, 9); blob(g, 130, 126, 82, 78, a, 9); blob(g, 88, 62, 28, 28, a, 9); blob(g, 172, 62, 28, 28, a, 9); }
		else if (act === 'ring') { box(20, 214, 220, 20, 9, b); box(28, 40, 16, 180, 8, b); box(216, 40, 16, 180, 8, b); blob(g, 130, 116, 84, 84, a, 9); blob(g, 130, 116, 62, 62, '#ffd96a', 4); }
		else if (act === 'throw') { g.save(); g.translate(130, 130); g.rotate(-0.5); box(-50, -80, 150, 92, 40, a); g.restore(); blob(g, 90, 188, 44, 44, b, 9); blob(g, 178, 192, 40, 40, b, 9); blob(g, 206, 66, 26, 42, INK, 4, -0.5); }
		else if (act === 'light') { box(110, 110, 40, 120, 14, b); g.beginPath(); g.moveTo(84, 20); g.lineTo(176, 20); g.lineTo(218, 136); g.lineTo(42, 136); g.closePath(); g.fillStyle = a; g.fill(); g.stroke(); }
		else if (act === 'music') { box(14, 70, 232, 150, 26, a); box(28, 150, 204, 60, 10, b); for (let i = 1; i < 7; i++) { g.beginPath(); g.moveTo(28 + i * 29, 154); g.lineTo(28 + i * 29, 206); g.lineWidth = 5; g.stroke(); } }
		else { box(14, 60, 232, 70, 30, b); box(10, 116, 240, 108, 34, a); blob(g, 130, 172, 26, 20, '#fff', 0); }
	}), s = still(c, 0, 0, 260, 240, 130, 226, 1); s.dark = shade(s, '#3a49b8', 0.8); s.drawn = true; return s;
})()); }
const MAN = { Nib: ['#3f6be8', '#ffc52e'], Pip: ['#33b864', '#fff'], Tub: ['#f0569a', '#7fe0f0'], Vroom: ['#e8362e', '#fff'], Snatch: ['#7a3fd0', '#ff9fd0'], Dusty: ['#8a7bb0', '#e8e0f8'], Drip: ['#1fa8a0', '#ffe9a0'], Coat: ['#9a6a3a', '#ffc52e'] };
function drawnMan(kind, pose) { const row = (Pics.crew[kind] ??= {}); return row[pose] || row.stand || (row[pose] = (() => {
	const [a, b] = MAN[kind], step = { walk1: 1, walk3: -1 }[pose] || 0, joy = /laugh|fly/.test(pose), c = made(170, 200, (g) => { g.lineWidth = 7; g.strokeStyle = INK; g.lineCap = 'round'; g.lineJoin = 'round';
		blob(g, 122, 112, 26, 34, '#ff4d5e', 7); blob(g, 62 + step * 10, 186, 17, 10, '#33204a'); blob(g, 100 - step * 10, 186, 17, 10, '#33204a'); blob(g, 82, 136, 44, 46, b, 7); g.save(); g.clip(); blob(g, 82, 168, 52, 40, a); g.fillStyle = a; g.fillRect(60, 116, 42, 40); g.restore(); blob(g, 82, 136, 44, 46, null, 7);
		blob(g, 78, 66, 44, 40, '#f2a97c', 7); blob(g, 62, 74, 13, 12, '#ff7a62', 5);
		if (joy) { g.lineWidth = 6; for (const x of [48, 88]) { g.beginPath(); g.arc(x, 60, 9, Math.PI, 0); g.stroke(); } g.beginPath(); g.arc(80, 82, 15, 0, Math.PI); g.closePath(); g.fillStyle = '#b3204a'; g.fill(); g.stroke(); }
		else { blob(g, 48, 56, 11, 13, '#fff', 4); blob(g, 86, 56, 12, 14, '#fff', 4); blob(g, 45, 58, 5, 7, INK); blob(g, 82, 58, 5, 7, INK); g.lineWidth = 5; g.beginPath(); g.arc(78, 84, 9, 0.2, 2.2); g.stroke(); }
		g.lineWidth = 7; g.beginPath(); g.ellipse(82, 30, 40, 15, 0, Math.PI, 0); g.closePath(); g.fillStyle = b; g.fill(); g.stroke();
		if (!joy) { g.beginPath(); g.moveTo(58, 130); g.lineTo(20, 172); g.lineWidth = 15; g.stroke(); g.strokeStyle = '#cfe4f5'; g.lineWidth = 7; g.stroke(); g.strokeStyle = INK; g.lineWidth = 6; g.beginPath(); g.roundRect(2, 168, 38, 16, 6); g.fillStyle = '#ff4d5e'; g.fill(); g.stroke(); }
	}); return still(c, 0, 0, 170, 200, 82, 194, 186);
})()); }
function drawnCat(form, pose) { const row = (Pics.cat[form] ??= {}); return row[pose] || row.stand || (row.stand = still(made(120, 130, (g) => { blob(g, 60, 84, 38, 36, '#ffd23c', 7); g.beginPath(); g.moveTo(26, 50); g.lineTo(20, 8); g.lineTo(50, 26); g.moveTo(94, 50); g.lineTo(100, 8); g.lineTo(70, 26); g.fillStyle = '#ffd23c'; g.fill(); g.lineWidth = 7; g.strokeStyle = INK; g.stroke(); blob(g, 60, 48, 42, 34, '#ffd23c', 7); blob(g, 44, 48, 6, 9, INK); blob(g, 76, 48, 6, 9, INK); }), 0, 0, 120, 130, 60, 122, 114)); }

// eyes and tongue over a toy. mode: 'sleep' or 'pant' or 'wake'
function face(g, x, y, gap, r, my, skin, mode, t, much = 1) {
	g.lineCap = 'round'; g.lineJoin = 'round'; g.strokeStyle = INK; const line = Math.max(1.6, r * 0.3);
	for (const s of [-1, 1]) {
		const ex = x + s * gap;
		if (mode === 'wake') { blob(g, ex, y, r, r * 1.2, '#fff', line); blob(g, ex - r * 0.15, y + r * 0.15, r * 0.5, r * 0.75, INK); blob(g, ex - r * 0.3, y - r * 0.25, r * 0.2, r * 0.25, '#fff'); continue; }
		blob(g, ex, y, r * 1.24, r * 1.38, skin, 0); g.strokeStyle = INK; g.lineWidth = line * 1.25; g.beginPath();
		if (mode === 'sleep') g.arc(ex, y - r * 0.1, r * 0.95, 0.25, Math.PI - 0.25); else { g.moveTo(ex + s * r, y - r * 0.8); g.lineTo(ex - s * r * 0.75, y + r * 0.05); g.lineTo(ex + s * r, y + r * 0.9); }
		g.stroke();
	}
	if (mode === 'pant') { // the tongue: the largest thing in the face, and it swings
		const w = r * 2, o = 1 + 0.18 * sin(t * 15), sway = sin(t * 7.5) * r * 0.5; blob(g, x, my, w * 0.95, r * 1.25 * o, '#7a1440', line); g.beginPath(); g.moveTo(x - r * 0.95, my); g.bezierCurveTo(x - r * 1.2 + sway, my + r * 3.4 * o * much, x + r * 1.2 + sway, my + r * 3.4 * o * much, x + r * 0.95, my); g.closePath(); g.fillStyle = '#ff6f9c'; g.fill(); g.lineWidth = line; g.stroke(); g.beginPath(); g.moveTo(x, my + r * 0.3); g.lineTo(x + sway * 0.6, my + r * 1.7 * o * much); g.lineWidth = line * 0.7; g.strokeStyle = '#c93a6c'; g.stroke();
	} else if (mode === 'sleep') { blob(g, x, my, r * 0.45, r * (0.4 + 0.25 * sin(t * 1.7)), '#7a1440', line * 0.7); }
}
const rows = (n) => (n <= 1 ? [[0, 0]] : n === 2 ? [[-0.55, 0], [0.55, 0]] : n === 3 ? [[-0.95, 0.1], [0, -0.25], [0.95, 0.1]] : Array.from({ length: n }, (_, i) => { const top = Math.ceil(n / 2), up = i < top, m = up ? top : n - top, k = up ? i : i - top; return [(k - (m - 1) / 2) * 1.02, up ? -0.5 : 0.5]; }));

function pools(g) {
	g.globalCompositeOperation = 'lighter';
	for (const a of G.things) if (a.open > 0.02 && a.t.lights) { const r = a.size.x * a.p.k * 0.95, u = a.panting ? 0.45 : 0.95 + 0.05 * sin(G.t * 3 + a.x); g.globalAlpha = a.open * u; g.drawImage(Art.pool, a.p.x - r, a.p.y - r * 0.62, r * 2, r * 1.2); }
	if (G.r.hand) { const c = G.cat, r = View.unit * (4 + G.r.hand * 0.5); g.globalAlpha = 0.7; g.drawImage(Art.pool, c.p.x - r, c.p.y - r * 0.6, r * 2, r * 1.2); }
	g.globalAlpha = 1; g.globalCompositeOperation = 'source-over';
}
function ring(g, a) { // a stitched ring; while a thing pants it is sewn anew, stitch by stitch
	const r = Math.max(23, a.size.x * a.p.k * 0.56), n = 16, d = G.drag, hot = d && d.to === a; g.lineCap = 'round';
	for (let i = 0; i < n; i++) {
		const done = i / n < a.breath, a0 = -Math.PI / 2 + (i / n) * TAU, a1 = a0 + (TAU / n) * 0.55; g.beginPath(); g.ellipse(a.p.x, a.p.y, r, r * 0.52, 0, a0, a1);
		g.lineWidth = hot ? 5 : a.t.lights ? 3.4 : 2; g.strokeStyle = hot ? '#fff' : a.panting ? (done ? '#ff8fb8' : 'rgba(70,40,110,.7)') : a.t.lights ? '#ffd23c' : 'rgba(150,160,240,.55)'; g.stroke();
	}
}
function toy(g, a) {
	const t = a.t, s = drawnToy(t.act), k = a.p.k, awake = t.lights > 0 || a.day, eager = a.day ? sin(G.t * 0.9 + a.x) > 0 : awake && !a.panting && a.near;
	let fat = clamp(a.fat.x * 0.09, -0.55, 0.6) + (a.panting ? sin(G.t * 15 + a.x) * 0.065 - 0.05 : awake ? sin(G.t * 3 + a.x) * 0.018 : sin(G.t * 1.7 + a.x) * 0.03 - 0.03), turn = clamp(a.lean.x * 0.12, -0.4, 0.4), y = a.p.y;
	if (eager) { y -= Math.abs(sin(G.t * 9 + a.x)) * a.size.x * k * 0.045; turn += sin(G.t * 9) * 0.03; }
	if (a.wake && G.t - a.wake < 0.9) { const u = (G.t - a.wake) / 0.9; fat += sin(u * Math.PI) * 0.16; }
	if (t.act === 'music' && a.act > G.t - 1.4) turn += sin(G.t * 12) * 0.08; if (G.great && G.great.act === 'music' && G.t - G.great.t < 3) turn += sin(G.t * 9) * 0.14;
	for (const v of G.men.values()) if (v.m.goal === t) { turn += clamp((v.x - a.x) * 0.03, -0.22, 0.22); fat += 0.1 + sin(G.t * 34) * 0.03; } // it gets long towards the nozzle
	if (t.hot && !a.panting) { // it has just got its light and is beside itself
		turn += sin(G.t * 21 + a.x) * 0.045; y -= Math.abs(sin(G.t * 11 + a.x)) * a.size.x * k * 0.05; if (Math.random() < 0.1) Bits.add({ kind: 'star', x: a.p.x + (Math.random() - 0.5) * a.size.x * k, y: a.p.y - Math.random() * a.size.x * k * 0.8, vy: -30, vx: 0, r: Math.max(5, View.unit * 0.55), d: 0.6, vr: 3 });
	}
	const w = a.size.x * k, scale = w / Math.sqrt(s.w * s.h), sx = 1 - fat * 0.6, sy = 1 + fat; g.drawImage(Art.shadow, a.p.x - w * 0.52, a.p.y - w * 0.2, w * 1.04, w * 0.4);
	stamp(g, s, a.p.x, y, scale, { sx, sy, turn }); if (a.open < 0.98) stamp(g, s.dark, a.p.x, y, scale, { sx, sy, turn, alpha: 1 - a.open });
	const f = FACE[t.act], mode = a.panting ? 'pant' : awake ? 'wake' : 'sleep';
	if (s.drawn || mode !== 'wake') { g.save(); g.translate(a.p.x, y); g.rotate(turn); const W = s.w * scale * sx, H = s.h * scale * sy, X = (q) => (q * s.w - s.ax) * scale * sx, Y = (q) => (q * s.h - s.ay) * scale * sy; const r = Math.max(f[3] * Math.sqrt(W * H), mode === 'pant' ? 5 : 2.5); face(g, X(f[0]), Y(f[1]), Math.max(f[2] * W, r * 1.05), r, Math.max(Y(f[4]), Y(f[1]) + r * 1.5), awake || a.panting ? f[5] : '#5f6fc0', mode, G.t + a.x); g.restore(); }
	a.top = y - (s.ay * scale) * sy;
	if (a.panting && Math.random() < 0.06) Bits.add({ kind: 'drop', x: a.p.x + (Math.random() - 0.5) * w * 0.7, y: a.top + w * 0.2, vx: (Math.random() - 0.5) * w * 1.6, vy: -w * 0.9, g: w * 4, r: Math.max(4, w * 0.07), d: 0.5 });
	if (!awake && !a.panting) { const u = (G.t * 0.45 + a.x * 0.13) % 1, r = Math.max(5, w * 0.1) * (0.6 + u * 0.7); g.globalAlpha = 1 - u; g.drawImage(Art.z, a.p.x + w * (0.22 + u * 0.18) - r, a.top - u * w * 0.4 - r, r * 2, r * 2); g.globalAlpha = 1; }
}
function lamps(g, a) { // its lights: in breath they sit at its feet; out of breath they jump above it and call
	const t = a.t, n = t.lights, w = a.size.x * a.p.k; a.up = null; if (!n || a.hideLights) return;
	const at = rows(n), hold = G.drag && G.drag.far && G.drag.from === a;
	if (a.panting && !hold) {
		const r = clamp(View.unit * 1.15, 11, 30) * (n > 3 ? 0.82 : 1), jump = Math.abs(sin(G.t * 5.2 + a.x)), y = Math.max(a.top - r * 1.5, r * 2.2) - jump * r * 0.6, x = a.top - r * 1.5 < r * 2.2 && n > 3 ? a.p.x + (a.p.x > View.w / 2 ? -1 : 1) * (w * 0.5 + r * 3.4) : a.p.x; /* no room above its head: beside it, never over its face */ a.up = { x, y, r: r * (n > 1 ? 1.7 : 1.1) };
		g.save(); g.translate(x, y); g.rotate(G.t * 0.9); g.fillStyle = 'rgba(255,225,120,.55)'; const far = r * (n > 1 ? 3.1 : 2.4); for (let i = 0; i < 8; i++) { g.rotate(TAU / 8); g.beginPath(); g.moveTo(-r * 0.2, -far * 0.45); g.lineTo(0, -far * (0.95 + 0.12 * sin(G.t * 8 + i * 2))); g.lineTo(r * 0.2, -far * 0.45); g.fill(); } g.restore();
		const pulse = (G.t * 1.1 + a.x * 0.1) % 1; g.globalAlpha = (1 - pulse) * 0.9; g.lineWidth = 3; g.strokeStyle = '#fff2b0'; g.beginPath(); g.arc(x, y, r * (1.2 + pulse * 2.2), 0, TAU); g.stroke(); g.globalAlpha = 1;
		for (let i = 0; i < n; i++) { const q = at[i], bx = x + q[0] * r * 1.5, by = y + q[1] * r * 1.5 + sin(G.t * 10 + i) * r * 0.12; g.drawImage(Art.glow, bx - r * 2.1, by - r * 2.1, r * 4.2, r * 4.2); g.drawImage(Art.light, bx - r * 1.35, by - r * 1.35, r * 2.7, r * 2.7); }
	} else { const r = clamp(View.unit * 0.42, 4.6, 11), y = a.p.y + Math.max(9, w * 0.13); for (let i = 0; i < n; i++) { const x = a.p.x + (i - (n - 1) / 2) * r * 2.1; g.globalAlpha = hold ? 0.35 : 1; g.drawImage(Art.dot, x - r * 1.3, y - r * 1.3, r * 2.6, r * 2.6); } g.globalAlpha = 1; }
}
const POSE = { laugh: ['laugh1', 'laugh2'], yawn: ['yawn'], suck: ['suck'], fly: ['fly'] };
function person(g, v) {
	const m = v.m, r = G.r, k = v.p.k, tall = v.size.x * k, going = m.hold <= r.now && !m.goal; let pose = 'stand', turn = 0, fat = clamp(v.fat.x * 0.07, -0.4, 0.5), y = v.p.y;
	if (v.hop && v.hop.h > 1.5) pose = 'fly'; else if (G.t < v.until && v.face) { const p = POSE[v.face] || ['stand']; pose = p[Math.floor(G.t * 9) % p.length]; if (v.face === 'laugh') { y -= Math.abs(sin(G.t * 13 + v.seed * 6)) * tall * 0.07; turn = sin(G.t * 13) * 0.07; } }
	else if (m.goal) { pose = 'suck'; fat += sin(G.t * 40) * 0.03; } else if (going) { pose = `walk${1 + (Math.floor((v.stride / TAU) * 4) & 3)}`; turn = sin(v.stride) * 0.075; y -= Math.abs(sin(v.stride)) * tall * 0.045; fat += Math.abs(cos(v.stride)) * 0.03; }
	if (v.rub && G.t - v.rub < 2) turn = sin(G.t * 11) * 0.12;
	if (m.hold > r.now && m.last === 'music') { turn = sin(G.t * 7.5) * 0.22; y -= Math.abs(sin(G.t * 7.5)) * tall * 0.1; pose = 'laugh1'; }
	if (m.hold > r.now && m.last === 'room') { pose = 'yawn'; }
	const s = drawnMan(m.kind, pose), scale = tall / s.unit, drift = m.kind === 'Drip' ? tall * (0.35 + 0.06 * sin(G.t * 2.2)) : 0; const sh = tall * 0.72 * (1 - Math.min(0.5, v.y * 0.04)), gy = v.p.y + v.y * k * 0.7; g.drawImage(Art.shadow, v.p.x - sh * 0.5, gy - sh * 0.19, sh, sh * 0.38);
	const flip = v.flip; y -= drift; v.head = y - tall; const fog = r.names.includes('fog') && m.d > 60 - 14 && !m.out ? clamp((60 - m.d) / 14) * 0.7 + 0.12 : 1;
	stamp(g, s, v.p.x, y, scale, { flip, sx: 1 - fat * 0.5, sy: 1 + fat, turn: turn + (v.turn || 0), pivot: v.turn ? 0.5 : 0, alpha: fog });
	if (v.tint && r.now < m.slow && m.last === 'wet') { g.globalAlpha = 0.65; blob(g, v.p.x, v.p.y, tall * 0.42, tall * 0.15, '#59c8f8'); g.globalAlpha = 1; if (Math.random() < 0.1) Bits.add({ kind: 'drop', x: v.p.x + (Math.random() - 0.5) * tall * 0.5, y: y - tall * 0.5, vy: 20, g: 300, r: Math.max(3, tall * 0.05), d: 0.4 }); }
	if (v.bag.x > 0.05) { // the sack on his back, with what is in it
		const b = v.bag.x * tall * 0.26, side = flip ? -1 : 1, bx = v.p.x + side * tall * 0.3, by = y - tall * 0.42 + sin(v.stride * 2) * tall * 0.02; blob(g, bx, by, b, b * 1.08, '#d9b27a', Math.max(2, tall * 0.035)); g.beginPath(); g.moveTo(bx - b * 0.3, by - b); g.lineTo(bx - b * 0.45, by - b * 1.5); g.lineTo(bx + b * 0.45, by - b * 1.5); g.lineTo(bx + b * 0.3, by - b); g.closePath(); g.fillStyle = '#f0cf98'; g.fill(); g.stroke();
		const at = rows(m.sack), lr = Math.max(5, Math.min(b * 0.42, View.unit * 0.9)); for (let i = 0; i < m.sack; i++) { const x = bx + at[i][0] * lr * 1.4, q = by + at[i][1] * lr * 1.4 + sin(G.t * 6 + i) * 1.5; g.drawImage(Art.glow, x - lr * 1.9, q - lr * 1.9, lr * 3.8, lr * 3.8); g.drawImage(Art.light, x - lr * 1.3, q - lr * 1.3, lr * 2.6, lr * 2.6); }
	}
	if (m.hold > r.now && m.last === 'room' || (v.face === 'yawn' && G.t < v.until)) { const u = (G.t * 0.7 + v.seed) % 1, q = Math.max(5, tall * 0.11); g.globalAlpha = 1 - u; g.drawImage(Art.z, v.p.x + tall * 0.2, v.head - u * tall * 0.4 - q, q * 2, q * 2); g.globalAlpha = 1; }
}
function cheese(g, o) { const pose = Math.floor((G.t - o.t) * 8) % 2 ? 'laugh1' : 'fly', s = drawnMan(o.kind, pose), tall = o.size * o.p.k, sh = tall * 0.6; g.drawImage(Art.shadow, o.p.x - sh / 2, o.p.y + o.y * o.p.k * 0.7 - sh * 0.19, sh, sh * 0.38); stamp(g, s, o.p.x, o.p.y, tall / s.unit, { turn: o.turn, pivot: 0.47, flip: o.flip }); }
function cat(g) {
	const c = G.cat, k = c.p.k, tall = c.size.x * k, tired = G.r.cat.ready > G.r.now && !c.jump, s = drawnCat(c.form + 1, c.pose), fat = clamp(c.fat.x * 0.08, -0.4, 0.5) + (tired ? sin(G.t * 15) * 0.05 : sin(G.t * 2.4) * 0.015); const sh = tall * 0.7; g.drawImage(Art.shadow, c.p.x - sh / 2, c.p.y + c.y * k * 0.7 - sh * 0.2, sh, sh * 0.4);
	stamp(g, s, c.p.x, c.p.y, tall / s.unit, { flip: c.flip, sx: 1 - fat * 0.5, sy: 1 + fat });
}
function halo(g, front) { // the lights that nobody has poured yet circle the monster
	const c = G.cat, n = G.r.hand - G.orbs.filter((o) => o.to === 'cat' && o.burst).length, r = clamp(View.unit * 0.95, 9, 24), tall = c.size.x * c.p.k; for (let i = 0; i < n; i++) { const a = G.t * 1.5 + (i / n) * TAU, z = sin(a); if (z > 0 !== front) continue; const w = Math.max(tall * 0.62, r * 2.4) + (n > 6 ? r : 0), x = c.p.x + cos(a) * w, y = c.p.y - tall * 0.5 + z * w * 0.34; g.drawImage(Art.glow, x - r * 1.9, y - r * 1.9, r * 3.8, r * 3.8); g.drawImage(Art.light, x - r * 1.25, y - r * 1.25, r * 2.5, r * 2.5); }
}
const placeOf = (who, into) => { if (who === 'cat') { into.x = G.cat.p.x; into.y = G.cat.p.y - G.cat.size.x * G.cat.p.k * 0.6; } else if (who === 'cart') { spot(CART.x, CART.z, 2.5, into); } else if (who === 'nose') { nosePlace(into); } else if (who.t) { into.x = who.p.x; into.y = who.top ?? who.p.y; } else if (who.m) { into.x = who.p.x; into.y = who.p.y - who.size.x * who.p.k * 0.5; } else if (who.act) { const a = thing(who); into.x = a.p.x; into.y = middle(a); } else if (who.sx !== undefined) { into.x = who.sx; into.y = who.sy; } else spot(who.x, who.z, who.y, into); return into; };
const pa = {}, pb = {};
function orbs(g) {
	const R0 = clamp(View.unit * 1.05, 10, 27);
	for (const o of G.orbs) {
		const u = clamp((G.t - o.t - o.i * 0.05) / Math.max(0.1, o.d - o.i * 0.05)); if (G.t < o.t + o.i * 0.05) continue; if (o.sx === null || o.sx === undefined) { placeOf(o.from, pa); o.sx = pa.x; o.sy = pa.y; } placeOf(o.to, pb); const e = ease.io(u), high = o.burst ? 120 : Math.hypot(pb.x - o.sx, pb.y - o.sy) * 0.34, side = (o.i % 2 ? 1 : -1) * o.i * 7 * sin(u * Math.PI);
		for (let q = 3; q >= 0; q--) { const uu = clamp(u - q * 0.045), ee = ease.io(uu), x = mix(o.sx, pb.x, ee) + side + (o.burst ? cos(o.i * 2.4) * 70 * sin(uu * Math.PI) : 0), y = mix(o.sy, pb.y, ee) - ease.hop(uu) * high, r = R0 * (1 - q * 0.2); g.globalAlpha = q ? 0.35 : 1; if (!q) g.drawImage(Art.glow, x - r * 2, y - r * 2, r * 4, r * 4); g.drawImage(Art.light, x - r * 1.3, y - r * 1.3, r * 2.6, r * 2.6); }
		g.globalAlpha = 1;
	}
}
function honey(g, x0, y0, x1, y1, bend, thick) { // the golden bow
	const mx = (x0 + x1) / 2 + bend, my = (y0 + y1) / 2 - Math.hypot(x1 - x0, y1 - y0) * 0.26, path = () => { g.beginPath(); g.moveTo(x0, y0); g.quadraticCurveTo(mx, my, x1, y1); g.stroke(); };
	g.lineCap = 'round'; g.strokeStyle = INK; g.lineWidth = thick + 6; path(); g.strokeStyle = '#ff9d1c'; g.lineWidth = thick; path(); g.strokeStyle = '#ffd23c'; g.lineWidth = thick * 0.62; path(); g.strokeStyle = 'rgba(255,250,215,.9)'; g.lineWidth = thick * 0.18; g.setLineDash([thick * 1.2, thick * 1.6]); g.lineDashOffset = -G.t * 90; path(); g.setLineDash([]);
	return [0.33, 0.66].map((u) => [(1 - u) ** 2 * x0 + 2 * u * (1 - u) * mx + u * u * x1, (1 - u) ** 2 * y0 + 2 * u * (1 - u) * my + u * u * y1]);
}
function pips(g, x, y, r, have, of, coming = 0) { const n = Math.max(of, have + coming), at = rows(n); for (let i = 0; i < n; i++) { const q = at[i], X = x + q[0] * r * 2.1, Y = y + q[1] * r * 2.1; if (i < have + coming) { const p = i >= have ? 1 + 0.16 * sin(G.t * 14) : 1; g.drawImage(Art.dot, X - r * 1.35 * p, Y - r * 1.35 * p, r * 2.7 * p, r * 2.7 * p); } else g.drawImage(Art.hole, X - r * 1.35, Y - r * 1.35, r * 2.7, r * 2.7); } }
function bow(g) {
	const d = G.drag, from = d && d.far ? d.from : null; if (G.pick && !d) { const a = G.pick, r = 14 + 3 * sin(G.t * 9); g.lineWidth = 5; g.strokeStyle = '#fff'; g.beginPath(); g.arc(a.p.x, middle(a), ringOf(a) + r * 0.4, 0, TAU); g.stroke(); } if (!from || (from === 'cat' && !G.r.hand)) return;
	placeOf(from === 'cat' ? 'cat' : from, pa); if (from !== 'cat') pa.y = middle(from); let x = d.x, y = d.y; const p = plan(d), to = d.to;
	if (to && to !== 'cat') { x = to.p.x; y = middle(to); } else if (to === 'cat') { placeOf('cat', pb); x = pb.x; y = pb.y; }
	const thick = clamp(View.unit * 0.75, 7, 17); honey(g, pa.x, pa.y, x, y, d.wob.x * 3, thick);
	if (to && to !== 'cat') { const r = Math.max(26, WIDE[p.size] * to.p.k * 0.5); g.lineWidth = 4; g.strokeStyle = '#fff'; g.setLineDash([9, 7]); g.lineDashOffset = -G.t * 40; g.beginPath(); g.ellipse(to.p.x, to.p.y, r, r * 0.55, 0, 0, TAU); g.stroke(); g.setLineDash([]); const top = Math.max(26, Math.min(to.top ?? y, y - 22) - 18), now = to.t.lights; pips(g, to.p.x, top, clamp(View.unit * 0.55, 7, 13), now, Rules.COST[Math.max(1, Math.min(3, Math.max(p.size, to.t.size + (p.size > to.t.size ? 0 : 1))))], p.n + (p.extra || 0)); }
	else { const n = p.n, at = rows(Math.min(8, n)), r = clamp(View.unit, 11, 24) * (n > 3 ? 0.75 : 1); for (const q of at) { const X = x + q[0] * r * 1.3, Y = y - r * 0.6 + q[1] * r * 1.3 + sin(G.t * 12 + q[0]) * 2; g.drawImage(Art.glow, X - r * 2, Y - r * 2, r * 4, r * 4); g.drawImage(Art.light, X - r * 1.3, Y - r * 1.3, r * 2.6, r * 2.6); } }
}
function near() { // who would be funny for whom: things that wait for somebody hop, and while one draws, those who would laugh glow
	const r = G.r; for (const a of G.things) a.near = a.t.ready <= r.now && r.crowd.some((m) => m.way === a.t.way && !m.out && Rules.beats(a.t.size, m.size) && m.last !== a.t.act && m.d - a.t.d < 24 && m.d > a.t.d - 6);
	const d = G.drag, to = d && d.far && d.to && d.to !== 'cat' ? d.to : null, size = to ? plan(d).size : 0; for (const v of G.men.values()) v.hot = !!to && Rules.beats(size, v.m.size) && (v.m.way === to.t.way || size === 3) && v.m.last !== to.t.act;
}
function acts(g) { // what an act draws beside its laugh
	for (const a of G.things) {
		const k = a.size.x * a.p.k, y0 = (a.top ?? a.p.y) + k * 0.3;
		if (a.jet && G.t - a.jet < 0.7) { const u = (G.t - a.jet) / 0.7; for (const v of a.hit || []) { g.lineCap = 'round'; g.globalAlpha = 1 - u; const x1 = v.p.x, y1 = v.p.y - v.size.x * v.p.k * 0.5, mx = (a.p.x + x1) / 2, my = Math.min(y0, y1) - k * 0.7; for (const [c, w] of [[INK, k * 0.16 + 5], ['#59c8f8', k * 0.16], ['#d5f6ff', k * 0.05]]) { g.strokeStyle = c; g.lineWidth = w; g.beginPath(); g.moveTo(a.p.x, y0); g.quadraticCurveTo(mx, my, x1, y1); g.stroke(); } } g.globalAlpha = 1; }
		if (a.beam && G.t - a.beam < 1.1) { const u = (G.t - a.beam) / 1.1; g.globalCompositeOperation = 'lighter'; g.globalAlpha = (1 - u) * 0.6; for (const v of a.hit || []) { const x1 = v.p.x, y1 = v.p.y, w = v.size.x * v.p.k * 0.55; g.fillStyle = '#ffd96a'; g.beginPath(); g.moveTo(a.p.x, y0 - 4); g.lineTo(x1 - w, y1); g.quadraticCurveTo(x1, y1 + w * 0.7, x1 + w, y1); g.closePath(); g.fill(); } g.globalAlpha = 1; g.globalCompositeOperation = 'source-over'; }
		if (a.tongue && G.t - a.tongue < 0.75) { const u = (G.t - a.tongue) / 0.75, out = sin(Math.min(1, u * 1.3) * Math.PI); for (const v of a.hit || []) { g.lineCap = 'round'; const x1 = mix(a.p.x, v.p.x, out), y1 = mix(y0, v.p.y, out); for (const [c, w] of [[INK, k * 0.24 + 5], ['#ff7f96', k * 0.24], ['#ffb3c4', k * 0.08]]) { g.strokeStyle = c; g.lineWidth = w; g.beginPath(); g.moveTo(a.p.x, y0); g.quadraticCurveTo((a.p.x + x1) / 2, Math.max(y0, y1) + k * 0.1, x1, y1); g.stroke(); } } }
	}
}
function great(g) { // the four-lights... the eight-lights scene: the whole hill
	const o = G.great; if (!o) return; const u = (G.t - o.t) / 1.6; if (u > 1) { G.great = null; return; } const w = View.w, h = View.h;
	if (o.act === 'wet') { g.globalAlpha = 0.75 * (1 - u * u); g.fillStyle = '#4fbdf2'; const x = mix(-w * 0.3, w * 1.3, ease.io(u)); g.beginPath(); g.moveTo(x - w * 0.7, h); for (let i = 0; i <= 14; i++) g.lineTo(x - w * 0.7 + (i / 14) * w * 0.8, h * 0.62 - sin((i / 14) * Math.PI) * h * 0.34 - sin(i * 1.7 + G.t * 9) * 8); g.lineTo(x + w * 0.2, h); g.closePath(); g.fill(); g.lineWidth = 7; g.strokeStyle = '#e8fbff'; g.stroke(); g.globalAlpha = 1; }
	else if (o.act === 'light') { g.globalAlpha = sin(u * Math.PI) * 0.85; g.drawImage(Back.day, 0, 0, w, h); g.globalAlpha = 1; }
	else if (o.act === 'ring' || o.act === 'music') { g.globalAlpha = (1 - u) * 0.8; for (let i = 0; i < 4; i++) { const q = clamp(u * 1.5 - i * 0.12); g.lineWidth = 12 * (1 - q); g.strokeStyle = ['#ffe27a', '#ff8fb8', '#8ce0ff', '#fff'][i]; g.beginPath(); g.ellipse(w / 2, h * 0.55, w * q * 0.8, h * q * 0.7, 0, 0, TAU); g.stroke(); } g.globalAlpha = 1; }
}

// ── the cart, the bell, the machine ──
function cart(g) {
	const p = spot(CART.x, CART.z, 0, pa), u = View.unit * 1.15, j = clamp(1 - (G.t - (G.jolt ?? -9)) * 2.5) * sin(G.t * 40) * 0.12; if (G.nose && G.nose.x.x > 0.3) return; g.save(); g.translate(p.x, p.y); g.rotate(j); g.lineJoin = 'round'; g.lineWidth = Math.max(2, u * 0.22); g.strokeStyle = INK;
	const n = G.r.cart, at = rows(Math.min(12, n)); for (let i = 0; i < Math.min(12, n); i++) { const r = Math.max(7, u * 0.8); g.drawImage(Art.glow, at[i][0] * r * 1.3 - r * 2, -u * 3.1 + at[i][1] * r - r * 2, r * 4, r * 4); g.drawImage(Art.light, at[i][0] * r * 1.3 - r * 1.3, -u * 3.1 + at[i][1] * r - r * 1.3, r * 2.6, r * 2.6); }
	const pic = Pics.gear.cart; if (pic) { stamp(g, pic, 0, 0, (p.k * 1.15) / pic.unit); g.restore(); return; }
	g.beginPath(); g.moveTo(-u * 3, -u * 2.8); g.lineTo(u * 3, -u * 2.8); g.lineTo(u * 2.4, -u * 0.8); g.lineTo(-u * 2.4, -u * 0.8); g.closePath(); g.fillStyle = '#a35bd0'; g.fill(); g.stroke(); g.beginPath(); g.moveTo(-u * 2.8, -u * 2); g.lineTo(u * 2.8, -u * 2); g.lineWidth = Math.max(1.5, u * 0.12); g.stroke(); for (const s of [-1, 1]) { blob(g, s * u * 1.5, -u * 0.55, u * 0.8, u * 0.8, '#ffc52e', Math.max(2, u * 0.2)); blob(g, s * u * 1.5, -u * 0.55, u * 0.2, u * 0.2, INK); } g.restore();
}
function bell(g, x, y, r, tilt = 0) { g.save(); g.translate(x, y); g.rotate(tilt); g.lineJoin = 'round'; g.lineWidth = Math.max(1.6, r * 0.12); g.strokeStyle = INK; blob(g, 0, r * 0.78, r * 0.2, r * 0.2, '#ff8a1f', r * 0.09); g.beginPath(); g.moveTo(-r, r * 0.62); g.quadraticCurveTo(-r * 0.62, r * 0.35, -r * 0.6, -r * 0.2); g.quadraticCurveTo(-r * 0.5, -r * 0.9, 0, -r * 0.92); g.quadraticCurveTo(r * 0.5, -r * 0.9, r * 0.6, -r * 0.2); g.quadraticCurveTo(r * 0.62, r * 0.35, r, r * 0.62); g.closePath(); g.fillStyle = '#ffc21f'; g.fill(); g.stroke(); g.beginPath(); g.moveTo(-r * 0.32, -r * 0.5); g.quadraticCurveTo(-r * 0.42, 0, -r * 0.5, r * 0.3); g.lineWidth = r * 0.14; g.strokeStyle = '#fff3b0'; g.lineCap = 'round'; g.stroke(); blob(g, 0, -r * 1.0, r * 0.16, r * 0.16, '#ff5a8f', r * 0.08); g.restore(); }
const BODY = { nose: '#ff5a6e', box: '#3fa4ff', wash: '#35c69a', stork: '#ff9d2e' };
function machine(g) {
	const n = G.nose, q = G.r.machine; if (!n) return; const u = View.unit, p = spot(0, 17, 0, pa), up = n.x.x, fat = clamp(n.fat.x * 0.05, -0.2, 0.3), rise = (1 - up) * u * 16, sneeze = n.sneeze ? G.t - n.sneeze : -1; let x = p.x, y = p.y + rise, sx = 1 + fat, sy = 1 - fat * 0.7; if (sneeze >= 0 && sneeze < 0.72) { sx += sneeze * 0.4; sy += sneeze * 0.35; x += sin(G.t * 60) * 3; } n.sx = 0; n.sz = 15; n.spot = null;
	const line = Math.max(2.5, u * 0.26), size = u * 4.4, wish = q && q.asks.length ? q.asks[0] : null, kitten = wish && wish.length === 1 && wish[0] === 0, joy = n.tick && G.t - n.tick < 0.9 || sneeze > 0.72, done = n.of - (q ? q.asks.length : 0);
	if (n.id === 'nose') { // the hose lies over the whole yard, three freckles on it
		const pt = (d) => { const a = spot(3.4 * sin(d * 3.1 + G.t * 0.9) * (0.4 + d), mix(14, -12, d), 1, {}); return [a.x, a.y + rise * (1 + d), a.k]; }; g.lineCap = 'round'; g.lineJoin = 'round';
		for (const [c, w] of [[INK, 2.3 * u + line * 2], [BODY.nose, 2.3 * u], ['#ff8f9c', 0.7 * u]]) { g.beginPath(); for (let i = 0; i <= 18; i++) { const a = pt(i / 18); if (i) g.lineTo(a[0], a[1]); else g.moveTo(a[0], a[1]); } g.lineWidth = w; g.strokeStyle = c; g.stroke(); }
		g.strokeStyle = 'rgba(43,26,74,.35)'; g.lineWidth = u * 0.3; for (let i = 1; i < 18; i += 1) { const a = pt(i / 18), knot = joy ? Math.max(0, 1 - Math.abs((G.t - n.tick) * 20 - i) * 0.4) : 0; if (knot) blob(g, a[0], a[1], u * (1.2 + knot), u * (1.1 + knot), BODY.nose, line); }
		const e = pt(1); blob(g, e[0], e[1], u * 1.8, u * 1.1, INK); blob(g, e[0], e[1] - 1, u * 1.2, u * 0.65, '#5a1440');
		for (let i = 0; i < 3; i++) { const a = pt([0.28, 0.52, 0.78][i]), on = i === done && kitten, r = u * (on ? 1.25 + 0.22 * sin(G.t * 8) : 0.6); if (on) { g.drawImage(Art.glow, a[0] - r * 3.4, a[1] - r * 3.4, r * 6.8, r * 6.8); n.spot = { x: a[0], y: a[1], r: Math.max(16, r) }; const b = ground(a[0], a[1]); n.sx = b.x; n.sz = b.z; } blob(g, a[0], a[1], r, r * 0.9, i < done ? '#ffd96a' : on ? '#ffe45e' : '#a3204a', line * 0.7); }
	}
	const pic = Pics.gear[joy ? `${n.id}_joy` : n.id] || Pics.gear[n.id]; if (pic) { g.drawImage(Art.shadow, x - size * 1.5, p.y - size * 0.35, size * 3, size * 0.7); stamp(g, pic, x, y, (p.k * 1.05) / pic.unit, { sx, sy }); } else body(g, n, x, y, sx, sy, size, line, joy);
	if (wish && n.id !== 'nose' && up > 0.7 && !joy) asking(g, n, q, wish, kitten, x, y, size, line);
}
function body(g, n, x, y, sx, sy, size, line, joy) { // a machine as long as it has no picture
	const u = View.unit; g.save(); g.translate(x, y); g.scale(sx, sy); g.lineWidth = line; g.strokeStyle = INK; g.lineJoin = 'round'; const c = BODY[n.id], eyeY = -size * 1.15;
	if (n.id === 'stork') for (const s of [-1.05, -0.4, 0.4, 1.05]) { const lift = joy ? sin(G.t * 20 + s * 4) * size * 0.2 : 0; g.lineCap = 'round'; for (const [k, w] of [[INK, u * 0.95], ['#ff5a6e', u * 0.5]]) { g.beginPath(); g.moveTo(s * size * 0.5, -size * 0.7); g.lineTo(s * size, lift * (s > 0 ? 1 : -1) + size * 0.2); g.lineWidth = w; g.strokeStyle = k; g.stroke(); } g.strokeStyle = INK; }
	const lift = n.id === 'stork' ? -size * 0.75 : 0; g.lineWidth = line; g.beginPath(); if (n.id === 'box') g.roundRect(-size * 1.05, -size * 1.95, size * 2.1, size * 1.95, size * 0.2); else if (n.id === 'wash') g.roundRect(-size * 1.35, -size * 1.7, size * 2.7, size * 1.7, size * 0.5); else g.ellipse(0, -size * 0.95 + lift, size * 1.12, size * 1.02, 0, 0, TAU); g.fillStyle = c; g.fill(); g.stroke();
	g.save(); g.clip(); g.fillStyle = 'rgba(43,26,74,.16)'; g.fillRect(-size * 2, -size * 0.5 + lift, size * 4, size * 2); g.restore();
	if (n.id === 'box') { g.setLineDash([u * 0.6, u * 0.45]); g.lineWidth = line * 0.6; g.strokeStyle = PAPER; g.strokeRect(-size * 0.88, -size * 1.78, size * 1.76, size * 1.62); g.setLineDash([]); g.strokeStyle = INK; g.lineWidth = line; g.beginPath(); g.moveTo(-size * 1.15, -size * 1.95); g.lineTo(size * 1.15, -size * 1.95 - (joy ? size * 0.4 : size * 0.05)); g.lineWidth = line * 3; g.stroke(); g.strokeStyle = '#ffc52e'; g.lineWidth = line * 1.4; g.stroke(); }
	if (n.id === 'wash') for (const s of [-1, 1]) { const t = G.t * (joy ? 18 : 5) * s; for (let i = 0; i < 9; i++) { g.beginPath(); g.ellipse(s * size * 1.35 + cos(t + i * 0.7) * size * 0.16, -size * 0.85 + (i - 4) * size * 0.19, size * 0.34, size * 0.12, 0, 0, TAU); g.fillStyle = ['#ff5a8f', '#ffd23c', '#59d0e8'][i % 3]; g.fill(); g.lineWidth = line * 0.5; g.strokeStyle = INK; g.stroke(); } }
	const ey = eyeY + lift, er = size * 0.25; if (joy) { g.lineWidth = line; for (const s of [-1, 1]) { g.beginPath(); g.arc(s * size * 0.42, ey + er * 0.4, er, Math.PI, 0); g.stroke(); } g.beginPath(); g.arc(0, ey + er * 1.7, er * 1.3, 0, Math.PI); g.closePath(); g.fillStyle = '#8a1440'; g.fill(); g.stroke(); }
	else { for (const s of [-1, 1]) { blob(g, s * size * 0.42, ey, er, er * 1.15, '#fff', line * 0.7); blob(g, s * size * 0.42 + sin(G.t * 0.9) * er * 0.35, ey - er * 0.1, er * 0.45, er * 0.6, INK); g.lineWidth = line; g.beginPath(); g.moveTo(s * size * 0.68, ey - er * 1.75); g.lineTo(s * size * 0.2, ey - er * 1.2); g.stroke(); } if (n.id === 'nose') blob(g, 0, ey + er * 1.8, er * 1.15, er * 0.9, '#a3204a', line * 0.7); else if (n.id === 'stork') { g.beginPath(); g.moveTo(-er, ey + er * 1.2); g.lineTo(er, ey + er * 1.2); g.lineTo(0, ey + er * 4.4); g.closePath(); g.fillStyle = '#ffe45e'; g.fill(); g.stroke(); } else { g.beginPath(); g.moveTo(-er * 1.2, ey + er * 2); g.quadraticCurveTo(0, ey + er * 1.4, er * 1.2, ey + er * 2); g.stroke(); } }
	g.restore();
}
function asking(g, n, q, wish, kitten, x, y, size, line) { // what it asks for: rings in the size, with the lights that go in
		const u = View.unit, met = G.r.ready(wish).map((t) => t.size), rs = wish.map((s) => [15, 19, 25, 34][s] * clamp(u / 13, 0.86, 1.5)), w = rs.reduce((a, b) => a + b * 2 + 8, 14), h = Math.max(...rs) * 2 + 16, bx = x, by = y - size * (n.id === 'stork' ? 3.1 : 2.5) - h * 0.5, left = clamp((q.till - G.r.now) / 14); g.fillStyle = PAPER; g.strokeStyle = INK; g.lineWidth = 4; g.beginPath(); g.roundRect(bx - w / 2, by - h / 2, w, h, 16); g.fill(); g.stroke(); g.beginPath(); g.moveTo(bx - 9, by + h / 2 - 2); g.lineTo(bx, by + h / 2 + 13); g.lineTo(bx + 9, by + h / 2 - 2); g.fill(); g.stroke();
		g.setLineDash([(2 * (w + h) - 40) * left, 9999]); g.lineWidth = 3.5; g.strokeStyle = left < 0.35 ? '#ff4d5e' : '#ffb01f'; g.beginPath(); g.roundRect(bx - w / 2 + 5, by - h / 2 + 5, w - 10, h - 10, 12); g.stroke(); g.setLineDash([]);
		let cx = bx - w / 2 + 11; wish.forEach((s, i) => { const r = rs[i], X = cx + r, ok = met.length && met.splice(met.indexOf(s) >= 0 ? met.indexOf(s) : 99, 1).length, wob = ok ? 0 : sin(G.t * 6 + i) * 1.5; cx += r * 2 + 8; blob(g, X, by + wob, r, r, ok ? '#ffe27a' : '#e4d3f2', 3.5); if (s === 0) paw(g, X, by + wob, r * 0.62); else pips(g, X, by + wob, [0, r * 0.5, r * 0.3, r * 0.19][s], ok ? Rules.COST[s] : 0, Rules.COST[s]); });
		if (kitten) { const r = u * (1.2 + 0.2 * sin(G.t * 8)), sy2 = y - size * (0.42 + (n.id === 'stork' ? 0.75 : 0)); g.drawImage(Art.glow, x - r * 3.2, sy2 - r * 3.2, r * 6.4, r * 6.4); blob(g, x, sy2, r, r, '#ff5a8f', line * 0.7); paw(g, x, sy2, r * 0.6, '#fff'); n.spot = { x, y: sy2, r: Math.max(18, r) }; n.sx = 0; n.sz = 17.5; }
}
function paw(g, x, y, r, c = '#7a3fd0') { blob(g, x, y + r * 0.35, r * 0.6, r * 0.5, c); for (const [a, b] of [[-0.75, -0.2], [-0.28, -0.65], [0.28, -0.65], [0.75, -0.2]]) blob(g, x + a * r, y + b * r, r * 0.24, r * 0.3, c); }
function finger(g, x, y, press) { const s = clamp(View.unit * 0.1, 0.95, 2) * (1 - press * 0.12); g.save(); g.translate(x, y); g.rotate(-0.3); g.scale(s, s); g.lineWidth = 3.5; g.strokeStyle = INK; g.fillStyle = '#fff'; g.lineJoin = 'round'; g.beginPath(); g.moveTo(-6, 4); g.quadraticCurveTo(-6, -4, 0, -4); g.quadraticCurveTo(6, -4, 6, 4); g.lineTo(6, 18); g.quadraticCurveTo(24, 18, 23, 32); g.quadraticCurveTo(22, 48, 6, 48); g.quadraticCurveTo(-8, 48, -14, 34); g.quadraticCurveTo(-16, 26, -6, 28); g.closePath(); g.fill(); g.stroke(); g.restore(); }
function hint(g) { // the first evening a hand shows it, until one has done it
	const r = G.r, h = G.hint; if (G.mode !== 'play' || G.drag) return;
	if (r.first && !h.did && r.things[0].lights && r.now > 5.5 && r.laughs > 0) { const a = G.things[0], b = G.things[1], u = (G.t * 0.62) % 1, e = ease.io(clamp((u - 0.15) / 0.55)), x0 = a.up ? a.up.x : a.p.x, y0 = a.up ? a.up.y : middle(a), x = mix(x0, b.p.x, e), y = mix(y0, middle(b), e) - ease.hop(e) * 30; if (u > 0.15 && u < 0.92) { g.globalAlpha = 0.55; honey(g, x0, y0, x, y, 0, 8); g.globalAlpha = 1; } finger(g, x, y, u > 0.08 && u < 0.72 ? 1 : 0); return; }
	const big = r.first && !h.bumped && [...G.men.values()].find((v) => v.m.sack > 0 && v.m.size !== 1); if (big) { const u = (G.t * 1.5) % 1; finger(g, big.p.x, big.p.y - big.size.x * big.p.k * 0.35 + ease.hop(u) * -10, u < 0.3 ? 1 : 0); return; }
	const n = G.nose; if (n && n.spot && r.machine && r.machine.now > (r.first ? 1.2 : 4) && (r.first || G.night < 4)) { const u = (G.t * 1.5) % 1; finger(g, n.spot.x, n.spot.y + ease.hop(u) * -9, u < 0.3 ? 1 : 0); }
}
// ── what lies over everything ──
const SIGN = { fog: '#c9d4f2', snow: '#ffffff', 'no moon': '#1b1450', 'all kittens': '#ffc52e', 'riding boots': '#c0703a', 'tail wind': '#8ce0ff', 'sleepy yard': '#9a8cf0', 'back door': '#7a4a2a', 'tough crowd': '#ff5a5f' };
function patch(g, x, y, s, c) { g.save(); g.translate(x, y); g.rotate(-0.05); g.fillStyle = c; g.strokeStyle = INK; g.lineWidth = 3; g.beginPath(); g.roundRect(-s / 2, -s / 2, s, s, s * 0.2); g.fill(); g.stroke(); g.setLineDash([s * 0.13, s * 0.1]); g.lineWidth = Math.max(1, s * 0.05); g.beginPath(); g.roundRect(-s * 0.4, -s * 0.4, s * 0.8, s * 0.8, s * 0.12); g.stroke(); g.setLineDash([]); g.restore(); }
function sign(g, name, x, y, s) { patch(g, x, y, s, name === 'fog' || name === 'snow' ? '#5a5fd0' : SIGN[name]); const r = s * 0.24; if (name === 'fog') { for (const o of [-0.5, 0.1, 0.6]) blob(g, x + o * r, y + Math.abs(o) * r * 0.5, r * 0.6, r * 0.5, '#e4eaff'); } else if (name === 'snow') { g.strokeStyle = '#fff'; g.lineWidth = s * 0.07; g.beginPath(); for (let i = 0; i < 3; i++) { const a = (i * Math.PI) / 3; g.moveTo(x - cos(a) * r, y - sin(a) * r); g.lineTo(x + cos(a) * r, y + sin(a) * r); } g.stroke(); } else if (name === 'no moon') { blob(g, x, y, r, r, '#ffe27a'); blob(g, x + r * 0.45, y - r * 0.2, r * 0.95, r * 0.95, '#1b1450'); } else if (name === 'all kittens') paw(g, x, y, r); else if (name === 'riding boots') { g.fillStyle = INK; g.beginPath(); g.roundRect(x - r * 0.6, y - r, r * 0.8, r * 1.7, 3); g.roundRect(x - r * 0.6, y + r * 0.2, r * 1.6, r * 0.7, 4); g.fill(); } else if (name === 'tail wind') { g.strokeStyle = INK; g.lineWidth = s * 0.07; g.lineCap = 'round'; g.beginPath(); for (const o of [-0.6, 0, 0.6]) { g.moveTo(x - r, y + o * r); g.quadraticCurveTo(x, y + o * r - r * 0.5, x + r, y + o * r); } g.stroke(); } else if (name === 'sleepy yard') g.drawImage(Art.z, x - r, y - r, r * 2, r * 2); else if (name === 'back door') { g.fillStyle = INK; g.beginPath(); g.roundRect(x - r * 0.7, y - r, r * 1.4, r * 2, r * 0.6); g.fill(); blob(g, x + r * 0.3, y, r * 0.16, r * 0.16, GOLD); } else { g.strokeStyle = INK; g.lineWidth = s * 0.08; g.lineCap = 'round'; g.beginPath(); g.moveTo(x - r * 0.8, y - r * 0.5); g.lineTo(x - r * 0.2, y - r * 0.2); g.moveTo(x + r * 0.8, y - r * 0.5); g.lineTo(x + r * 0.2, y - r * 0.2); g.moveTo(x - r * 0.5, y + r * 0.6); g.lineTo(x + r * 0.5, y + r * 0.6); g.stroke(); } }
function above(g) {
	const s = clamp(View.h * 0.085, 28, 44), x = 10 + s / 2, y = 10 + s / 2, r = G.r; patch(g, x, y, s, '#ffd23c'); g.fillStyle = INK; g.font = `800 ${Math.round(s * 0.52)}px "Trebuchet MS", "Segoe UI", sans-serif`; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(String(G.night), x, y + 1); r.names.forEach((n, i) => sign(g, n, x + (i + 1) * (s * 0.88 + 5), y, s * 0.82));
}
function string(g) { // the five lanterns of the night: one goes out for each wave
	const r = G.r; if (!r.first && G.mode === 'play') { const n = r.of, gap = clamp(View.w * 0.045, 24, 46), x0 = View.w / 2 - (gap * (n - 1)) / 2, yy = 8, w = gap * 0.27; g.strokeStyle = INK; g.lineWidth = 3; g.beginPath(); g.moveTo(x0 - gap, 2); g.quadraticCurveTo(View.w / 2, 16, x0 + gap * n, 2); g.stroke(); for (let i = 0; i < n; i++) { const X = x0 + i * gap, off = i < r.waves, Y = yy + 13 + sin(G.t * 2 + i) * 1.2; if (!off) g.drawImage(Art.glow, X - w * 2.6, Y - w * 2.6, w * 5.2, w * 5.2); blob(g, X, Y, w * 0.85, w, off ? '#4a3a8a' : ['#ff8a1f', '#ffc21f', '#ff5a8f', '#8ce05a', '#59d0e8'][i % 5], 2.5); g.fillStyle = INK; g.fillRect(X - w * 0.5, Y - w * 1.25, w, 3); } }
}
const Flakes = Array.from({ length: 70 }, (_, i) => [(i * 0.618) % 1, (i * 0.381) % 1, 0.5 + (i % 5) * 0.16]);
function weather(g) {
	const n = G.r.names, w = View.w, h = View.h, t = G.t; if (n.includes('snow')) { g.fillStyle = '#fff'; g.beginPath(); for (const [a, b, s] of Flakes) { const x = ((a + sin(t * 0.5 + b * 9) * 0.02 + 1) % 1) * w, y = ((b + t * 0.07 * s) % 1) * h; g.moveTo(x + 3 * s, y); g.arc(x, y, 3 * s, 0, TAU); } g.fill(); }
	if (n.includes('fog')) { g.globalAlpha = 0.5; for (let i = 0; i < 9; i++) { const x = ((i * 0.137 + t * 0.012) % 1.2 - 0.1) * w, y = h * (0.86 + 0.07 * sin(i * 2.1 + t * 0.4)), r = h * 0.2; g.drawImage(Art.puff, x - r, y - r * 0.7, r * 2, r * 1.4); } g.globalAlpha = 1; }
	if (n.includes('tail wind')) { g.strokeStyle = 'rgba(220,240,255,.4)'; g.lineWidth = 2.5; g.lineCap = 'round'; g.beginPath(); for (let i = 0; i < 9; i++) { const u = (t * 0.7 + i * 0.37) % 1, x = w * ((i * 0.23) % 1), y = h * (1.1 - u * 1.2); g.moveTo(x, y); g.quadraticCurveTo(x + 14, y - 26, x + 2, y - 60); } g.stroke(); }
}
const LAWN = [[-31, 17], [31, 17], [-34, -1], [34, -1]];
function trophies(g) { // whoever was tickled empty stays on the lawn as a toy
	G.trophies.forEach((id, i) => { if (!LAWN[i] || (G.nose && G.nose.id === id)) return; const p = spot(LAWN[i][0], LAWN[i][1], 0, pa), pic = Pics.gear[`${id}_joy`], s = View.unit * 1.5, hop = G.mode === 'dawn' ? Math.abs(sin(G.t * 6 + i)) * s * 0.4 : 0; g.drawImage(Art.shadow, p.x - s * 1.5, p.y - s * 0.4, s * 3, s * 0.8); if (pic) stamp(g, pic, p.x, p.y - hop, (p.k * 0.36) / pic.unit); else body(g, { id }, p.x, p.y - hop, 1, 1, s, Math.max(1.5, s * 0.07), true); });
}
const list = []; const zOf = (o) => o.z;
function paint() {
	const g = c2d; g.setTransform(View.dpr, 0, 0, View.dpr, 0, 0); g.globalAlpha = 1; const w = View.w, h = View.h; if (!G.r || !Back.night) { g.fillStyle = '#241a6b'; g.fillRect(0, 0, w, h); return; }
	const small = G.small, far = small < 0.995; if (far) { g.drawImage(Doll.cloth ??= made(canvas.width, canvas.height, (q) => { q.scale(View.dpr, View.dpr); quilt(q, w, h, Math.max(90, h * 0.33)); }), 0, 0, w, h); g.save(); g.translate(w / 2, h * 0.47); g.scale(small, small); g.translate(-w / 2, -h * 0.5); const r = 26 / small * (1 - small); g.beginPath(); g.roundRect(0, 0, w, h, h * 0.42 * (1 - small)); g.lineWidth = r; g.strokeStyle = INK; g.stroke(); g.lineWidth = r * 0.55; g.strokeStyle = '#ff8fb8'; g.stroke(); g.clip(); }
	const q = G.shake * G.shake * View.unit * 0.5; if (q > 0.05) { g.save(); g.translate(sin(G.t * 71) * q, cos(G.t * 59) * q); }
	const day = G.day; if (day > 0.99) g.drawImage(Back.day, -6, -6, w + 12, h + 12); else { g.drawImage(Back.night, q > 0.05 ? -6 : 0, q > 0.05 ? -6 : 0, w + (q > 0.05 ? 12 : 0), h + (q > 0.05 ? 12 : 0)); if (day > 0.01) pull(g, day, w, h); }
	if (day < 0.5 && G.r.names.includes('no moon')) { g.fillStyle = 'rgba(10,4,52,.5)'; g.fillRect(-9, -9, w + 18, h + 18); } // dark lies on the ground, never on the lights
	if (day < 0.9) pools(g); near(); for (const a of G.things) if (G.mode === 'play') ring(g, a); for (const v of G.men.values()) if (v.hot) { const r = v.size.x * v.p.k * 0.5; g.lineWidth = 4; g.strokeStyle = '#7dff9a'; g.beginPath(); g.ellipse(v.p.x, v.p.y, r, r * 0.45, 0, 0, TAU); g.stroke(); }
	string(g); { const p = spot(BELL.x, BELL.z, 0, pa), u = View.unit; g.lineWidth = Math.max(2, u * 0.2); g.strokeStyle = INK; blob(g, p.x, p.y, u * 2.3, u * 0.9, '#a8692f', Math.max(2, u * 0.2)); blob(g, p.x, p.y - u * 0.35, u * 2.3, u * 0.9, '#ff9fd0', Math.max(2, u * 0.2)); bell(g, p.x, p.y - u * 1.8, u * 1.25, sin(G.t * 9) * 0.25 * clamp(1.5 - G.clock)); }
	trophies(g); list.length = 0; for (const a of G.things) list.push(a); for (const v of G.men.values()) list.push(v); for (const o of G.rollers) list.push(o); list.push(G.cat); list.sort((a, b) => zOf(a) - zOf(b)); let carted = false;
	for (const o of list) { if (!carted && o.z > CART.z - 1) { cart(g); carted = true; } if (o === G.cat) { halo(g, false); cat(g); halo(g, true); } else if (o.t && o.t.act) toy(g, o); else if (o.m && o.air === undefined) person(g, o); else cheese(g, o); } if (!carted) cart(g);
	acts(g); machine(g); great(g); for (const a of G.things) if (G.mode === 'play') lamps(g, a); orbs(g); Bits.draw(g); weather(g); bow(g); hint(g);
	if (q > 0.05) g.restore(); if (far) { g.restore(); dolls(g, w, h); }
	above(g); if (G.mode === 'dawn' && G.dawn > 1.2) { const u = ease.back(clamp((G.dawn - 1.2) / 0.5)), r = h * 0.15 * u, x = w / 2, y = h * 0.52; g.drawImage(Art.flash, x - r * 2.6, y - r * 2.6, r * 5.2, r * 5.2); bell(g, x, y, r, sin(G.t * 7) * 0.2 * (0.4 + 0.6 * Math.max(0, sin(G.t * 1.6)))); if (G.dawn > 2.4) { const v = (G.t * 1.2) % 1; finger(g, x + r * 0.3, y + r * 0.5 + ease.hop(v) * -10, v < 0.3 ? 1 : 0); } }
}
function pull(g, day, w, h) { // the quilt is pulled off (or over): a hem that runs across the picture
	const x = mix(-w * 0.15, w * 1.15, 1 - day), slope = h * 0.35; g.save(); g.beginPath(); g.moveTo(w + 20, -20); g.lineTo(x + slope, -20); for (let i = 0; i <= 10; i++) g.lineTo(x + slope * (1 - i / 10) + sin(i * 1.4 + G.t * 9) * 9, (h * i) / 10); g.lineTo(w + 20, h + 20); g.closePath(); g.clip(); g.drawImage(Back.day, 0, 0, w, h); g.restore();
	g.beginPath(); for (let i = -1; i <= 11; i++) { const X = x + slope * (1 - i / 10) + sin(i * 1.4 + G.t * 9) * 9, Y = (h * i) / 10; if (i < 0) g.moveTo(X, Y); else g.lineTo(X, Y); } g.lineWidth = 24; g.strokeStyle = INK; g.stroke(); g.lineWidth = 17; g.strokeStyle = '#ff8fb8'; g.stroke(); g.setLineDash([12, 10]); g.lineWidth = 3; g.strokeStyle = '#fff'; g.stroke(); g.setLineDash([]);
}
const Doll = { cloth: null };
function dolls(g, w, h) { // lost: the yard is a doll's house on somebody's quilt, and somebody sleeps beside it
	const u = clamp((G.lose - 1.4) / 0.6), r = h * 0.34, snore = sin(G.t * 1.8), x = w * 0.86, y = h * 1.02 + (1 - ease.out(u)) * r * 1.6; g.lineWidth = 6; g.strokeStyle = INK; blob(g, x, y, r * (1.05 + snore * 0.03), r * (0.95 + snore * 0.05), '#ff9f8a', 6); blob(g, x - r * 0.42, y - r * 0.2, r * 0.2, r * (0.14 + snore * 0.03), '#a83a4a', 5); blob(g, x + r * 0.42, y - r * 0.2, r * 0.2, r * (0.14 + snore * 0.03), '#a83a4a', 5); for (let i = 0; i < 2; i++) { const v = (G.t * 0.35 + i * 0.5) % 1, q = 10 + v * 22; g.globalAlpha = (1 - v) * u; g.drawImage(Art.z, x - r * 0.7 - v * 50 - q, y - r * 0.9 - v * h * 0.35 - q, q * 2, q * 2); } g.globalAlpha = 1;
	const s = drawnCat(1, sin(G.t * 1.4) > 0 ? 'win1' : 'stand'), cx = w * 0.19, cy = h * 0.93 + (1 - ease.out(u)) * h * 0.6; stamp(g, s, cx, cy, (h * 0.4) / s.unit, { sy: 1 + 0.02 * sin(G.t * 3) }); if (u > 0.9) { const b = h * 0.055 * (1 + 0.12 * sin(G.t * 6)), X = cx + h * 0.2, Y = cy - h * 0.2; g.drawImage(Art.flash, X - b * 4, Y - b * 4, b * 8, b * 8); bell(g, X, Y, b, sin(G.t * 10) * 0.35); if (G.lose > 2.8) { const v = (G.t * 1.2) % 1; finger(g, X + 4, Y + 8 + ease.hop(v) * -9, v < 0.3 ? 1 : 0); } }
}

// ── Page ── fingers, mouse, keys, start
const Watch = { ms: [], gaps: [] };
let seenReal = 0; const SPEED = Number(query.get('speed')) || 1;
function step(dt) { update(dt); seenReal = performance.now(); } // tests move the time by hand (webnight.held = true)
function tick() {
	const real = performance.now(); if (window.webnight.held) { seenReal = real; requestAnimationFrame(tick); return; }
	const gap = real - seenReal, dt = Math.min(0.1, gap / 1000) * SPEED; seenReal = real; if (G.mode !== 'load') { for (let left = dt; left > 0; left -= 0.034) update(Math.min(left, 0.034)); paint(); }
	Watch.ms.push(performance.now() - real); Watch.gaps.push(gap); if (Watch.ms.length > 900) { Watch.ms.shift(); Watch.gaps.shift(); } requestAnimationFrame(tick);
}
let held = null;
canvas.addEventListener('pointerdown', (e) => { if (held !== null) return; held = e.pointerId; G.touch = e.pointerType === 'touch'; Sound.wake(); try { canvas.setPointerCapture(e.pointerId); } catch { /* gone already */ } down(e.clientX, e.clientY); e.preventDefault(); });
canvas.addEventListener('pointermove', (e) => { if (e.pointerId === held) move(e.clientX, e.clientY); });
for (const name of ['pointerup', 'pointercancel']) canvas.addEventListener(name, (e) => { if (e.pointerId !== held) return; held = null; if (name === 'pointerup') up(); else G.drag = null; });
window.addEventListener('contextmenu', (e) => e.preventDefault());
// Keys: 1 to 8 are the things (two keys: from, to; the same key again: to the monster), 0 is what circles the monster, space bumps whoever is nearest to a light
const KEYS = ['1', '2', '3', '4', '5', '6', '7', '8'], SEAT = [2, 6, 0, 4, 5, 1, 7, 3]; // from left to right as they stand
window.addEventListener('keydown', (e) => {
	if (e.repeat || e.ctrlKey || e.metaKey || e.altKey) return; Sound.wake(); const go = e.key === ' ' || e.key === 'Enter';
	if (go) { e.preventDefault(); if (G.mode === 'dawn' || G.mode === 'lost') return down(0, 0); if (G.mode === 'play') { if (G.r.machine && G.r.poke()) { Log.did('bumps'); return; } const near = [...G.men.values()].filter((v) => G.r.best(v.m.size) !== undefined).sort((a, b) => (b.m.sack - a.m.sack) || a.m.d - b.m.d)[0]; if (near) leapOn(near); } return; }
	if (G.mode !== 'play') return; const i = KEYS.indexOf(e.key), a = i >= 0 ? G.things[SEAT[i]] : e.key === '0' ? 'cat' : null; if (!a) return;
	if (G.pick || G.pickCat) { const from = G.pick || 'cat'; G.pick = null; G.pickCat = false; send(from, from === a ? 'cat' : a, 1); } else if (a === 'cat') { G.pickCat = G.r.hand > 0; } else if (a.t.lights) { G.pick = a; Sound.grab(a.t.lights); } else { a.fat.v -= 3; Sound.no(); }
});
const button = document.getElementById('sound'), loud = (yes) => { Sound.on = yes; button.classList.toggle('off', !yes); store.set('webnight.sound', yes); };
button.addEventListener('click', () => { Sound.wake(); loud(!Sound.on); button.blur(); });
document.addEventListener('visibilitychange', () => { window.webnight.held = document.hidden; seenReal = performance.now(); Sound.hush(document.hidden); if (document.hidden) { G.drag = null; held = null; } });
window.addEventListener('pagehide', () => { if (G.mode === 'play' && Log.row) Log.end('left'); });
function resize() { fit(); Doll.cloth = null; backs(); } window.addEventListener('resize', resize);
window.webnight = { G, Rules, View, Watch, Log, Pics, step, paint, open, again, down, move, up, held: false, spot, middle, thingAt, manAt, plan };
(async () => {
	loud(store.get('webnight.sound', true)); Log.wake(); fit(); requestAnimationFrame(tick); await Promise.race([Pics.all(), new Promise((r) => setTimeout(r, 9000))]); backs();
	G.trophies = store.get('webnight.toys', []); const best = store.get('webnight.best', 0); open(Number(query.get('night')) || Math.min(best + 1, 200)); G.woke = true;
})();
})();
