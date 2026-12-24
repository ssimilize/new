// Draws a scene written by scripts/scene.luau: opens viewer.html in a headless Chrome and saves one PNG a shot.
//   node render.mjs <folder with scene.json> <pixels per point> <Roblox content folder or ""> <old game's art folder>
// Prints "#png <index> <path>" for each, "#warn <text>" for what the page had to say. tools/shot.py is the only caller.
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright-core';

const here = path.dirname(fileURLToPath(import.meta.url));
const [out, ratio, content, art] = process.argv.slice(2);
const CHROME = process.env.CHROME || 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json', '.png': 'image/png', '.jpg': 'image/jpeg' };

// First part of an address -> the folder it is served from. Nothing else on the disk can be read.
const ROOTS = {
	scene: out,
	viewer: path.join(here, 'viewer'),
	node_modules: path.join(here, 'node_modules'),
	roblox: content,
	rigs: art && path.join(art, 'rigs'),
	skins: art && path.join(art, 'export'),
};

let finish;
const finished = new Promise((resolve, reject) => { finish = { resolve, reject }; });

const server = http.createServer(async (req, res) => {
	const url = new URL(req.url, 'http://localhost');
	if (req.method === 'POST') {
		const parts = [];
		for await (const part of req) parts.push(part);
		const body = Buffer.concat(parts);
		if (url.pathname === '/png') {
			const file = path.join(out, `shot-${url.searchParams.get('i')}.png`);
			fs.writeFileSync(file, body);
			console.log(`#png ${url.searchParams.get('i')} ${file.replaceAll('\\', '/')}`);
		} else if (url.pathname === '/warn') {
			console.log(`#warn ${body.toString().replaceAll('\n', ' | ')}`);
		} else if (url.pathname === '/done') {
			finish.resolve(body.toString());
		} else if (url.pathname === '/failed') {
			finish.reject(new Error(body.toString()));
		}
		res.end();
		return;
	}
	const [, root, ...rest] = decodeURIComponent(url.pathname).split('/');
	const base = root === 'viewer.html' ? here : ROOTS[root];
	const file = base && path.resolve(base, root === 'viewer.html' ? root : rest.join('/'));
	if (!file || !file.startsWith(path.resolve(base))) {
		res.writeHead(404).end();
		return;
	}
	if (url.pathname === '/scene/scene.dat' && fs.existsSync(`${file}.0`)) { // scripts/scene writes it in pieces: scene.dat.0, .1, ...
		const pieces = [];
		while (fs.existsSync(`${file}.${pieces.length}`)) pieces.push(`${file}.${pieces.length}`);
		res.writeHead(200, { 'content-type': 'application/octet-stream' });
		for (const piece of pieces) res.write(fs.readFileSync(piece));
		res.end();
		return;
	}
	fs.readFile(file, (err, data) => {
		if (err) return res.writeHead(404).end();
		res.writeHead(200, { 'content-type': TYPES[path.extname(file).toLowerCase()] ?? 'application/octet-stream' });
		res.end(data);
	});
});

let browser;
async function stop(code) {
	await browser?.close().catch(() => {});
	process.exit(code);
}
// The parent holds our input open: when it dies, so do we, and Chrome with us.
process.stdin.on('end', () => stop(3)).on('error', () => stop(3)).resume();

try {
	await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
	browser = await chromium.launch({
		executablePath: CHROME,
		args: process.env.SHOT_SOFTWARE
			? ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist']
			: ['--use-angle=d3d11', '--enable-gpu', '--ignore-gpu-blocklist'],
	});
	const page = await browser.newPage({ viewport: { width: 640, height: 360 } });
	page.on('pageerror', (err) => finish.reject(err));
	page.on('console', (message) => {
		if (message.type() === 'error' || message.type() === 'warning') {
			const text = message.text();
			if (!text.includes('404') && !text.includes('Program Info Log')) console.log(`#warn page: ${text.slice(0, 900).replaceAll('\n', ' | ')}`);
		}
	});
	page.on('crash', () => finish.reject(new Error('the page crashed')));
	await page.goto(`http://127.0.0.1:${server.address().port}/viewer.html?ratio=${ratio}`);
	console.log(`#info ${await finished}`);
	await stop(0);
} catch (err) {
	console.log(`#error ${String(err?.stack ?? err).replaceAll('\n', ' | ')}`);
	await stop(1);
}
