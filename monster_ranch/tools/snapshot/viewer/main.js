// Loads a scene, draws every shot (the world, then the interface over it) and sends the PNGs back.
// (The triangles are called scene.dat: on this PC a download manager swallows every address that ends in .bin.)
import { Assets } from './assets.js';
import { World } from './world.js';
import { Gui } from './gui.js';

const post = (path, body) => fetch(path, { method: 'POST', body });
const ratio = Number(new URLSearchParams(location.search).get('ratio')) || 1;

async function main() {
	const began = performance.now();
	const scene = await (await fetch('/scene/scene.json')).json();
	const got = await fetch('/scene/scene.dat');
	const bin = await got.arrayBuffer();
	if (!got.ok || !bin.byteLength) throw new Error(`scene.dat: ${got.status}, ${bin.byteLength} bytes`);
	const assets = new Assets(scene, bin, (text) => post('/warn', text));
	await assets.load();
	const [width, height] = scene.size;
	const world = new World(assets, width, height, ratio);
	const gui = new Gui(assets, world, ratio);
	const canvas = new OffscreenCanvas(Math.round(width * ratio), Math.round(height * ratio));
	const ctx = canvas.getContext('2d');
	for (const [index, shot] of scene.shots.entries()) {
		assets.group = shot.group;
		const boards = gui.boards(shot); // interface that stands in the world
		ctx.setTransform(1, 0, 0, 1, 0, 0);
		ctx.drawImage(world.draw(shot, boards), 0, 0);
		gui.overlay(ctx, shot, boards);
		const blob = await canvas.convertToBlob({ type: 'image/png' });
		await post(`/png?i=${index}`, blob);
	}
	await post('/done', `${scene.shots.length} shots in ${Math.round(performance.now() - began)} ms on ${world.gpu}`);
}

main().catch((err) => post('/failed', String(err?.stack ?? err)));
