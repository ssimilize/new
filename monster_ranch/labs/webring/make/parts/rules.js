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
