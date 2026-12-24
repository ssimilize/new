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
