// node labs/webring/make/hearts.mjs [fights]     what the heart on the ladder is worth: who only reads, who plans one beat ahead, who presses anything.
// SEARCH=1 tries favourites and star counts for c and d.
import fs from 'node:fs';
const Rules = new Function(`${fs.readFileSync(new URL('./parts/rules.js', import.meta.url), 'utf8')}; return Rules;`)();
const { WIN, FIGHTS, ENDLESS, Fight } = Rules, N = Number(process.argv[2]) || 3000;
const LAPS = Number(process.env.LAPS) || 1; // the endless fight: only so many rounds, later it is all speed
const pickOf = (l) => l[Math.floor(Math.random() * l.length)];
// What may it take next? (the habit, as somebody who knows it would say)
function options(brain, pool, foe, me) {
	const may = [0, 1, 2, 3].filter((b) => b <= pool && b !== foe);
	if (!may.length) return [foe];
	if (brain === 'stairs') return [(foe + 1) % (pool + 1)];
	if (brain === 'chaser') { const good = may.filter((b) => WIN[b][me] > 0); return good.length ? good : may; }
	return may;
}
// How good is it to have the body `me` when it stands in `foe`, `left` stars before it pops? Only among answers that win: a planner gives no star away.
function worth(f, me, foe, left, deep) {
	const next = options(f.who.brain, f.pool, foe, me); let sum = 0;
	for (const n of next) {
		const good = [0, 1, 2, 3].filter((b) => b <= f.max && b !== me && WIN[b][n] > 0);
		if (!good.length) { sum += -0.6; continue; }
		if (left === 1) sum += good.includes(f.fav) ? 1 : 0;
		else sum += deep > 0 ? Math.max(...good.map((b) => worth(f, b, n, left - 1, deep - 1))) : 0;
	}
	return sum / next.length;
}
const WHO = {
	random: { knows: 0, react: 700 },
	reader: { knows: 0.95, react: 500, calm: 0.6, reads: 0.7, bolt: true },
	planner: { knows: 0.95, react: 500, calm: 0.6, reads: 0.7, bolt: true, plans: 0.8 }, // forgets it in one beat of five
};
function beat(f, who) {
	const p = f.plan(), may = f.choices(), any = () => pickOf(may);
	if (who.bolt && f.charge >= Rules.READY && f.def.bolt && (p.pops.length > 1 || p.cloud || !p.right.length)) f.bolt(p.pops[0].body);
	// the bolt gives a star more: it pops one beat sooner, while the loved body still wins
	if (who.plans && f.def.bolt && f.charge >= Rules.READY && !p.struck && f.pool > 0 && f.need() - f.theirs === (p.comet ? 3 : 2) && p.right.includes(f.fav) && Math.random() < who.plans) f.bolt(p.final.body);
	const foe = p.final.body, seen = Math.random() < (p.cloud && !p.struck ? who.reads ?? 0 : 1), right = p.right;
	let at = p.final.at * p.T + (who.react * (0.75 + 0.5 * Math.random())) / 1000 * (p.pops.length > 1 ? 1.15 : 1), answer;
	if (at > p.T - 0.06 && !p.waits) return f.clash(null, 9);
	if (seen && Math.random() < who.knows) {
		const left = f.need() - f.theirs - (p.comet ? 2 : 1) - (p.struck ? 1 : 0);
		if (!right.length) answer = may.includes(foe) ? foe : any();
		else if (f.pool > 0 && left > 0 && who.plans && Math.random() < who.plans) { const v = right.map((b) => worth(f, b, foe, left, 2)), best = Math.max(...v); answer = pickOf(right.filter((_, i) => v[i] === best)); }
		else answer = right.includes(f.fav) ? f.fav : pickOf(right);
	} else answer = any();
	if (answer === foe && Math.random() < (who.calm ?? 0)) at = p.T - 0.1 - Math.random() * 0.3;
	return f.clash(answer, Math.max(0, p.T - at));
}
function run(def, who, n = N) {
	let won = 0, beats = 0, got = 0, of = 0, all = 0; const far = [];
	for (let i = 0; i < n; i++) {
		const f = new Fight(def, {});
		while (!f.over && f.beat < 400 && !(def.endless && f.foes >= LAPS * ENDLESS.length)) { const out = beat(f, who); if (out.heart !== undefined) { got += out.heart; } all += !!out.hug; }
		of += ENDLESS.reduce((a, e, i) => a + (def.endless ? e.pool * Math.floor((f.foes + ENDLESS.length - 1 - i) / ENDLESS.length) : 0), 0) + (def.endless ? f.hearts.length : f.who.pool); won += f.over === 'won'; beats += f.beat; far.push(f.foes);
	}
	far.sort((a, b) => a - b);
	return { share: got / (of || 1), all: all / n, won: won / n, beats: beats / n, foes: far.reduce((a, b) => a + b, 0) / n, middle: far[n >> 1], got: got / n };
}
const pc = (v) => `${Math.round(100 * v)}%`.padStart(4);
if (process.env.SEARCH) {
	const row = [], n = 1200;
	const base = FIGHTS.find((f) => f.id === 'd');
	for (const s0 of [1, 2]) for (const s1 of [1, 2, 3]) for (const s2 of [2, 3, 4]) for (const s3 of [2, 3, 4]) for (let likes = 0; likes < 4; likes++) row.push([`d ${s0}${s1}${s2}${s3} likes ${likes}`, { ...base, stars: [s0, s1, s2, s3], likes }]);
	for (const [pool, line] of [[1, ''], [2, ''], [3, '']]) for (const brain of ['any', 'stairs', 'chaser', 'swing']) for (const stars of [[1, 2, 2, 2], [1, 2, 3, 3], [1, 2, 3, 4], [1, 3, 2, 3]]) for (let likes = 0; likes < 4; likes++) row.push([`e pool ${pool} ${brain} ${stars.join('')} likes ${likes}`, { ...FIGHTS[4], endless: false, line, pool, brain, likes, stars, tricks: ['late'] }]);
	const out = row.map(([name, def]) => ({ name, a: run(def, WHO.reader, n), b: run(def, WHO.planner, n) }));
	const good = (v) => v.b.share - v.a.share - Math.max(0, v.a.share - 0.4) * 0.7;
	for (const head of ['d', 'e pool 1', 'e pool 2 any', 'e pool 2 stairs', 'e pool 2 chaser', 'e pool 2 swing', 'e pool 3 any', 'e pool 3 stairs', 'e pool 3 chaser', 'e pool 3 swing']) for (const v of out.filter((v) => v.name.startsWith(head)).sort((x, y) => good(y) - good(x)).slice(0, head === 'd' ? 12 : 3)) console.log(v.name.padEnd(28), `hearts ${pc(v.a.share)} ${pc(v.b.share)}  all ${pc(v.a.all)} ${pc(v.b.all)}  won ${pc(v.a.won)} ${pc(v.b.won)}  beats ${v.a.beats.toFixed(1)} ${v.b.beats.toFixed(1)}`);
} else for (const def of FIGHTS.filter((f) => f.likes !== undefined || f.endless)) for (const [name, who] of Object.entries(WHO)) {
	const v = run(def, who); console.log(def.id, name.padEnd(8), `hearts ${pc(v.share)} of all there are, ${v.got.toFixed(1)} a fight; all of them ${v.all.toFixed(2)} times a fight;`, def.endless ? `foes ${v.foes.toFixed(1)}, middle ${v.middle}` : `won ${pc(v.won)}`, `beats ${v.beats.toFixed(1)}`);
}
