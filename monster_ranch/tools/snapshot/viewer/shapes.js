// The shapes a part can have, one stud long in every direction, and the quads of decals on them.
import * as THREE from 'three';

function solid(faces) {
	// faces: lists of corners, counter-clockwise from outside; flat normals.
	const position = [], normal = [], uv = [];
	const a = new THREE.Vector3(), b = new THREE.Vector3(), c = new THREE.Vector3();
	for (const face of faces) {
		a.set(...face[0]); b.set(...face[1]).sub(a); c.set(...face[2]).sub(a);
		const n = b.cross(c).normalize();
		for (let i = 2; i < face.length; i++) for (const p of [face[0], face[i - 1], face[i]]) {
			position.push(...p);
			normal.push(n.x, n.y, n.z);
			uv.push(p[0] + 0.5, 0.5 - p[1]);
		}
	}
	const geometry = new THREE.BufferGeometry();
	geometry.setAttribute('position', new THREE.Float32BufferAttribute(position, 3));
	geometry.setAttribute('normal', new THREE.Float32BufferAttribute(normal, 3));
	geometry.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
	return geometry;
}

const h = 0.5;
const MAKERS = {
	block: () => new THREE.BoxGeometry(1, 1, 1),
	ball: () => new THREE.SphereGeometry(h, 48, 32),
	cylinder: () => new THREE.CylinderGeometry(h, h, 1, 48).rotateZ(Math.PI / 2),
	upright: () => new THREE.CylinderGeometry(h, h, 1, 48),
	// The slope faces up and to the front (-z), the back is a full wall.
	wedge: () => solid([
		[[-h, -h, -h], [h, -h, -h], [h, -h, h], [-h, -h, h]],
		[[-h, -h, h], [h, -h, h], [h, h, h], [-h, h, h]],
		[[-h, -h, -h], [-h, h, h], [h, h, h], [h, -h, -h]],
		[[-h, -h, -h], [-h, -h, h], [-h, h, h]],
		[[h, -h, -h], [h, h, h], [h, -h, h]],
	]),
	// The high corner is at the right front.
	corner: () => solid([
		[[-h, -h, -h], [h, -h, -h], [h, -h, h], [-h, -h, h]],
		[[h, -h, -h], [-h, -h, -h], [h, h, -h]],
		[[h, -h, h], [h, -h, -h], [h, h, -h]],
		[[-h, -h, h], [h, -h, h], [h, h, -h]],
		[[-h, -h, -h], [-h, -h, h], [h, h, -h]],
	]),
	// A classic head: a cylinder with rounded edges.
	head: () => {
		const points = [new THREE.Vector2(0, -h)];
		for (let i = 0; i <= 8; i++) points.push(new THREE.Vector2(0.3 + 0.2 * Math.sin((i * Math.PI) / 16), -0.3 - 0.2 * Math.cos((i * Math.PI) / 16)));
		for (let i = 0; i <= 8; i++) points.push(new THREE.Vector2(0.3 + 0.2 * Math.cos((i * Math.PI) / 16), 0.3 + 0.2 * Math.sin((i * Math.PI) / 16)));
		points.push(new THREE.Vector2(0, h));
		return new THREE.LatheGeometry(points, 40);
	},
	truss: () => {
		const bars = [];
		const bar = (x, y, z, sx, sy, sz) => bars.push(new THREE.BoxGeometry(sx, sy, sz).translate(x, y, z));
		for (const x of [-0.42, 0.42]) for (const z of [-0.42, 0.42]) bar(x, 0, z, 0.14, 1, 0.14);
		for (const y of [-0.42, 0, 0.42]) for (const s of [-0.42, 0.42]) { bar(0, y, s, 1, 0.08, 0.1); bar(s, y, 0, 0.1, 0.08, 1); }
		const position = [], normal = [], uv = [], index = [];
		for (const b of bars) {
			const base = position.length / 3;
			position.push(...b.attributes.position.array); normal.push(...b.attributes.normal.array); uv.push(...b.attributes.uv.array);
			index.push(...Array.from(b.index.array, (i) => i + base));
		}
		const g = new THREE.BufferGeometry();
		g.setAttribute('position', new THREE.Float32BufferAttribute(position, 3));
		g.setAttribute('normal', new THREE.Float32BufferAttribute(normal, 3));
		g.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
		g.setIndex(index);
		return g;
	},
};

const made = new Map();
export function shape(name) {
	if (!made.has(name)) made.set(name, MAKERS[name]());
	return made.get(name);
}

// face: [normal axis, sign, u axis and sign, v axis and sign]: u to the right and v down for someone who looks at it.
export const FACES = {
	Front: [2, -1, 0, -1, 1, -1], Back: [2, 1, 0, 1, 1, -1], Right: [0, 1, 2, -1, 1, -1],
	Left: [0, -1, 2, 1, 1, -1], Top: [1, 1, 0, -1, 2, -1], Bottom: [1, -1, 0, -1, 2, 1],
};

// The triangles of a shape that look towards one face, with the picture laid over them from that side.
export function decal(name, face, size, tile) {
	const key = `${name}|${face}|${tile ? [size, tile] : ''}`;
	if (made.has(key)) return made.get(key);
	const [axis, sign, ua, us, va, vs] = FACES[face] ?? FACES.Front;
	const source = shape(name).index ? shape(name).toNonIndexed() : shape(name);
	const p = source.attributes.position.array, n = source.attributes.normal.array;
	const position = [], normal = [], uv = [];
	for (let t = 0; t < p.length; t += 9) {
		const facing = [0, 1, 2].map((k) => (n[t + k] + n[t + 3 + k] + n[t + 6 + k]) / size[k]);
		const strongest = [0, 1, 2].reduce((best, k) => (Math.abs(facing[k]) > Math.abs(facing[best]) + 1e-4 ? k : best), name === 'wedge' ? 1 : 0);
		if (strongest !== axis || Math.sign(facing[axis]) !== sign) continue;
		for (let v = t; v < t + 9; v += 3) {
			position.push(p[v], p[v + 1], p[v + 2]);
			normal.push(n[v], n[v + 1], n[v + 2]);
			let a = p[v + ua] * us + 0.5, b = p[v + va] * vs + 0.5;
			if (tile) {
				a = (a * size[ua] + tile[2]) / tile[0];
				b = (b * size[va] + tile[3]) / tile[1];
			}
			uv.push(a, b);
		}
	}
	const geometry = new THREE.BufferGeometry();
	geometry.setAttribute('position', new THREE.Float32BufferAttribute(position, 3));
	geometry.setAttribute('normal', new THREE.Float32BufferAttribute(normal, 3));
	geometry.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
	made.set(key, geometry);
	return geometry;
}
