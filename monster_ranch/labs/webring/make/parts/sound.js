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
