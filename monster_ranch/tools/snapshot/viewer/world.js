// One shot of the 3D world as a canvas: parts, lights, sky, effects, then the post effects.
import * as THREE from 'three';
import { matrix, toLinear, list } from './assets.js';
import { material, patchShaders } from './materials.js';
import { shape, decal, FACES } from './shapes.js';
import { daylight, makeSky, setSky } from './sky.js';
import { Effects } from './effects.js';
import { Post } from './post.js';

patchShaders();
const linear = (c) => c.map(toLinear);
const NEAREST_LAMPS = 24;

export class World {
	constructor(assets, width, height, ratio) {
		Object.assign(this, { assets, width, height, ratio });
		const renderer = new THREE.WebGLRenderer({ antialias: false, alpha: true, preserveDrawingBuffer: true, powerPreference: 'high-performance' });
		renderer.setPixelRatio(1);
		renderer.outputColorSpace = THREE.LinearSRGBColorSpace; // post.js writes the picture's colours itself
		renderer.toneMapping = THREE.NoToneMapping;
		renderer.shadowMap.type = THREE.PCFShadowMap;
		renderer.info.autoReset = false;
		this.renderer = renderer;
		const debug = renderer.getContext().getExtension('WEBGL_debug_renderer_info');
		this.gpu = debug ? renderer.getContext().getParameter(debug.UNMASKED_RENDERER_WEBGL).slice(0, 80) : '?';
		this.post = new Post(renderer);
		this.effects = new Effects(assets);
		this.sky = makeSky();
		this.pmrem = new THREE.PMREMGenerator(renderer);
		this.mirrors = new Map();
		this.boards = new Map();
	}

	// ── Things ──

	posed(source, scale, bones) {
		// Every corner goes with its bones: now * inverse of the rest place, in the part's own space.
		const { min, max } = source;
		const mid = [0, 1, 2].map((k) => (min[k] + max[k]) / 2);
		const move = source.bones.map((bone) => {
			const rest = bone.rest.clone();
			const e = rest.elements;
			for (let k = 0; k < 3; k++) e[12 + k] = (e[12 + k] - mid[k]) * scale[k];
			const now = bones?.[bone.name];
			return now ? matrix(now).multiply(rest.invert()).elements : null;
		});
		const { positions: p, normals: n, skin } = source, count = p.length / 3;
		const position = new Float32Array(p.length), normal = new Float32Array(p.length);
		for (let i = 0; i < count; i++) {
			const x = (p[i * 3] - mid[0]) * scale[0], y = (p[i * 3 + 1] - mid[1]) * scale[1], z = (p[i * 3 + 2] - mid[2]) * scale[2];
			const nx = n[i * 3], ny = n[i * 3 + 1], nz = n[i * 3 + 2];
			let ox = 0, oy = 0, oz = 0, mx = 0, my = 0, mz = 0, total = 0;
			for (let k = 0; k < 4; k++) {
				const w = skin[i * 8 + 4 + k] / 255;
				if (!w) continue;
				const m = move[skin[i * 8 + k]];
				total += w;
				if (!m) {
					ox += w * x; oy += w * y; oz += w * z; mx += w * nx; my += w * ny; mz += w * nz;
					continue;
				}
				ox += w * (m[0] * x + m[4] * y + m[8] * z + m[12]);
				oy += w * (m[1] * x + m[5] * y + m[9] * z + m[13]);
				oz += w * (m[2] * x + m[6] * y + m[10] * z + m[14]);
				mx += w * (m[0] * nx + m[4] * ny + m[8] * nz);
				my += w * (m[1] * nx + m[5] * ny + m[9] * nz);
				mz += w * (m[2] * nx + m[6] * ny + m[10] * nz);
			}
			if (total < 0.01) { ox = x; oy = y; oz = z; mx = nx; my = ny; mz = nz; total = 1; }
			position.set([ox / total, oy / total, oz / total], i * 3);
			normal.set([mx, my, mz], i * 3);
		}
		return this.buffers(source, position, normal);
	}

	buffers(source, position, normal) {
		const geometry = new THREE.BufferGeometry();
		geometry.setAttribute('position', new THREE.BufferAttribute(position, 3));
		geometry.setAttribute('normal', new THREE.BufferAttribute(normal, 3));
		geometry.setAttribute('uv', new THREE.BufferAttribute(source.uvs, 2));
		if (source.color) geometry.setAttribute('color', new THREE.BufferAttribute(source.color, 4));
		if (source.index) geometry.setIndex(new THREE.BufferAttribute(source.index, 1));
		return geometry;
	}

	// -> geometry, and the scale the mesh object needs
	meshOf(ref, size, bones) {
		const source = ref.i === undefined ? this.assets.fileMesh(ref) : this.assets.mesh(ref.i);
		if (!source) return null;
		const { min, max } = source;
		const scale = [0, 1, 2].map((k) => size[k] / Math.max(max[k] - min[k], 1e-6));
		if (bones && source.skin) {
			const geometry = this.posed(source, scale, bones);
			this.waste.push(geometry);
			return { geometry, scale: [1, 1, 1], source };
		}
		source.still ??= this.buffers(source, source.positions, source.normals).translate(
			-(min[0] + max[0]) / 2, -(min[1] + max[1]) / 2, -(min[2] + max[2]) / 2);
		return { geometry: source.still, scale, source };
	}

	part(part) {
		const group = new THREE.Group();
		group.matrixAutoUpdate = false;
		group.matrix.copy(matrix(part.cf));
		let color = linear(part.c), kind = part.k, size = part.s, geometry, scale = size, offset = [0, 0, 0], picture = part.tex, vertex = false, tint = false;
		const special = part.special;
		if (special) {
			const s = special.s;
			offset = special.o;
			size = scale = [size[0] * s[0], size[1] * s[1], size[2] * s[2]];
			kind = { Head: 'head', Sphere: 'ball', Wedge: 'wedge', Cylinder: 'cylinder', CylinderMesh: 'upright' }[special.k] ?? 'block';
			if (kind === 'head') { const d = Math.min(part.s[0], part.s[2]); scale = [d * s[0], part.s[1] * s[1], d * s[2]]; }
			if (special.k === 'FileMesh') {
				const made = special.mesh && this.meshOf(special.mesh, [0, 1, 2].map((k) => (special.mesh.max[k] - special.mesh.min[k]) * s[k]));
				if (made) ({ geometry, scale } = made);
				picture = special.tex;
				tint = true;
				color = special.vc.map((v) => toLinear(Math.min(1, v)));
			}
		} else if (kind === 'ball') scale = Array(3).fill(Math.min(...size));
		else if (kind === 'cylinder') { const d = Math.min(size[1], size[2]); scale = [size[0], d, d]; }
		else if (kind === 'mesh') {
			const made = this.meshOf(part.mesh, size, part.bones);
			if (made) {
				({ geometry, scale } = made);
				vertex = Boolean(made.source.color) && !part.bare;
				tint = part.bare === true;
			} else kind = 'block';
		}
		geometry ??= shape(kind);
		const surface = part.surface;
		// Relief, shine and a see-through picture over the paint: the material below counts for nothing.
		const skin = surface && surface.alpha !== 'Transparency' && (surface.normal || surface.rough) && {
			over: this.assets.map(surface.img, true), normal: this.assets.map(surface.normal), rough: this.assets.map(surface.rough),
			metal: this.assets.map(surface.metal),
		};
		if (skin) picture = null;
		else if (surface?.img) {
			picture = surface.img;
			color = surface.alpha === 'Transparency' ? linear(surface.c) : color;
		}
		const look = {
			m: part.m, c: color, t: Math.min(1, part.t), r: part.r ?? 0, ds: part.ds, vertex, tint,
			map: picture ? this.assets.texture(picture) : null, skin, cut: surface?.alpha === 'Transparency' && Boolean(surface.img),
		};
		const add = (g, m, s) => {
			const mesh = new THREE.Mesh(g, m);
			mesh.scale.set(...s);
			mesh.position.set(...offset);
			mesh.renderOrder = m.userData.order;
			group.add(mesh);
			return mesh;
		};
		if (part.t < 1) {
			const mesh = add(geometry, material(look), scale);
			mesh.castShadow = part.sh && part.t < 0.5 && part.m !== 'Neon' && part.m !== 'ForceField';
			mesh.receiveShadow = part.m !== 'Neon' && part.m !== 'ForceField';
			group.userData.body = mesh;
		}
		for (const [i, d] of list(part.decals).entries()) {
			const texture = this.assets.texture(d.img);
			if (!texture) continue;
			const g = kind === 'mesh' ? geometry : decal(kind, d.f, scale, d.tile);
			const mesh = add(g, material({ m: part.m === 'Neon' ? 'Neon' : 'SmoothPlastic', c: linear(d.c), t: d.t, r: 0, map: texture, cut: true, decal: 1 + (d.z ?? 1) + i * 0.1 }), scale);
			mesh.receiveShadow = true;
		}
		group.updateMatrixWorld(true);
		return group;
	}

	lamp(light) {
		const color = new THREE.Color(...linear(light.c));
		const power = light.b * Math.PI * 0.9;
		let lamp;
		if (light.k === 'PointLight') lamp = new THREE.PointLight(color, power, light.range, 0);
		else {
			lamp = new THREE.SpotLight(color, power, light.range + (light.area ?? 0), Math.min(1.5, (light.angle * Math.PI) / 360), 0.35, 0);
			lamp.target.position.set(...light.p).add(new THREE.Vector3(...light.d));
			lamp.target.updateMatrixWorld();
		}
		lamp.position.set(...light.p);
		return lamp;
	}

	// The sun's shadow map covers what the camera sees of the things that throw shadows.
	shade(lamp, camera, groups, softness) {
		let far = 20;
		const sphere = new THREE.Sphere(), at = new THREE.Vector3();
		const frustum = new THREE.Frustum().setFromProjectionMatrix(new THREE.Matrix4().multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse));
		for (const group of groups) {
			const mesh = group.userData.body;
			if (!mesh?.castShadow) continue;
			mesh.geometry.boundingSphere ?? mesh.geometry.computeBoundingSphere();
			sphere.copy(mesh.geometry.boundingSphere).applyMatrix4(mesh.matrixWorld);
			if (sphere.radius > 250 || !frustum.intersectsSphere(sphere)) continue;
			far = Math.max(far, at.copy(sphere.center).applyMatrix4(camera.matrixWorldInverse).z * -1 + sphere.radius * 1.5);
		}
		far = Math.min(far, 420);
		const t = Math.tan((camera.fov * Math.PI) / 360), wide = Math.hypot(t, t * camera.aspect);
		// The smallest ball around the pyramid from the eye to `far`.
		const depth = Math.min(far, (far * (1 + wide * wide)) / 2), radius = Math.hypot(far - depth, Math.min(far * wide, depth === far ? far * wide : Infinity));
		const centre = new THREE.Vector3(0, 0, -depth).applyMatrix4(camera.matrixWorld);
		const map = lamp.shadow, side = 4096, texel = (2 * radius) / side;
		Object.assign(map.camera, { left: -radius, right: radius, top: radius, bottom: -radius, near: 1, far: 1200 + radius * 2 });
		map.camera.updateProjectionMatrix();
		map.mapSize.set(side, side);
		map.radius = Math.max(0.8, (0.06 + softness * 0.95) / texel);
		map.normalBias = Math.max(0.03, texel * 1.5);
		map.bias = -0.0002;
		// Steps of whole texels, or edges would crawl from shot to shot.
		const view = new THREE.Matrix4().lookAt(lamp.position, new THREE.Vector3(), new THREE.Vector3(0, 1, 0));
		centre.applyMatrix4(view.clone().invert());
		centre.x = Math.round(centre.x / texel) * texel;
		centre.y = Math.round(centre.y / texel) * texel;
		centre.applyMatrix4(view);
		lamp.target.position.copy(centre);
		lamp.position.normalize().multiplyScalar(1200 + radius).add(centre);
		lamp.target.updateMatrixWorld();
		lamp.castShadow = true;
	}

	// ── A shot ──

	draw(shot, boards) {
		const { renderer, width, height, ratio } = this;
		this.waste = [];
		const camera = new THREE.PerspectiveCamera(shot.cam.fov, width / height, 0.1, 12000);
		camera.matrixAutoUpdate = false;
		camera.matrix.copy(matrix(shot.cam.cf));
		camera.updateMatrixWorld(true);
		const light = daylight(shot), l = shot.lighting;
		const scene = new THREE.Scene();
		scene.matrixWorldAutoUpdate = false;
		setSky(this.sky, light);
		scene.add(this.sky);
		if (light.fog) scene.fog = new THREE.Fog(new THREE.Color(light.fog.x, light.fog.y, light.fog.z), light.start, light.end);

		const lamp = new THREE.DirectionalLight(new THREE.Color(...light.lampColor), light.strength * Math.PI);
		lamp.position.copy(light.lamp);
		scene.add(lamp, lamp.target, new THREE.AmbientLight(new THREE.Color(...light.ambient), Math.PI));
		if (l.EnvironmentDiffuseScale > 0) {
			const half = light.low.clone().add(light.top).multiplyScalar(0.5);
			scene.add(new THREE.HemisphereLight(new THREE.Color(...half), new THREE.Color(...half.clone().multiplyScalar(0.45)), Math.PI * 0.55 * l.EnvironmentDiffuseScale));
		}
		// Foil and Metal mirror the sky even when the surroundings are switched off, only weaker.
		if (!this.mirrors.has(light.key)) {
			const around = new THREE.Scene();
			around.add(this.sky);
			this.mirrors.set(light.key, this.pmrem.fromScene(around, 0, 0.1, 10).texture);
			scene.add(this.sky);
		}
		scene.environment = this.mirrors.get(light.key);
		scene.environmentIntensity = 0.25 + 0.75 * l.EnvironmentSpecularScale;

		const eye = new THREE.Vector3().setFromMatrixPosition(camera.matrixWorld);
		const lamps = list(shot.lights).map((x) => [Math.hypot(x.p[0] - eye.x, x.p[1] - eye.y, x.p[2] - eye.z) - x.range, x]);
		lamps.sort((a, b) => a[0] - b[0]);
		if (lamps.length > NEAREST_LAMPS) this.assets.warn(`${shot.label}: ${lamps.length} lights, only the nearest ${NEAREST_LAMPS} are drawn`);
		for (const [, x] of lamps.slice(0, NEAREST_LAMPS)) {
			const made = this.lamp(x);
			made.updateMatrixWorld();
			scene.add(made);
		}

		const parts = list(shot.parts).map((part) => this.part(part));
		for (const group of parts) scene.add(group);
		const lit = Math.min(1.5, light.ambient.y + light.strength * 0.7 + 0.3 * l.EnvironmentDiffuseScale * light.low.y);
		for (const mesh of this.effects.make(shot, camera.matrixWorld, lit, { color: light.fog, start: light.start, end: light.end })) {
			scene.add(mesh);
			this.waste.push(mesh.geometry);
			mesh.updateMatrixWorld(true);
		}
		for (const board of boards) if (!board.top) this.board(scene, camera, board, lit);

		lamp.updateMatrixWorld();
		const shadows = l.GlobalShadows && l.LightingStyle !== 'Soft' && light.strength > 0;
		renderer.shadowMap.enabled = shadows;
		if (shadows) this.shade(lamp, camera, parts, l.ShadowSoftness);
		lamp.updateMatrixWorld();

		const w = Math.round(width * ratio), h = Math.round(height * ratio);
		const marks = list(shot.highlights).map((x) => ({ ...x, meshes: x.parts.map((i) => parts[i]?.userData.body).filter(Boolean) }));
		const post = Array.isArray(shot.post) ? {} : shot.post;
		this.post.draw(scene, camera, { w, h, ratio, post, marks, light, exposure: 2 ** (l.ExposureCompensation ?? 0) });
		scene.traverse((o) => o.isLight && o.dispose());
		for (const geometry of this.waste) geometry.dispose();
		return renderer.domElement;
	}

	// Interface on a face of a part or in the air.
	board(scene, camera, board, lit) {
		const texture = this.assets.wrap(board.canvas);
		texture.wrapS = texture.wrapT = THREE.ClampToEdgeWrapping; // or its left edge shines through at its right one: seams in the sky
		const glow = 1 + (lit - 1) * (board.layer.influence ?? 0);
		const plate = new THREE.MeshBasicMaterial({ map: texture, transparent: true, depthWrite: false, color: new THREE.Color(glow, glow, glow).multiplyScalar(board.layer.bright ?? 1), fog: board.layer.face !== undefined, side: THREE.FrontSide, polygonOffset: true, polygonOffsetFactor: -2, polygonOffsetUnits: -4 });
		const quad = new THREE.PlaneGeometry(1, 1);
		const uv = quad.attributes.uv;
		for (let i = 0; i < uv.count; i++) uv.setY(i, 1 - uv.getY(i)); // pictures are stored top row first
		const mesh = new THREE.Mesh(quad, plate);
		mesh.matrixAutoUpdate = false;
		if (board.layer.face !== undefined) {
			const [axis, sign, ua, us, va, vs] = FACES[board.layer.face] ?? FACES.Front, s = board.layer.s;
			const unit = (k, v) => new THREE.Vector3().setComponent(k, v);
			const x = unit(ua, us), y = unit(va, -vs), z = unit(axis, sign);
			mesh.matrix.makeBasis(x.multiplyScalar(s[ua]), y.multiplyScalar(s[va]), z)
				.setPosition(unit(axis, sign * (s[axis] / 2 + 0.01 + (board.layer.z ?? 0))))
				.premultiply(matrix(board.layer.cf));
		} else {
			// Straight in front of the camera at its depth, over the part of the screen it was painted for.
			const [x, y, w, h] = board.rect, k = 1 / board.perStud;
			mesh.matrix.makeScale(w * k, h * k, 1)
				.setPosition((x + w / 2 - this.width / 2) * k, (this.height / 2 - y - h / 2) * k, -board.depth)
				.premultiply(camera.matrixWorld);
		}
		mesh.renderOrder = 2;
		if (board.layer.s && Math.max(...board.layer.s) > 3000) {
			// A side of the painted sky: behind everything, however far away that is.
			Object.assign(plate, { transparent: false, depthTest: false, polygonOffset: false });
			mesh.renderOrder = -1;
		}
		mesh.updateMatrixWorld(true);
		scene.add(mesh);
		this.waste.push(quad, texture, plate);
	}

	// A ViewportFrame: its own small world with one lamp, no shadows, no sky, no effects.
	viewport(view, w, h) {
		const { renderer } = this;
		this.waste = [];
		const camera = new THREE.PerspectiveCamera(view.cam.fov, w / h, 0.05, 5000);
		camera.matrixAutoUpdate = false;
		camera.matrix.copy(matrix(view.cam.cf));
		camera.updateMatrixWorld(true);
		const scene = new THREE.Scene();
		scene.matrixWorldAutoUpdate = false;
		const lamp = new THREE.DirectionalLight(new THREE.Color(...linear(view.light)), Math.PI);
		lamp.position.set(...view.dir).negate();
		scene.add(lamp, lamp.target, new THREE.AmbientLight(new THREE.Color(...linear(view.ambient)), Math.PI));
		lamp.updateMatrixWorld();
		for (const part of list(view.parts)) scene.add(this.part(part));
		renderer.shadowMap.enabled = false;
		this.post.plain(scene, camera, w, h);
		for (const geometry of this.waste) geometry.dispose();
		const canvas = new OffscreenCanvas(w, h);
		canvas.getContext('2d').drawImage(renderer.domElement, 0, 0);
		return canvas;
	}
}
