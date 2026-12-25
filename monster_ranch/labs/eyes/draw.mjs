// tools/snapshot/render.mjs with a browser that stays open: starting Chrome took 8 to 30 s on this PC, the drawing itself 2.
//   node draw.mjs <folder with scene.json> <Roblox content folder or ""> <old game's art folder>
// Writes <folder>/draw.json { port }. GET /draw draws the scene that lies in the folder now -> { ok, said }, shot-<i>.png beside it.
// GET /quit ends it; so do 15 minutes without a picture.
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const viewer = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../tools/snapshot');
const { chromium } = createRequire(path.join(viewer, 'render.mjs'))('playwright-core');
const [out, content, art] = process.argv.slice(2);
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json', '.png': 'image/png', '.jpg': 'image/jpeg' };
const ROOTS = {
	scene: out, viewer: path.join(viewer, 'viewer'), node_modules: path.join(viewer, 'node_modules'),
	roblox: content, rigs: art && path.join(art, 'rigs'), skins: art && path.join(art, 'export'),
};
let browser, page, said = [], finish = () => {}, alone;

async function stop() {
	await browser?.close().catch(() => {});
	process.exit(0);
}
function wake() {
	clearTimeout(alone);
	alone = setTimeout(stop, 15 * 60 * 1000);
}
async function draw() {
	wake();
	said = [];
	const finished = new Promise((resolve) => { finish = resolve; });
	const late = setTimeout(() => finish({ ok: false, text: 'the page took longer than 90 s' }), 90000);
	await page.goto(`http://127.0.0.1:${server.address().port}/viewer.html?ratio=1`);
	const end = await finished;
	clearTimeout(late);
	return { ok: end.ok, said: [...said, end.text] };
}

const server = http.createServer(async (req, res) => {
	const url = new URL(req.url, 'http://localhost');
	const [, root, ...rest] = decodeURIComponent(url.pathname).split('/');
	if (req.method === 'POST') {
		const parts = [];
		for await (const part of req) parts.push(part);
		const body = Buffer.concat(parts);
		if (root === 'png') fs.writeFileSync(path.join(out, `shot-${Number(url.searchParams.get('i'))}.png`), body);
		else if (root === 'warn') said.push(body.toString());
		else finish({ ok: root === 'done', text: body.toString() });
		return res.end();
	}
	if (root === 'draw') return res.end(JSON.stringify(await draw().catch((err) => ({ ok: false, said: [String(err)] }))));
	if (root === 'quit') return res.end('', stop);
	const base = root === 'viewer.html' ? viewer : ROOTS[root];
	const file = base && path.resolve(base, root === 'viewer.html' ? root : rest.join('/'));
	if (!file || !file.startsWith(path.resolve(base))) return res.writeHead(404).end();
	fs.readFile(file, (err, data) => {
		if (err) return res.writeHead(404).end();
		const fresh = root === 'scene' ? 'no-store' : 'max-age=3600';
		res.writeHead(200, { 'content-type': TYPES[path.extname(file).toLowerCase()] ?? 'application/octet-stream', 'cache-control': fresh });
		res.end(data);
	});
});

wake();
await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
browser = await chromium.launch({
	executablePath: process.env.CHROME || 'C:/Program Files/Google/Chrome/Application/chrome.exe',
	args: ['--use-angle=d3d11', '--enable-gpu', '--ignore-gpu-blocklist'],
});
page = await browser.newPage({ viewport: { width: 640, height: 360 } });
page.on('pageerror', (err) => finish({ ok: false, text: String(err) }));
page.on('crash', () => finish({ ok: false, text: 'the page crashed' }));
fs.writeFileSync(path.join(out, 'draw.json'), JSON.stringify({ port: server.address().port }));
