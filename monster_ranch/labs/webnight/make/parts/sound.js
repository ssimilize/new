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
