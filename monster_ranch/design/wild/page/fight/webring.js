// Written by make/build.py from make/parts: change it there.
(() => {
'use strict';
// ── Rules ── pure: no pictures, no clock. make/sim.mjs plays them ten thousand times.
const Rules = (() => {
	const WIN = [[0, -1, 1, 1], [1, 0, -1, -1], [-1, 1, 0, -1], [-1, 1, 1, 0]]; // WIN[mine][theirs]; kitten horse house hill
	const COST = [0, 1, 3, 8];
	const READY = 2; // beats until the bolt is there; a hit struck with it counts one star more (NUMBERS.md 19.7, 19.8: in the wild)
	const TIME = [1.8, 2.0, 2.2, 2.4]; // seconds a beat, by the biggest body it still has
	const top = (lights) => (lights >= 8 ? 3 : lights >= 3 ? 2 : lights >= 1 ? 1 : 0);

	// pool: its biggest body. stars: how many it takes until it shrinks. slow: longer beats. pop: when it changes, as a part of the
	// beat. tap: how far from the beat its own tap is when both are the same size. mine: my own lights.
	// likes: the body of mine it would love to be beaten with (measured with hearts.mjs: who only reads gets four hearts of ten, who thinks ahead eight).
	const RUNGS = [1, 2, 3, 4]; // a kitten gives up after one star, a hill after four
	const FIGHTS = [
		{ id: 'a', line: 'budling', pool: 2, stars: 4, slow: 1.3, pop: 0.25, tap: 1.2, mine: 3, brain: 'script', script: [2, 0, 2, 0], waits: true, safe: true, sits: true },
		{ id: 'b', line: 'inklet', pool: 1, stars: 2, slow: 1.25, pop: 0.25, tap: 1.0, mine: 3, brain: 'swing', hints: true },
		{ id: 'c', line: 'boolet', pool: 2, stars: RUNGS, slow: 1.12, pop: 0.25, tap: 0.8, mine: 8, brain: 'stairs', likes: 3, hints: true, think: true },
		{ id: 'd', line: 'yetikit', pool: 3, stars: RUNGS, slow: 1, pop: 0.5, tap: 0.3, mine: 8, brain: 'chaser', likes: 2, bolt: true },
		{ id: 'e', line: null, pool: 1, stars: RUNGS, slow: 1, pop: 0.3, tap: 0.5, mine: 8, brain: 'any', bolt: true, endless: true },
	];
	const ENDLESS = [ // who comes, in this order, then again and quicker
		{ line: 'inklet', pool: 1, brain: 'any', likes: 2, tricks: ['late'] },
		{ line: 'budling', pool: 2, brain: 'any', likes: 3, tricks: ['cloud'] },
		{ line: 'gravitoad', pool: 2, brain: 'any', likes: 1, tricks: ['comet'] },
		{ line: 'boolet', pool: 2, brain: 'stairs', likes: 3, tricks: ['twice'] },
		{ line: 'yetikit', pool: 3, brain: 'chaser', likes: 2, tricks: ['late', 'cloud'] },
		{ line: 'gravitoad', pool: 3, brain: 'any', likes: 1, tricks: ['comet', 'twice'] },
	];

	class Fight {
		// extra: lights I kept from the one before. friend: somebody at the edge who takes one star off me, once.
		constructor(def, { extra = 0, friend = false, tries = 0, rng = Math.random } = {}) {
			Object.assign(this, { def, rng, friend, tries, lights: def.mine + extra, mine: 0, me: 0, foes: 0, beat: 0, over: null, open: true });
			this.charge = 0; this.frozen = false; this.log = []; this.seen = [0, 0, 0, 0]; this.loved = 0; this.hugs = 0;
			this.enter(def.endless ? ENDLESS[0] : def);
		}
		enter(who) {
			Object.assign(this, { who, line: who.line, pool: who.pool, foe: who.pool, theirs: 0, step: 0, last: null, foeOpen: true });
			// The heart on the ladder (NUMBERS.md 15.4): how it would love to be beaten. It stays there for the whole fight; hearts: one entry for every time it popped smaller.
			this.fav = who.likes === undefined ? -1 : Math.min(who.likes, this.max); this.hearts = [];
			this.round = this.def.endless ? Math.floor(this.foes / ENDLESS.length) : 0;
		}
		get max() { return top(this.lights); }
		can(body) { return body <= this.max && (this.open || body !== this.me); }
		choices() { return [0, 1, 2, 3].filter((b) => this.can(b)); }
		need() { const s = this.def.stars; return Array.isArray(s) ? s[this.pool] : s - (this.pool === 0 && this.who.pool > 0 && !this.def.sits ? 1 : 0); } // the shrunken kitten gives up sooner (RING.md 5)
		get next() { return this.now && this.who.brain === 'stairs' && this.pool > 0 ? (this.now.final.body + 1) % (this.pool + 1) : -1; } // what it takes in the beat after this one, if that can be known
		get full() { return this.hearts.length > 0 && this.hearts.every(Boolean); }

		pick(not) {
			const may = [];
			for (let b = 0; b <= this.pool; b++) if (b !== not) may.push(b);
			if (!may.length) return this.foe;
			const any = () => may[Math.floor(this.rng() * may.length)];
			const brain = this.who.brain, n = this.step++;
			if (brain === 'script') return this.who.script[n % this.who.script.length];
			if (brain === 'swing') return this.foe === 0 ? this.pool : 0;
			if (brain === 'stairs') return (this.foe + 1) % (this.pool + 1); // grows one step at a time, then falls down to a kitten
			if (brain === 'chaser') { // takes what beats the body I have just had
				const good = may.filter((b) => WIN[b][this.me] > 0);
				return good.length ? good[Math.floor(this.rng() * good.length)] : any();
			}
			return any();
		}
		// What the other one will do in this beat. Times are parts of the beat.
		plan() {
			const d = this.def, hard = this.round;
			const T = TIME[this.pool] * d.slow * (d.id === 'd' ? 1 + 0.05 * Math.min(4, this.tries) : 1) * Math.max(0.78, 1 - 0.07 * hard);
			const p = { T, pops: [], cloud: false, comet: false, hint: -1, tap: d.tap * (0.75 + 0.5 * this.rng()) * Math.max(0.6, 1 - 0.12 * hard), waits: !!d.waits };
			const tricks = this.who.tricks || [], trick = this.beat > 0 && tricks.length && this.rng() < 0.55 ? tricks[Math.floor(this.rng() * tricks.length)] : null;
			const at = d.pop;
			if (this.frozen) { p.pops.push({ at: 0.25, body: this.foe, same: true }); p.frozen = true; }
			else if (this.pool === 0) p.pops.push({ at: 0.25, body: 0, same: true });
			else {
				const body = this.pick(this.foe);
				if (trick === 'twice') {
					const may = [0, 1, 2, 3].filter((b) => b <= this.pool && b !== body && b !== this.foe);
					if (may.length) p.pops.push({ at: 0.25, body: may[Math.floor(this.rng() * may.length)], bluff: true }, { at: 0.55, body });
					else p.pops.push({ at: 0.55, body });
				} else p.pops.push({ at: trick === 'late' ? 0.55 : at, body });
			}
			p.cloud = trick === 'cloud' && !this.frozen; p.comet = trick === 'comet';
			p.final = p.pops[p.pops.length - 1];
			const right = this.choices().filter((b) => WIN[b][p.final.body] > 0);
			p.right = right;
			if (d.waits || d.hints) { const body = p.final.body; if (!this.seen[body]) p.hint = right.length ? (this.theirs + 1 >= this.need() && right.includes(this.fav) ? this.fav : right.find((b) => b !== this.fav) ?? right[0]) : p.final.body; }
			return (this.now = p);
		}
		// The bolt: the other one keeps the body it has in this moment, for this beat and the next one.
		bolt(body) {
			if (!this.def.bolt || this.charge < READY) return false;
			this.charge = 0; this.frozen = true; this.foe = body;
			this.now.final = { at: 0, body }; this.now.right = this.choices().filter((b) => WIN[b][body] > 0); this.now.struck = true;
			return true;
		}
		// answer: a body or null. early: seconds between my tap and the beat. more: things only the log wants.
		clash(answer, early, more = {}) {
			const p = this.now, foe = p.final.body, from = this.me, may = this.choices();
			let slept = answer === null || answer === undefined || !may.includes(answer);
			if (slept) answer = this.me; // no tap: it stays as it is, and loses every tie (RING.md 1.8)
			let res = WIN[answer][foe], tie = answer === foe;
			if (tie) res = !slept && early <= p.tap ? 1 : -1;
			const worth = (p.comet ? 2 : 1) + (p.struck && res > 0 ? 1 : 0), out = { answer, foe, res, tie, slept, worth, shrunk: 0, got: 0, over: null, saved: false };
			this.log.push({ T: +p.T.toFixed(2), pops: p.pops.map((x) => [+x.at.toFixed(2), x.body]), foe, from, max: this.max, a: slept ? null : answer, ms: more.ms ?? null, taps: more.taps ?? null,
				could: p.right.length, right: slept ? 0 : WIN[answer][foe] > 0 ? 1 : 0, tie: tie ? 1 : 0, early: tie && !slept ? +early.toFixed(2) : undefined, tap: tie ? +p.tap.toFixed(2) : undefined,
				res, hint: p.hint >= 0 ? 1 : undefined, trick: p.cloud ? 'cloud' : p.comet ? 'comet' : p.pops.length > 1 ? 'twice' : p.final.at > 0.5 ? 'late' : undefined, bolt: p.struck ? 1 : p.frozen ? 2 : undefined, stars: [this.mine, this.theirs] });
			this.frozen = !!p.struck; // struck now: it still holds in the next beat
			this.me = answer; this.foe = foe; this.open = tie; this.beat++; this.charge = Math.min(READY, this.charge + 1);
			if (res > 0) {
				this.theirs += worth; this.seen[foe] = 1;
				if (this.theirs >= this.need()) {
					this.theirs = 0;
					if (this.pool === 0 || this.def.sits) out.over = 'won';
					const to = this.def.sits ? 0 : Math.max(0, this.pool - 1);
					out.got = COST[this.pool] - COST[to]; out.shrunk = this.pool - to;
					this.lights = Math.min(16, this.lights + out.got); this.pool = to; this.step = 0; this.frozen = false;
					if (out.shrunk) { this.foe = Math.min(this.foe, to); if (this.fav >= 0) { out.heart = answer === this.fav; this.hearts.push(out.heart); this.loved += out.heart ? 1 : 0; } }
					if (out.over === 'won' && this.full) { out.hug = true; this.hugs++; }
				}
			} else {
				this.mine = Math.min(3, this.mine + worth);
				if (this.def.safe) this.mine = Math.min(2, this.mine);
				if (this.mine >= 3) {
					if (this.friend) { this.friend = false; this.mine = 2; out.saved = true; } else out.over = 'lost';
				}
			}
			if (out.over === 'won' && this.def.endless) {
				this.foes++; out.over = null; out.next = true; this.mine = Math.max(0, this.mine - 1); this.lights = this.def.mine;
				if (out.hug) { this.me = 0; this.open = true; } // they have rolled over the meadow as two kittens
				this.enter(ENDLESS[this.foes % ENDLESS.length]);
			}
			return Object.assign(this, { over: out.over }) && out;
		}
	}
	return { WIN, COST, TIME, READY, FIGHTS, ENDLESS, Fight, top };
})();

// ── Sound ── everything is made here, no files. Times are seconds from now.
const Sound = (() => {
	let ctx, out, band, fx, hiss, on = true;
	const GROWL = [330, 165, 82.5, 41.25]; // one octave lower for each size
	const midi = (n) => 440 * 2 ** ((n - 69) / 12);
	function wake() {
		if (ctx) { if (ctx.state === 'suspended') ctx.resume(); return; }
		const Made = window.AudioContext || window.webkitAudioContext;
		if (!Made) return;
		ctx = new Made({ latencyHint: 'interactive' });
		const press = ctx.createDynamicsCompressor();
		press.threshold.value = -16; press.ratio.value = 5; press.attack.value = 0.004; press.release.value = 0.16;
		out = ctx.createGain(); out.gain.value = on ? 0.85 : 0;
		band = ctx.createGain(); band.gain.value = 0.62;
		fx = ctx.createGain(); fx.gain.value = 1;
		band.connect(press); fx.connect(press); press.connect(out); out.connect(ctx.destination);
		hiss = ctx.createBuffer(1, ctx.sampleRate, ctx.sampleRate);
		const data = hiss.getChannelData(0);
		for (let i = 0; i < data.length; i++) data[i] = Math.random() * 2 - 1;
		const first = ctx.createBufferSource(); first.buffer = ctx.createBuffer(1, 1, ctx.sampleRate); first.connect(ctx.destination); first.start();
	}
	function shape(gain, t, g, attack, d) {
		gain.setValueAtTime(0.0001, t); gain.linearRampToValueAtTime(g, t + attack); gain.exponentialRampToValueAtTime(0.0001, t + Math.max(attack + 0.01, d));
	}
	function tone(o) {
		if (!ctx || !on) return;
		const t = ctx.currentTime + Math.max(0, o.t || 0), d = o.d || 0.2, osc = ctx.createOscillator(), g = ctx.createGain();
		osc.type = o.type || 'sine'; osc.frequency.setValueAtTime(o.f, t);
		if (o.to) osc.frequency.exponentialRampToValueAtTime(o.to, t + (o.glide || d));
		if (o.wave) { const lfo = ctx.createOscillator(), amount = ctx.createGain(); lfo.frequency.value = o.wave[0]; amount.gain.value = o.wave[1]; lfo.connect(amount); amount.connect(osc.frequency); lfo.start(t); lfo.stop(t + d + 0.05); }
		shape(g.gain, t, o.g ?? 0.2, o.a ?? 0.005, d);
		let last = osc;
		if (o.low) { const f = ctx.createBiquadFilter(); f.type = 'lowpass'; f.Q.value = o.q || 1; f.frequency.setValueAtTime(o.low, t); if (o.lowTo) f.frequency.exponentialRampToValueAtTime(o.lowTo, t + d); last.connect(f); last = f; }
		last.connect(g); g.connect(o.bus || fx); osc.start(t); osc.stop(t + d + 0.05);
	}
	function noise(o) {
		if (!ctx || !on) return;
		const t = ctx.currentTime + Math.max(0, o.t || 0), d = o.d || 0.1, src = ctx.createBufferSource(), f = ctx.createBiquadFilter(), g = ctx.createGain();
		src.buffer = hiss; src.loop = true; f.type = o.type || 'bandpass'; f.Q.value = o.q || 1; f.frequency.setValueAtTime(o.f || 1000, t);
		if (o.to) f.frequency.exponentialRampToValueAtTime(o.to, t + d);
		if (o.rise) { g.gain.setValueAtTime(0.0001, t); g.gain.exponentialRampToValueAtTime(o.g ?? 0.2, t + d * 0.95); g.gain.linearRampToValueAtTime(0.0001, t + d); } else shape(g.gain, t, o.g ?? 0.2, o.a ?? 0.002, d);
		src.connect(f); f.connect(g); g.connect(o.bus || fx); src.start(t, Math.random() * 0.8); src.stop(t + d + 0.05);
	}
	const SCALE = [0, 2, 4, 7, 9], CHORDS = [[0, 4, 7], [9, 12, 16], [5, 9, 12], [7, 11, 14]], BASS = [0, -3, 5, 7];
	const TUNES = { a: [0, 2, 4, 2, 5, 4, 2, 1], b: [4, 2, 0, 2, 4, 5, 7, 5], c: [0, 0, 3, 4, 3, 1, 2, 0], d: [2, 4, 5, 7, 5, 4, 2, 4], e: [0, 4, 2, 5, 4, 7, 5, 9] };
	const KEY = { a: 60, b: 62, c: 57, d: 55, e: 59 };
	return {
		wake,
		get on() { return on; },
		set on(yes) { on = yes; if (out) out.gain.value = on ? 0.85 : 0; },
		// One quarter of a beat. n: which one since the last clash; beat: count of beats; roll: the clash comes at its end; calm: waiting
		quarter({ t, q, n, beat, id, roll, calm, small, quiet }) {
			if (!ctx || !on) return;
			const key = KEY[id] + small, chord = beat % 4, half = q / 2;
			if (n === 0 && !calm) { noise({ t, d: 0.5, f: 6000, type: 'highpass', g: 0.16, bus: band }); }
			if (n % 2 === 0) { tone({ t, f: 150, to: 44, d: 0.2, g: calm ? 0.35 : 0.62, bus: band }); } else { noise({ t, d: 0.12, f: 1900, q: 0.7, g: calm ? 0.1 : 0.26, bus: band }); tone({ t, f: 240, to: 170, d: 0.08, g: 0.16, bus: band }); }
			for (const k of [0, 1]) noise({ t: t + k * half, d: k ? 0.05 : 0.03, f: 9000, type: 'highpass', g: k ? 0.09 : 0.05, bus: band });
			for (const k of [0, 1]) tone({ t: t + k * half, f: midi(key - 24 + BASS[chord] + (k ? 12 : 0)), d: half * 0.9, type: 'triangle', g: 0.3, low: 700, bus: band });
			if (!calm && n < 3) for (const step of CHORDS[chord]) tone({ t: t + half, f: midi(key + step), d: 0.14, type: 'triangle', g: 0.07, bus: band });
			const tune = TUNES[id];
			for (const k of [0, 1]) {
				const i = (n * 2 + k + beat * 3) % 8, deg = roll ? n * 2 + k + 2 : tune[i] + (beat % 2 ? 1 : 0);
				if (!roll && (i === 3 || quiet)) continue;
				const note = key + 12 + SCALE[((deg % 5) + 5) % 5] + 12 * Math.floor(deg / 5);
				tone({ t: t + k * half, f: midi(note), d: 0.22, g: 0.13, bus: band }); tone({ t: t + k * half, f: midi(note) * 4, d: 0.05, g: 0.03, bus: band });
			}
			if (roll) { // the lift: drums that get closer, air that rises, silence for a blink
				for (let k = 0; k < 6; k++) noise({ t: t + (k * q) / 6, d: 0.07, f: 1500 + k * 260, q: 0.8, g: 0.07 + k * 0.035, bus: band });
				noise({ t, d: q * 0.97, f: 400, to: 5200, q: 1.4, g: 0.24, rise: true, bus: band });
				tone({ t, f: midi(key - 12), to: midi(key + 12), d: q, type: 'sawtooth', g: 0.05, a: q * 0.8, low: 900, lowTo: 3000, bus: band });
			}
		},
		growl(size, soft = 1) {
			const f = GROWL[size], d = [0.24, 0.36, 0.55, 0.85][size], g = 0.34 * soft;
			if (size === 0) { tone({ f: 520, to: 880, glide: 0.08, d: 0.24, type: 'triangle', g: 0.26 * soft, wave: [28, 60] }); tone({ f: 1040, to: 1500, d: 0.16, type: 'sine', g: 0.08 * soft }); return; }
			for (const x of [1, 1.012]) tone({ f: f * 1.25 * x, to: f * 0.92 * x, d, type: 'sawtooth', g: g * 0.6, a: 0.03, low: 350 + 900 / size, lowTo: 260, q: 4, wave: [26 - size * 3, f * 0.16] });
			tone({ f: f * 2.5, to: f * 1.9, d: d * 0.8, type: 'square', g: g * 0.17, low: 900, wave: [22, f * 0.3] }); // for small speakers
			if (size >= 2) { tone({ f: size === 3 ? 38 : 55, to: 30, d: d * 1.1, g: 0.55 * soft }); noise({ d: d * 0.9, f: 160, q: 0.8, g: 0.32 * soft }); }
		},
		pop(from, to) {
			const base = [900, 560, 340, 200][to];
			if (to >= from) { tone({ f: base * 0.45, to: base * 1.5, d: 0.16, type: 'square', g: 0.1, low: 2600 }); tone({ f: base * 0.5, to: base * 1.6, d: 0.17, g: 0.3 }); }
			else { tone({ f: base * 2.1, to: base * 0.8, d: 0.15, g: 0.3 }); tone({ f: base * 3, to: base * 1.4, d: 0.09, type: 'triangle', g: 0.14 }); }
			noise({ d: 0.07, f: 2400, q: 0.6, g: 0.22 });
		},
		tick(size, sharp) { tone({ f: [1300, 1000, 760, 560][size], d: 0.05, type: 'triangle', g: 0.2 }); if (sharp) { tone({ t: 0.02, f: 1960, d: 0.25, g: 0.13 }); tone({ t: 0.06, f: 2940, d: 0.3, g: 0.1 }); } },
		no() { tone({ f: 190, to: 150, d: 0.09, type: 'triangle', g: 0.22 }); },
		thump(size) { tone({ f: [420, 190, 120, 85][size], to: [180, 70, 42, 30][size], d: [0.12, 0.22, 0.36, 0.6][size], g: 0.8 }); noise({ d: [0.05, 0.1, 0.2, 0.42][size], f: [2400, 1100, 500, 240][size], q: 0.5, g: 0.5 }); },
		boing(t = 0, up = 1) { tone({ t, f: 190 * up, to: 520 * up, glide: 0.24, d: 0.34, type: 'triangle', g: 0.26, wave: [17, 70 * up] }); },
		whoosh(t = 0, d = 0.24) { noise({ t, d, f: 500, to: 2600, q: 1.1, g: 0.2, rise: true }); },
		whistle(d) { tone({ f: 2100, to: 420, d, type: 'sine', g: 0.09, a: d * 0.3 }); },
		giggle(size, n = 6, t0 = 0) { const f = [900, 640, 420, 270][size]; for (let i = 0; i < n; i++) { const t = t0 + i * 0.085; tone({ t, f: f * (1.25 - i * 0.05 + (i % 2) * 0.12), to: f * (0.95 - i * 0.04), d: 0.075, type: 'sawtooth', g: 0.12, low: f * 3.2, q: 5 }); tone({ t, f: f * 1.2, to: f * 0.9, d: 0.07, g: 0.13 }); } },
		star(n) { for (const [k, f] of [[0, 1175], [0.07, 1568], [0.14, 2349]].entries()) tone({ t: f[0], f: f[1] * 2 ** (n / 12 * 2), d: 0.4 - k * 0.05, g: 0.13, type: 'triangle' }); },
		ding(i) { const f = midi(76 + SCALE[i % 5] + 12 * Math.floor(i / 5)); tone({ f, d: 0.5, g: 0.15 }); tone({ f: f * 3, d: 0.12, g: 0.04 }); },
		win() { [0, 4, 7, 12, 7, 12, 16].forEach((s, i) => { tone({ t: i * 0.1, f: midi(67 + s), d: 0.35, type: 'triangle', g: 0.2 }); tone({ t: i * 0.1, f: midi(55 + s), d: 0.25, type: 'square', g: 0.05, low: 1500 }); }); },
		lose() { [7, 5, 4, 0].forEach((s, i) => tone({ t: i * 0.14, f: midi(60 + s), to: midi(59 + s), d: 0.3, type: 'triangle', g: 0.2, wave: [6, 8] })); this.giggle(0, 7, 0.5); },
		heart() { [0, 7, 12, 16].forEach((s, i) => tone({ t: i * 0.09, f: midi(72 + s), d: 0.6, g: 0.12 })); },
		zap() { noise({ d: 0.3, f: 5000, to: 900, q: 0.7, g: 0.5 }); tone({ f: 1400, to: 90, d: 0.28, type: 'sawtooth', g: 0.25, low: 4000 }); for (let i = 0; i < 6; i++) tone({ t: i * 0.035, f: 600 + Math.random() * 1800, d: 0.03, type: 'square', g: 0.08 }); },
		puff() { noise({ d: 0.35, f: 700, to: 200, q: 0.5, g: 0.35 }); },
	};
})();

// ── Pictures ── loading, small drawings made in code, particles
const FRAMES = {"staticat":{"1":{"tall":200,"sheets":1,"frames":{"stand":[0,0,0,145,207,79,200],"yell":[0,149,0,134,245,82,239],"wind":[0,287,0,149,214,81,211],"hit":[0,440,0,201,233,77,227],"air":[0,645,0,168,214,86,213],"blink":[0,817,0,157,206,66,199],"ouch":[0,978,0,173,166,77,160],"shock":[0,1155,0,164,228,86,222],"dizzy1":[0,1323,0,151,215,77,209],"dizzy2":[0,1478,0,150,207,83,200],"win1":[0,1632,0,177,225,97,284],"win2":[0,1813,0,159,213,78,206],"win3":[0,0,249,155,225,84,220],"giggle":[0,159,249,165,194,91,187],"laugh1":[0,328,249,155,196,66,177],"laugh2":[0,487,249,193,171,116,201]}},"2":{"tall":270,"sheets":1,"frames":{"stand":[0,0,0,128,277,66,270],"yell":[0,132,0,129,297,81,292],"wind":[0,265,0,149,266,85,266],"hit":[0,418,0,211,296,42,292],"air":[0,633,0,199,287,106,299],"blink":[0,836,0,138,286,60,279],"ouch":[0,978,0,149,227,73,222],"shock":[0,1131,0,172,243,93,238],"dizzy1":[0,1307,0,127,269,74,264],"dizzy2":[0,1438,0,125,262,76,257],"win1":[0,1567,0,125,221,57,314],"win2":[0,1696,0,134,276,65,270],"win3":[0,1834,0,129,272,73,267],"giggle":[0,0,301,165,288,75,279],"laugh1":[0,169,301,165,235,61,283],"laugh2":[0,338,301,277,134,170,235]}},"3":{"tall":340,"sheets":1,"frames":{"stand":[0,0,0,219,350,113,340],"yell":[0,223,0,212,368,124,360],"wind":[0,439,0,240,338,134,335],"hit":[0,683,0,315,409,92,403],"air":[0,1002,0,275,402,137,401],"blink":[0,1281,0,211,362,106,352],"ouch":[0,1496,0,234,317,124,309],"shock":[0,1734,0,229,302,135,293],"dizzy1":[0,0,413,204,328,115,320],"dizzy2":[0,208,413,204,325,113,317],"win1":[0,416,413,222,305,125,398],"win2":[0,642,413,199,360,101,351],"win3":[0,845,413,204,344,106,336],"giggle":[0,1053,413,260,390,122,380],"laugh1":[0,1317,413,207,350,104,323],"laugh2":[0,1528,413,396,200,255,283]}},"4":{"tall":400,"sheets":1,"frames":{"stand":[0,0,0,305,409,175,400],"yell":[0,309,0,312,413,202,405],"wind":[0,625,0,341,375,209,373],"hit":[0,970,0,415,398,135,393],"air":[0,1389,0,348,434,178,432],"blink":[0,1741,0,300,379,164,370],"ouch":[0,0,438,302,391,171,383],"shock":[0,306,438,319,324,192,316],"dizzy1":[0,629,438,285,342,178,335],"dizzy2":[0,918,438,283,353,173,345],"win1":[0,1205,438,390,379,227,370],"win2":[0,0,833,508,361,282,502],"win3":[0,512,833,361,360,217,353],"giggle":[0,877,833,374,413,205,411],"laugh1":[0,1255,833,325,362,110,417],"laugh2":[0,1584,833,431,349,268,399]}}},"budling":{"1":{"tall":200,"sheets":1,"frames":{"stand":[0,0,0,133,207,74,200],"yell":[0,137,0,139,246,72,241],"wind":[0,280,0,128,210,61,208],"hit":[0,412,0,150,225,46,221],"air":[0,566,0,168,221,98,223],"blink":[0,738,0,168,211,84,204],"ouch":[0,910,0,138,156,55,150],"shock":[0,1052,0,148,239,79,233],"dizzy1":[0,1204,0,150,222,83,216],"dizzy2":[0,1358,0,157,217,96,211],"win1":[0,1519,0,157,228,81,275],"win2":[0,1680,0,137,213,66,206],"win3":[0,1821,0,136,222,74,217],"giggle":[0,0,250,161,176,100,170],"laugh1":[0,165,250,155,200,68,205],"laugh2":[0,324,250,197,171,129,223],"sneak":[0,525,250,145,187,69,177]}},"2":{"tall":270,"sheets":1,"frames":{"stand":[0,0,0,108,277,54,270],"yell":[0,112,0,110,305,72,300],"wind":[0,226,0,128,261,75,260],"hit":[0,358,0,182,296,27,291],"air":[0,544,0,191,228,107,244],"blink":[0,739,0,130,244,54,237],"ouch":[0,873,0,142,188,65,183],"shock":[0,1019,0,117,281,59,275],"dizzy1":[0,1140,0,120,258,66,253],"dizzy2":[0,1264,0,106,242,65,236],"win1":[0,1374,0,109,263,54,355],"win2":[0,1487,0,108,268,50,261],"win3":[0,1599,0,100,289,50,283],"giggle":[0,1703,0,165,181,77,172],"laugh1":[0,1872,0,145,221,62,284],"laugh2":[0,0,309,221,152,118,255],"sneak":[0,225,309,166,209,65,198]}},"3":{"tall":340,"sheets":1,"frames":{"stand":[0,0,0,178,348,93,340],"yell":[0,182,0,181,422,119,417],"wind":[0,367,0,210,339,126,338],"hit":[0,581,0,309,407,51,401],"air":[0,894,0,310,276,173,306],"blink":[0,1208,0,177,297,93,288],"ouch":[0,1389,0,186,290,109,283],"shock":[0,1579,0,170,354,100,347],"dizzy1":[0,1753,0,173,304,108,298],"dizzy2":[0,0,426,172,286,105,279],"win1":[0,176,426,160,323,83,466],"win2":[0,340,426,163,346,84,338],"win3":[0,507,426,163,365,84,358],"giggle":[0,674,426,255,232,117,228],"laugh1":[0,933,426,204,250,98,444],"laugh2":[0,1141,426,242,175,84,324],"sneak":[0,1387,426,284,274,114,261]}},"4":{"tall":400,"sheets":1,"frames":{"stand":[0,0,0,205,408,106,400],"yell":[0,209,0,206,461,133,455],"wind":[0,419,0,240,391,142,389],"hit":[0,663,0,364,423,58,417],"air":[0,1031,0,354,318,195,355],"blink":[0,1389,0,205,334,106,326],"ouch":[0,1598,0,205,357,106,350],"shock":[0,0,465,249,336,126,331],"dizzy1":[0,253,465,196,332,121,326],"dizzy2":[0,453,465,196,313,119,307],"win1":[0,653,465,189,318,97,310],"win2":[0,846,465,190,328,92,548],"win3":[0,1040,465,189,419,97,413],"giggle":[0,1233,465,298,258,130,255],"laugh1":[0,1535,465,297,271,139,481],"laugh2":[0,0,888,266,231,100,456],"sneak":[0,270,888,335,327,134,316]}}},"inklet":{"1":{"tall":200,"sheets":1,"frames":{"stand":[0,0,0,143,220,77,200],"yell":[0,147,0,178,223,92,216],"wind":[0,329,0,186,205,97,198],"hit":[0,519,0,160,237,58,227],"air":[0,683,0,147,249,73,228],"blink":[0,834,0,189,185,98,180],"ouch":[0,1027,0,192,180,97,167],"shock":[0,1223,0,156,246,83,239],"dizzy1":[0,1383,0,162,222,89,216],"dizzy2":[0,1549,0,169,222,95,215],"win1":[0,1722,0,146,278,71,303],"win2":[0,0,282,209,194,108,183],"win3":[0,213,282,142,256,72,250],"giggle":[0,359,282,139,269,70,264],"laugh1":[0,502,282,158,247,58,259],"laugh2":[0,664,282,237,164,139,223],"sneak":[0,905,282,233,184,119,175]}},"2":{"tall":270,"sheets":1,"frames":{"stand":[0,0,0,130,265,72,270],"yell":[0,134,0,161,282,86,274],"wind":[0,299,0,186,257,96,250],"hit":[0,489,0,111,295,23,292],"air":[0,604,0,138,276,69,288],"blink":[0,746,0,179,240,88,231],"ouch":[0,929,0,204,218,105,211],"shock":[0,1137,0,101,301,54,303],"dizzy1":[0,1242,0,141,277,72,275],"dizzy2":[0,1387,0,133,275,82,271],"win1":[0,1524,0,102,332,48,379],"win2":[0,1630,0,236,232,119,233],"win3":[0,1870,0,98,313,49,315],"giggle":[0,0,336,115,321,53,329],"laugh1":[0,119,336,149,277,59,289],"laugh2":[0,272,336,267,136,165,257],"sneak":[0,543,336,247,249,123,237]}},"3":{"tall":340,"sheets":1,"frames":{"stand":[0,0,0,206,337,113,340],"yell":[0,210,0,236,349,125,340],"wind":[0,450,0,257,327,136,317],"hit":[0,711,0,183,374,48,369],"air":[0,898,0,216,351,105,364],"blink":[0,1118,0,254,299,123,288],"ouch":[0,1376,0,298,287,150,279],"shock":[0,1678,0,163,379,83,378],"dizzy1":[0,1845,0,193,355,109,351],"dizzy2":[0,0,383,204,348,122,341],"win1":[0,208,383,165,415,79,475],"win2":[0,377,383,352,297,177,297],"win3":[0,733,383,177,392,81,393],"giggle":[0,914,383,161,398,81,406],"laugh1":[0,1079,383,207,377,74,387],"laugh2":[0,1290,383,346,204,213,340],"sneak":[0,1640,383,360,313,181,300]}},"4":{"tall":400,"sheets":1,"frames":{"stand":[0,0,0,237,398,126,400],"yell":[0,241,0,294,385,156,381],"wind":[0,539,0,292,374,152,366],"hit":[0,835,0,198,424,80,416],"air":[0,1037,0,259,391,122,412],"blink":[0,1300,0,298,336,146,325],"ouch":[0,1602,0,190,363,104,360],"shock":[0,0,428,407,346,206,325],"dizzy1":[0,411,428,265,381,154,371],"dizzy2":[0,680,428,230,371,149,365],"win1":[0,914,428,394,361,200,347],"win2":[0,1312,428,223,348,123,555],"win3":[0,1539,428,170,427,87,429],"giggle":[0,1713,428,193,444,95,455],"laugh1":[0,0,876,322,314,86,386],"laugh2":[0,326,876,345,253,287,439],"sneak":[0,675,876,433,368,221,355]}}},"boolet":{"1":{"tall":200,"sheets":1,"frames":{"stand":[0,0,0,169,207,86,200],"yell":[0,173,0,166,214,90,209],"wind":[0,343,0,179,207,96,199],"hit":[0,526,0,199,237,63,224],"air":[0,729,0,186,235,81,225],"blink":[0,919,0,183,197,92,190],"ouch":[0,1106,0,190,185,96,171],"shock":[0,1300,0,149,249,76,240],"dizzy1":[0,1453,0,163,225,88,217],"dizzy2":[0,1620,0,168,214,91,207],"win2":[0,1792,0,194,199,98,188],"win3":[0,0,253,155,241,78,232],"laugh1":[0,159,253,177,220,91,219],"laugh2":[0,340,253,215,226,107,226],"sneak":[0,559,253,204,188,103,180],"win1":[0,0,253,155,241,78,232],"giggle":[0,1792,0,194,199,98,188]}},"2":{"tall":270,"sheets":1,"frames":{"stand":[0,0,0,136,276,72,270],"yell":[0,140,0,143,270,87,265],"wind":[0,287,0,139,252,80,247],"hit":[0,430,0,184,305,41,295],"air":[0,618,0,165,296,63,289],"blink":[0,787,0,159,239,72,233],"ouch":[0,950,0,166,214,77,203],"shock":[0,1120,0,139,313,65,307],"dizzy1":[0,1263,0,139,278,74,274],"dizzy2":[0,1406,0,136,267,80,264],"win2":[0,1546,0,155,238,77,227],"win3":[0,1705,0,134,307,72,303],"giggle":[0,1843,0,138,341,77,336],"laugh1":[0,0,345,161,273,68,269],"laugh2":[0,165,345,253,198,176,277],"sneak":[0,422,345,164,241,82,232],"win1":[0,1705,0,134,307,72,303]}},"3":{"tall":340,"sheets":1,"frames":{"stand":[0,0,0,292,354,138,340],"yell":[0,296,0,289,333,142,325],"wind":[0,589,0,321,361,150,347],"hit":[0,914,0,324,378,101,368],"air":[0,1242,0,310,372,127,360],"blink":[0,1556,0,310,318,147,300],"shock":[0,0,382,269,371,120,366],"dizzy1":[0,273,382,306,361,146,348],"dizzy2":[0,583,382,310,350,152,336],"win2":[0,897,382,334,368,157,349],"win3":[0,1235,382,270,362,122,361],"giggle":[0,1509,382,247,351,117,364],"laugh1":[0,0,757,336,387,168,387],"laugh2":[0,340,757,374,332,187,332],"sneak":[0,718,757,372,353,167,334],"win1":[0,1235,382,270,362,122,361],"ouch":[0,296,0,289,333,142,325]}},"4":{"tall":400,"sheets":1,"frames":{"stand":[0,0,0,328,415,155,400],"yell":[0,332,0,324,348,157,339],"wind":[0,660,0,358,371,162,360],"hit":[0,1022,0,334,395,118,389],"air":[0,1360,0,338,388,143,378],"blink":[0,0,419,363,327,166,312],"ouch":[0,367,419,311,306,146,303],"shock":[0,682,419,433,426,204,407],"dizzy1":[0,1119,419,339,388,159,375],"dizzy2":[0,1462,419,329,364,157,352],"win1":[0,0,849,345,387,171,370],"giggle":[0,349,849,264,358,128,373],"laugh1":[0,617,849,343,411,171,411],"laugh2":[0,964,849,397,349,198,349],"sneak":[0,1365,849,430,415,189,394],"win2":[0,0,849,345,387,171,370],"win3":[0,349,849,264,358,128,373]}}},"yetikit":{"1":{"tall":200,"sheets":1,"frames":{"stand":[0,0,0,156,206,75,200],"yell":[0,160,0,149,242,79,238],"wind":[0,313,0,158,208,82,203],"hit":[0,475,0,197,235,56,227],"air":[0,676,0,179,249,77,223],"blink":[0,859,0,158,208,68,202],"ouch":[0,1021,0,163,163,82,157],"shock":[0,1188,0,151,232,77,227],"dizzy1":[0,1343,0,157,216,82,213],"dizzy2":[0,1504,0,157,212,80,208],"win1":[0,1665,0,193,238,93,272],"win2":[0,0,253,187,210,87,205],"win3":[0,191,253,201,212,99,206],"giggle":[0,396,253,201,229,75,224],"laugh1":[0,601,253,172,211,81,237],"laugh2":[0,777,253,209,174,129,227],"sneak":[0,990,253,180,178,98,162]}},"2":{"tall":270,"sheets":1,"frames":{"stand":[0,0,0,128,275,62,270],"yell":[0,132,0,121,293,62,289],"wind":[0,257,0,119,261,61,256],"hit":[0,380,0,154,295,42,287],"air":[0,538,0,138,308,60,279],"blink":[0,680,0,132,261,55,255],"ouch":[0,816,0,133,219,68,214],"shock":[0,953,0,124,291,63,286],"dizzy1":[0,1081,0,132,271,70,268],"dizzy2":[0,1217,0,132,265,69,261],"win1":[0,1353,0,153,281,74,320],"win2":[0,1510,0,146,265,70,260],"win3":[0,1660,0,171,258,88,252],"giggle":[0,1835,0,175,272,68,268],"laugh1":[0,0,312,133,266,63,301],"laugh2":[0,137,312,258,159,149,248],"sneak":[0,399,312,207,156,129,133]}},"3":{"tall":340,"sheets":1,"frames":{"stand":[0,0,0,223,346,113,340],"yell":[0,227,0,213,358,111,353],"wind":[0,444,0,227,328,117,322],"hit":[0,675,0,256,375,104,367],"air":[0,935,0,228,408,114,355],"blink":[0,1167,0,237,330,105,323],"ouch":[0,1408,0,237,277,123,270],"shock":[0,1649,0,215,370,112,364],"dizzy1":[0,0,412,221,342,117,337],"dizzy2":[0,225,412,223,325,118,320],"win1":[0,452,412,276,374,143,400],"win2":[0,732,412,272,329,140,322],"win3":[0,1008,412,304,313,161,307],"giggle":[0,1316,412,250,333,115,329],"laugh1":[0,1570,412,250,360,126,382],"laugh2":[0,0,790,346,256,205,334],"sneak":[0,350,790,303,218,167,188]}},"4":{"tall":400,"sheets":1,"frames":{"stand":[0,0,0,268,405,133,400],"yell":[0,272,0,255,394,130,390],"wind":[0,531,0,268,380,136,374],"hit":[0,803,0,290,437,129,429],"air":[0,1097,0,265,479,133,412],"blink":[0,1366,0,285,370,124,365],"ouch":[0,1655,0,263,371,128,366],"shock":[0,0,483,284,327,148,317],"dizzy1":[0,288,483,256,393,139,380],"dizzy2":[0,548,483,258,363,139,359],"win1":[0,810,483,336,395,179,361],"win2":[0,1150,483,342,377,182,464],"win3":[0,1496,483,368,346,200,341],"giggle":[0,0,882,311,378,162,375],"laugh1":[0,315,882,347,379,160,431],"laugh2":[0,666,882,405,301,246,414],"sneak":[0,1075,882,358,260,193,225]}}},"gravitoad":{"1":{"tall":200,"sheets":1,"frames":{"stand":[0,0,0,194,212,97,200],"yell":[0,198,0,190,246,101,235],"wind":[0,392,0,191,202,101,191],"hit":[0,587,0,228,230,78,217],"air":[0,819,0,208,210,104,200],"blink":[0,1031,0,194,186,96,180],"ouch":[0,1229,0,201,161,107,155],"shock":[0,1434,0,189,228,99,216],"dizzy1":[0,1627,0,187,205,105,194],"dizzy2":[0,1818,0,188,197,103,186],"win1":[0,0,250,191,222,96,275],"win2":[0,195,250,192,202,96,190],"win3":[0,391,250,191,223,94,214],"giggle":[0,586,250,199,256,95,248],"laugh1":[0,789,250,198,197,99,199],"laugh2":[0,991,250,193,195,99,200],"sneak":[0,1188,250,246,185,120,175]}},"2":{"tall":270,"sheets":1,"frames":{"stand":[0,0,0,305,288,153,270],"yell":[0,309,0,275,333,152,317],"wind":[0,588,0,283,278,153,260],"hit":[0,875,0,341,312,123,294],"air":[0,1220,0,315,291,160,274],"blink":[0,1539,0,285,252,145,245],"ouch":[0,0,337,322,219,167,214],"shock":[0,326,337,295,311,153,294],"dizzy1":[0,625,337,285,280,160,264],"dizzy2":[0,914,337,298,269,161,253],"win1":[0,1216,337,304,297,152,371],"win2":[0,1524,337,302,276,147,259],"win3":[0,0,652,291,302,142,290],"giggle":[0,295,652,309,343,153,333],"laugh1":[0,608,652,287,266,149,276],"laugh2":[0,899,652,272,300,135,295],"sneak":[0,1175,652,366,249,184,236]}},"3":{"tall":340,"sheets":1,"frames":{"stand":[0,0,0,366,356,195,340],"yell":[0,370,0,372,390,193,375],"wind":[0,746,0,388,360,204,339],"hit":[0,1138,0,422,378,159,362],"air":[0,1564,0,388,371,195,355],"blink":[0,0,394,378,355,192,343],"ouch":[0,382,394,384,312,204,302],"shock":[0,770,394,357,395,196,380],"dizzy1":[0,1131,394,344,363,198,349],"dizzy2":[0,1479,394,357,345,208,331],"win1":[0,0,793,363,355,193,437],"win2":[0,367,793,371,350,199,336],"win3":[0,742,793,364,348,193,338],"giggle":[0,1110,793,368,398,187,388],"laugh1":[0,1482,793,357,355,178,371],"laugh2":[0,0,1195,379,348,217,365],"sneak":[0,383,1195,425,350,219,337]}},"4":{"tall":400,"sheets":2,"frames":{"stand":[0,0,0,432,417,228,400],"yell":[0,436,0,452,435,229,419],"wind":[0,892,0,458,417,236,390],"hit":[0,1354,0,513,450,211,433],"air":[0,0,454,478,435,239,417],"blink":[0,482,454,466,409,234,396],"ouch":[0,952,454,424,416,218,399],"shock":[0,1380,454,462,341,250,330],"dizzy1":[0,0,893,412,415,233,400],"dizzy2":[0,416,893,414,409,234,394],"win1":[0,834,893,438,406,227,393],"win2":[0,1276,893,423,387,226,506],"win3":[0,0,1312,436,398,237,382],"giggle":[0,440,1312,427,455,212,445],"laugh1":[0,871,1312,405,419,208,470],"laugh2":[0,1280,1312,450,409,244,471],"sneak":[1,0,0,535,419,275,403]}}}};
const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v)), mix = (a, b, u) => a + (b - a) * u, TAU = Math.PI * 2;
const ease = { out: (u) => 1 - (1 - u) ** 3, in: (u) => u * u * u, io: (u) => (u < 0.5 ? 4 * u ** 3 : 1 - (2 - 2 * u) ** 3 / 2), back: (u) => Math.max(0, 1 + 2.7 * (u - 1) ** 3 + 1.7 * (u - 1) ** 2), hop: (u) => 4 * u * (1 - u) };
const INK = '#2b1a4a', GOLD = '#ffc21f', PAPER = '#fff3d6';

const HOUR = ['', '', '_evening', '_evening', '_night'];
const Pics = (() => {
	const all = new Map();
	function get(name) {
		if (all.has(name)) return all.get(name);
		const image = new Image(), entry = { image, ready: false, primed: false };
		entry.done = new Promise((resolve) => { image.onload = () => { entry.w = image.naturalWidth; entry.h = image.naturalHeight; (image.decode ? image.decode().catch(() => {}) : Promise.resolve()).then(() => window.createImageBitmap ? createImageBitmap(image).then((b) => { entry.image = b; }, () => {}) : null).then(() => { entry.ready = true; resolve(true); }); }; image.onerror = () => { console.warn('missing', name); resolve(false); }; });
		image.src = `pics/${name}.webp`;
		all.set(name, entry);
		return entry;
	}
	const image0 = (entry) => { if (entry.image.src) entry.image.src = ''; };
	const sheets = (line) => Object.entries(FRAMES[line] || {}).flatMap(([form, f]) => Array.from({ length: f.sheets }, (_, i) => `${line}_${form}_${i}`));
	return {
		get, sheets, all,
		waiting: (lines) => [...all].some(([n, e]) => !e.primed && e.ready && lines.some((l) => n.startsWith(`${l}_`))),
		// a new picture goes to the graphics card with the first stroke: one a frame, unseen, before it is needed
		prime(g) { for (const e of all.values()) if (e.ready && !e.primed) { e.primed = true; g.globalAlpha = 0.004; g.drawImage(e.image, 0, 0, 2, 2); g.globalAlpha = 1; return; } },
		line: (line) => Promise.all(sheets(line).sort((a, b) => a.slice(-1) - b.slice(-1)).map((n) => get(n).done)),
		meadows: (index) => Promise.all([1, 2, 3, 4].map((n) => get(`meadow_${n}${HOUR[index]}`).done)),
		forget(keep) { for (const [name, entry] of all) if (!keep.some((k) => name.startsWith(k))) { if (entry.image.close) entry.image.close(); entry.ready = false; image0(entry); all.delete(name); } },
	};
})();

// One frame of one body: { image, x, y, w, h, ax, ay, tall }
function frame(line, form, name) {
	const body = FRAMES[line]?.[form + 1];
	const f = body && (body.frames[name] || body.frames.stand);
	return f && { entry: Pics.get(`${line}_${form + 1}_${f[0]}`), x: f[1], y: f[2], w: f[3], h: f[4], ax: f[5], ay: /laugh|air/.test(name) ? f[4] * 0.985 : Math.min(f[6], f[4] + body.frames.stand[4] * [0.3, 0.2, 0.08, 0.04][form]), tall: body.frames.stand[6] * [1, 1, 0.97, 0.95][form] };
}

function made(w, h, fn) { const c = document.createElement('canvas'); c.width = w; c.height = h; fn(c.getContext('2d'), w, h); return c; }
function starPath(g, x, y, r, inner = 0.52, n = 5, turn = -Math.PI / 2) { g.beginPath(); for (let i = 0; i < n * 2; i++) { const a = turn + (i * Math.PI) / n, q = i % 2 ? r * inner : r; g.lineTo(x + Math.cos(a) * q, y + Math.sin(a) * q); } g.closePath(); }
function heartPath(g, x, y, r) { g.beginPath(); g.moveTo(x, y + r * 0.9); g.bezierCurveTo(x - r * 1.5, y - r * 0.2, x - r * 0.75, y - r * 1.15, x, y - r * 0.35); g.bezierCurveTo(x + r * 0.75, y - r * 1.15, x + r * 1.5, y - r * 0.2, x, y + r * 0.9); g.closePath(); }
const Art = {
	light: made(128, 128, (g) => { const a = g.createRadialGradient(64, 64, 4, 64, 64, 62); a.addColorStop(0, 'rgba(255,214,90,.95)'); a.addColorStop(0.32, 'rgba(255,176,20,.62)'); a.addColorStop(0.6, 'rgba(255,150,0,.2)'); a.addColorStop(1, 'rgba(255,140,0,0)'); g.fillStyle = a; g.fillRect(0, 0, 128, 128); g.fillStyle = '#ffd23c'; g.beginPath(); g.arc(64, 64, 19, 0, TAU); g.fill(); g.fillStyle = '#fff6c8'; g.beginPath(); g.arc(58, 57, 8, 0, TAU); g.fill(); }),
	star: made(128, 128, (g) => { g.lineJoin = 'round'; starPath(g, 64, 67, 50); g.lineWidth = 15; g.strokeStyle = INK; g.stroke(); g.fillStyle = '#ffd42e'; g.lineWidth = 5; g.strokeStyle = '#ffd42e'; g.stroke(); g.fill(); starPath(g, 60, 62, 27); g.fillStyle = '#fff0a0'; g.fill(); }),
	puff: made(128, 128, (g) => { const blobs = [[46, 70, 30], [78, 74, 32], [62, 48, 32]]; g.fillStyle = '#c9b38a'; for (const [x, y, r] of blobs) { g.beginPath(); g.arc(x, y, r + 4, 0, TAU); g.fill(); } g.fillStyle = '#fff4dc'; for (const [x, y, r] of blobs) { g.beginPath(); g.arc(x - 1, y - 2, r, 0, TAU); g.fill(); } }),
	fog: made(256, 256, (g) => { const blobs = [[90, 150, 62], [165, 150, 66], [128, 100, 70], [70, 110, 48], [186, 104, 50]]; g.fillStyle = '#8fa3e8'; for (const [x, y, r] of blobs) { g.beginPath(); g.arc(x, y, r + 6, 0, TAU); g.fill(); } g.fillStyle = '#f4f6ff'; for (const [x, y, r] of blobs) { g.beginPath(); g.arc(x - 2, y - 5, r, 0, TAU); g.fill(); } g.fillStyle = '#ffffff'; g.beginPath(); g.arc(112, 84, 44, 0, TAU); g.fill(); }),
	heart: made(96, 96, (g) => { heartPath(g, 48, 48, 32); g.lineWidth = 10; g.lineJoin = 'round'; g.strokeStyle = INK; g.stroke(); g.fillStyle = '#ff4d7e'; g.fill(); g.fillStyle = '#ffb3c8'; g.beginPath(); g.arc(37, 36, 7, 0, TAU); g.fill(); }),
	flash: made(256, 256, (g) => { const a = g.createRadialGradient(128, 128, 0, 128, 128, 127); a.addColorStop(0, 'rgba(255,252,225,1)'); a.addColorStop(0.35, 'rgba(255,226,120,.85)'); a.addColorStop(0.7, 'rgba(255,186,30,.35)'); a.addColorStop(1, 'rgba(255,170,0,0)'); g.fillStyle = a; g.fillRect(0, 0, 256, 256); }),
	burst: made(512, 512, (g) => { g.lineJoin = 'round'; starPath(g, 256, 256, 236, 0.62, 13, 0.2); g.fillStyle = '#ff8a1f'; g.fill(); starPath(g, 256, 256, 196, 0.62, 13, 0.24); g.fillStyle = '#ffd42e'; g.fill(); starPath(g, 256, 256, 142, 0.6, 13, 0.3); g.fillStyle = '#fffbe6'; g.fill(); }),
	bolt: made(96, 96, (g) => { g.beginPath(); for (const [x, y] of [[56, 6], [20, 54], [43, 54], [34, 90], [76, 38], [52, 38], [66, 6]]) g.lineTo(x, y); g.closePath(); g.lineJoin = 'round'; g.lineWidth = 11; g.strokeStyle = INK; g.stroke(); g.fillStyle = '#5ff0ff'; g.fill(); }),
	comet: made(160, 160, (g) => { starPath(g, 80, 84, 60); g.lineJoin = 'round'; g.lineWidth = 16; g.strokeStyle = '#7a1fd0'; g.stroke(); g.fillStyle = '#ff5fb0'; g.fill(); starPath(g, 74, 76, 32); g.fillStyle = '#ffd6ec'; g.fill(); }),
};

const CONFETTI = ['#ff4d7e', '#ffc21f', '#35c8f5', '#7ddb3c', '#9a62f2', '#ff8a1f'];
const Bits = {
	list: [],
	add(o) { if (this.list.length < 260) this.list.push(Object.assign({ t: 0, d: 0.6, vx: 0, vy: 0, g: 0, r: 10, r2: null, a: 1, rot: 0, vr: 0, drag: 0 }, o)); },
	step(dt) { const list = this.list; let n = 0; for (const p of list) { p.t += dt; if (p.t < p.d) { if (p.t > 0) { p.vy += p.g * dt; const k = Math.exp(-p.drag * dt); p.vx *= k; p.vy *= k; p.x += p.vx * dt; p.y += p.vy * dt; p.rot += p.vr * dt; } list[n++] = p; } } list.length = n; },
	draw(g, back) {
		for (const p of this.list) {
			if (p.t < 0 || !!p.back !== back) continue;
			const u = p.t / p.d, r = p.r2 === null ? p.r : mix(p.r, p.r2, ease.out(u)), a = p.a * (p.hold ? clamp((1 - u) / (1 - p.hold)) : 1 - u * u);
			g.globalAlpha = a;
			if (p.kind === 'ring') { g.lineWidth = Math.max(1, p.w * (1 - u)); g.strokeStyle = p.c; g.beginPath(); g.ellipse(p.x, p.y, r, r * (p.flat ?? 0.3), 0, 0, TAU); g.stroke(); continue; }
			if (p.kind === 'line') { const s = Math.hypot(p.vx, p.vy) || 1, l = p.l * (1 - u); g.lineWidth = p.w * (1 - u * 0.6); g.strokeStyle = p.c; g.lineCap = 'round'; g.beginPath(); g.moveTo(p.x, p.y); g.lineTo(p.x - (p.vx / s) * l, p.y - (p.vy / s) * l); g.stroke(); continue; }
			if (p.kind === 'chip') { g.save(); g.translate(p.x, p.y); g.rotate(p.rot); g.scale(1, Math.cos(p.rot * 2.3)); g.fillStyle = p.c; g.fillRect(-r, -r * 0.6, r * 2, r * 1.2); g.restore(); continue; }
			const image = Art[p.kind];
			if (p.rot) { g.save(); g.translate(p.x, p.y); g.rotate(p.rot); g.drawImage(image, -r, -r, r * 2, r * 2); g.restore(); } else g.drawImage(image, p.x - r, p.y - r, r * 2, r * 2);
		}
		g.globalAlpha = 1;
	},
	dust(x, y, size, n = 8, back = false) { size = Math.min(size, canvas.height / canvas.ratio * 0.24); for (let i = 0; i < n; i++) { const a = (i / n) * TAU + Math.random(), s = size * (1.1 + Math.random()); this.add({ kind: 'puff', x: x + Math.cos(a) * size * 0.4, y: y - Math.random() * size * 0.1, vx: Math.cos(a) * s * 2.4, vy: Math.sin(a) * s * 0.5 - size * 0.7, drag: 4, r: size * (0.12 + Math.random() * 0.1), r2: size * (0.26 + Math.random() * 0.16), d: 0.45 + Math.random() * 0.35, back }); } },
	sparks(x, y, size, n, colour) { for (let i = 0; i < n; i++) { const a = Math.random() * TAU, s = size * (2.5 + Math.random() * 3.5); this.add({ kind: 'line', x, y, vx: Math.cos(a) * s, vy: Math.sin(a) * s, l: size * 0.26, w: size * 0.03, c: colour || ['#fff', '#ffd42e', '#ff8a1f'][i % 3], d: 0.25 + Math.random() * 0.25, drag: 3 }); } },
	confetti(x, y, size, n) { for (let i = 0; i < n; i++) { const a = -Math.PI / 2 + (Math.random() - 0.5) * 2.4, s = size * (1.5 + Math.random() * 2.4); this.add({ kind: 'chip', x, y, vx: Math.cos(a) * s, vy: Math.sin(a) * s, g: size * 4.2, drag: 1.3, r: size * (0.018 + Math.random() * 0.016), c: CONFETTI[i % 6], d: 1.1 + Math.random() * 0.7, vr: 6 + Math.random() * 8, hold: 0.7 }); } },
};

// ── Stage ── a flat picture with a real camera: every body has a place (x), a depth (k = pixels a stud, in screen heights) and a
// height above the ground (Y, studs). Feet stand at hy + (c - Y) * k: hy is the horizon, c the height of the eye.
const TALL = [2.5, 7, 17, 42]; // studs: kitten horse house hill
const BIG = { '01': [0.25, 0.62, 0.66], '02': [0.21, 0.82, 0.74], '03': [0.155, 0.97, 0.82], '12': [0.29, 0.7, 0.68], '13': [0.22, 0.95, 0.8], '23': [0.33, 0.82, 0.74] };
const SAME = [[0.42, 0.6], [0.47, 0.62], [0.52, 0.64], [0.6, 0.68]]; // height on the screen, horizon

function layout(me, foe) { // like a film maker: the eye is always down with the smaller one, and the big one leans into the picture
	const lo = Math.min(me, foe), hi = Math.max(me, foe);
	if (lo === hi) {
		const [S, hy] = SAME[lo], k = S / TALL[lo];
		return { lo, hy, c: (0.885 - hy) / k, me: { x: 0.72, k }, foe: { x: 0.27, k } };
	}
	const [a, b, hy] = BIG[`${lo}${hi}`], ks = a / TALL[lo], kb = b / TALL[hi], c = (0.915 - hy) / ks;
	const small = (x) => ({ x, k: ks }), big = (x) => ({ x, k: kb });
	return { lo, hy, c, me: me === lo ? small(0.77) : big(0.65), foe: foe === lo ? small(0.24) : big(0.36) };
}

class Body {
	constructor(side, line, size) {
		Object.assign(this, { side, line, size, dir: side === 'me' ? -1 : 1, lh: Math.log(TALL[size]), vh: 0, x: 0.5, lk: 0, frame: 'stand', until: 0, squash: 0, vs: 0, mood: null, hidden: false, seed: Math.random() * 9, lights: 0, ring: 0, charged: 0 });
	}
	show(name, seconds, now) { this.frame = name; this.until = now + seconds; }
	step(dt, home, now) {
		// height swings a little over its mark: that is the pop
		const to = Math.log(TALL[this.size]);
		for (let n = Math.ceil(dt / 0.008), h = dt / n; n > 0; n--) { this.vh += ((to - this.lh) * 620 - this.vh * 27) * h; this.lh += this.vh * h; this.vs += (-this.squash * 520 - this.vs * 17) * h; this.squash += this.vs * h; }
		const u = 1 - Math.exp(-dt * 13);
		this.x = mix(this.x, home.x, u); this.lk = mix(this.lk, Math.log(home.k), u);
		this.lights = mix(this.lights, 1, 1 - Math.exp(-dt * 9)); this.ring += dt;
	}
	get h() { return Math.exp(this.lh); }
	idle(now) {
		if (now < this.until) return this.frame;
		if (this.mood === 'dizzy') return Math.floor(now * 5) % 2 ? 'dizzy1' : 'dizzy2';
		if (this.mood === 'laugh') return Math.floor(now * 8) % 2 ? 'laugh1' : 'laugh2';
		if (this.mood === 'giggle') return Math.floor(now * 5.5) % 2 ? 'giggle' : 'win2';
		if (this.mood === 'glad') return ['win2', 'win3', 'win1', 'win3'][Math.floor(now * 5) % 4];
		if (this.mood === 'shy') return 'sneak';
		return (now + this.seed) % 2.7 < 0.13 ? 'blink' : 'stand';
	}
}

// ── Clashes ── what both do around the beat. t: seconds since the beat (it begins at -WIND). d: from the loser to the winner, +1 or -1.
// Each answers { win, lose } with x, lk, Y (studs), rot, sx, sy, frame, back (drawn behind). Six wins and a tie for each size.
const WIND = 0.27, HOLD = 0.11;
const kindOf = (win, lose, n) => (win === lose ? 'bump' : win === 0 ? (lose === 2 ? 'under' : 'ear') : lose === 0 ? 'catch' : win === 3 && lose === 1 ? 'stomp' : win === 3 ? (n % 2 ? 'stomp' : 'belly') : n % 2 ? 'belly' : 'cork');
const flick = (t, a, b, hz = 9) => (Math.floor(t * hz) % 2 ? a : b);

const Clash = {
	// jumps on top: flat as a pancake
	stomp(t, W, L, d) {
		if (t < 0) { const v = clamp((t + WIND) / WIND), u = ease.io(v); return { win: { x: mix(W.x, L.x, u), lk: mix(W.lk, L.lk, u), Y: W.h * 0.42 * ease.hop(v) + L.h * 0.2 * v, frame: 'air', sy: 1 + 0.12 * v }, lose: { frame: 'shock', dx: Math.sin(t * 90) * 0.004, sy: 1 - 0.18 * v } }; }
		const s = t - HOLD;
		const lose = s < 0.17 ? { frame: 'ouch', sy: 0.2, sx: 1.75 } : { frame: flick(t, 'dizzy1', 'dizzy2', 6), sy: mix(0.2, 1, ease.back(clamp((s - 0.17) / 0.24))), sx: mix(1.75, 1, ease.out(clamp((s - 0.17) / 0.2))), rot: Math.sin(s * 16) * 0.09 * clamp(1.2 - s) };
		if (s < 0) return { win: { x: L.x, lk: L.lk, Y: L.h * 0.14, frame: 'ouch', sy: 0.8, sx: 1.16 }, lose };
		const u = clamp(s / 0.36);
		return { win: { x: mix(L.x, W.x, ease.out(u)), lk: mix(L.lk, W.lk, u), Y: W.h * 0.3 * ease.hop(u) + L.h * 0.14 * (1 - u), frame: flick(t, 'win1', 'win3', 6), sy: 1.06 }, lose };
	},
	// belly first: the other one rolls away like a ball and hops back
	belly(t, W, L, d) {
		const gap = 0.3 * (W.h * Math.exp(L.lk) * 0.75 + L.h * Math.exp(L.lk) * 0.7) * W.px, at = L.x + d * gap;
		if (t < 0) { const v = clamp((t + WIND) / WIND), u = v < 0.3 ? -0.12 * (v / 0.3) : mix(-0.12, 1, ease.in((v - 0.3) / 0.7)); return { win: { x: mix(W.x, at, u), lk: mix(W.lk, L.lk, Math.max(0, u) * 0.7), frame: v < 0.35 ? 'wind' : 'hit', rot: -d * 0.12 * u }, lose: { frame: 'wind', x: L.x - d * 0.012 * v } }; }
		const s = t - HOLD;
		if (s < 0) return { win: { x: at, lk: mix(W.lk, L.lk, 0.7), frame: 'hit', sx: 0.84, sy: 1.1 }, lose: { frame: 'ouch', sx: 0.62, sy: 1.16 } };
		const u = clamp(s / 0.42), away = clamp(L.x - d * 0.2, 0.17, 0.85) - L.x; // between the bolt button and the ladder
		const lose = u < 1 ? { x: L.x + away * ease.out(u), Y: L.h * 0.34 * Math.abs(Math.sin(u * Math.PI * 2)) * (1 - u * 0.5), rot: -d * TAU * 1.5 * ease.out(u), pivot: 0.45, frame: 'laugh1' } : { x: L.x + away * (1 - ease.io(clamp((s - 0.42) / 0.3))), Y: L.h * 0.2 * ease.hop(clamp((s - 0.42) / 0.3)), frame: flick(t, 'dizzy1', 'dizzy2', 6) };
		return { win: { x: mix(at, W.x, ease.io(clamp((s - 0.1) / 0.32))), lk: mix(mix(W.lk, L.lk, 0.7), W.lk, clamp(s / 0.4)), frame: flick(t, 'win2', 'win3', 6), Y: W.h * 0.08 * ease.hop(clamp(s / 0.3)) }, lose };
	},
	// sits down on it: it shoots out like a cork
	cork(t, W, L, d) {
		if (t < 0) { const v = clamp((t + WIND) / WIND), u = ease.io(v); return { win: { x: mix(W.x, L.x, u), lk: mix(W.lk, L.lk, u), Y: W.h * 0.5 * ease.hop(v) + L.h * 0.25 * v, frame: 'air' }, lose: { frame: 'shock', sy: 1 - 0.12 * v } }; }
		const s = t - HOLD;
		if (s < 0) return { win: { x: L.x, lk: L.lk, Y: 0, frame: 'giggle', sy: 0.8, sx: 1.2 }, lose: { frame: 'ouch', x: L.x - d * 0.03, sy: 0.35, sx: 1.4, back: true } };
		const u = clamp(s / 0.46), v = clamp((s - 0.16) / 0.32);
		return { win: { x: mix(L.x, W.x, ease.io(v)), lk: mix(L.lk, W.lk, v), Y: W.h * 0.22 * ease.hop(v), frame: s < 0.18 ? 'giggle' : flick(t, 'win2', 'win3', 6), sy: 1 + 0.1 * Math.sin(s * 30) * Math.exp(-s * 8) },
			lose: { x: clamp(L.x - d * 0.13 * ease.hop(u), 0.17, 0.85), Y: L.h * 1.25 * ease.hop(u), rot: -d * TAU * 2 * u, pivot: 0.45, sx: 1 - 0.3 * (1 - u), sy: 1 + 0.35 * (1 - u), frame: u < 1 ? 'air' : flick(t, 'dizzy1', 'dizzy2', 6) } };
	},
	// horse catches kitten: up in the air it goes
	catch(t, W, L, d) {
		const at = L.x + d * 0.32 * W.h * Math.exp(L.lk) * W.px;
		if (t < 0) { const v = clamp((t + WIND) / WIND), u = v < 0.3 ? -0.1 * (v / 0.3) : mix(-0.1, 1, ease.in((v - 0.3) / 0.7)); return { win: { x: mix(W.x, at, u), lk: mix(W.lk, L.lk, Math.max(0, u)), frame: v < 0.35 ? 'wind' : 'hit', Y: W.h * 0.1 * ease.hop(v) }, lose: { frame: 'shock', dx: Math.sin(t * 100) * 0.004 } }; }
		const s = t - HOLD;
		if (s < 0) return { win: { x: at, lk: L.lk, frame: 'hit', sx: 0.92 }, lose: { frame: 'ouch', sy: 0.7, sx: 1.2 } };
		const u = clamp(s / 0.5);
		return { win: { x: mix(at, W.x, ease.io(clamp((s - 0.3) / 0.3))), lk: mix(L.lk, W.lk, ease.io(clamp((s - 0.3) / 0.3))), frame: s < 0.3 ? 'win3' : flick(t, 'win1', 'win2', 6), rot: d * 0.06 * Math.sin(s * 9) }, lose: { Y: W.h * 0.95 * ease.hop(u), x: L.x - d * 0.05 * ease.hop(u), rot: TAU * 3 * u, pivot: 0.5, frame: u < 1 ? 'air' : flick(t, 'dizzy1', 'dizzy2', 6) } };
	},
	// kitten runs under the house and tickles until it falls over laughing
	under(t, W, L, d) {
		if (t < 0) { const v = clamp((t + WIND) / WIND), u = ease.in(v); return { win: { x: mix(W.x, L.x + d * 0.02, u), lk: mix(W.lk, L.lk + 0.35, u), Y: W.h * 0.35 * Math.abs(Math.sin(v * 7)), frame: v < 0.25 ? 'wind' : 'hit' }, lose: { frame: v > 0.5 ? 'shock' : 'stand' } }; }
		const s = t - HOLD, out = clamp((s - 0.12) / 0.4);
		const win = s < 0.12 ? { hide: true } : { x: mix(L.x + d * 0.03, W.x, ease.out(out)), lk: mix(L.lk + 0.35, W.lk, out), Y: W.h * 1.4 * ease.hop(out), frame: out < 1 ? 'win1' : flick(t, 'win2', 'win3', 6), rot: d * TAU * ease.io(out), pivot: 0.5 };
		return { win, lose: laughing(t, L, d) };
	},
	// kitten jumps into the ear of the hill
	ear(t, W, L, d) {
		const up = L.h * 0.74;
		if (t < 0) { const v = clamp((t + WIND) / WIND), u = ease.io(v); return { win: { x: mix(W.x, L.x + d * 0.045, u), lk: mix(W.lk, L.lk + 0.95, u), Y: mix(0, up, ease.out(v)), frame: 'air', rot: -d * 0.4 * v }, lose: { frame: v > 0.55 ? 'shock' : 'stand' } }; }
		const s = t - HOLD, out = clamp((s - 0.14) / 0.42);
		const win = s < 0.14 ? { hide: true } : { x: mix(L.x + d * 0.05, W.x, ease.out(out)), lk: mix(L.lk + 0.95, W.lk, ease.in(out)), Y: up * (1 - out * out) + W.h * 0.6 * ease.hop(out), frame: out < 1 ? 'air' : flick(t, 'win2', 'win3', 6), rot: d * TAU * out, pivot: 0.5 };
		return { win, lose: laughing(t, L, d) };
	},
	// the same size: nose to nose, and whoever tapped closer to the beat stays where it is
	bump(t, W, L, d) {
		const mid = (W.x + L.x) / 2, k = (W.lk + L.lk) / 2, gap = 0.27 * W.h * Math.exp(k) * W.px, small = W.size === 0;
		if (t < 0) { const v = clamp((t + WIND) / WIND), u = v < 0.3 ? -0.14 * (v / 0.3) : mix(-0.14, 1, ease.in((v - 0.3) / 0.7)), f = v < 0.35 ? 'wind' : 'hit'; return { win: { x: mix(W.x, mid + d * gap, u), frame: f, Y: small ? W.h * 0.25 * ease.hop(v) : 0 }, lose: { x: mix(L.x, mid - d * gap, u), frame: f, Y: small ? L.h * 0.25 * ease.hop(v) : 0 } }; }
		const s = t - HOLD;
		if (s < 0) return { win: { x: mid + d * gap * 0.8, frame: 'ouch', sx: 0.74, sy: 1.1 }, lose: { x: mid - d * gap * 0.8, frame: 'ouch', sx: 0.74, sy: 1.1 } };
		const push = clamp(s / 0.14), u = clamp((s - 0.1) / 0.4);
		return { win: { x: mix(mid + d * gap * 0.8 - d * 0.03 * ease.out(push), W.x, ease.io(clamp((s - 0.3) / 0.3))), frame: s < 0.2 ? 'hit' : flick(t, 'win1', 'win3', 6) }, lose: s < 0.1 ? { x: mid - d * gap * (0.8 + 0.5 * push), frame: 'shock', rot: -d * 0.2 * push } : { x: mix(mid - d * gap * 1.3, L.x, ease.out(u)), Y: L.h * 0.3 * ease.hop(u), rot: -d * TAU * ease.out(u), pivot: 0.45, frame: u < 1 ? 'air' : flick(t, 'dizzy1', 'dizzy2', 6) } };
	},
};
function laughing(t, L, d) { // it shakes, it giggles, it lies on its back
	const s = t - HOLD;
	if (s < 0) return { frame: 'shock', Y: L.h * 0.05, sy: 1.08, sx: 0.95 };
	if (s < 0.2) return { frame: flick(t, 'giggle', 'win2', 11), rot: Math.sin(s * 62) * 0.07, sy: 1 + Math.sin(s * 50) * 0.04 };
	return { frame: flick(t, 'laugh1', 'laugh2', 8), rot: Math.sin(s * 14) * 0.08, Y: L.h * 0.03 * Math.abs(Math.sin(s * 18)), pivot: 0.3 };
}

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

// ── Painting ──
const GRADE = [null, null, '#fff0dc', '#ffe3c8', '#b9b6ff'];
function round(c, x, y, w, h, r) { c.beginPath(); c.roundRect(x, y, w, h, Math.max(0, r)); }

function sprite(c, line, size, name, x, y, height, dir = 1, o = {}) { // feet at x, y; height in pixels
	const f = frame(line, size, name);
	if (!f || !f.entry.ready) return false;
	const s = height / f.tall, sx = (o.sx ?? 1) * s, sy = (o.sy ?? 1) * s;
	c.save();
	c.translate(x, y);
	if (o.rot) { const p = height * (o.pivot ?? 0); c.translate(0, -p); c.rotate(o.rot); c.translate(0, p); }
	c.scale(sx * dir, sy);
	c.drawImage(f.entry.image, f.x, f.y, f.w, f.h, -f.ax, -f.ay, f.w, f.h);
	c.restore();
	return true;
}
const shades = new Map();
function silhouette(line, size, colour, px) { // the shape of a body in one colour
	const key = `${line}${size}${colour}${Math.round(px / 8)}`;
	if (shades.has(key)) return shades.get(key);
	const f = frame(line, size, 'stand');
	if (!f || !f.entry.ready) return null;
	const s = Math.min(px / f.w, px / f.h) * canvas.ratio, c = made(Math.max(1, Math.ceil(f.w * s)), Math.max(1, Math.ceil(f.h * s)), (q, w, h) => { q.drawImage(f.entry.image, f.x, f.y, f.w, f.h, 0, 0, w, h); if (colour) { q.globalCompositeOperation = 'source-in'; q.fillStyle = colour; q.fillRect(0, 0, w, h); } });
	shades.set(key, c);
	return c;
}

function plate(level, zoom, alpha) {
	const e = Pics.get(`meadow_${level + 1}${HOUR[G.index]}`);
	if (!e.ready) return;
	const w0 = e.w, h0 = e.h, ph = Math.max(1.35 * H, (W * 1.06 * h0) / w0) * zoom, pw = (ph * w0) / h0;
	g.globalAlpha = alpha;
	g.drawImage(e.image, W / 2 - pw / 2 + (0.45 - (G.me.x + G.foe.x) / 2) * W * 0.05, G.cam.hy * H - ph * 0.63, pw, ph);
	g.globalAlpha = 1;
}
const FRONT = [[[1, 0.02, 0.44, -0.1], [5, 0.12, 0.17, 0], [1, 0.93, 0.4, -0.08]], [[1, 0.02, 0.22, -0.04], [5, 0.075, 0.08, 0], [1, 0.95, 0.2, -0.03]], [[1, 0.03, 0.1, -0.01], [1, 0.94, 0.1, -0.01]], [[4, -0.01, 0.34, -0.2], [4, 0.08, 0.26, -0.18], [4, 0.99, 0.36, -0.2]]]; // picture, place, height, how deep it stands below the edge
const LIGHT = [null, null, '#ffc79a', '#ffc79a', '#6a6fd2'], plants = new Map();
function plant(i, e) { // the same plant in the light of this hour
	const c = LIGHT[G.index], key = `${i}${c}`;
	if (!c) return e.image;
	if (!plants.has(key)) plants.set(key, made(e.w, e.h, (q, w, h) => { q.drawImage(e.image, 0, 0); q.globalCompositeOperation = 'multiply'; q.fillStyle = c; q.fillRect(0, 0, w, h); q.globalCompositeOperation = 'destination-in'; q.drawImage(e.image, 0, 0); }));
	return plants.get(key);
}
function front(level, alpha, zoom) { // blades before the eye of a kitten, tree tops before the eye of a hill
	g.globalAlpha = alpha;
	for (const [i, x, h, sink] of FRONT[level]) {
		const e = Pics.get(`prop_${i}`); if (!e.ready || (i === 5 && (G.fight.def.bolt || G.fight.def.think))) continue; // the bolt button has that corner, or somebody who thinks
		const ph = h * H * zoom, pw = (ph * e.w) / e.h;
		g.save(); g.translate(x * W + (x - 0.5) * (zoom - 1) * W, H * (1 + Math.abs(sink) * 0.9)); g.transform(1, 0, Math.sin(now * 1.7 + x * 9) * 0.045, 1, 0, 0); g.drawImage(plant(i, e), -pw / 2, -ph, pw, ph); g.restore();
	}
	g.globalAlpha = 1;
}

const HUG = { leap: 0.5, roll: 1.25 };
function hugging(b) { // the small one flies at the big one's neck, they roll over the meadow and come to rest side by side
	const t = now - G.hug.t0, mine = b === G.me, px = Math.exp(b.lk) * H / U, r = b.h * 0.27, side = mine ? 1 : -1, out = { act: true, lk: b.lk, Y: 0, rot: 0, sx: 1, sy: 1, dx: 0, pivot: 0.45, frame: 'win2' };
	const c0 = 0.7 - r * px, happy = Math.floor(now * 6 + (mine ? 1 : 0)) % 2 ? 'win2' : 'giggle';
	if (t < HUG.leap) { const u = clamp(t / HUG.leap); return Object.assign(out, mine ? { x: 0.7, frame: u < 0.5 ? 'shock' : 'win3', back: true } : { x: mix(b.x, c0 - r * px, ease.io(u)), Y: b.h * 0.65 * ease.hop(u), rot: 0.25 * Math.sin(u * Math.PI), frame: 'air' }); }
	const u = clamp((t - HUG.leap) / HUG.roll), a = TAU * 2 * ease.out(u), c = mix(c0, 0.5, ease.out(u)), ang = (mine ? 0 : Math.PI) + a, live = Math.min(1, u * 8) * (u < 1 ? clamp((1 - u) * 6) : 0);
	if (u < 1) return Object.assign(out, { x: c + Math.cos(ang) * r * px, Y: r * live * (1 + Math.sin(ang)) * 0.9, rot: -a, back: Math.sin(ang) > 0 });
	const s = t - HUG.leap - HUG.roll; return Object.assign(out, { x: 0.5 + side * r * px, rot: -side * 0.13 * ease.out(clamp(s / 0.2)) + Math.sin(now * 5 + side) * 0.02, pivot: 0, Y: b.h * 0.05 * Math.abs(Math.sin(now * 7 + side)), frame: happy });
}
function pose(b) { // what the clash says, else how it stands about
	if (G.hug && now > G.hug.t0) return hugging(b);
	const s = G.show, free = s && (b === G.me ? s.meFree : s.foeFree), h = home(), seat = (o) => ({ x: o.x, lk: o.lk, h: o.h, size: o.size, px: H / U });
	const base = { x: b.x, lk: b.lk, Y: 0, rot: 0, sx: 1, sy: 1, dx: 0, frame: null };
	const beatNow = G.beat, t = beatNow && G.mode === 'beat' && !beatNow.closed && beatNow.T < Infinity ? now - beatNow.start - beatNow.T : null;
	if (s && !free && now < s.end) {
		let k = now - s.start; // the picture is held on the hit by the clashes themselves (HOLD)
		if (k >= -WIND) return Object.assign(base, Clash[s.kind](k, seat(s.win), seat(s.lose), Math.sign(s.win.x - s.lose.x) || 1)[b === s.win ? 'win' : 'lose'], { act: true });
	}
	if (s && !free && now >= s.end && !b.mood) b.mood = b === s.win ? null : s.kind === 'under' || s.kind === 'ear' ? 'laugh' : 'dizzy';
	if (t !== null && t > -WIND && !G.foe.hidden) { // the run-up, as it will most likely go
		const a = beatNow.answer, f = beatNow.p.final.body;
		const res = a === null ? 0 : a === f ? (beatNow.T - beatNow.tapAt <= beatNow.p.tap ? 1 : -1) : WINS[a][f];
		if (res && G.foe.size === f) { const w = res > 0 ? G.me : G.foe, l = other(w); return Object.assign(base, Clash[kindOf(w.size, l.size, G.fight.beat + 1)](t, seat(w), seat(l), Math.sign(w.x - l.x) || 1)[b === w ? 'win' : 'lose'], { act: true }); }
	}
	return base;
}
function lights(b, p, back) { // golden lights around the body: as many as it costs
	const n = COST[b.size], S = b.h * Math.exp(p.lk) * H, x = X(p.x + p.dx), y = feet(p.lk, b.h * 0.46 + p.Y), u = b.lights;
	for (let i = 0; i < n; i++) {
		const a = (i / n) * TAU + now * 1.5, z = Math.sin(a);
		if (z < 0 !== back) continue;
		const r = S * mix(1.1, 0.56, u), s = clamp(S * 0.1, H * 0.035, H * 0.075) * (1 + z * 0.22);
		g.drawImage(Art.light, x + Math.cos(a) * r - s, y + z * r * 0.24 - Math.sin(now * 2 + i * 2) * S * 0.05 - s, s * 2, s * 2);
	}
}
function person(b) {
	const p = pose(b);
	if (p.hide || b.hidden) return;
	const q = G.beat ? (((now - G.beat.start) / G.beat.q) % 1 + 1) % 1 : (now / 0.62) % 1, dip = p.act ? 0 : 0.035 * Math.exp(-q * 7), breath = p.act ? 0 : Math.sin(now * 2.6 + b.seed) * 0.012;
	const S = b.h * Math.exp(p.lk) * H, x = X(p.x + (p.dx || 0)), y = feet(p.lk, p.Y || 0), ground = feet(p.lk, 0);
	const sq = b.squash, sy = (p.sy ?? 1) * (1 - dip + breath) * (1 + sq * 0.5), sx = (p.sx ?? 1) * (1 + dip * 0.7 - breath) * (1 - sq * 0.35);
	const name = now < b.until && !(p.act && G.show && now > G.show.start) ? b.frame : p.act ? p.frame || 'stand' : b.idle(now);
	const air = clamp(1 - (p.Y || 0) / (b.h * 1.4), 0.25, 1);
	g.globalAlpha = 0.34 * air; g.fillStyle = '#0d3b1c'; g.beginPath(); g.ellipse(x, ground, S * 0.42 * (p.sx ?? 1) * (0.6 + air * 0.4), S * 0.075 * (0.6 + air * 0.4) + 2, 0, 0, TAU); g.fill(); g.globalAlpha = 1;
	const shake = b.charged > now ? Math.sin(now * 95) * S * 0.012 : 0;
	return { p, S, x, y, draw() {
		sprite(g, b.line, b.size, name, x + shake, y, S, b.dir, { rot: p.rot || 0, pivot: p.pivot, sx, sy });
		if (b.charged > now) { g.strokeStyle = '#5ff0ff'; g.lineWidth = Math.max(2, H * 0.006); g.lineJoin = 'round'; for (let k = 0; k < 3; k++) { g.beginPath(); for (let i = 0; i <= 9; i++) { const a = now * 7 + k * 2.1 + i * 0.22, r = S * (0.5 + 0.08 * Math.sin(i * 41 + Math.floor(now * 24) * 7 + k)); g.lineTo(x + Math.cos(a) * r * 0.9, y - S * 0.45 + Math.sin(a) * r * 0.75); } g.stroke(); } }
	} };
}
function dizzyStars(b, count, d) { // what it has caught, around its head
	if (!count || !d || b.hidden) return;
	const top = clamp(d.y - d.S * 0.92, H * 0.075, H * 0.95), r = clamp(d.S * 0.3, H * 0.06, H * 0.17), s = clamp(d.S * 0.09, H * 0.026, H * 0.042);
	for (let i = 0; i < count; i++) { const a = now * 3.1 + (i / count) * TAU, z = Math.sin(a), q = s * (1 + z * 0.25); g.drawImage(Art.star, d.x + Math.cos(a) * r - q, top + z * r * 0.28 - q, q * 2, q * 2); }
}

function world() {
	const { cam, me, foe } = G, pl = G.plate, u = ease.io(pl.u), down = pl.now < pl.old;
	const sh = cam.shake * H, ox = Math.sin(now * 71) * sh, oy = Math.cos(now * 83) * sh, fx = X((me.x + foe.x) / 2), fy = cam.hy * H;
	g.save();
	g.translate(fx + ox, fy + oy); g.rotate(cam.roll * 0.05); g.scale(cam.zoom, cam.zoom); g.translate(-fx, -fy);
	if (pl.u < 1) { plate(pl.old, down ? 1 + 0.5 * u : 1 - 0.0 * u, 1); plate(pl.now, down ? mix(1.0, 1, u) : 1 + 0.45 * (1 - u), u); } else plate(pl.now, 1, 1);
	const b = G.beat, live = G.mode === 'beat' && b && b.open && !b.closed;
	// two rings on the ground: when they meet, it happens
	if (live && b.T < Infinity) {
		const t = clamp((now - b.start) / b.T), lk = Math.min(me.lk, foe.lk), x = X((home().me.x + home().foe.x) / 2), y = H * 0.9, r = mix(H * 0.42, H * 0.07, t), hot = b.T - (now - b.start) < 0.32;
		g.lineWidth = H * 0.012; g.strokeStyle = 'rgba(43,26,74,.55)'; g.beginPath(); g.ellipse(x, y, H * 0.07, H * 0.02, 0, 0, TAU); g.stroke();
		g.lineWidth = H * (hot ? 0.017 : 0.011); g.strokeStyle = hot ? '#5ff0ff' : GOLD; g.beginPath(); g.ellipse(x, y, r, r * 0.29, 0, 0, TAU); g.stroke();
	}
	Bits.draw(g, true);
	const s = G.show;
	if (s && s.hit && now < s.start + 0.2) { // the held picture: the burst stands behind the two, so that their faces show
		const v = (now - s.start) / 0.2, r = H * (0.27 + 0.06 * Math.max(s.win.size, s.lose.size)) * (0.75 + 0.4 * ease.out(v)) * (s.kind === 'ear' ? 0.6 : 1); g.save(); g.globalAlpha = 1 - ease.in(v); g.translate(...s.at); g.rotate(G.turn); g.drawImage(Art.burst, -r, -r, r * 2, r * 2); g.restore(); g.globalAlpha = 1;
	}
	const list = [me, foe].map((o) => ({ o, d: person(o) })).filter((e) => e.d);
	list.sort((a, c) => (c.d.p.back ? 1 : 0) - (a.d.p.back ? 1 : 0) || a.d.p.lk - c.d.p.lk);
	for (const e of list) { lights(e.o, e.d.p, true); e.d.draw(); lights(e.o, e.d.p, false); }
	const tint = GRADE[G.index];
	if (tint) { g.globalCompositeOperation = 'multiply'; g.fillStyle = tint; g.fillRect(-W, -H, W * 3, H * 3); g.globalCompositeOperation = 'source-over'; if (G.index === 4) for (const e of list) { lights(e.o, e.d.p, false); } }
	for (const e of list) dizzyStars(e.o, e.o === me ? G.stars.me : G.stars.foe, e.d);
	if (G.cloud && foe.hidden) { // only the voice and the lights tell who is in there
		const S = H * 0.62, x = X(0.27), y = H * 0.62, n = COST[foe.size], grow = ease.back(clamp((now - G.cloud.t0) / 0.25));
		for (let i = 0; i < 5; i++) { const a = i * 1.26 + now * 0.5, s = S * 0.42 * grow; g.drawImage(Art.fog, x + Math.cos(a) * S * 0.2 - s, y + Math.sin(a) * S * 0.13 - s, s * 2, s * 2); }
		for (let i = 0; i < n; i++) { const a = (i / n) * TAU + now * 1.3, s = H * 0.055; g.globalAlpha = 0.55 + 0.45 * Math.sin(now * 6 + i); g.drawImage(Art.light, x + Math.cos(a) * S * 0.25 - s, y + Math.sin(a) * S * 0.16 - s, s * 2, s * 2); g.globalAlpha = 1; }
	}
	if (G.comet && now > G.comet.t0) { const v = clamp((now - G.comet.t0) / (G.comet.t1 - G.comet.t0)), h = home(), tx = X((h.me.x + h.foe.x) / 2), x = mix(U * 0.86, tx, v * v), y = mix(-H * 0.08, H * 0.62, v * v), r = H * mix(0.035, 0.1, v); for (let i = 9; i > 0; i--) { const w = Math.max(0, v - i * 0.022); g.globalAlpha = 0.5 * (1 - i / 10); const q = r * (1 - i * 0.07); g.drawImage(Art.comet, mix(U * 0.86, tx, w * w) - q, mix(-H * 0.08, H * 0.62, w * w) - q, q * 2, q * 2); } g.globalAlpha = 1; g.save(); g.translate(x, y); g.rotate(now * 9); g.drawImage(Art.comet, -r, -r, r * 2, r * 2); g.restore(); }
	Bits.draw(g, false);
	for (const l of G.flights) { if (now < l.t0) continue; const v = ease.io(clamp((now - l.t0) / l.d)), [x0, y0] = headOf(l.from), [x1, y1] = headOf(l.to), s = H * 0.05; for (let i = 0; i < 4; i++) { const w = Math.max(0, v - i * 0.05), q = s * (1 - i * 0.2); g.globalAlpha = 1 - i * 0.24; g.drawImage(Art.light, mix(x0, x1, w) - q, mix(clamp(y0, 0, H), clamp(y1, 0, H), w) + Math.sin(w * Math.PI) * l.side * H * 0.6 - q, q * 2, q * 2); } g.globalAlpha = 1; }
	// friends at the edge
	G.friends.forEach((line, i) => { const jump = G.friendHop && now - G.friendHop < 0.9 && i === G.friends.length - 1 ? (now - G.friendHop) / 0.9 : 0, x = mix(U * (0.40 + i * 0.062), X(me.x), Math.sin(jump * Math.PI)), happy = G.stars.foeAt > now - 0.8 || jump || /choice|sit|gift/.test(G.mode); sprite(g, line, 0, happy ? ['win2', 'win3'][Math.floor(now * 6 + i) % 2] : 'stand', x, H * 0.985 - (happy ? Math.abs(Math.sin(now * 9 + i)) * H * 0.03 : 0) - ease.hop(jump) * H * 0.3, H * 0.115, i % 2 ? -1 : 1); });
	if (pl.u < 1) { front(pl.old, 1 - u, down ? 1 + 0.7 * u : 1); front(pl.now, u, down ? 1 : 1.7 - 0.7 * u); } else front(pl.now, 1, 1);
	g.restore();
}

// ── What lies over the picture ──
const hit = (x, y, w, h, fn) => G.hits.push({ x, y, w, h, fn });
function ladder() {
	const f = G.fight, b = G.beat, live = G.mode === 'beat' && b && !b.closed, open = live && b.open, { x, s, gap } = rung(0);
	for (let i = 0; i < 4; i++) {
		const y = H - (s + gap) * (i + 1), able = i <= f.max, can = able && f.can(i), chosen = live && b.answer === i, here = !chosen && !can && able, hint = open && b.answer === null && b.p.hint === i;
		const press = clamp(1 - (now - G.slot[i]) / 0.18), no = clamp(1 - (now - G.nope[i]) / 0.25), lift = chosen ? 0 : can && open ? H * 0.012 : 0, hop = hint ? Math.abs(Math.sin(now * 5)) * H * 0.018 : 0;
		const px = x + Math.sin(now * 60) * no * 5 - (hint ? hop : 0), py = y + press * 3 - lift * 0.4, r = s * 0.24;
		g.globalAlpha = open || chosen || G.mode !== 'beat' ? 1 : 0.86;
		round(g, px, py + H * 0.011, s, s, r); g.fillStyle = INK; g.fill();
		round(g, px, py, s, s, r); g.fillStyle = chosen ? GOLD : !able ? '#54457d' : here ? '#c79bff' : open ? PAPER : '#e4d3ae'; g.fill(); g.lineWidth = Math.max(2.5, s * 0.045); g.strokeStyle = hint ? '#ff4d7e' : INK; g.stroke();
		if (hint) { round(g, px - 5, py - 5, s + 10, s + 10, r + 5); g.lineWidth = 4 + 2 * Math.sin(now * 10); g.strokeStyle = '#ff4d7e'; g.stroke(); }
		const part = [0.5, 0.64, 0.78, 0.9][i] * s, shape = silhouette(MAMA, i, chosen || here ? '' : able ? INK : '#3a2d60', part);
		if (shape) { const w = shape.width / canvas.ratio, h = shape.height / canvas.ratio; g.save(); if (here) g.globalAlpha = 0.75; g.translate(px + s / 2, py + s * 0.93); g.scale(-(1 + press * 0.12), 1 + press * 0.2); g.drawImage(shape, -w / 2, -h, w, h); g.restore(); }
		if (!able) for (let k = 0; k < COST[i]; k++) { const lit = k < f.lights, a = COST[i] === 8 ? k % 4 : k, row = COST[i] === 8 ? Math.floor(k / 4) : 0, cols = COST[i] === 8 ? 4 : COST[i]; g.beginPath(); g.arc(px + s / 2 + (a - (cols - 1) / 2) * s * 0.17, py + s * (0.14 + row * 0.15), s * 0.055, 0, TAU); g.fillStyle = lit ? GOLD : '#2f2350'; g.fill(); }
		if (!touch) { g.globalAlpha = 0.85; g.fillStyle = able && !here ? INK : PAPER; g.font = `900 ${Math.round(s * 0.17)}px "Trebuchet MS", sans-serif`; g.textAlign = 'left'; g.textBaseline = 'top'; if (able) g.fillText(i + 1, px + s * 0.09, py + s * 0.08); }
		g.globalAlpha = 1;
		if (i === f.fav && G.wish) { // how it would love to be beaten
			const [hx, hy] = favSpot(), miss = clamp(1 - (now - G.missed) / 0.9), q = G.beat && G.beat.T < Infinity ? (((now - G.beat.start) / G.beat.q) % 1 + 1) % 1 : (now / 0.6) % 1, r = s * 0.25 * (1 + 0.22 * Math.exp(-q * 5) + 0.7 * clamp(1 - (now - G.wish) / 0.3) + miss * 0.3);
			g.save(); g.translate(hx + Math.sin(now * 55) * miss * s * 0.07, hy); g.drawImage(Art.heart, -r, -r, r * 2, r * 2); g.restore();
		}
		if (G.mode === 'beat') hit(x - s * 0.35, y - gap / 2, s * 1.5 + 20, s + gap, () => choose(i));
	}
	slots(x - s * 0.02, H - (s + gap) * 4 - H * 0.03, s * 0.34, 3, G.stars.me, G.stars.meAt, s);
	if (f.def.bolt) {
		const r = Math.min(H * 0.095, 62), bx = r + H * 0.035, by = H - r - H * 0.035, full = f.charge >= Rules.READY, on = full && open, no = clamp(1 - (now - G.press) / 0.25);
		g.beginPath(); g.arc(bx + Math.sin(now * 60) * no * 5, by + H * 0.01, r, 0, TAU); g.fillStyle = INK; g.fill();
		g.beginPath(); g.arc(bx + Math.sin(now * 60) * no * 5, by - (on ? 2 + Math.sin(now * 8) * 2 : 0), r, 0, TAU); g.fillStyle = full ? '#7a3df0' : '#54457d'; g.fill(); g.lineWidth = 3; g.strokeStyle = INK; g.stroke();
		for (let i = 0, n = Rules.READY; i < n; i++) { g.beginPath(); g.arc(bx, by - (on ? 2 : 0), r * 0.84, -Math.PI / 2 + (i / n) * TAU + 0.12, -Math.PI / 2 + ((i + 1) / n) * TAU - 0.12); g.lineWidth = r * 0.14; g.strokeStyle = i < f.charge ? '#5ff0ff' : '#2f2350'; g.stroke(); }
		const q = r * (full ? 0.66 + 0.05 * Math.sin(now * 8) : 0.52); g.globalAlpha = full ? 1 : 0.5; g.drawImage(Art.bolt, bx - q, by - q, q * 2, q * 2); g.globalAlpha = 1;
		hit(0, by - r * 1.3, bx + r * 1.4, r * 2.8, strike);
	}
}
function slots(x, y, size, n, full, at, wide, hole = 'rgba(43,26,74,.55)') { // small holes that fill with stars
	const bounce = clamp(1 - (now - at) / 0.4), step = wide ? wide / n : size;
	for (let i = 0; i < n; i++) { const r = size * 0.42 * (i === full - 1 ? 1 + bounce * 0.9 : 1), cx = x + step * (i + 0.5); if (i < full) g.drawImage(Art.star, cx - r * 1.25, y - r * 1.25, r * 2.5, r * 2.5); else { starPath(g, cx, y, r * 0.95); g.lineJoin = 'round'; g.fillStyle = hole; g.fill(); } }
}
function theirs() { // which bodies it still has, small, in its own corner
	const f = G.fight, { x, y, s, w: wide, h: high } = tag();
	round(g, x, y, s * 4.35, s * 1.85, s * 0.4); g.fillStyle = 'rgba(43,26,74,.82)'; g.fill();
	for (let i = 0; i < 4; i++) {
		const here = !G.foe.hidden && i === G.foe.size, shape = silhouette(f.line, i, i > f.pool ? '#54457d' : here ? '' : PAPER, [0.5, 0.64, 0.78, 0.92][i] * s);
		if (here) { round(g, x + s * (0.12 + i * 1.03), y + s * 0.1, s * 1.02, s * 1.08, s * 0.26); g.fillStyle = GOLD; g.fill(); }
		if (shape) { const w = shape.width / canvas.ratio, h = shape.height / canvas.ratio; g.globalAlpha = i > f.pool ? 0.6 : 1; g.drawImage(shape, x + s * (0.63 + i * 1.03) - w / 2, y + s * 1.12 - h, w, h); g.globalAlpha = 1; }
	}
	const n = f.need(); slots(x + s * 0.15, y + s * 1.52, s * 0.55, n, Math.min(n, G.stars.foe), G.stars.foeAt, 0, '#8672b8');
	if (!G.hearts.n) return;
	round(g, x, y + high + s * 0.12, s * (0.25 + 0.85 * G.hearts.n), s * 0.82, s * 0.36); g.fillStyle = 'rgba(43,26,74,.82)'; g.fill();
	for (let i = 0; i < G.hearts.n; i++) { // full: it got its wish. grey and broken off: somebody else's way. a light hole: still to be had
		const h = G.hearts.at[i], [cx, cy] = heartSpot(i), age = h ? now - h.t : -1, shiver = h && !h.got ? clamp(1 - age / 0.9) : 0;
		if (h?.got && age >= 0) { const r = s * 0.42 * (1 + 0.9 * clamp(1 - age / 0.4) + 0.06 * Math.sin(now * 5 + i)); g.drawImage(Art.heart, cx - r, cy - r, r * 2, r * 2); continue; }
		g.save(); g.translate(cx + Math.sin(now * 60) * shiver * s * 0.12, cy); g.scale(1 + shiver * 0.5, 1 + shiver * 0.5); heartPath(g, 0, 0, s * 0.27); g.lineWidth = s * 0.07; g.lineJoin = 'round'; g.strokeStyle = shiver ? '#ff8fb0' : h && !h.got ? '#5b4c86' : '#ffb3c8'; if (!(h && !h.got)) { g.fillStyle = 'rgba(255,143,176,.22)'; g.fill(); } g.stroke(); g.restore();
	}
}
function thinker() { // the mushroom knows its habit: it thinks of the body that comes after this one
	const f = G.fight, e = Pics.get('prop_5'), mh = H * 0.15, mx = H * 0.1; if (!f.def.think || !e.ready) return;
	if (!G.thought) return;
	const { v } = G.thought;
	const u = clamp((now - G.thought.t) / 0.22), nod = Math.sin(now * 3) * 0.03, w = (mh * e.w) / e.h;
	g.save(); g.translate(mx, H * 0.995); g.rotate(nod); g.scale(1, 1 + 0.08 * Math.sin(u * Math.PI)); g.drawImage(plant(5, e), -w / 2, -mh, w, mh); g.restore();
	if (v < 0) return;
	const r = Math.max(26, H * 0.09) * ease.back(clamp(u, 0.05)), cy = H * 0.8 - Math.max(26, H * 0.09) + Math.sin(now * 2) * H * 0.004, cx = mx + H * 0.012;
	for (const [dx, dy, q] of [[-0.012, 0.835, 0.011], [0, 0.812, 0.016]]) { g.beginPath(); g.arc(mx + dx * H, dy * H, q * H, 0, TAU); g.fillStyle = '#fff'; g.fill(); g.lineWidth = 2; g.strokeStyle = INK; g.stroke(); }
	g.beginPath(); g.arc(cx, cy, r, 0, TAU); g.fillStyle = '#fff'; g.fill(); g.lineWidth = Math.max(2, H * 0.005); g.strokeStyle = INK; g.stroke();
	const shape = silhouette(f.line, v, '', Math.max(26, H * 0.09) * [0.85, 1.1, 1.35, 1.5][v]); if (shape) { const w = (shape.width / canvas.ratio) * clamp(u, 0.05), h = (shape.height / canvas.ratio) * clamp(u, 0.05); g.drawImage(shape, cx - w / 2, cy + r * 0.72 - h, w, h); }
}
function hearts() { // on their way
	for (const l of G.glides) { const u = ease.io(clamp((now - l.t0) / l.d)), [x1, y1] = l.to(), r = H * (0.045 + 0.02 * Math.sin(u * Math.PI)); g.drawImage(Art.heart, mix(l.from[0], x1, u) - r, mix(clamp(l.from[1], H * 0.05, H * 0.9), y1, u) - Math.sin(u * Math.PI) * H * 0.16 - r, r * 2, r * 2); }
}
function big(x, y, r, colour, fn, draw) { // one round button in the middle
	const p = 1 + 0.04 * Math.sin(now * 5);
	g.beginPath(); g.arc(x, y + r * 0.13, r * p, 0, TAU); g.fillStyle = INK; g.fill();
	g.beginPath(); g.arc(x, y, r * p, 0, TAU); g.fillStyle = colour; g.fill(); g.lineWidth = r * 0.09; g.strokeStyle = INK; g.stroke();
	g.save(); g.translate(x, y); g.scale(p, p); draw(r); g.restore();
	hit(x - r * 1.3, y - r * 1.3, r * 2.6, r * 2.6, fn);
}
const FACES = ['budling', 'inklet', 'boolet', 'yetikit', 'gravitoad'];
function faces(y, r) { // the five fights
	const done = Log.done, free = query.has('all') ? 9 : FIGHTS.findIndex((f) => !done[f.id]);
	FIGHTS.forEach((f, i) => {
		const x = U * 0.5 + (i - 2) * r * 2.5, ok = free < 0 || i <= free, here = i === G.index;
		g.beginPath(); g.arc(x, y + r * 0.12, r, 0, TAU); g.fillStyle = INK; g.fill();
		g.save(); g.beginPath(); g.arc(x, y, r, 0, TAU); g.fillStyle = here ? GOLD : ok ? '#7ddb5a' : '#54457d'; g.fill(); g.clip();
		const shape = silhouette(FACES[i], 0, ok ? '' : '#3a2d60', r * 1.9); if (shape) { const w = shape.width / canvas.ratio, h = shape.height / canvas.ratio; g.drawImage(shape, x - w / 2, y - h * 0.5, w, h); }
		g.restore(); g.beginPath(); g.arc(x, y, r, 0, TAU); g.lineWidth = r * 0.12; g.strokeStyle = INK; g.stroke();
		if (done[f.id]) g.drawImage(Art.star, x + r * 0.3, y + r * 0.2, r * 0.9, r * 0.9);
		if (ok) hit(x - r * 1.2, y - r * 1.2, r * 2.4, r * 2.4, () => open(i));
	});
}
function card(x, y, w, h, hue, fn, draw) {
	const lift = Math.sin(now * 3 + x) * h * 0.008, r = h * 0.1;
	round(g, x, y + h * 0.035, w, h, r); g.fillStyle = INK; g.fill();
	round(g, x, y + lift, w, h, r); g.fillStyle = hue; g.fill();
	g.save(); g.clip(); draw(x, y + lift, w, h); g.restore();
	round(g, x, y + lift, w, h, r); g.lineWidth = h * 0.022; g.strokeStyle = INK; g.stroke();
	hit(x - 6, y - 6, w + 12, h + 12, fn);
}
function choice() { // keep its Big, or give it back
	const u = ease.back(clamp((now - G.at) / 0.3)), h = H * 0.62 * u, w = Math.min(U * 0.44, h * 1.12), y = H * 0.5 - h / 2 + H * 0.02, pool = G.fight.def.pool, line = G.foe.line;
	g.globalAlpha = 0.45 * clamp(u); g.fillStyle = INK; g.fillRect(0, 0, W, H); g.globalAlpha = 1;
	const hill = (x0, y0, cw, ch, c) => { g.fillStyle = c; g.beginPath(); g.ellipse(x0 + cw * 0.5, y0 + ch * 1.12, cw * 0.95, ch * 0.42, 0, 0, TAU); g.fill(); }, ring = (cx, cy, rx, n, s) => { for (let i = 0; i < n; i++) { const a = (i / n) * TAU + now * 1.4; g.drawImage(Art.light, cx + Math.cos(a) * rx - s, cy + Math.sin(a) * rx * 0.3 - s, s * 2, s * 2); } };
	card(W / 2 - w - H * 0.03, y, w, h, '#ffb52e', () => decide(false), (x0, y0, cw, ch) => { hill(x0, y0, cw, ch, '#e8860f'); sprite(g, MAMA, Math.max(1, top(G.fight.lights)), Math.floor(now * 4) % 2 ? 'win2' : 'win3', x0 + cw * 0.6, y0 + ch * 0.93, ch * 0.74, -1); ring(x0 + cw * 0.6, y0 + ch * 0.55, cw * 0.36, Math.min(8, Math.max(2, COST[pool])), ch * 0.075); sprite(g, line, 0, 'sneak', x0 + cw * 0.17, y0 + ch * 0.94, ch * 0.2, 1); });
	card(W / 2 + H * 0.03, y, w, h, '#ff8fb0', () => decide(true), (x0, y0, cw, ch) => { hill(x0, y0, cw, ch, '#e2527f'); sprite(g, line, pool, Math.floor(now * 4) % 2 ? 'win2' : 'blink', x0 + cw * 0.4, y0 + ch * 0.93, ch * 0.72, 1); ring(x0 + cw * 0.4, y0 + ch * 0.55, cw * 0.34, Math.max(1, COST[pool]), ch * 0.06); sprite(g, MAMA, 0, 'win3', x0 + cw * 0.83, y0 + ch * 0.94, ch * 0.25, -1); const r = ch * (0.13 + 0.015 * Math.sin(now * 6)); g.drawImage(Art.heart, x0 + cw * 0.78 - r, y0 + ch * 0.42 - r, r * 2, r * 2); });
}
function over() {
	G.hits.length = 0;
	if (G.mode === 'title') {
		if (query.has('all') || Object.keys(Log.done).length) faces(H - clamp(H * 0.085, 32, 62), clamp(H * 0.055, 20, 40));
		big(U * 0.54, H * 0.5, clamp(H * 0.12, 44, 96), GOLD, () => open(G.index), (r) => { g.beginPath(); g.moveTo(-r * 0.3, -r * 0.46); g.lineTo(r * 0.52, 0); g.lineTo(-r * 0.3, r * 0.46); g.closePath(); g.lineJoin = 'round'; g.lineWidth = r * 0.24; g.strokeStyle = INK; g.stroke(); g.fillStyle = INK; g.fill(); });
		return;
	}
	if (G.mode === 'choice') { choice(); return; }
	if (G.mode === 'gift') return;
	theirs(); ladder(); thinker(); hearts();
	if (G.fight.def.endless) { // how many it has beaten, and how many hearts it got: side by side
		const s = H * 0.085, t = tag(), x = Math.max(U * 0.42, t.x + t.w + s * 0.6), f = G.fight; g.font = `900 ${Math.round(s * 0.62)}px "Trebuchet MS", sans-serif`; g.textAlign = 'left'; g.textBaseline = 'middle'; g.lineJoin = 'round';
		const num = (v, nx) => { g.lineWidth = s * 0.16; g.strokeStyle = INK; g.strokeText(`${v}`, nx, H * 0.075); g.fillStyle = PAPER; g.fillText(`${v}`, nx, H * 0.075); };
		sprite(g, Rules.ENDLESS[Math.max(0, f.foes - 1) % Rules.ENDLESS.length].line, 0, f.foes ? 'win2' : 'stand', x, H * 0.115, s, 1); num(f.foes, x + s * 0.5); g.drawImage(Art.heart, x + s * 1.75, H * 0.075 - s * 0.42, s * 0.84, s * 0.84); num(G.loved, x + s * 2.7);
	}
	if (G.mode === 'lost' && G.step >= 1) big(U * 0.5, H * (G.fight.def.endless ? 0.42 : 0.5), clamp(H * 0.12, 42, 92), '#7ddb3c', again, (r) => { g.lineWidth = r * 0.2; g.strokeStyle = INK; g.lineCap = 'round'; g.beginPath(); g.arc(0, 0, r * 0.45, -0.5, 4.3); g.stroke(); g.beginPath(); g.moveTo(r * 0.62, -r * 0.62); g.lineTo(r * 0.6, 0); g.lineTo(r * 0.08, -r * 0.3); g.closePath(); g.fillStyle = INK; g.fill(); });
}
function paint() {
	g.setTransform(canvas.ratio, 0, 0, canvas.ratio, 0, 0); g.imageSmoothingQuality = 'medium';
	if (!/beat|intro/.test(G.mode)) Pics.prime(g); // it takes some 40 ms: never while somebody has to tap
	world(); over();
}

// ── Page ── input, the corner for grown-ups, start
const Watch = { ms: [], worst: 0 };
function step(dt) { now += dt; seenReal = performance.now(); update(dt); } // tests move the time by hand (webring.held = true)
function tick() {
	requestAnimationFrame(tick); // first: an error in one picture must not stop the game
	if (window.webring.held) { seenReal = performance.now(); return; }
	const real = performance.now(), dt = Math.min(0.1, (real - seenReal) / 1000) * SPEED;
	seenReal = real; now += dt;
	if (G.mode !== 'load') { for (let left = dt; left > 0; left -= 0.034) update(Math.min(left, 0.034)); paint(); }
	const ms = performance.now() - real; Watch.ms.push(ms); if (Watch.ms.length > 600) Watch.ms.shift();
}
canvas.addEventListener('pointerdown', (e) => {
	touch = e.pointerType === 'touch'; Sound.wake(); G.woke = true;
	const x = e.clientX, y = e.clientY;
	for (let i = G.hits.length - 1; i >= 0; i--) { const h = G.hits[i]; if (x >= h.x && x <= h.x + h.w && y >= h.y && y <= h.y + h.h) { h.fn(); e.preventDefault(); return; } }
	if (G.mode === 'title') open(G.index); // anywhere: it starts
	else if (G.mode === 'lost' && G.step >= 1 && !G.fight.def.endless) again();
});
window.addEventListener('keydown', (e) => {
	if (e.repeat || e.ctrlKey || e.metaKey || e.altKey) return;
	Sound.wake(); G.woke = true;
	const n = ['1', '2', '3', '4'].indexOf(e.key), go = e.key === ' ' || e.key === 'Enter';
	if (n >= 0 && G.mode === 'beat') choose(n);
	else if ((go || e.key === '5' || e.key === 'b') && G.mode === 'beat') strike();
	else if (G.mode === 'title' && (go || n >= 0)) open(G.index);
	else if (G.mode === 'lost' && G.step >= 1 && (go || n >= 0)) again();
	else if (G.mode === 'choice') { if (n === 0 || e.key === 'ArrowLeft') decide(false); else if (n === 1 || e.key === 'ArrowRight') decide(true); }
	if (go) e.preventDefault();
});
window.addEventListener('contextmenu', (e) => e.preventDefault());

const panel = document.getElementById('panel'), askBox = document.getElementById('ask');
function ask(open) { askBox.hidden = !open; }
function feel(value) { Log.keep({ time: `${Date.now()}f`, kind: 'face', value, best: G.best }); for (const b of document.querySelectorAll('[data-face]')) b.classList.toggle('on', b.dataset.face === value); setTimeout(() => ask(false), 700); Sound.heart(); }
for (const b of document.querySelectorAll('[data-face]')) b.addEventListener('click', () => feel(b.dataset.face));
document.getElementById('help').addEventListener('click', () => { panel.hidden = false; rulePicture(); });
panel.addEventListener('click', (e) => { if (e.target === panel || e.target.id === 'shut') panel.hidden = true; });
document.getElementById('sound').addEventListener('click', (e) => { Sound.on = !Sound.on; e.currentTarget.classList.toggle('off', !Sound.on); });
document.getElementById('front').addEventListener('click', () => { panel.hidden = true; ask(false); title(); });

function rulePicture() { // big beats small, and the kitten tickles giants
	const c = document.getElementById('rule'), q = c.getContext('2d'), w = c.width, h = c.height, xs = [0.1, 0.29, 0.53, 0.82], tall = [0.15, 0.27, 0.42, 0.6], base = h * 0.7;
	q.clearRect(0, 0, w, h);
	q.fillStyle = '#7ddb5a'; q.beginPath(); q.ellipse(w / 2, h * 1.02, w * 0.75, h * 0.4, 0, 0, TAU); q.fill();
	xs.forEach((x, i) => { sprite(q, MAMA, i, i ? 'stand' : 'win3', w * x, base, h * tall[i], 1); for (let k = 0; k < COST[i]; k++) q.drawImage(Art.light, w * x + (k % 4 - (Math.min(4, COST[i]) - 1) / 2) * 26 - 15, h * 0.03 + Math.floor(k / 4) * 26, 30, 30); });
	const arrow = (a, b, dip, colour, width) => { const x0 = w * xs[a], x1 = w * xs[b], y = base + 14; q.lineWidth = width; q.strokeStyle = colour; q.lineCap = 'round'; q.beginPath(); q.moveTo(x0, y); q.quadraticCurveTo((x0 + x1) / 2, y + dip * 2, x1, y); q.stroke(); const s = Math.sign(x1 - x0), t = Math.atan2(-dip * 2, (x1 - x0) / 2); q.save(); q.translate(x1, y); q.rotate(t); q.beginPath(); q.moveTo(8, 0); q.lineTo(-20, -15); q.lineTo(-20, 15); q.closePath(); q.fillStyle = colour; q.fill(); q.restore(); };
	arrow(1, 0, 22, INK, 7); arrow(2, 1, 22, INK, 7); arrow(3, 2, 22, INK, 7); arrow(3, 1, 46, INK, 7);
	arrow(0, 2, 66, '#ff4d7e', 9); arrow(0, 3, 92, '#ff4d7e', 9);
}
function title() {
	const done = Log.done, next = FIGHTS.findIndex((f) => !done[f.id]);
	G.extra = 0; G.friends = []; enter(next < 0 ? 4 : next); G.mode = 'title'; G.vamp = 0; document.body.className = 'title';
}
window.webring = { G, Pics, step, paint, enter, begin, frame, Rules, Watch, choose, strike, decide, again, open, title, ask, exact, clock: () => now };
(async () => {
	Log.wake();
	const wanted = FIGHTS.findIndex((f) => f.id === query.get('fight')), done = Log.done, next = FIGHTS.findIndex((f) => !done[f.id]), index = wanted >= 0 ? wanted : next < 0 ? 4 : next;
	enter(index); // asks for its pictures at once
	const first = [Pics.meadows(index), ...[1, 2, 3, 4, 5].map((i) => Pics.get(`prop_${i}`).done), ...FACES.map((l) => Pics.get(`${l}_1_0`).done), Pics.line(MAMA), Pics.line(FIGHTS[index].line || 'inklet')];
	requestAnimationFrame(tick);
	await Promise.race([Promise.all(first), new Promise((r) => setTimeout(r, 6000))]);
	G.mode = 'title'; document.body.className = 'title';
	if (wanted >= 0 && query.has('go')) open(index);
})();
})();
