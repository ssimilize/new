// ── Pictures ── loading, small drawings made in code, particles
const FRAMES = /*FRAMES*/{};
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
