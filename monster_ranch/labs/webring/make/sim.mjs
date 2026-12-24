// node labs/webring/make/sim.mjs [fights]     how far different players get, without pictures: thousands of fights by the rules of the toy.
import fs from 'node:fs';
const Rules = new Function(`${fs.readFileSync(new URL('./parts/rules.js', import.meta.url), 'utf8')}; return Rules;`)();
const { WIN, FIGHTS, Fight } = Rules, N = Number(process.argv[2]) || 4000;
if (process.env.D) Object.assign(FIGHTS[3], JSON.parse(process.env.D)); // try other numbers for the fourth fight

// knows: how often it picks well (a wrong one picks any body); react: ms from the last pop to the tap, spread +- 25 %;
// calm: chance that it aims for the beat when only the same size is left; plans: keeps the body it will need; reads: sees through a cloud
const PLAYERS = {
	random: { knows: 0, react: 700 },
	'child 900 ms': { knows: 0.72, react: 900, calm: 0.3, reads: 0.4 },
	'500 ms': { knows: 0.92, react: 500, calm: 0.6, reads: 0.7, bolt: true },
	'500 ms, any': { knows: 0.5, react: 500, calm: 0.5, reads: 0.3 },
	'900 ms, sure': { knows: 0.95, react: 900, calm: 0.6, reads: 0.7, bolt: true },
	'reads only': { knows: 1, react: 350, calm: 0, reads: 1 }, // presses what the picture shows, faultless, and never thinks ahead
	'reads + aims': { knows: 1, react: 350, calm: 1, reads: 1 },
	'reads + plans': { knows: 1, react: 350, calm: 0, reads: 1, plans: true },
	'reads + bolt': { knows: 1, react: 350, calm: 0, reads: 1, bolt: true },
	perfect: { knows: 1, react: 350, calm: 1, reads: 1, plans: true, bolt: true },
};
function beat(f, who, learnt) {
	const p = f.plan(), may = f.choices(), any = () => may[Math.floor(Math.random() * may.length)];
	if (who.bolt && f.charge >= 2 && f.def.bolt && (p.pops.length > 1 || p.cloud || !p.right.length)) {
		const wish = p.pops[0]; f.bolt(wish.body);
	}
	const foe = p.final.body, seen = Math.random() < (p.cloud && !p.struck ? who.reads ?? 0 : 1);
	const react = (who.react * (0.75 + 0.5 * Math.random())) / 1000 * (p.pops.length > 1 ? 1.15 : 1);
	let at = p.final.at * p.T + react, answer;
	if (at > p.T - 0.06 && !p.waits) return f.clash(null, 9);
	const know = p.hint >= 0 ? Math.max(who.knows, who.knows ? 0.9 : 0) : Math.min(1, who.knows + (learnt[foe] || 0) * 0.02);
	const right = p.right;
	if (seen && Math.random() < know) {
		if (right.length) answer = who.plans && right.length > 1 ? (foe >= 1 ? Math.max(...right) : right[0]) : right[Math.floor(Math.random() * right.length)];
		else answer = may.includes(foe) ? foe : any();
	} else answer = any();
	if (answer === foe && Math.random() < (who.calm ?? 0)) at = p.T - 0.1 - Math.random() * 0.3;
	return f.clash(answer, Math.max(0, p.T - at));
}
console.log(`${N} fights each: won, beats | endless: monsters beaten (middle, best of ten)`);
for (const [name, who] of Object.entries(PLAYERS)) {
	const row = [];
	for (const def of FIGHTS) {
		let won = 0, beats = 0, first = []; const far = [], tries = [], right = [0, 0], none = [0, 0];
		for (let i = 0; i < N; i++) {
			const learnt = [0, 0, 0, 0], f = new Fight(def, {});
			while (!f.over && f.beat < 300) beat(f, who, learnt);
			won += f.over === 'won'; beats += f.beat; far.push(f.foes);
			for (const b of f.log) { right[0] += b.right; right[1] += b.could > 0; none[0] += !b.could; none[1]++; }
			if (def.id === 'd' && i < N / 4) { let n = 1, g; do { g = new Fight(def, { tries: n - 1 }); while (!g.over) beat(g, who, learnt); n++; } while (g.over !== 'won' && n < 40); tries.push(n - 1); }
		}
		far.sort((a, b) => a - b); tries.sort((a, b) => a - b);
		row.push(def.endless ? `e ${far[N >> 1]} / ${far[(N * 0.9) | 0]}` : `${def.id} ${Math.round((100 * won) / N)}% ${(beats / N).toFixed(1)}b${def.id === 'd' ? ` (tries ${tries[tries.length >> 1]}, nothing beats it ${Math.round((100 * none[0]) / none[1])}%)` : ''}`);
	}
	console.log(name.padEnd(14), row.join('   '));
}
