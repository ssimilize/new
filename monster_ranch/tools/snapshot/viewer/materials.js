// How a surface looks. LOOK holds what the lab measured in Studio (design/engine-facts.md, section 8): how much
// darker and greyer a colour gets on each material, and which relief it has.
import * as THREE from 'three';

// name: [brightness on the screen, greyness, roughness, relief, pattern, studs a tile, shade of the pattern, metalness]
const LOOK = {
	Plastic: [1, 0, 0.42, 0.15, 'grain', 3, 0], SmoothPlastic: [1, 0, 0.36, 0, null, 1, 0],
	Ice: [1, 0, 0.12, 0.1, 'blotch', 9, 0], Glass: [1, 0, 0.06, 0, null, 1, 0], CeramicTiles: [1, 0, 0.2, 0.6, 'tiles', 4, 0.08],
	Neon: [1, 0, 1, 0, null, 1, 0], ForceField: [1, 0, 1, 0, null, 1, 0], Brick: [0.9, 0.05, 0.85, 1.2, 'bricks', 4, 0.2],
	Snow: [0.85, 0, 0.75, 0.9, 'blotch', 3, 0.03], Sand: [0.85, 0, 0.9, 0.7, 'grain', 4, 0.06], Salt: [0.85, 0, 0.85, 0.9, 'grain', 4, 0.05],
	Limestone: [0.85, 0, 0.9, 0.6, 'blotch', 6, 0.08], Plaster: [0.85, 0, 0.9, 0.5, 'grain', 5, 0.03], Leather: [0.85, 0, 0.6, 0.6, 'cells', 1.5, 0.05],
	Wood: [0.85, 0, 0.7, 0.4, 'streaks', 6, 0.22], WoodPlanks: [0.8, 0, 0.7, 0.9, 'planks', 6, 0.25],
	Foil: [0.97, 0, 0.16, 1.8, 'crumple', 3, 0, 0.15], Glacier: [0.9, 0, 0.15, 0.5, 'streaks', 9, 0.3],
	ClayRoofTiles: [0.8, 0.05, 0.7, 1.4, 'bricks', 3, 0.2], RoofShingles: [0.8, 0.1, 0.85, 1.2, 'bricks', 3, 0.2],
	Carpet: [0.68, 0.25, 1, 1, 'weave', 1.6, 0.08], Marble: [0.65, 0.2, 0.2, 0.05, 'streaks', 10, 0.12],
	Concrete: [0.65, 0.25, 0.92, 0.5, 'grain', 6, 0.1], Rubber: [0.65, 0.2, 0.75, 0.1, 'grain', 3, 0.02],
	Metal: [0.65, 0.2, 0.28, 0.1, 'streaks', 4, 0.05, 0.4], DiamondPlate: [0.62, 0.2, 0.35, 1, 'diamond', 2, 0.05, 0.4],
	Cardboard: [0.65, 0.25, 0.95, 0.3, 'streaks', 4, 0.05], Slate: [0.65, 0.25, 0.7, 1, 'crumple', 6, 0.12],
	Sandstone: [0.65, 0.2, 0.92, 0.8, 'streaks', 6, 0.12], Pavement: [0.55, 0.25, 0.92, 0.8, 'tiles', 5, 0.12],
	Cobblestone: [0.45, 0.3, 0.9, 1.4, 'cells', 6, 0.3], Pebble: [0.6, 0.2, 0.85, 1.4, 'cells', 3, 0.35],
	CrackedLava: [0.6, 0.1, 0.8, 1.4, 'cells', 8, 0.6],
	Fabric: [0.3, 0.3, 1, 0.7, 'weave', 2, 0.1], Granite: [0.38, 0.3, 0.6, 0.4, 'blotch', 2, 0.35], Rock: [0.32, 0.35, 0.9, 1.6, 'crumple', 10, 0.25],
	Basalt: [0.3, 0.35, 0.8, 1.2, 'crumple', 8, 0.25], Mud: [0.3, 0.3, 0.6, 1, 'blotch', 6, 0.25], Ground: [0.32, 0.3, 0.95, 1.2, 'grain', 6, 0.3],
	Grass: [0.32, 0.2, 0.95, 1.3, 'blades', 5, 0.35], LeafyGrass: [0.3, 0.2, 0.95, 1.6, 'blades', 7, 0.45], Asphalt: [0.3, 0.35, 0.95, 0.9, 'grain', 4, 0.2],
	CorrodedMetal: [0.6, 0, 0.8, 0.8, 'blotch', 6, 0.5, 0.1],
};

const SIZE = 256;
const tiles = new Map();

// Noise that repeats at the edges of its square.
function noise(cells, seed) {
	const at = new Float32Array(cells * cells);
	let s = seed * 9301 + 49297;
	for (let i = 0; i < at.length; i++) at[i] = (s = (s * 16807) % 2147483647) / 2147483647;
	return (x, y) => {
		const fx = x * cells, fy = y * cells, ix = Math.floor(fx), iy = Math.floor(fy);
		const u = fx - ix, v = fy - iy, uu = u * u * (3 - 2 * u), vv = v * v * (3 - 2 * v);
		const g = (a, b) => at[(((b % cells) + cells) % cells) * cells + (((a % cells) + cells) % cells)];
		return (g(ix, iy) * (1 - uu) + g(ix + 1, iy) * uu) * (1 - vv) + (g(ix, iy + 1) * (1 - uu) + g(ix + 1, iy + 1) * uu) * vv;
	};
}
function layered(cells, count, seed) {
	const all = Array.from({ length: count }, (_, i) => noise(cells << i, seed + i));
	return (x, y) => all.reduce((sum, n, i) => sum + n(x, y) / 2 ** (i + 1), 0) / (1 - 0.5 ** count);
}
// Distance to the nearest and second nearest of some points, for pebbles, leather, crumpled foil.
function cells(count, seed) {
	const jx = noise(count, seed), jy = noise(count, seed + 5);
	return (x, y) => {
		const fx = x * count, fy = y * count, ix = Math.floor(fx), iy = Math.floor(fy);
		let a = 9, b = 9;
		for (let j = -1; j <= 1; j++) for (let i = -1; i <= 1; i++) {
			const px = ix + i + jx((ix + i) / count, (iy + j) / count), py = iy + j + jy((ix + i) / count, (iy + j) / count);
			const d = Math.hypot(fx - px, fy - py);
			if (d < a) { b = a; a = d; } else if (d < b) b = d;
		}
		return [a, b];
	};
}

const PATTERNS = {
	grain: () => layered(32, 3, 3),
	blotch: () => layered(6, 5, 7),
	streaks: () => { const n = layered(4, 5, 11), f = noise(64, 2); return (x, y) => 0.75 * n(x, (y * 8) % 1) + 0.25 * f(x, y); },
	weave: () => { const n = noise(64, 4); return (x, y) => {
		const a = Math.sin(x * 40 * Math.PI) ** 2, b = Math.sin(y * 40 * Math.PI) ** 2;
		return ((Math.floor(x * 40) + Math.floor(y * 40)) & 1 ? a : b) * 0.6 + 0.4 * n(x, y); }; },
	cells: () => { const c = cells(8, 5); return (x, y) => { const [a, b] = c(x, y); return Math.min(1, (b - a) * 2.2); }; },
	crumple: () => { const c = cells(6, 9), d = cells(14, 12), n = layered(8, 3, 6);
		return (x, y) => 0.5 * c(x, y)[0] + 0.25 * d(x, y)[0] + 0.25 * n(x, y); },
	blades: () => { const n = layered(24, 3, 8), m = noise(64, 3); return (x, y) => 0.55 * n(x, y) + 0.45 * m((x * 2) % 1, y); },
	bricks: () => { const n = layered(16, 3, 2); return (x, y) => {
		const row = Math.floor(y * 8), bx = (x * 4 + (row & 1) * 0.5) % 1, by = (y * 8) % 1;
		const edge = Math.min(bx * 2, (1 - bx) * 2, by, 1 - by);
		return Math.min(1, edge * 10) * (0.75 + 0.25 * n(x, y)); }; },
	planks: () => { const n = layered(4, 5, 4); return (x, y) => {
		const by = (y * 4) % 1, edge = Math.min(by, 1 - by);
		return Math.min(1, edge * 20) * (0.6 + 0.4 * n(x, (y * 8) % 1)); }; },
	tiles: () => (x, y) => { const a = (x * 4) % 1, b = (y * 4) % 1; return Math.min(1, Math.min(a, 1 - a, b, 1 - b) * 20); },
	diamond: () => (x, y) => {
		const a = (x * 6) % 1 - 0.5, b = (y * 6) % 1 - 0.5, turn = (Math.floor(x * 6) + Math.floor(y * 6)) & 1;
		const u = (a + b) * 0.7, v = (a - b) * 0.7;
		return Math.max(0, 1 - Math.hypot(turn ? u * 5 : u * 1.8, turn ? v * 1.8 : v * 5)); },
};

function pattern(name) {
	let texture = tiles.get(name);
	if (!texture) {
		const height = PATTERNS[name]();
		const data = new Uint8Array(SIZE * SIZE * 4);
		for (let y = 0; y < SIZE; y++) for (let x = 0; x < SIZE; x++) {
			const h = height(x / SIZE, y / SIZE), at = (y * SIZE + x) * 4;
			data[at] = data[at + 1] = data[at + 2] = Math.max(0, Math.min(255, h * 255));
			data[at + 3] = 255;
		}
		texture = new THREE.DataTexture(data, SIZE, SIZE);
		texture.wrapS = texture.wrapT = THREE.RepeatWrapping;
		texture.magFilter = THREE.LinearFilter;
		texture.minFilter = THREE.LinearMipmapLinearFilter;
		texture.generateMipmaps = true;
		texture.anisotropy = 8;
		texture.needsUpdate = true;
		tiles.set(name, texture);
	}
	return texture;
}

const VERTEX = `
varying vec3 vMat; varying vec3 vMatN;
`;
const VERTEX_MAIN = `
vec3 matScale = vec3(length(modelMatrix[0].xyz), length(modelMatrix[1].xyz), length(modelMatrix[2].xyz));
vMat = position * matScale; vMatN = normal / matScale;
`;
const FRAGMENT = `
varying vec3 vMat; varying vec3 vMatN;
uniform vec4 look;   // brightness (linear), greyness, relief, shade
uniform float tile;
#ifdef RELIEF
uniform sampler2D relief;
float heightAt(vec3 p, vec3 w) {
	return texture2D(relief, p.zy).r * w.x + texture2D(relief, p.xz).r * w.y + texture2D(relief, p.xy).r * w.z;
}
#endif
`;

const cache = new Map();

/* want = { m, c: linear colour, t, r, ds, map, tint, vertex, unlit, alphaMap, decal, skin: { over, normal, rough, metal } } */
export function material(want) {
	const key = [want.m, want.c.map((v) => v.toFixed(4)), want.t.toFixed(3), want.r, want.ds, want.map?.id, want.tint, want.vertex, want.cut, want.decal, want.alpha,
		want.skin && [want.skin.over?.id, want.skin.normal?.id, want.skin.rough?.id, want.skin.metal?.id].join()].join('|');
	let made = cache.get(key);
	if (made) return made;
	const [bright, grey, rough, bump, kind, studs, shade, metal = 0] = (want.skin ? null : LOOK[want.m]) ?? LOOK.SmoothPlastic;
	const clear = Boolean(want.t > 0.01 || want.cut || want.decal);
	made = new THREE.MeshStandardMaterial({
		color: new THREE.Color(...want.c),
		roughness: want.r > 0 ? Math.min(rough, 0.35 - 0.3 * want.r) : rough,
		metalness: Math.max(metal, want.r ?? 0),
		opacity: 1 - want.t,
		transparent: clear,
		depthWrite: !clear || want.m === 'Glass',
		side: want.ds ? THREE.DoubleSide : THREE.FrontSide,
		shadowSide: THREE.DoubleSide,
		vertexColors: want.vertex === true,
		map: want.map ?? null,
	});
	if (want.skin) {
		const { over, normal, rough: shine, metal: mirror } = want.skin;
		// Green is up in the picture: towards its first row, and v grows the other way.
		Object.assign(made, { map: over, normalMap: normal, normalScale: new THREE.Vector2(1, -1), roughnessMap: shine, metalnessMap: mirror });
		if (shine) made.roughness = 1;
		made.metalness = mirror ? 1 : 0;
	}
	// Roblox sorts every see-through thing itself, but Glass goes first and hides what is behind it.
	made.userData.order = !clear ? 0 : want.m === 'Glass' ? 1 : 2;
	if (want.decal) {
		made.polygonOffset = true;
		made.polygonOffsetFactor = -1 - want.decal;
		made.polygonOffsetUnits = -1 - want.decal;
		made.userData.order = want.t > 0.01 ? 2 : 0.5;
	}
	const uniforms = {
		look: { value: new THREE.Vector4(bright ** 2.2, grey, want.decal ? 0 : bump, want.map ? shade * 0.3 : shade) },
		tile: { value: 1 / studs },
		relief: { value: kind && pattern(kind) },
	};
	const relief = kind && !want.decal;
	const flags = [relief && 'RELIEF', want.m === 'Neon' && 'NEON', want.m === 'ForceField' && 'FORCEFIELD', want.m === 'Glass' && 'GLASS',
		want.m === 'CorrodedMetal' && 'RUST', want.cut && 'CUT', want.tint && 'TINT', want.skin && 'SKIN'].filter(Boolean);
	made.customProgramCacheKey = () => flags.join();
	made.onBeforeCompile = (shader) => {
		Object.assign(shader.uniforms, uniforms);
		const defines = flags.map((flag) => `#define ${flag}\n`).join('');
		shader.vertexShader = VERTEX + shader.vertexShader.replace('#include <begin_vertex>', `#include <begin_vertex>\n${VERTEX_MAIN}`);
		shader.fragmentShader = defines + FRAGMENT + shader.fragmentShader
			.replace('#include <map_fragment>', `
				vec3 grain = vec3(0.0);
				#ifdef RELIEF
					vec3 wNormal = pow(abs(normalize(vMatN)), vec3(4.0)); wNormal /= wNormal.x + wNormal.y + wNormal.z;
					vec3 at = vMat * tile;
					grain.x = heightAt(at, wNormal);
					grain.y = heightAt(at + dFdx(at), wNormal) - grain.x;
					grain.z = heightAt(at + dFdy(at), wNormal) - grain.x;
					// Far away one grain is smaller than a pixel: there the engine's normal map has averaged out, and so must this one,
					// or a dull thing in raking light is full of pepper.
					grain.yz *= 1.0 - smoothstep(0.008, 0.026, max(length(dFdx(at)), length(dFdy(at))));
				#endif
				#ifdef USE_MAP
					vec4 picture = texture2D(map, vMapUv);
					#if defined(SKIN)
					#elif defined(CUT)
						diffuseColor *= picture;
					#elif defined(TINT)
						diffuseColor.rgb = mix(vec3(1.0), picture.rgb, picture.a) * diffuseColor.rgb;
					#else
						diffuseColor.rgb = mix(diffuseColor.rgb, picture.rgb, picture.a);
					#endif
				#endif
				#ifdef RUST
					diffuseColor.rgb = mix(vec3(0.22, 0.07, 0.025), vec3(0.09, 0.075, 0.06), smoothstep(0.4, 0.6, grain.x));
				#endif`)
			.replace('#include <color_fragment>', `
				#include <color_fragment>
				#if defined(SKIN) && defined(USE_MAP)
					diffuseColor.rgb = mix(diffuseColor.rgb, picture.rgb, picture.a);
				#endif
				{
					float luma = dot(diffuseColor.rgb, vec3(0.2126, 0.7152, 0.0722));
					diffuseColor.rgb = mix(diffuseColor.rgb, vec3(luma), look.y) * look.x;
					diffuseColor.rgb *= 1.0 + (grain.x - 0.6) * 2.0 * look.w;
				}`)
			.replace('#include <lights_fragment_end>', `
				#include <lights_fragment_end>
				reflectedLight.directSpecular *= mix(1.0, 0.45, smoothstep(0.2, 0.35, roughnessFactor));`)
			.replace('#include <normal_fragment_maps>', `
				#include <normal_fragment_maps>
				#ifdef RELIEF
				{
					vec3 px = dFdx(-vViewPosition), py = dFdy(-vViewPosition);
					vec3 r1 = cross(py, normal), r2 = cross(normal, px);
					float det = dot(px, r1) * faceDirection;
					vec3 grad = sign(det) * (grain.y * r1 + grain.z * r2) * look.z * 0.075 / tile * 0.25;
					normal = normalize(abs(det) * normal - grad);
				}
				#endif`)
			.replace('#include <opaque_fragment>', `
				#if defined(NEON) && defined(USE_MAP) && !defined(CUT)
					// A baked picture on Neon: Part.Color, which the dump corrects, does not count there. Measured in Studio
					// (packages/Craft/Glow): 0.56 of a colour looks as it was painted, more than that shines.
					outgoingLight = diffuseColor.rgb / 0.279;
				#elif defined(NEON)
					outgoingLight = diffuseColor.rgb * max(vec3(1.0), 5.0 * diffuseColor.rgb);
				#endif
				#if defined(FORCEFIELD) || defined(GLASS)
					float rim = pow(1.0 - saturate(abs(dot(normalize(normal), normalize(vViewPosition)))), 2.5);
				#endif
				#ifdef FORCEFIELD
					outgoingLight = diffuseColor.rgb * (0.6 + 2.0 * rim);
					diffuseColor.a *= 0.12 + 0.88 * rim;
				#endif
				#ifdef GLASS
					diffuseColor.a = min(1.0, diffuseColor.a + rim * 0.6 * (1.0 - diffuseColor.a) + max(max(totalSpecular.r, totalSpecular.g), totalSpecular.b));
				#endif
				#include <opaque_fragment>`);
	};
	cache.set(key, made);
	return made;
}

// Shadows with a soft edge without grain, light that ends at a light's Range, and haze instead of three's fog:
// fogNear = where it begins, fogFar > 0: legacy fog ends there, < 0: minus the thickness of an Atmosphere.
export function patchShaders() {
	const chunk = THREE.ShaderChunk;
	const swap = (name, from, to) => {
		const text = chunk[name].replace(from, to);
		if (text === chunk[name]) throw new Error(`three.js changed: ${name} has no such text`);
		chunk[name] = text;
	};
	swap('shadowmap_pars_fragment', /shadow = \(\s*texture\([\s\S]*?\) \* 0\.2;/, `
		shadow = 0.0;
		for (int i = 0; i < 24; i++) {
			vec2 off = vogelDiskSample(i, 24, phi) * radius;
			shadow += texture(shadowMap, vec3(shadowCoord.xy + off, shadowCoord.z + clamp(dot(off, slope), -0.0025, 0.0)));
		}
		shadow /= 24.0;`);
	// How deep the lit face itself runs over the soft edge, or slanted faces would shade themselves.
	swap('shadowmap_pars_fragment', 'shadowCoord.z += shadowBias;', `
			vec3 sx = dFdx(shadowCoord.xyz), sy = dFdy(shadowCoord.xyz);
			float area = sx.x * sy.y - sx.y * sy.x;
			vec2 slope = abs(area) < 1e-14 ? vec2(0.0) : vec2(sy.y * sx.z - sx.y * sy.z, sx.x * sy.z - sy.x * sx.z) / area;
			shadowCoord.z += shadowBias;`);
	// Lamps leave only a faint shine on things; the sun a stronger one.
	swap('lights_fragment_begin', '#if ( NUM_DIR_LIGHTS > 0 )', 'reflectedLight.directSpecular *= 0.2;\n#if ( NUM_DIR_LIGHTS > 0 )');
	swap('lights_pars_begin', /float distanceFalloff = [\s\S]*?return distanceFalloff;/, `
		float reach = saturate(1.0 - pow2(lightDistance / max(cutoffDistance, 0.01)));
		return reach * reach / (1.0 + 0.02 * lightDistance * lightDistance);`);
	swap('fog_fragment', 'float fogFactor = smoothstep( fogNear, fogFar, vFogDepth );', `
		float fogFactor = fogFar > 0.0 ? saturate((vFogDepth - fogNear) / max(fogFar - fogNear, 0.01)) : 1.0 - exp(min(0.0, (vFogDepth - fogNear) * fogFar));
		`);
	// The shine takes its share of the light from above, and the surroundings give it back. A small picture (ViewportFrame) has none:
	// there it was lost, and what turned away from the camera lost up to a seventh of its colour. In white light it looks as it is painted.
	swap('lights_physical_pars_fragment', '( 1.0 - singleScattering - multiScattering );', `
	#ifdef USE_ENVMAP
		( 1.0 - singleScattering - multiScattering );
	#else
		1.0;
	#endif`);
	// The sky lights through the lamps below, so the surroundings only make reflections.
	swap('lights_fragment_maps', /iblIrradiance \+= getIBLIrradiance\( geometryNormal \);/, '');
}
