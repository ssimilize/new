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
