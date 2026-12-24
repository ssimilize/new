// Plays the real page in headless Chrome.   python tools/slot.py look node labs/webring/make/play.mjs <what> [out folder]      SCREEN=pc or phone for one of them
//   clash   every pair and every kind of clash at some moments, both screens      flow   the pictures between the fights
//   bots    whole fights by players of different skill, game time, through the page's own buttons      speed   milliseconds a frame, real time
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath, pathToFileURL } from 'node:url';
const here = path.dirname(fileURLToPath(import.meta.url)), root = path.resolve(here, '../../..');
const { chromium } = createRequire(path.join(root, 'tools/snapshot/render.mjs'))('playwright-core');
const [what = 'bots', out = path.join(process.env.TEMP, 'webring/play')] = process.argv.slice(2);
fs.mkdirSync(out, { recursive: true });
const browser = await chromium.launch({ executablePath: process.env.CHROME || 'C:/Program Files/Google/Chrome/Application/chrome.exe', args: ['--use-angle=d3d11', '--enable-gpu', '--ignore-gpu-blocklist', '--mute-audio', '--autoplay-policy=no-user-gesture-required', '--allow-file-access-from-files'] });
async function page(size, more = '') {
	const p = await browser.newPage({ viewport: size, deviceScaleFactor: size.width < 800 ? 2 : 1 });
	p.on('pageerror', (e) => console.log('ERROR', e.message.slice(0, 300))); p.on('console', (m) => { if (/error|warning/.test(m.type())) console.log(m.type(), m.text().slice(0, 200)); });
	await p.goto(`${pathToFileURL(path.join(here, '../index.html'))}?all${more}`);
	await p.waitForFunction(() => window.webring && window.webring.G.mode && window.webring.G.mode !== 'load', null, { timeout: 60000 });
	return p;
}
const SCREENS = Object.fromEntries(Object.entries({ pc: { width: 1280, height: 720 }, phone: { width: 740, height: 360 } }).filter(([k]) => !process.env.SCREEN || k === process.env.SCREEN));

if (what === 'clash') {
	const NAMES = ['kitten', 'horse', 'house', 'hill'], only = process.argv[4];
	for (const [screen, size] of Object.entries(SCREENS)) {
		const p = await page(size);
		await p.evaluate(async () => { webring.held = true; for (const l of ['budling', 'inklet', 'boolet', 'yetikit', 'gravitoad']) { webring.enter(webring.Rules.FIGHTS.findIndex((f) => f.line === l) < 0 ? 4 : webring.Rules.FIGHTS.findIndex((f) => f.line === l)); } await new Promise((r) => setTimeout(r, 2500)); });
		for (let me = 0; me < 4; me++) for (let foe = 0; foe < 4; foe++) {
			if (only && only !== `${me}${foe}`) continue;
			for (const odd of me !== foe && Math.min(me, foe) > 0 ? [0, 1] : [me === foe ? foe % 2 : 0]) {
				const times = [-0.5, -0.12, 0.05, 0.25, 0.42, 0.62];
				await p.evaluate(({ me, foe, odd }) => {
					const w = webring, G = w.G; w.enter(3, true); G.mode = 'intro'; w.step(0.01);
					const f = G.fight; f.pool = 3; f.lights = 8; f.open = true; f.beat = odd; f.me = me === 0 ? 1 : 0;
					f.pick = () => foe; G.me.size = f.me;
				}, { me, foe, odd });
				for (const [i, t] of times.entries()) {
					await p.evaluate(({ me, t }) => {
						const w = webring, G = w.G;
						if (!w.start) w.start = 0;
						for (let n = 0; n < 900; n++) {
							const b = G.beat;
							if (!G.show && b && G.mode === 'beat' && b.open && b.answer === null && w.clock() > b.start + b.T - 0.75) w.choose(me);
							const at = G.show ? G.show.start : b ? b.start + b.T : 1e9;
							if (w.clock() >= at + t - 0.004) break;
							w.step(1 / 120);
						}
						w.paint();
					}, { me, t });
					await p.screenshot({ path: path.join(out, `${screen}_${me}${foe}_${odd}_${i}.jpg`), type: 'jpeg', quality: 88 });
				}
			}
		}
		await p.close(); console.log(screen, 'done');
	}
}

if (what === 'flow') {
	for (const [screen, size] of Object.entries(SCREENS)) {
		const p = await page(size), shot = (n) => p.screenshot({ path: path.join(out, `${screen}_${n}.jpg`), type: 'jpeg', quality: 88 }), run = (s) => p.evaluate((s) => { for (let i = 0; i < s * 60; i++) webring.step(1 / 60); webring.paint(); }, s);
		await shot('00_title'); await p.click('#help'); await p.waitForTimeout(300); await shot('01_rule'); await p.click('#shut');
		await p.evaluate(() => { webring.held = true; webring.enter(0); webring.begin(); });
		await p.waitForTimeout(1500); await run(2.1); await shot('02_first'); await p.evaluate(() => webring.choose(0)); await run(0.12); await shot('03_answer');
		const upto = (mode, step) => p.evaluate(({ mode, step }) => { const w = webring, G = w.G; for (let n = 0; n < 9000 && !(G.mode === mode && (step === undefined || G.step >= step)); n++) { const b = G.beat; if (G.mode === 'beat' && b.open && b.answer === null && w.clock() > b.lastPop + 0.5 && b.popped === b.p.pops.length) w.choose(b.p.right[0] ?? b.p.final.body); w.step(1 / 60); } w.paint(); }, { mode, step });
		await upto('sit', 2); await run(0.4); await shot('04_sits'); await upto('choice'); await run(0.8); await shot('05_choice'); await p.evaluate(() => webring.decide(true)); await run(0.95); await shot('06_given');
		await upto('breath', 1); await run(0.25); await shot('07_shrinks'); await upto('choice'); await run(0.6); await shot('08_choice'); await p.evaluate(() => webring.decide(false)); await run(0.7); await shot('09_kept');
		await p.evaluate(() => { webring.enter(3); webring.begin(); }); await p.waitForTimeout(2500); await run(1.9); await shot('10_hill');
		await p.evaluate(() => { const w = webring, G = w.G; for (let n = 0; n < 9000 && !(G.mode === 'lost' && G.step >= 1); n++) { const b = G.beat; if (G.mode === 'beat' && b.open && b.answer === null) { const bad = G.fight.choices().find((c) => w.Rules.WIN[c][b.p.final.body] < 0); if (bad !== undefined) w.choose(bad); } w.step(1 / 60); } }); await run(0.8); await shot('11_lost');
		for (const [trick, n] of [['cloud', 12], ['comet', 13], ['twice', 14]]) { await p.evaluate((trick) => { const w = webring; w.enter(4); const f = w.G.fight; f.who = { line: 'inklet', pool: 3, brain: 'any', tricks: [trick] }; f.pool = 3; f.beat = 5; f.charge = 2; f.rng = () => 0.3; w.G.foe.size = 3; w.begin(); }, trick); await p.waitForTimeout(1500); await run(1.05 + (trick === 'comet' ? 1.35 : trick === 'cloud' ? 1.0 : 0.62)); await shot(`${n}_${trick}`); }
		await p.evaluate(() => webring.strike()); await run(0.1); await shot('15_bolt');
		await p.close();
	}
}

if (what === 'bots') {
	const PLAYERS = {
		random: { knows: 0, react: 700 }, 'child 900 ms': { knows: 0.72, react: 900, calm: 0.3, reads: 0.4 }, '500 ms': { knows: 0.92, react: 500, calm: 0.6, reads: 0.7, bolt: 1 },
		'900 ms, sure': { knows: 0.95, react: 900, calm: 0.6, reads: 0.7, bolt: 1 }, perfect: { knows: 1, react: 350, calm: 1, reads: 1, plans: 1, bolt: 1 } };
	const n = Number(process.env.PLAYS) || 6, p = await page({ width: 1280, height: 720 });
	for (const [name, who] of Object.entries(PLAYERS)) {
		const row = await p.evaluate(({ who, n }) => {
			const w = webring, G = w.G, W = w.Rules.WIN, out = []; w.held = true;
			for (let index = 0; index < 5; index++) {
				let won = 0, beats = 0, far = [], secs = 0;
				for (let i = 0; i < n; i++) {
					G.friends = []; G.extra = 0; w.enter(index); w.begin(); let plan = null, t0 = w.clock();
					for (let k = 0; k < 60 * (index === 4 ? 120 : 400); k++) {
						const b = G.beat;
						if (G.mode === 'beat' && b.open && !b.closed && plan?.b !== b) {
							const f = G.fight, may = f.choices(), any = () => may[Math.floor(Math.random() * may.length)], foe = b.p.final.body, seen = Math.random() < (b.p.cloud ? who.reads ?? 0 : 1);
							let a = any(); if (seen && Math.random() < who.knows) a = b.p.right.length ? (who.plans ? Math.max(...b.p.right) : b.p.right[Math.floor(Math.random() * b.p.right.length)]) : may.includes(foe) ? foe : a;
							let at = b.start + b.p.final.at * b.p.T + (who.react / 1000) * (0.75 + 0.5 * Math.random());
							if (a === foe && Math.random() < (who.calm ?? 0) && b.T < Infinity) at = b.start + b.T - 0.1 - Math.random() * 0.25;
							plan = { b, a, at };
						}
						if (plan && plan.b === b && b.answer === null && !b.closed && w.clock() >= plan.at) w.choose(plan.a);
						w.step(1 / 60);
						if (G.mode === 'choice' || (G.mode === 'lost' && G.step >= 1)) break;
					}
					won += G.mode === 'choice'; beats += G.fight.beat; far.push(G.fight.foes); secs += w.clock() - t0; w.ask(false);
				}
				far.sort((a, b) => a - b); out.push(index === 4 ? `e ${far[n >> 1]} beaten` : `${'abcd'[index]} ${Math.round(100 * won / n)}% ${(beats / n).toFixed(1)}b ${(secs / n).toFixed(0)}s`);
			}
			return out;
		}, { who, n });
		console.log(name.padEnd(14), row.join('   '));
	}
	const log = await p.evaluate(() => JSON.parse(localStorage.getItem('webring.log') || '[]'));
	fs.writeFileSync(path.join(out, 'log.json'), JSON.stringify(log, null, 1)); console.log(log.length, 'fights in the log; one beat:', JSON.stringify(log.find((l) => l.fight === 'd')?.beats[1]));
}

if (what === 'page') { // one whole fight in real time at the sizes the concept page gives it, by taps: won once, lost once
	for (const [screen, size] of Object.entries({ phone375: { width: 375, height: 281 }, pc: { width: 1280, height: 720 } })) {
		const p = await page(size), shot = (n) => p.screenshot({ path: path.join(out, `${screen}_${n}.jpg`), type: 'jpeg', quality: 90 });
		await shot('0_title'); await p.mouse.click(size.width / 2, size.height / 2);
		for (const wish of ['won', 'lost']) {
			if (wish === 'lost') await p.evaluate(() => webring.open(1));
			const t0 = Date.now(); let taps = 0, seen = null, n = 0, end = null, small = 1e9;
			while (Date.now() - t0 < 90000 && !end) {
				const s = await p.evaluate((wish) => {
					const w = webring, G = w.G, b = G.beat;
					if (G.mode === 'choice') return { end: 'won' }; if (G.mode === 'lost' && G.step >= 1) return { end: 'lost' };
					if (G.mode !== 'beat' || !b.open || b.closed || b.answer !== null || w.clock() < b.lastPop + 0.45 || b.popped !== b.p.pops.length) return { show: !!G.show };
					const may = G.fight.choices(), foe = b.p.final.body, a = wish === 'won' ? b.p.right[0] ?? foe : may.find((c) => w.Rules.WIN[c][foe] < 0) ?? may[0];
					return { a, hits: G.hits.map((h) => [h.x, h.y, h.w, h.h]) };
				}, wish);
				if (s.end) end = s.end;
				else if (s.a !== undefined && s.hits.length) { // the four silhouettes stand in one column, the hill on top
					const right = Math.max(...s.hits.map((h) => h[0])), col = s.hits.filter((h) => h[0] > right - 12).sort((q, r) => r[1] - q[1]), h = col[s.a]; small = Math.min(small, h[2], h[3]);
					await p.mouse.click(h[0] + h[2] / 2, h[1] + h[3] / 2); taps++; if (n < 2) await shot(`${wish}_${n}a`);
					await p.waitForFunction(() => webring.G.show, null, { timeout: 6000 }).catch(() => {}); if (n < 3) { await p.waitForTimeout(120); await shot(`${wish}_${n}b`); } n++;
				} else await p.waitForTimeout(25);
			}
			await p.waitForTimeout(500); await shot(`${wish}_end`);
			console.log(screen, `wanted ${wish}, got ${end}`, `${taps} taps, ${((Date.now() - t0) / 1000).toFixed(0)} s, smallest target ${Math.round(small)} px`);
		}
		console.log(screen, 'log', await p.evaluate(() => JSON.parse(localStorage.getItem('webring.log')).map((l) => `${l.fight}:${l.result}`).join(' ')));
		await p.close();
	}
}

if (what === 'hearts') { // the heart on the ladder, in game time: c with every heart and a hug, c with one missed, d, the endless fight
	for (const [screen, size] of Object.entries({ pc: { width: 1280, height: 720 }, phone375: { width: 375, height: 281 } })) {
		const p = await page(size); let n = 0;
		const shot = async (name) => { await p.evaluate(() => webring.paint()); await p.screenshot({ path: path.join(out, `hearts_${screen}_${String(n++).padStart(2, '0')}_${name}.jpg`), type: 'jpeg', quality: 88 }); };
		await p.evaluate(() => {
			const w = webring; w.held = true;
			w.till = (test, plan, most = 6000) => { const G = w.G; for (let i = 0; i < most && !test(G); i++) { const b = G.beat; if (plan && G.mode === 'beat' && b.open && !b.closed && b.answer === null && w.clock() > b.lastPop + 0.4) { const a = plan(b.p.final.body, G); if (a !== undefined) w.choose(a); } w.step(1 / 60); } return `${G.mode} hearts ${G.fight.hearts} loved ${G.loved}`; };
			w.go = (s, plan) => { const t = w.clock() + s; w.till(() => w.clock() >= t, plan); };
			w.good = (foe, G) => { const f = G.fight, r = G.beat.p.right, last = f.need() - f.theirs === 1; return last && r.includes(f.fav) ? f.fav : r.find((b) => b !== f.fav) ?? r[0] ?? foe; };
			w.poor = (foe, G) => G.beat.p.right.find((b) => b !== G.fight.fav) ?? G.beat.p.right[0] ?? foe;
		});
		const start = async (i) => { await p.evaluate((i) => { webring.enter(i); webring.begin(); }, i); await p.waitForFunction(() => [...webring.Pics.all.values()].every((e) => e.ready), null, { timeout: 20000 }).catch(() => console.log('pictures late')); };
		await start(2); await p.evaluate(() => webring.go(0.75)); await shot('c_wish_flies'); await p.evaluate(() => webring.go(0.65)); await shot('c_wish'); await p.evaluate(() => webring.go(0.9, webring.good)); await shot('c_bubble');
		console.log(await p.evaluate(() => webring.till((G) => G.mode === 'breath', webring.good))); await shot('c_pop'); await p.evaluate(() => webring.go(0.3)); await shot('c_laughs'); await p.evaluate(() => webring.go(0.6)); await shot('c_heart_to_me'); await p.evaluate(() => webring.go(0.55)); await shot('c_heart_to_row'); await p.evaluate(() => webring.go(0.6)); await shot('c_row');
		console.log(await p.evaluate(() => webring.till((G) => G.hug, webring.good)));
		for (const [i, s] of [0.35, 0.22, 0.2, 0.2, 0.3, 0.9, 0.6].entries()) { await p.evaluate((s) => webring.go(s), s); await shot(`c_hug${i}`); }
		console.log(await p.evaluate(() => webring.till((G) => G.mode === 'choice'))); await p.evaluate(() => { webring.go(0.5); webring.decide(true); webring.go(0.9); }); await shot('c_given');
		await start(2); console.log(await p.evaluate(() => webring.till((G) => G.mode === 'breath' && G.step === 1, webring.poor))); await p.evaluate(() => webring.go(0.12)); await shot('c_missed'); await p.evaluate(() => webring.go(1.6, webring.poor)); await shot('c_after');
		await start(3); await p.evaluate(() => webring.go(2.9, webring.good)); await shot('d'); console.log(await p.evaluate(() => webring.till((G) => G.hearts.at.length >= 2 && G.mode === 'beat' && G.beat.open, webring.good))); await shot('d_later');
		await start(4); console.log(await p.evaluate(() => webring.till((G) => G.hug, webring.good))); await p.evaluate(() => webring.go(1.0)); await shot('e_hug'); await p.evaluate(() => webring.till((G) => !G.hug)); await p.evaluate(() => webring.go(0.12)); await shot('e_goes'); await p.evaluate(() => webring.go(2.6)); await shot('e_next');
		await p.close(); console.log(screen, 'done');
	}
}

if (what === 'speed') {
	for (const [screen, size] of Object.entries(SCREENS)) for (const fight of ['d', 'e']) {
		const t0 = Date.now(), p = await page(size, `&fight=${fight}`), shown = Date.now() - t0;
		await p.evaluate(async (fight) => {
			const w = webring; window.gaps = []; window.late = 0; window.big = 0; window.slowest = [];
			const t0 = performance.now(); await w.open(fight === 'd' ? 3 : 4); window.toFight = performance.now() - t0; w.Watch.ms.length = 0;
			setInterval(() => { const G = w.G, b = G.beat; if (G.mode === 'beat' && b.open && b.answer === null && w.clock() > b.lastPop + 0.3) { const r = b.p.right, f = b.p.final.body; if (r.length) w.choose(r[0]); else if (w.clock() > b.start + b.T - 0.12) w.choose(f); } if (G.mode === 'lost' && G.step >= 1) w.again(); }, 15);
			let last = performance.now(); const loop = () => { const n = performance.now(), G = w.G; gaps.push(n - last); if (n - last > 30) slowest.push(`${Math.round(n - last)} ms in ${G.mode} beat ${G.fight.beat} foe ${G.fight.foes}`); last = n; const f = w.frame(G.foe.line, G.foe.size, 'stand'); if (G.mode === 'beat' && !f.entry.ready) late++; big = Math.max(big, w.Pics.all.size); requestAnimationFrame(loop); }; loop();
		}, fight);
		await p.waitForTimeout(fight === 'd' ? 15000 : 50000);
		console.log(screen, fight, await p.evaluate((shown) => { const q = (l, u) => { const s = [...l].sort((a, b) => a - b); return +s[Math.min(s.length - 1, Math.floor(s.length * u))].toFixed(1); }; return `first picture ${shown} ms (browser included), to the fight ${Math.round(toFight)} ms; work a frame: middle ${q(webring.Watch.ms, 0.5)}, 95 % ${q(webring.Watch.ms, 0.95)}, worst ${q(webring.Watch.ms, 1)} ms; frame to frame: middle ${q(gaps, 0.5)}, 95 % ${q(gaps, 0.95)}, worst ${q(gaps, 1)}; foes beaten ${webring.G.fight.foes}; frames without the foe's picture ${late}; pictures in memory at most ${big}; ${slowest.slice(0, 6).join(', ')}`; }, shown));
		await p.close();
	}
}
await browser.close();
