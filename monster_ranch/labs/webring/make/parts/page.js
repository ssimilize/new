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
