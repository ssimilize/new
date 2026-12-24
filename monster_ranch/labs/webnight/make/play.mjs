// Plays the real page in headless Chrome.   python tools/slot.py look node labs/webnight/make/play.mjs <what ...> [out=folder]      SCREEN=pc or phone for one of them
//   first          the first evening with real fingers (mouse events), a picture every few seconds, and what the log says
//   night:7:well   night 7 played by a bot of sim.mjs, eight pictures        lost:6  a night lost on purpose        still:3:20  night 3 after 20 s
//   speed          milliseconds a frame, real time, in a full night            idle  the first evening with no hand at all
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath, pathToFileURL } from 'node:url';
const here = path.dirname(fileURLToPath(import.meta.url)), root = path.resolve(here, '../../..');
const { chromium } = createRequire(path.join(root, 'tools/snapshot/render.mjs'))('playwright-core');
const words = process.argv.slice(2), out = (words.find((w) => w.startsWith('out=')) || `out=${path.join(process.env.TEMP, 'webnight/play')}`).slice(4); fs.mkdirSync(out, { recursive: true });
const browser = await chromium.launch({ executablePath: process.env.CHROME || 'C:/Program Files/Google/Chrome/Application/chrome.exe', args: ['--use-angle=d3d11', '--enable-gpu', '--ignore-gpu-blocklist', '--mute-audio', '--autoplay-policy=no-user-gesture-required', '--allow-file-access-from-files'] });
const SCREENS = Object.fromEntries(Object.entries({ phone: { width: 568, height: 320 }, pc: { width: 1280, height: 720 } }).filter(([k]) => !process.env.SCREEN || k === process.env.SCREEN));
const HANDS = fs.readFileSync(path.join(here, 'sim.mjs'), 'utf8').match(/export function hands[\s\S]*?\n}\n/)[0].replace('export ', '');
let errors = 0; setTimeout(async () => { console.log('ERROR gave up after 4 minutes'); await browser.close(); process.exit(1); }, 240000).unref();
async function page(size, more = '') {
	const p = await browser.newPage({ viewport: size, deviceScaleFactor: size.width < 800 ? 2 : 1 });
	p.on('pageerror', (e) => { if (errors++ < 6) console.log('ERROR', e.stack.slice(0, 500)); }); p.on('console', (m) => { if (/error|warning/.test(m.type()) && !/ERR_FILE_NOT_FOUND/.test(m.text()) && errors++ < 6) console.log(m.type(), m.text().slice(0, 200)); });
	await p.goto(`${pathToFileURL(path.join(here, '../index.html'))}?${more}`); await p.waitForFunction(() => window.webnight && window.webnight.G.woke, null, { timeout: 60000 }); await p.evaluate(() => { webnight.held = true; }); return p;
}
const run = (p, s) => p.evaluate((s) => { for (let i = 0; i < s * 60; i++) webnight.step(1 / 60); webnight.paint(); }, s);
const until = (p, cond, clock) => p.evaluate(({ cond, clock }) => { const w = webnight, G = w.G, ok = new Function('G', `return ${cond}`); let n = 0; while (!ok(G) && G.mode === 'play' && G.clock < clock && n++ < 12000) w.step(1 / 60); w.paint(); }, { cond, clock });
const shot = (p, n) => p.screenshot({ path: path.join(out, `${n}.jpg`), type: 'jpeg', quality: 88 });
const bot = (p, night, who, seed = 1) => p.evaluate(({ HANDS, night, who, seed }) => { const w = webnight, R = w.Rules; w.open(night, true); const make = new Function('R', `const { COST, SPEED, REACH, MOST, KINDS, beats } = R; ${HANDS}; return hands;`)(R); window.act = make(w.G.r, who, R.dice(seed * 7 + night)); }, { HANDS, night, who, seed });
const go = (p, s) => p.evaluate((s) => { const w = webnight; for (let i = 0; i < s * 60 && w.G.mode === 'play'; i++) { w.step(1 / 60); if (i % 6 === 0) window.act(); } w.paint(); return { mode: w.G.mode, t: Math.round(w.G.clock), home: w.G.r.home, crowd: w.G.r.crowd.length, wave: w.G.r.waves }; }, s);

for (const word of words.filter((w) => !w.startsWith('out='))) {
	const [what, a, b] = word.split(':'); if (what === 'speed') { for (const [screen, size] of Object.entries(SCREENS)) { const p = await page(size); await bot(p, 12, 'well'); await p.evaluate(() => { webnight.held = false; setInterval(() => { if (webnight.G.mode === 'play') window.act(); }, 100); webnight.Watch.ms.length = webnight.Watch.gaps.length = 0; }); await p.waitForTimeout(15000); console.log('speed', screen, await p.evaluate(() => { const q = (l, u) => +[...l].sort((a, b) => a - b)[Math.floor(l.length * u)].toFixed(1), W = webnight.Watch; return `work: middle ${q(W.ms, 0.5)}, 95 % ${q(W.ms, 0.95)} ms; frame to frame: middle ${q(W.gaps, 0.5)}, 95 % ${q(W.gaps, 0.95)} ms; crowd ${webnight.G.r.crowd.length}`; })); await p.close(); } continue; }
	for (const [screen, size] of Object.entries(SCREENS)) {
		const p = await page(size);
		if (what === 'first' || what === 'idle') {
			await p.evaluate(() => webnight.open(1)); let n = 0; const snap = async (s, more = '') => { await run(p, s); await shot(p, `${screen}_${what}_${String(n++).padStart(2, '0')}${more}`); };
			if (what === 'idle') { for (let i = 0; i < 14; i++) await snap(8); console.log('idle', screen, await p.evaluate(() => [webnight.G.mode, Math.round(webnight.G.clock)].join(' '))); await p.close(); continue; }
			const at = (e) => p.evaluate((e) => { const w = webnight, G = w.G; const a = G.things[e]; return a.up ? [a.up.x, a.up.y] : [a.p.x, w.middle(a)]; }, e);
			await snap(0.6); await snap(2.2); await until(p, 'G.r.laughs', 15); await snap(0.15, '_boing'); await snap(0.5); await snap(1.4, '_pant');
			await until(p, 'G.clock > 7', 8); await snap(0.1, '_hint'); await until(p, 'G.clock > 9.8', 10);
			const f = await at(0), t = await at(1); await p.mouse.move(...f); await p.mouse.down(); await snap(0.05, '_grab'); for (let i = 1; i <= 8; i++) { await p.mouse.move(f[0] + ((t[0] - f[0]) * i) / 8, f[1] + ((t[1] - f[1]) * i) / 8 - Math.sin((i / 8) * Math.PI) * 30); await run(p, 0.03); if (i === 5) await snap(0.01, '_bow'); } await snap(0.1, '_on'); await p.mouse.up(); await snap(0.3, '_fly'); await snap(1.1, '_woke');
			await until(p, 'G.r.laughs > 1', 24); await snap(0.25, '_slide'); await snap(0.6); await until(p, 'G.r.crowd.some((m) => m.sack && m.size === 2)', 60); await snap(0.8, '_sack');
			const m = await p.evaluate(() => { const v = [...webnight.G.men.values()][0]; return v ? [v.p.x, v.p.y - v.size.x * v.p.k * 0.45] : null; }); if (m) { await p.mouse.move(...m); await p.mouse.down(); await run(p, 0.05); await p.mouse.up(); await snap(0.4, '_bump'); await snap(0.5, '_burst'); }
			await until(p, 'G.nose', 90); await snap(4.2, '_nose'); for (let i = 0; i < 3; i++) { await run(p, 1); const s = await p.evaluate(() => { const n = webnight.G.nose; return n && n.spot ? [n.spot.x, n.spot.y] : null; }); if (s) { await p.mouse.click(...s); await run(p, 0.5); } if (i === 0) await snap(0.1, '_tickle'); } await snap(0.5); await snap(0.45, '_sneeze'); await snap(0.7);
			await until(p, 'false', 140); await snap(1.1, '_dawn'); await snap(2.2, '_bell'); await p.mouse.click(size.width / 2, size.height / 2); await run(p, 0.6); await snap(0.4, '_night2');
			console.log('first', screen, await p.evaluate(() => JSON.stringify(JSON.parse(localStorage.getItem('webnight.log') || '[]').slice(-1)[0]) + ` now night ${webnight.G.night} ${webnight.G.mode}`));
		}
		if (what === 'night' || what === 'lost') { const night = Number(a), who = b || (what === 'lost' ? 'nothing' : 'well'); await bot(p, night, who); let r, i = 0; for (; i < (what === 'lost' ? 90 : 60); i++) { r = await go(p, i < 1 ? 5 : 6.3); if (r.mode !== 'play') break; if (what === 'night' && i < 14) await shot(p, `${screen}_night${night}_${String(i).padStart(2, '0')}`); } console.log(word, screen, JSON.stringify(r)); if (r.mode === 'lost') for (const s of [0.6, 1, 1.6]) { await run(p, s); await shot(p, `${screen}_lost_${s}`); } }
		if (what === 'still') { await bot(p, Number(a), 'well'); await go(p, Number(b)); await shot(p, `${screen}_still${a}_${b}`); }
		await p.close();
	}
}
console.log(errors, 'errors'); await browser.close();
