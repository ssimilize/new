// What a scene is made of: triangles and pixels from scene.dat, pet bodies, pictures and fonts from this PC.
import * as THREE from 'three';
import { lookalike } from './lookalike.js';

export const list = (value) => (Array.isArray(value) ? value : []); // an empty Lua table arrives as {}

const LINEAR = new Float32Array(256);
for (let i = 0; i < 256; i++) LINEAR[i] = i / 255 <= 0.04045 ? i / 255 / 12.92 : ((i / 255 + 0.055) / 1.055) ** 2.4;
export const toLinear = (v) => (v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4);
export const toSrgb = (v) => (v <= 0.0031308 ? v * 12.92 : 1.055 * v ** (1 / 2.4) - 0.055);

const fromBase64 = (text) => Uint8Array.from(atob(text), (c) => c.charCodeAt(0)).buffer;

// The first mip of a DXT1, DXT3 or DXT5 file as pixels; null for anything else.
function dds(data) {
	const head = new DataView(data);
	if (data.byteLength < 128 || head.getUint32(0, true) !== 0x20534444) return null;
	const h = head.getUint32(12, true), w = head.getUint32(16, true);
	const four = String.fromCharCode(...new Uint8Array(data, 84, 4));
	const image = new ImageData(w, h);
	const out = image.data;
	if (!four.startsWith('DXT')) {
		if (head.getUint32(88, true) !== 32) return null;
		const raw = new Uint8Array(data, 128, w * h * 4);
		for (let i = 0; i < raw.length; i += 4) {
			out[i] = raw[i + 2]; out[i + 1] = raw[i + 1]; out[i + 2] = raw[i]; out[i + 3] = raw[i + 3];
		}
		return image;
	}
	const one = four === 'DXT1';
	let at = 128;
	const c = [[0, 0, 0, 255], [0, 0, 0, 255], [0, 0, 0, 255], [0, 0, 0, 255]];
	for (let by = 0; by < h; by += 4) {
		for (let bx = 0; bx < w; bx += 4) {
			let alphas = null, bitsLow = 0, bitsHigh = 0;
			if (!one) {
				if (four === 'DXT5') {
					const a0 = head.getUint8(at), a1 = head.getUint8(at + 1);
					alphas = [a0, a1];
					for (let i = 1; i < 7; i++) {
						alphas.push(a0 > a1 ? ((7 - i) * a0 + i * a1) / 7 : i < 5 ? ((5 - i) * a0 + i * a1) / 5 : i === 5 ? 0 : 255);
					}
					bitsLow = head.getUint8(at + 2) | (head.getUint8(at + 3) << 8) | (head.getUint8(at + 4) << 16);
					bitsHigh = head.getUint8(at + 5) | (head.getUint8(at + 6) << 8) | (head.getUint8(at + 7) << 16);
				}
				at += 8;
			}
			const c0 = head.getUint16(at, true), c1 = head.getUint16(at + 2, true), bits = head.getUint32(at + 4, true);
			for (const [i, v] of [c0, c1].entries()) {
				c[i][0] = ((v >> 11) * 255) / 31; c[i][1] = (((v >> 5) & 63) * 255) / 63; c[i][2] = ((v & 31) * 255) / 31;
			}
			const opaque = !one || c0 > c1;
			for (let k = 0; k < 3; k++) {
				c[2][k] = opaque ? (2 * c[0][k] + c[1][k]) / 3 : (c[0][k] + c[1][k]) / 2;
				c[3][k] = opaque ? (c[0][k] + 2 * c[1][k]) / 3 : 0;
			}
			c[3][3] = opaque ? 255 : 0;
			for (let i = 0; i < 16; i++) {
				const x = bx + (i & 3), y = by + (i >> 2);
				if (x >= w || y >= h) continue;
				const p = c[(bits >>> (2 * i)) & 3], o = (y * w + x) * 4;
				out[o] = p[0]; out[o + 1] = p[1]; out[o + 2] = p[2];
				let alpha = p[3];
				if (alphas) alpha = alphas[((i < 8 ? bitsLow >> (3 * i) : bitsHigh >> (3 * (i - 8))) & 7)];
				else if (!one) alpha = ((head.getUint8(at - 8 + (i >> 1)) >> (i & 1 ? 4 : 0)) & 15) * 17;
				out[o + 3] = alpha;
			}
			at += 8;
		}
	}
	return image;
}

function toCanvas(source, w = source.width, h = source.height) {
	const canvas = new OffscreenCanvas(w, h);
	const ctx = canvas.getContext('2d');
	if (source instanceof ImageData) ctx.putImageData(source, 0, 0);
	else ctx.drawImage(source, 0, 0);
	return canvas;
}

export class Assets {
	constructor(scene, bin, warn) {
		Object.assign(this, { scene, bin, warn, group: 0 });
		this.canvases = new Map();
		this.textures = new Map();
		this.geometries = new Map();
		this.rigs = new Map();
		this.families = new Map();
	}

	// Finds every file the shots name and fetches them side by side.
	async load() {
		const files = new Set(), forms = new Set(), skins = new Set(), fonts = new Set();
		const seen = (value) => {
			if (Array.isArray(value)) {
				if (typeof value[0] !== 'number') value.forEach(seen);
			} else if (value && typeof value === 'object') {
				if (typeof value.em === 'number') {
					fonts.add(value.file);
					return;
				}
				if (value.form) (value.min ? forms : skins).add(value.form);
				else if (typeof value.file === 'string') files.add(value.file);
				for (const key in value) if (key !== 'ps' && key !== 'cf') seen(value[key]);
			}
		};
		this.scene.shots.forEach(seen);
		if (fonts.size) fonts.add('TwemojiMozilla.ttf');
		const get = async (url) => {
			const answer = await fetch(url);
			return answer.ok ? answer : null;
		};
		await Promise.all([
			...[...files].map(async (file) => {
				let canvas = null;
				if (file !== '?') {
					const answer = await get(`/roblox/${file}`);
					if (answer && /\.(png|jpe?g)$/i.test(file)) canvas = toCanvas(await createImageBitmap(await answer.blob()));
					else if (answer && /\.dds$/i.test(file)) {
						const image = dds(await answer.arrayBuffer());
						canvas = image && toCanvas(image);
					}
					if (!canvas) this.warn(`drawn with a stand-in: rbxasset://${file}`);
				}
				this.canvases.set(file, canvas ?? lookalike(file));
			}),
			...[...skins].map(async (form) => {
				const answer = await get(`/skins/${form}.png`);
				if (answer) this.canvases.set(`form:${form}`, toCanvas(await createImageBitmap(await answer.blob())));
				else {
					this.warn(`no texture on this PC for the pet ${form}`);
					this.canvases.set(`form:${form}`, lookalike('?'));
				}
			}),
			...[...forms].map(async (form) => {
				const answer = await get(`/rigs/${form}/mesh.json`);
				if (answer) this.rigs.set(form, this.readRig(await answer.json()));
				else this.warn(`no body on this PC for the pet ${form}`);
			}),
			...[...fonts].map(async (file) => {
				const family = `f${this.families.size}`;
				this.families.set(file, family);
				const answer = await get(`/roblox/fonts/${file}`);
				if (!answer) return this.warn(`no font file ${file}`);
				const face = new FontFace(family, await answer.arrayBuffer());
				document.fonts.add(await face.load());
			}),
		]);
	}

	font(file, em) {
		return `${em}px ${this.families.get(file) ?? 'sans-serif'}, ${this.families.get('TwemojiMozilla.ttf') ?? 'sans-serif'}`;
	}

	readRig(json) {
		const tris = new Uint16Array(fromBase64(json.tris));
		const positions = new Float32Array(fromBase64(json.positions)), normals = new Float32Array(fromBase64(json.normals));
		const uvs = new Float32Array(fromBase64(json.uvs)), skin = new Uint8Array(fromBase64(json.skin));
		const names = {};
		const bones = list(json.bones).map((bone, i) => {
			const [x, y, z, qx, qy, qz, qw] = bone.cframe;
			names[bone.name] = i;
			return { name: bone.name, rest: new THREE.Matrix4().compose(
				new THREE.Vector3(x, y, z), new THREE.Quaternion(qx, qy, qz, qw), new THREE.Vector3(1, 1, 1)) };
		});
		return { index: tris, positions, normals, uvs, skin, bones };
	}

	// The picture an image property names, as a canvas.
	canvas(ref) {
		if (!ref) return null;
		if (ref.form) return this.canvases.get(`form:${ref.form}`);
		if (ref.file) return this.canvases.get(ref.file);
		const key = `${this.group}/${ref.i}`;
		let canvas = this.canvases.get(key);
		if (!canvas) {
			const group = list(this.scene.groups)[this.group];
			const image = group.images[ref.i];
			const pixels = new Uint8ClampedArray(this.bin, group.base + image.at, image.w * image.h * 4);
			canvas = toCanvas(new ImageData(pixels, image.w, image.h));
			this.canvases.set(key, canvas);
		}
		return canvas;
	}

	texture(ref) {
		const canvas = this.canvas(ref);
		if (!canvas) return null;
		let texture = this.textures.get(canvas);
		if (!texture) {
			texture = this.wrap(canvas);
			this.textures.set(canvas, texture);
		}
		return texture;
	}

	// A map of a SurfaceAppearance made at run time, byte for byte. Like the engine's live pictures it has no smaller
	// copies for the distance, so what flickers there flickers here.
	map(ref, colour) {
		if (!ref) return null;
		if (ref.i === undefined) return this.texture(ref);
		const key = `${this.group}/${ref.i}/raw`;
		let made = this.textures.get(key);
		if (!made) {
			const group = list(this.scene.groups)[this.group], image = group.images[ref.i];
			const pixels = new Uint8Array(this.bin.slice(group.base + image.at, group.base + image.at + image.w * image.h * 4));
			made = new THREE.DataTexture(pixels, image.w, image.h);
			if (colour) made.colorSpace = THREE.SRGBColorSpace;
			made.wrapS = made.wrapT = THREE.RepeatWrapping;
			made.magFilter = made.minFilter = THREE.LinearFilter;
			made.needsUpdate = true;
			this.textures.set(key, made);
		}
		return made;
	}

	wrap(canvas) {
		// Clear pixels take their neighbours' colour, or every soft edge gets a dark rim from the smaller copies.
		const texture = new THREE.CanvasTexture(canvas);
		texture.colorSpace = THREE.SRGBColorSpace;
		texture.wrapS = texture.wrapT = THREE.RepeatWrapping;
		texture.anisotropy = 8;
		texture.flipY = false;
		return texture;
	}

	// A mesh made at run time.
	mesh(index) {
		const key = `${this.group}/${index}`;
		let made = this.geometries.get(key);
		if (!made) {
			const group = list(this.scene.groups)[this.group];
			const m = group.meshes[index];
			const n = m.n;
			if (group.base + m.c + n * 4 > this.bin.byteLength) throw new Error(`mesh ${index}: ${JSON.stringify(m)} in ${this.bin.byteLength}`);
			const floats = (at, size) => new Float32Array(this.bin, group.base + at, n * size);
			const bytes = new Uint8Array(this.bin, group.base + m.c, n * 4);
			const color = new Float32Array(n * 4);
			for (let i = 0; i < n * 4; i++) color[i] = (i & 3) === 3 ? bytes[i] / 255 : LINEAR[bytes[i]];
			made = {
				min: m.min, max: m.max, alpha: m.alpha,
				positions: floats(m.p, 3), normals: floats(m.nr, 3), uvs: floats(m.uv, 2), color,
				skin: m.sk === undefined ? null : new Uint8Array(this.bin, group.base + m.sk, n * 8),
				bones: list(m.bones).map((bone) => ({ name: bone.name, rest: matrix(bone.cf) })),
			};
			this.geometries.set(key, made);
		}
		return made;
	}

	fileMesh(ref) {
		const rig = this.rigs.get(ref.form);
		return rig && { ...rig, min: ref.min, max: ref.max };
	}
}

// CFrame:GetComponents() as a matrix.
export function matrix(cf) {
	return new THREE.Matrix4().set(
		cf[3], cf[4], cf[5], cf[0], cf[6], cf[7], cf[8], cf[1], cf[9], cf[10], cf[11], cf[2], 0, 0, 0, 1);
}

// A ColorSequence at t, in linear light.
export function colorAt(keys, t) {
	let i = 1;
	while (i < keys.length - 1 && keys[i][0] < t) i++;
	const a = keys[i - 1], b = keys[Math.min(i, keys.length - 1)];
	const u = b[0] > a[0] ? Math.min(1, Math.max(0, (t - a[0]) / (b[0] - a[0]))) : 1;
	return [1, 2, 3].map((k) => toLinear(a[k]) * (1 - u) + toLinear(b[k]) * u);
}

// A NumberSequence at t; `seed` 0 to 1 picks a place inside the envelope.
export function numberAt(keys, t, seed = 0.5) {
	let i = 1;
	while (i < keys.length - 1 && keys[i][0] < t) i++;
	const a = keys[i - 1], b = keys[Math.min(i, keys.length - 1)];
	const u = b[0] > a[0] ? Math.min(1, Math.max(0, (t - a[0]) / (b[0] - a[0]))) : 1;
	const at = (k) => k[1] + (k[2] ?? 0) * (seed * 2 - 1);
	return at(a) * (1 - u) + at(b) * u;
}
