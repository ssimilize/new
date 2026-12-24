// Starts the page without a browser and lets bots play it: finds what throws. No queue needed.   node labs/webnight/make/dry.mjs [night:seconds:bot ...]
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const here = path.dirname(fileURLToPath(import.meta.url)), bad = new Map(), hold = {};
const note = (s) => bad.set(s, (bad.get(s) || 0) + 1);
// a canvas that draws nothing but looks at every number (NaN, a negative radius, a picture that is none)
const known = new Set('save restore translate rotate scale setTransform beginPath closePath moveTo lineTo quadraticCurveTo bezierCurveTo arc ellipse rect roundRect fill stroke clip fillRect strokeRect clearRect fillText strokeText setLineDash drawImage createRadialGradient createLinearGradient measureText'.split(' '));
let deep = 0;
function pen() {
	return new Proxy({}, { get(o, k) {
		if (!known.has(k)) return o[k];
		return (...a) => {
			if (k === 'save') deep++; if (k === 'restore') deep--;
			for (const v of a) if (typeof v === 'number' && !Number.isFinite(v)) note(`${k} with ${v}${new Error().stack.split('\n').slice(2, 4).join(' ')}`);
			const at = () => new Error().stack.split('\n').slice(3, 6).join(' ');
			if (k === 'arc' && a[2] < 0 || k === 'ellipse' && (a[2] < 0 || a[3] < 0)) note(`${k} with a radius below 0 ${at()}`);
			if (k === 'drawImage' && (!a[0] || !a[0].width)) note(`drawImage of nothing ${at()}`);
			if (/^create/.test(k)) return { addColorStop() {} }; if (k === 'measureText') return { width: 10 };
		};
	}, set(o, k, v) { if (typeof v === 'number' && !Number.isFinite(v)) note(`${String(k)} = ${v}${new Error().stack.split('\n').slice(2, 4).join(' ')}`); o[k] = v; return true; } });
}
const element = () => { const c = { width: 300, height: 150, style: {}, classList: { toggle() {} }, on: {}, blur() {}, setPointerCapture() {}, addEventListener(n, f) { c.on[n] = f; }, getContext() { return (c.pen ??= pen()); } }; return c; };
const sound = () => new Proxy(function () {}, { get: (o, k) => (k === Symbol.toPrimitive ? () => 0 : k === 'length' ? 8 : k === 'getChannelData' ? () => new Float32Array(48000) : k === 'sampleRate' ? 48000 : k === 'currentTime' ? hold.t || 0 : k === 'state' ? 'running' : k === 'then' ? undefined : sound()), set: () => true, apply: () => sound(), construct: () => sound() });
const parts = {}, get = (id) => (parts[id] ??= element()), keep = {}, wins = {};
const win = { innerWidth: 568, innerHeight: 320, devicePixelRatio: 2, addEventListener(n, f) { wins[n] = f; } };
const AudioContext = function () { return sound(); }; win.AudioContext = AudioContext;
class Image { set src(v) { const f = path.join(here, '..', v); if (!fs.existsSync(f)) return setTimeout(() => this.onerror()); this.width = this.height = 2048; setTimeout(() => this.onload()); } }
const doc = { getElementById: get, createElement: element, addEventListener() {}, hidden: false };
const names = { window: win, document: doc, location: { search: '' }, localStorage: { getItem: (k) => keep[k] ?? null, setItem: (k, v) => { keep[k] = String(v); } }, Image, AudioContext, requestAnimationFrame() {}, innerWidth: 568, innerHeight: 320, navigator: {} };
const code = fs.readFileSync(path.join(here, '../webnight.js'), 'utf8');
new Function(...Object.keys(names), code + '\n//# sourceURL=webnight.js')(...Object.values(names));
await new Promise((r) => setTimeout(r, 300));
const w = win.webnight, text = fs.readFileSync(path.join(here, 'sim.mjs'), 'utf8').match(/export function hands[\s\S]*?\n}\n/)[0].replace('export ', '');
console.log('started:', w.G.woke, 'mode', w.G.mode, 'night', w.G.night);
const make = new Function('R', `const { COST, SPEED, REACH, MOST, KINDS, beats } = R; ${text}; return hands;`)(w.Rules);
for (const word of process.argv.length > 2 ? process.argv.slice(2) : ['1:10:nothing', '1:130:fingers', '6:10:well', '6:400:well', '6:400:mash', '7:300:nothing', '40:200:well']) {
	const [night, seconds, who] = word.split(':'); w.open(Number(night), true); const act = who === 'fingers' ? null : make(w.G.r, who, w.Rules.dice(3)), rnd = w.Rules.dice(5), seen = new Set(); let threw = null, n = 0, high = 0;
	const c = get('stage').on, touch = (x, y) => ({ clientX: x, clientY: y, pointerId: 1, pointerType: 'touch', preventDefault() {} });
	try {
		for (let i = 0; i < seconds * 30; i++) {
			hold.t = i / 30; w.step(1 / 30); seen.add(w.G.mode); if (act && i % 3 === 0 && w.G.mode === 'play') act(); deep = 0; w.paint(); if (deep) note(`save and restore do not match: ${deep}`); high = Math.max(high, w.G.men.size); n++;
			if (!act && i % 20 === 0) { c.pointerdown(touch(rnd() * 568, rnd() * 320)); for (let k = 0; k < 4; k++) c.pointermove(touch(rnd() * 568, rnd() * 320)); w.paint(); c.pointerup(touch(rnd() * 568, rnd() * 320)); if (i % 60 === 0) for (const key of ['3', '5', ' ', '0', '1']) wins.keydown({ key, preventDefault() {} }); }
		}
	} catch (e) { threw = e.stack.split('\n').slice(0, 5).join('\n   '); }
	const r = w.G.r; console.log(word, threw ? `THROWS after ${n} frames\n   ${threw}` : 'ok', `| ${[...seen].join(' ')} | night ${w.G.night}, wave ${r.waves}/${r.of}, laughs ${r.laughs}, home ${r.home}, crowd up to ${high}`);
}
for (const [s, n] of bad) console.log(`${n} x ${s}`); console.log(bad.size, 'kinds of bad drawing;', 'log rows', JSON.parse(keep['webnight.log'] || '[]').length);
