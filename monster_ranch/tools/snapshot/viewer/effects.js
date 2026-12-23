// Beams, trails and particles as triangles in the world, lit and blended the way their properties say.
import * as THREE from 'three';
import { colorAt, matrix, numberAt, list } from './assets.js';

const programs = new Map();
function glow(texture, emission) {
	const key = `${texture?.id}|${emission}`;
	if (!programs.has(key)) {
		programs.set(key, new THREE.ShaderMaterial({
			uniforms: { map: { value: texture }, emission: { value: emission }, fogColor: { value: null }, fogNear: { value: 0 }, fogFar: { value: 0 } },
			vertexShader: `
				attribute vec4 tint; varying vec4 vTint; varying vec2 vUv; varying float vFogDepth;
				void main() { vTint = tint; vUv = uv; vec4 p = modelViewMatrix * vec4(position, 1.0); vFogDepth = -p.z; gl_Position = projectionMatrix * p; }`,
			// LightEmission 0 covers what is behind it, 1 adds to it: one blend does both with colours times alpha.
			fragmentShader: `
				uniform sampler2D map; uniform float emission; uniform vec3 fogColor; uniform float fogNear, fogFar;
				varying vec4 vTint; varying vec2 vUv; varying float vFogDepth;
				void main() {
					vec4 c = vTint; ${texture ? 'c *= texture2D(map, vUv);' : ''}
					float f = fogFar == 0.0 ? 0.0 : fogFar > 0.0 ? clamp((vFogDepth - fogNear) / (fogFar - fogNear), 0.0, 1.0) : 1.0 - exp(min(0.0, (vFogDepth - fogNear) * fogFar));
					c.rgb = mix(c.rgb, fogColor * (1.0 - emission), f);
					c.a *= 1.0 - f * emission;
					gl_FragColor = vec4(c.rgb * c.a, c.a * (1.0 - emission));
				}`,
			transparent: true, depthWrite: false, side: THREE.DoubleSide,
			blending: THREE.CustomBlending, blendSrc: THREE.OneFactor, blendDst: THREE.OneMinusSrcAlphaFactor, blendEquation: THREE.AddEquation,
		}));
	}
	return programs.get(key);
}

function build(quads, texture, emission) {
	const n = quads.length;
	if (!n) return null;
	const centre = new THREE.Vector3();
	for (const q of quads) centre.add(q[0]).add(q[2]);
	centre.divideScalar(n * 2);
	const position = new Float32Array(n * 12), uv = new Float32Array(n * 8), tint = new Float32Array(n * 16), index = [];
	quads.forEach((q, i) => {
		for (let k = 0; k < 4; k++) {
			position.set([q[k].x - centre.x, q[k].y - centre.y, q[k].z - centre.z], (i * 4 + k) * 3);
			uv.set(q[4][k], (i * 4 + k) * 2);
			tint.set(k < 2 ? q[5] : q[6] ?? q[5], (i * 4 + k) * 4);
		}
		index.push(i * 4, i * 4 + 1, i * 4 + 2, i * 4, i * 4 + 2, i * 4 + 3);
	});
	const geometry = new THREE.BufferGeometry();
	geometry.setAttribute('position', new THREE.BufferAttribute(position, 3));
	geometry.setAttribute('uv', new THREE.BufferAttribute(uv, 2));
	geometry.setAttribute('tint', new THREE.BufferAttribute(tint, 4));
	geometry.setIndex(index);
	const mesh = new THREE.Mesh(geometry, glow(texture, emission));
	mesh.position.copy(centre);
	mesh.renderOrder = 2;
	mesh.frustumCulled = false;
	mesh.userData.own = true;
	return mesh;
}

export class Effects {
	constructor(assets) {
		this.assets = assets;
	}

	// lit: how bright white is here, for things that take part in the light (LightInfluence).
	make(shot, eye, lit, fog) {
		const out = [];
		this.eye = new THREE.Vector3().setFromMatrixPosition(eye);
		this.right = new THREE.Vector3().setFromMatrixColumn(eye, 0);
		this.up = new THREE.Vector3().setFromMatrixColumn(eye, 1);
		this.lit = lit;
		for (const beam of list(shot.beams)) out.push(this.beam(beam, shot.time));
		for (const trail of list(shot.trails)) out.push(this.trail(trail));
		for (const emitter of list(shot.emitters)) out.push(this.emitter(emitter));
		const made = out.filter(Boolean);
		for (const mesh of made) {
			const u = mesh.material.uniforms;
			u.fogColor.value = fog.color ?? new THREE.Vector3();
			u.fogNear.value = fog.start;
			u.fogFar.value = fog.color ? fog.end : 0;
		}
		return made;
	}

	tint(e, t, seed) {
		const c = colorAt(e.c, t), k = (e.br ?? 1) * (1 + (this.lit - 1) * (e.li ?? 0));
		return [c[0] * k, c[1] * k, c[2] * k, 1 - Math.min(1, Math.max(0, numberAt(e.t, t, seed)))];
	}

	ribbon(e, rows, length) {
		const quads = [];
		const stretch = e.mode === 'Stretch';
		for (let i = 1; i < rows.length; i++) {
			const a = rows[i - 1], b = rows[i];
			if (a.cut) continue;
			const v = (r) => (stretch ? r.t * (e.len ?? 1) : (r.at / Math.max(e.len ?? 1, 0.01))) - (e.shift ?? 0);
			quads.push([a.l, a.r, b.r, b.l, [[0, v(a)], [1, v(a)], [1, v(b)], [0, v(b)]], this.tint(e, a.t), this.tint(e, b.t)]);
		}
		return build(quads, this.assets.texture(e.img), e.le ?? 0);
	}

	beam(e, time) {
		const a = matrix(e.a), b = matrix(e.b);
		const p0 = new THREE.Vector3().setFromMatrixPosition(a), p3 = new THREE.Vector3().setFromMatrixPosition(b);
		const p1 = new THREE.Vector3().setFromMatrixColumn(a, 0).multiplyScalar(e.c0).add(p0);
		const p2 = new THREE.Vector3().setFromMatrixColumn(b, 0).multiplyScalar(-e.c1).add(p3);
		const curve = new THREE.CubicBezierCurve3(p0, p1, p2, p3);
		const za = new THREE.Vector3().setFromMatrixColumn(a, 2), zb = new THREE.Vector3().setFromMatrixColumn(b, 2);
		const count = Math.max(1, Math.min(1000, e.seg)), rows = [];
		let at = 0, last = p0;
		for (let i = 0; i <= count; i++) {
			const t = i / count, p = curve.getPoint(t), along = curve.getTangent(t);
			const view = this.eye.clone().sub(p).normalize();
			const side = e.face ? along.clone().cross(view) : za.clone().lerp(zb, t);
			if (side.lengthSq() < 1e-8) side.set(0, 1, 0);
			side.normalize().multiplyScalar((e.w0 + (e.w1 - e.w0) * t) / 2);
			at += p.distanceTo(last);
			last = p;
			p.addScaledVector(view, e.z ?? 0);
			rows.push({ l: p.clone().sub(side), r: p.clone().add(side), t, at });
		}
		return this.ribbon({ ...e, shift: ((time ?? 0) % 1000) * (e.speed ?? 0) }, rows);
	}

	trail(e) {
		const rows = [];
		let at = 0, last = null;
		for (const [pa, pb, age, cut] of e.pts) {
			const a = new THREE.Vector3(...pa), b = new THREE.Vector3(...pb), mid = a.clone().add(b).multiplyScalar(0.5);
			const t = Math.min(1, age / Math.max(e.life, 0.001));
			const width = numberAt(e.ws, t);
			if (last) at += mid.distanceTo(last);
			let half = b.clone().sub(a).multiplyScalar(width / 2);
			if (e.face && last) {
				const long = half.length();
				half = mid.clone().sub(last).cross(this.eye.clone().sub(mid)).normalize().multiplyScalar(long);
			}
			last = mid;
			rows.push({ l: mid.clone().sub(half), r: mid.clone().add(half), t, at, cut });
		}
		// `cut` belongs to the older point: no quad between it and the next newer one.
		for (let i = 0; i < rows.length - 1; i++) rows[i].cut = rows[i + 1].cut;
		return this.ribbon(e, rows);
	}

	emitter(e) {
		const quads = [];
		const grid = { Grid2x2: 2, Grid4x4: 4, Grid8x8: 8 }[e.book] ?? 1;
		const v = new THREE.Vector3(), at = new THREE.Vector3();
		for (const [x, y, z, vx, vy, vz, t, rot, seed, age] of list(e.ps)) {
			at.set(x, y, z);
			const size = Math.max(0, numberAt(e.s, t, seed)), squash = numberAt(e.q, t, seed);
			const w = size * (squash > 0 ? 1 / (1 + squash) : 1 - squash), h = size * (squash > 0 ? 1 + squash : 1 / (1 - squash));
			let right = this.right, up = this.up;
			const toEye = this.eye.clone().sub(at).normalize();
			if (e.face === 'FacingCameraWorldUp') {
				up = new THREE.Vector3(0, 1, 0);
				right = up.clone().cross(toEye).normalize();
			} else if (e.face === 'VelocityParallel' && v.set(vx, vy, vz).lengthSq() > 1e-8) {
				up = v.clone().normalize();
				right = up.clone().cross(toEye).normalize();
			} else if (e.face === 'VelocityPerpendicular' && v.set(vx, vy, vz).lengthSq() > 1e-8) {
				right = v.clone().cross(Math.abs(v.y) > 0.99 * v.length() ? new THREE.Vector3(1, 0, 0) : new THREE.Vector3(0, 1, 0)).normalize();
				up = right.clone().cross(v).normalize();
			}
			const a = (-rot * Math.PI) / 180, c = Math.cos(a), s = Math.sin(a);
			const r = right.clone().multiplyScalar(c).addScaledVector(up, s).multiplyScalar(w / 2);
			const u = up.clone().multiplyScalar(c).addScaledVector(right, -s).multiplyScalar(h / 2);
			at.addScaledVector(toEye, e.z ?? 0);
			const corner = (i, j) => at.clone().addScaledVector(r, i).addScaledVector(u, j);
			let cell = 0;
			if (grid > 1) {
				const frames = grid * grid, passed = (e.bookRate ?? 1) * age;
				cell = e.bookMode === 'OneShot' ? Math.min(frames - 1, Math.floor(t * frames))
					: e.bookMode === 'Random' ? Math.floor(((seed * 7919 + Math.floor(passed) * 0.618) % 1) * frames)
						: Math.floor(passed) % frames;
			}
			const u0 = (cell % grid) / grid, v0 = Math.floor(cell / grid) / grid, d = 1 / grid;
			const tint = this.tint(e, t, seed);
			quads.push([corner(-1, 1), corner(1, 1), corner(1, -1), corner(-1, -1), [[u0, v0], [u0 + d, v0], [u0 + d, v0 + d], [u0, v0 + d]], tint]);
			quads.at(-1).far = this.eye.distanceToSquared(at);
		}
		quads.sort((a, b) => b.far - a.far);
		return build(quads, this.assets.texture(e.img), e.le ?? 0);
	}
}
