// ── Page ── fingers, mouse, keys, start
const Watch = { ms: [], gaps: [] };
let seenReal = 0; const SPEED = Number(query.get('speed')) || 1;
function step(dt) { update(dt); seenReal = performance.now(); } // tests move the time by hand (webnight.held = true)
function tick() {
	const real = performance.now(); if (window.webnight.held) { seenReal = real; requestAnimationFrame(tick); return; }
	const gap = real - seenReal, dt = Math.min(0.1, gap / 1000) * SPEED; seenReal = real; if (G.mode !== 'load') { for (let left = dt; left > 0; left -= 0.034) update(Math.min(left, 0.034)); paint(); }
	Watch.ms.push(performance.now() - real); Watch.gaps.push(gap); if (Watch.ms.length > 900) { Watch.ms.shift(); Watch.gaps.shift(); } requestAnimationFrame(tick);
}
let held = null;
canvas.addEventListener('pointerdown', (e) => { if (held !== null) return; held = e.pointerId; G.touch = e.pointerType === 'touch'; Sound.wake(); try { canvas.setPointerCapture(e.pointerId); } catch { /* gone already */ } down(e.clientX, e.clientY); e.preventDefault(); });
canvas.addEventListener('pointermove', (e) => { if (e.pointerId === held) move(e.clientX, e.clientY); });
for (const name of ['pointerup', 'pointercancel']) canvas.addEventListener(name, (e) => { if (e.pointerId !== held) return; held = null; if (name === 'pointerup') up(); else G.drag = null; });
window.addEventListener('contextmenu', (e) => e.preventDefault());
// Keys: 1 to 8 are the things (two keys: from, to; the same key again: to the monster), 0 is what circles the monster, space bumps whoever is nearest to a light
const KEYS = ['1', '2', '3', '4', '5', '6', '7', '8'], SEAT = [2, 6, 0, 4, 5, 1, 7, 3]; // from left to right as they stand
window.addEventListener('keydown', (e) => {
	if (e.repeat || e.ctrlKey || e.metaKey || e.altKey) return; Sound.wake(); const go = e.key === ' ' || e.key === 'Enter';
	if (go) { e.preventDefault(); if (G.mode === 'dawn' || G.mode === 'lost') return down(0, 0); if (G.mode === 'play') { if (G.r.machine && G.r.poke()) { Log.did('bumps'); return; } const near = [...G.men.values()].filter((v) => G.r.best(v.m.size) !== undefined).sort((a, b) => (b.m.sack - a.m.sack) || a.m.d - b.m.d)[0]; if (near) leapOn(near); } return; }
	if (G.mode !== 'play') return; const i = KEYS.indexOf(e.key), a = i >= 0 ? G.things[SEAT[i]] : e.key === '0' ? 'cat' : null; if (!a) return;
	if (G.pick || G.pickCat) { const from = G.pick || 'cat'; G.pick = null; G.pickCat = false; send(from, from === a ? 'cat' : a, 1); } else if (a === 'cat') { G.pickCat = G.r.hand > 0; } else if (a.t.lights) { G.pick = a; Sound.grab(a.t.lights); } else { a.fat.v -= 3; Sound.no(); }
});
const button = document.getElementById('sound'), loud = (yes) => { Sound.on = yes; button.classList.toggle('off', !yes); store.set('webnight.sound', yes); };
button.addEventListener('click', () => { Sound.wake(); loud(!Sound.on); button.blur(); });
document.addEventListener('visibilitychange', () => { window.webnight.held = document.hidden; seenReal = performance.now(); Sound.hush(document.hidden); if (document.hidden) { G.drag = null; held = null; } });
window.addEventListener('pagehide', () => { if (G.mode === 'play' && Log.row) Log.end('left'); });
function resize() { fit(); Doll.cloth = null; backs(); } window.addEventListener('resize', resize);
window.webnight = { G, Rules, View, Watch, Log, Pics, step, paint, open, again, down, move, up, held: false, spot, middle, thingAt, manAt, plan };
(async () => {
	loud(store.get('webnight.sound', true)); Log.wake(); fit(); requestAnimationFrame(tick); await Promise.race([Pics.all(), new Promise((r) => setTimeout(r, 9000))]); backs();
	G.trophies = store.get('webnight.toys', []); const best = store.get('webnight.best', 0); open(Number(query.get('night')) || Math.min(best + 1, 200)); G.woke = true;
})();
