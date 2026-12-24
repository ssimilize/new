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
