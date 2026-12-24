// The rules played by bots, without pictures.   node labs/webnight/make/sim.mjs [plays a night]  or  each <from> <to> <plays>
//   RULES='[{},{"lights":14}]' compares rules (options of Night)
//   nothing  sits there       never  bumps, moves no light       mash  anything, anywhere       late  slow, sees 5 s, errs in a third       well  as in night.py
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const here = path.dirname(fileURLToPath(import.meta.url));
const box = { exports: {} }; new Function('module', fs.readFileSync(path.join(here, 'parts/rules.js'), 'utf8'))(box); const R = box.exports;
const { COST, SPEED, REACH, MOST, KINDS, beats } = R;
export function hands(g, player, rng) { // one pair of hands; call it after every step
	const [react, slip, look] = { nothing: [1e9, 0, 0], never: [1e9, 0, 0], late: [2.6, 0.35, 5], well: [2.4, 0.08, g.sight], mash: [1, 1, g.sight] }[player];
	let busy = 0, may = 0;
	return () => {
		const now = g.now; if (player === 'nothing' || g.over) return;
		if (g.crowd.length && may <= now && g.cat.ready <= now) {
			const m = g.crowd.reduce((a, b) => ((b.out ? 30 - b.d / 2 : b.d) < (a.out ? 30 - a.d / 2 : a.d) ? b : a)); may = now + 2.9 + 1.1;
			if (rng() < (player === 'mash' ? 0.45 : 0.75)) g.bump(m);
		} else if (g.machine && !g.crowd.length && g.cat.ready <= now && rng() < 0.02) g.poke();
		if (player === 'never' || busy > now) return;
		busy = now + react * rng.span(0.8, 1.25);
		let pick = null, size = 0, best = 0.5;
		if (player === 'mash') { pick = rng.pick(g.things); size = rng.pick([0, 1, 2]); }
		else {
			const q = g.machine;
			if (q && q.asks.length) for (const s of q.asks[0]) if (g.things.filter((t) => t.size === s && t.ready <= now + 1).length < q.asks[0].filter((x) => x === s).length) {
				const fresh = g.things.filter((t) => t.size !== s && t.ready <= now + 1);
				if (fresh.length) { pick = fresh.reduce((a, t) => (Math.abs(COST[t.size] - COST[s]) < Math.abs(COST[a.size] - COST[s]) ? t : a)); size = s; best = q.till - now < 7 ? 9 : 3; }
			}
			const coming = g.crowd.filter((m) => m.hold < now + 2 && (m.d - 10) / (SPEED[m.size] * g.fast) < look);
			if (coming.length) for (const t of g.things) if (t.ready <= now + 1.5) for (const s of [0, 1, 2, 3]) {
				if (s === t.size) continue;
				const lead = 0.5 + R.GROW[s] * g.grow + 0.12 * COST[s]; let value = 0;
				for (const m of coming) {
					if (m.way !== t.way && s < 3) continue;
					const there = m.d + (m.out ? 1 : -1) * SPEED[m.size] * g.fast * lead;
					if (beats(s, m.size) && Math.abs(there - t.d) < REACH[s] * g.reach + 3 && t.act !== m.last) { value += (KINDS[m.kind][2] === t.act ? 2 : KINDS[m.kind][3] === t.act ? 0 : 1) * (m.sack ? 1.6 : 1); if (beats(t.size, m.size)) value -= 1.2; }
				}
				value = Math.min(value, MOST[s]) - 0.12 * COST[s]; if (value > best) { pick = t; size = s; best = value; }
			}
		}
		if (!pick || size === pick.size) return;
		if (rng() < slip) size = rng.pick([0, 1, 2]);
		let short = COST[size] - pick.lights;
		if (short <= 0) { g.draw(pick, 'cat', -short); return; }
		const givers = g.things.filter((t) => t !== pick && t.lights > 0).map((t) => [t, (t.ready <= now ? 1000 : 0) + (g.crowd.some((m) => m.way === t.way && beats(t.size, m.size)) ? 100 : 0) + t.lights]).sort((a, b) => a[1] - b[1]);
		let have = g.hand; const from = [];
		for (const [t] of givers) { if (have >= short) break; if (t.ready <= now && g.crowd.some((m) => m.way === t.way && beats(t.size, m.size) && m.d - t.d > -6 && m.d - t.d < 40)) continue; const n = Math.min(t.lights, short - have); from.push([t, n]); have += n; busy += 1.2; }
		if (have < short) return;
		for (const [t, n] of from) { g.draw(t, pick, n); short -= n; }
		if (short > 0) g.draw('cat', pick, short);
	};
}
export function play(night, player, seed = 0, o = {}) {
	const g = new R.Night(night, { seed, ...o }), rng = R.dice(seed * 7 + night + 99), act = hands(g, player, rng); let empty = 0, still = 0, longest = 0, before = 0; // empty: nobody in the yard; longest: the longest time without a draw while somebody is there
	while (!g.over && g.now < 540) { g.step(0.1); g.events.length = 0; act(); if (!g.crowd.length && !g.machine) empty += 0.1; else still += 0.1; if (g.moves > before) { before = g.moves; still = 0; } longest = Math.max(longest, still); }
	return { won: g.over === 'won' || (!g.over && g.home * 2 > g.lights), kept: g.over === 'lost' ? 0 : g.kept ?? g.home / g.lights, minutes: g.now / 60, moves: g.moves, laughs: g.laughs, empty, longest };
}
export { R };
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
	if (process.argv[2] === 'each') { // node sim.mjs each 3 24 6: each night from 3 to 24, six plays
		const [from, to, k] = process.argv.slice(3).map(Number); for (let night = from; night <= to; night++) { const f = (who) => Array.from({ length: k }, (_, s) => play(night, who, s)), won = (l) => String(Math.round(100 * l.filter((r) => r.won).length / k)).padStart(4), g = new R.Night(night); let id = ''; while (!g.over && g.now < 400 && !id) { g.step(0.1); const e = g.events.find((e) => e.type === 'machine'); if (e) id = e.id; g.events.length = 0; } console.log(String(night).padStart(3), 'never', won(f('never')), 'late', won(f('late')), 'well', won(f('well')), id.padEnd(6), g.names.join(', ')); }
		process.exit(0);
	}
	const n = Number(process.argv[2]) || 8, span = (a, b) => Array.from({ length: b - a + 1 }, (_, i) => a + i), bands = { 1: [1], 2: [2], '3-5': span(3, 5), '6-12': span(6, 12), '15-24': span(15, 24), '30-42': span(30, 42), '50-65': span(50, 65), '90-105': span(90, 105) }, t0 = Date.now();
	for (const o of JSON.parse(process.env.RULES || '[{}]')) {
	console.log(JSON.stringify(o));
	console.log('won of 100 / light kept'.padEnd(26), Object.keys(bands).map((b) => b.padStart(8)).join(''));
	for (const player of (process.env.BOTS || 'nothing never mash late well').split(' ')) {
		const rows = Object.values(bands).map((nights) => { const all = nights.flatMap((night) => Array.from({ length: n }, (_, s) => play(night, player, s, o))), sum = (f) => all.reduce((a, r) => a + f(r), 0) / all.length; return [sum((r) => (r.won ? 100 : 0)), sum((r) => r.kept * 100), sum((r) => r.minutes), sum((r) => r.moves) / sum((r) => r.minutes), sum((r) => r.empty) / sum((r) => r.minutes) / 0.6, sum((r) => r.longest), sum((r) => r.laughs) / sum((r) => r.minutes)]; });
		console.log(player.padEnd(26), rows.map((r) => `${r[0].toFixed(0)}/${r[1].toFixed(0)}`.padStart(8)).join(''));
		if (player === 'well' || player === 'never') console.log('   minutes'.padEnd(26), rows.map((r) => r[2].toFixed(1).padStart(8)).join(''));
		if (player === 'well') for (const [name, i] of [['moves a minute', 3], ['laughs a minute', 6], ['yard empty, % of time', 4], ['longest wait to draw, s', 5]]) console.log(`   ${name}`.padEnd(26), rows.map((r) => r[i].toFixed(0).padStart(8)).join(''));
	}
	}
	console.log(((Date.now() - t0) / 1000).toFixed(1), 's');
}
