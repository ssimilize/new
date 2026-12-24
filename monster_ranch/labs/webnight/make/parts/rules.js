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
