// The game's own viewer (tools/snapshot), changed while it is being served: every shot is drawn on nothing, with clean edges.
// Same arguments as tools/snapshot/render.mjs. shots.py is the only caller.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const home = path.join(root, 'tools/snapshot');
const swap = (text, pairs) => pairs.reduce((t, [a, b]) => {
	if (!t.includes(a)) throw new Error(`the viewer has changed, this is gone: ${a}`);
	return t.replaceAll(a, b);
}, text);
const PATCH = {
	'main.js': [["ctx.drawImage(world.draw(shot, boards), 0, 0);", "ctx.clearRect(0, 0, canvas.width, canvas.height); ctx.drawImage(world.draw(shot, []), 0, 0);"], ["gui.overlay(ctx, shot, boards);", ""]],
	'world.js': [["scene.add(this.sky);", ""]],
	'post.js': [
		["renderer.setClearColor(0x000000, 1);", "renderer.setClearColor(0x000000, 0);"],
		["vec3 c = all.rgb * exposure + texture2D(bloom, vUv).rgb * bloomK;", "vec3 c = all.rgb / max(all.a, 0.001) * exposure + texture2D(bloom, vUv).rgb * bloomK * 0.4;"],
		["gl_FragColor = vec4(clamp(c, 0.0, 1.0), 1.0);", "gl_FragColor = vec4(clamp(c, 0.0, 1.0) * all.a, all.a);"],
	],
};
const read = fs.readFile;
fs.readFile = (file, back) => read(file, (err, data) => {
	const pairs = PATCH[path.basename(String(file))];
	if (err || !pairs || !String(file).includes('viewer')) return back(err, data);
	try { back(null, Buffer.from(swap(data.toString('utf8'), pairs))); } catch (e) { console.log(`#error ${e.message}`); back(e); }
});
await import(pathToFileURL(path.join(home, 'render.mjs')));
