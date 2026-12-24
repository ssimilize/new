// ── Pictures ── loading, small drawings made in code, bits that fly
const FRAMES = /*FRAMES*/{};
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
