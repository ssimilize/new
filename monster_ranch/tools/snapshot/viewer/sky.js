// The sky: Roblox's default look by the hour, tinted by an Atmosphere, with sun, moon, stars and thin clouds.
import * as THREE from 'three';
import { toLinear } from './assets.js';

const lin = (c) => new THREE.Vector3(...c.map(toLinear));
const mix = (a, b, t) => a.clone().lerp(b, Math.min(1, Math.max(0, t)));

const DAY = { top: lin([0.27, 0.56, 0.88]), low: lin([0.6, 0.83, 0.93]), ground: lin([0.5, 0.72, 0.85]) };
const NIGHT = { top: lin([0.02, 0.03, 0.09]), low: lin([0.06, 0.09, 0.2]), ground: lin([0.03, 0.05, 0.11]) };
const DUSK = lin([1, 0.62, 0.36]);

// What the light of a shot is made of: numbers for the lamps, the haze and the sky's shader.
export function daylight(shot) {
	const l = shot.lighting, post = shot.post ?? {}, air = Array.isArray(post) ? null : post.Atmosphere;
	const sun = new THREE.Vector3(...l.sun).normalize();
	const up = THREE.MathUtils.smoothstep(sun.y, -0.08, 0.25);
	const dusk = Math.max(0, 1 - Math.abs(sun.y - 0.04) / 0.22);
	const top = mix(NIGHT.top, DAY.top, up), low = mix(NIGHT.low, DAY.low, up), ground = mix(NIGHT.ground, DAY.ground, up);
	low.lerp(DUSK, dusk * 0.65);
	const bright = 0.12 + 0.88 * up;
	let fog = null, start = 0, end = 0;
	if (air) {
		// An Atmosphere hides Lighting's own fog. The thickness a stud is fitted by eye: 0.3 is half at 1,400 studs.
		const color = lin(air.Color).multiplyScalar(bright), decay = lin(air.Decay).multiplyScalar(bright);
		const much = Math.min(1, air.Density * 1.3 + air.Haze * 0.08);
		low.lerp(color, much * 0.75);
		ground.lerp(color, much * 0.8);
		top.lerp(mix(top, decay.lerp(color, 0.5), 0.6), Math.min(1, air.Haze * 0.09 + Math.max(0, air.Density - 0.35)));
		fog = mix(low, color, 0.5);
		start = air.StartDistance ?? 0;
		end = -(0.012 * air.Density ** 3 + 0.0006 * air.Density);
	} else if (l.FogEnd < 50000) {
		fog = lin(l.FogColor);
		start = l.FogStart;
		end = Math.max(l.FogEnd, l.FogStart + 0.1);
		low.copy(fog); ground.copy(fog);
		top.lerp(fog, Math.min(1, 800 / l.FogEnd));
	}
	const shift = lin(l.ColorShift_Top);
	const lampColor = up > 0.02
		? mix(new THREE.Vector3(1, 0.98, 0.94), new THREE.Vector3(1, 0.6, 0.32), dusk * 0.8)
		: new THREE.Vector3(0.45, 0.58, 0.95);
	lampColor.add(shift);
	const ambient = new THREE.Vector3();
	const a = lin(l.Ambient), o = lin(l.OutdoorAmbient);
	ambient.set(Math.max(a.x, o.x), Math.max(a.y, o.y), Math.max(a.z, o.z));
	return {
		key: JSON.stringify([l, air, Array.isArray(post) ? null : post.Sky]), sun, up, top, low, ground, fog, start, end, ambient,
		lamp: sun.y > 0 ? sun.clone() : sun.clone().negate(),
		lampColor,
		strength: 0.36 * l.Brightness * (up > 0.02 ? 0.3 + 0.7 * up : 0.3),
		sky: post.Sky ?? { SunAngularSize: 21, MoonAngularSize: 11, StarCount: 3000, CelestialBodiesShown: true },
		glare: air ? air.Glare * Math.min(1, air.Haze) : 0,
		sunColor: lampColor,
	};
}

const VERT = `
varying vec3 vDir;
void main() { vDir = position; gl_Position = projectionMatrix * vec4(mat3(modelViewMatrix) * position, 1.0); gl_Position.z = gl_Position.w; }`;
const FRAG = `
varying vec3 vDir;
uniform vec3 top, low, ground, sun, sunColor;
uniform float up, sunSize, moonSize, stars, glare, clouds;
float hash(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(vec3(i, 1.0)), hash(vec3(i + vec2(1, 0), 1.0)), f.x), mix(hash(vec3(i + vec2(0, 1), 1.0)), hash(vec3(i + vec2(1, 1), 1.0)), f.x), f.y);
}
void main() {
	vec3 d = normalize(vDir);
	float h = d.y;
	vec3 c = h > 0.0 ? mix(low, top, pow(clamp(h * 1.6, 0.0, 1.0), 0.6)) : mix(low, ground, smoothstep(0.0, 0.25, -h));
	if (h > 0.02 && clouds > 0.0) {
		vec2 p = d.xz / (h + 0.12) * vec2(1.1, 2.6);
		float n = 0.0, a = 0.5;
		for (int i = 0; i < 5; i++) { n += a * noise(p); p = p * 2.1 + 3.7; a *= 0.5; }
		c = mix(c, vec3(mix(0.12, 0.92, up)), smoothstep(0.52, 0.85, n) * clouds * smoothstep(0.02, 0.2, h));
	}
	float at = dot(d, normalize(sun));
	float angle = acos(clamp(at, -1.0, 1.0));
	if (sunSize > 0.0) c += sunColor * (smoothstep(sunSize, sunSize * 0.75, angle) * 6.0 + 0.5 * exp(-angle / (sunSize * 1.6)) + glare * 0.06 * exp(-angle * 2.5)) * smoothstep(-0.12, 0.02, sun.y);
	if (moonSize > 0.0) c += vec3(0.9, 0.93, 1.0) * smoothstep(moonSize, moonSize * 0.9, acos(clamp(-at, -1.0, 1.0))) * smoothstep(0.1, -0.05, sun.y);
	if (up < 0.6 && stars > 0.0 && h > 0.0) {
		vec3 cell = floor(d * 130.0);
		float s = step(1.0 - stars * 0.0000012, hash(cell));
		c += s * smoothstep(0.5, 0.1, length(fract(d * 130.0) - 0.5)) * (1.0 - up / 0.6) * 0.9;
	}
	gl_FragColor = vec4(c, 1.0);
}`;

export function makeSky() {
	const material = new THREE.ShaderMaterial({
		vertexShader: VERT, fragmentShader: FRAG, side: THREE.BackSide, depthWrite: false, depthTest: true, toneMapped: false,
		uniforms: Object.fromEntries(['top', 'low', 'ground', 'sun', 'sunColor', 'up', 'sunSize', 'moonSize', 'stars', 'glare', 'clouds'].map((k) => [k, { value: 0 }])),
	});
	const mesh = new THREE.Mesh(new THREE.SphereGeometry(1, 32, 24), material);
	mesh.frustumCulled = false;
	mesh.renderOrder = -10;
	return mesh;
}

export function setSky(mesh, light) {
	const u = mesh.material.uniforms;
	for (const key of ['top', 'low', 'ground', 'sun', 'sunColor', 'up', 'glare']) u[key].value = light[key];
	const bodies = light.sky.CelestialBodiesShown !== false;
	u.sunSize.value = bodies ? (light.sky.SunAngularSize ?? 21) * 0.0032 : 0;
	u.moonSize.value = bodies ? (light.sky.MoonAngularSize ?? 11) * 0.0045 : 0;
	u.stars.value = light.sky.StarCount ?? 3000;
	u.clouds.value = light.fog && light.end > 0 ? 0 : 0.7;
}
