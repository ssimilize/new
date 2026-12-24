// ── Stage ── the yard as a place: camera (as in make/scenes/plate.luau), the two ways, where things stand
const View = { w: 1, h: 1, dpr: 1, s: 1, x: 0, y: 0, pw: 2200, ph: 1000 };
function fit() {
	const w = window.innerWidth, h = window.innerHeight; View.dpr = Math.min(window.devicePixelRatio || 1, 2, Math.sqrt(2.3e6 / (w * h)));
	canvas.width = Math.round(w * View.dpr); canvas.height = Math.round(h * View.dpr); View.w = w; View.h = h;
	View.s = Math.min(h / 1000, w / 1700); if (View.s * 2200 < w) View.s = Math.min(w / 2200, h / 880); View.x = w / 2; View.y = h / 2; View.unit = 26.4 * View.s; // points for a stud in the middle of the yard
}
const EYE = 76 * Math.SQRT1_2, FOCAL = 500 / Math.tan((14 * Math.PI) / 180);
function spot(x, z, y = 0, into = {}) { const a = y - EYE, b = z - EYE, deep = -(a + b) * Math.SQRT1_2, k = (FOCAL / deep) * View.s; into.x = View.x + x * k; into.y = View.y - (a - b) * Math.SQRT1_2 * k; into.k = k; return into; }
function ground(px, py) { // the other way round: which place on the grass lies under a finger
	const u = (px - View.x) / View.s / FOCAL, v = (View.y - py) / View.s / FOCAL, dy = (v - 1) * Math.SQRT1_2, dz = (-v - 1) * Math.SQRT1_2, t = -EYE / dy; return { x: u * t, z: EYE + dz * t };
}
const LEFT = [[-3.5, 20], [-12, 18.5], [-19, 13], [-20.5, 4], [-16, -4], [-9, -10], [-1.5, -17]];
const Line = (() => { // smooth line and how long it is
	const p = [], n = LEFT.length;
	for (let i = 0; i < n - 1; i++) { const [a, b, c, d] = [LEFT[Math.max(0, i - 1)], LEFT[i], LEFT[i + 1], LEFT[Math.min(n - 1, i + 2)]]; for (let k = 0; k < 12; k++) { const t = k / 12, f = (q) => 0.5 * (2 * b[q] + (c[q] - a[q]) * t + (2 * a[q] - 5 * b[q] + 4 * c[q] - d[q]) * t * t + (3 * b[q] - a[q] - 3 * c[q] + d[q]) * t ** 3); p.push([f(0), f(1), 0]); } }
	p.push([...LEFT[n - 1], 0]); for (let i = 1; i < p.length; i++) p[i][2] = p[i - 1][2] + Math.hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1]);
	return p;
})();
function way(w, d, into = {}) { // d: 60 at the cart, 0 at the bell
	const all = Line[Line.length - 1][2], s = clamp((1 - d / 60) * all, 0, all); let lo = 0, hi = Line.length - 1; while (hi - lo > 1) { const m = (lo + hi) >> 1; if (Line[m][2] <= s) lo = m; else hi = m; }
	const a = Line[lo], b = Line[hi], u = (s - a[2]) / (b[2] - a[2] || 1), side = w ? -1 : 1; into.x = side * mix(a[0], b[0], u); into.z = mix(a[1], b[1], u); into.dx = side * (b[0] - a[0]); into.dz = b[1] - a[1]; return into;
}
const PLACE = [[-9.3, 10.5], [9.3, 10.5], [-25.6, 8.2], [25.6, 8.2], [-8.3, -1.2], [8.3, -1.2], [-18.6, -12.6], [18.6, -12.6]]; // in the order of Rules.YARD
const BELL = { x: 0, z: -18.5 }, CART = { x: 0, z: 19.4 }, NEST = { x: 0, z: 4.5 };
const WIDE = [4.6, 8.4, 13, 23]; // how wide a thing is, in studs, by size
const TALL = [4.6, 7.6, 11.6, 17.5]; // how tall a Muchling is
const CATS = [5, 8.6, 13, 21];
