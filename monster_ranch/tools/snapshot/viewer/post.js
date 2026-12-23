// From the light of the world to the colours of the picture: depth of field, bloom, sun rays, blur, colour
// correction, and the Highlights over everything.
import * as THREE from 'three';

const COPY = 'varying vec2 vUv; void main() { vUv = uv; gl_Position = vec4(position.xy, 0.0, 1.0); }';
const pass = (uniforms, fragmentShader, extra) => new THREE.ShaderMaterial({
	vertexShader: COPY, fragmentShader: `varying vec2 vUv;\n${fragmentShader}`, depthTest: false, depthWrite: false, toneMapped: false,
	uniforms: Object.fromEntries(Object.entries(uniforms).map(([k, value]) => [k, { value }])), ...extra,
});
const white = new THREE.MeshBasicMaterial({ color: 0xffffff });

export class Post {
	constructor(renderer) {
		this.renderer = renderer;
		this.quad = new THREE.Mesh(new THREE.PlaneGeometry(2, 2));
		this.quad.frustumCulled = false;
		this.flat = new THREE.Scene().add(this.quad);
		this.eye = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);
		this.targets = new Map();
		const depth = `uniform sampler2D depth; uniform float near, far;
			float away(vec2 uv) { float z = texture2D(depth, uv).x; return near * far / (far - z * (far - near)); }`;
		this.focus = pass({ map: null, depth: null, near: 0, far: 0, texel: new THREE.Vector2(), at: 0, radius: 0, nearK: 0, farK: 0, size: 0 }, `
			uniform sampler2D map; uniform vec2 texel; uniform float at, radius, nearK, farK, size; ${depth}
			float blur(float d) { float off = abs(d - at) - radius; return clamp(off / max(radius + at * 0.5, 4.0), 0.0, 1.0) * (d < at ? nearK : farK); }
			void main() {
				float here = away(vUv), own = blur(here);
				vec3 sum = texture2D(map, vUv).rgb; float total = 1.0;
				for (int i = 1; i < 48; i++) {
					float r = sqrt(float(i) / 48.0), a = float(i) * 2.39996;
					vec2 p = vUv + vec2(cos(a), sin(a)) * r * size * texel;
					float d = away(p), b = blur(d);
					float reach = d > here ? own : b; // a sharp thing in front does not smear over what is behind it
					float w = smoothstep(r - 0.15, r + 0.15, reach * 1.0);
					sum += min(texture2D(map, p).rgb, vec3(6.0)) * w; total += w;
				}
				gl_FragColor = vec4(sum / total, 1.0);
			}`);
		this.bright = pass({ map: null, threshold: 1 }, `
			uniform sampler2D map; uniform float threshold;
			void main() { vec3 c = min(texture2D(map, vUv).rgb, vec3(8.0)); float m = max(c.r, max(c.g, c.b));
				gl_FragColor = vec4(c * clamp((m - threshold) / max(m, 0.001), 0.0, 1.0), 1.0); }`);
		this.gauss = pass({ map: null, step: new THREE.Vector2(), sigma: 1 }, `
			uniform sampler2D map; uniform vec2 step; uniform float sigma;
			void main() { vec4 sum = vec4(0.0); float total = 0.0;
				for (int i = -20; i <= 20; i++) { float x = float(i) / 20.0 * 2.5; float w = exp(-0.5 * x * x); sum += texture2D(map, vUv + step * x * sigma) * w; total += w; }
				gl_FragColor = sum / total; }`);
		this.last = pass({ map: null, bloom: null, bloomK: 0, exposure: 1, tint: new THREE.Vector3(1, 1, 1), bright: 0, contrast: 0, saturation: 0,
			depth: null, near: 0, far: 0, sun: new THREE.Vector3(), rays: 0, spread: 0, flat_: 0 }, `
			uniform sampler2D map, bloom; uniform float bloomK, exposure, bright, contrast, saturation, rays, spread, flat_; uniform vec3 tint, sun; ${depth}
			vec3 srgb(vec3 c) { c = clamp(c, 0.0, 1.0); return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c)); }
			void main() {
				vec4 all = texture2D(map, vUv);
				vec3 c = all.rgb * exposure + texture2D(bloom, vUv).rgb * bloomK;
				if (rays > 0.0 && sun.z > 0.0) {
					vec2 way = (sun.xy - vUv) * (0.35 + 0.65 * spread); float seen = 0.0;
					for (int i = 0; i < 40; i++) seen += step(0.9999, texture2D(depth, vUv + way * float(i) / 40.0).x) * (1.0 - float(i) / 40.0);
					c += vec3(1.0, 0.94, 0.8) * seen / 20.0 * rays * smoothstep(1.1, 0.0, length(sun.xy - vUv)) * sun.z;
				}
				if (all.a > 0.0 && flat_ > 0.0) c /= all.a;
				c = srgb(c);
				c = (c - 0.5) * (1.0 + contrast) + 0.5 + bright;
				c = mix(vec3(dot(c, vec3(0.299, 0.587, 0.114))), c, 1.0 + saturation) * tint;
				gl_FragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
				if (flat_ > 0.0) gl_FragColor = vec4(gl_FragColor.rgb * all.a, all.a);
			}`);
		// A Highlight: the shapes white in a picture of their own, filled, and lined where white ends.
		this.mark = pass({ map: null, texel: new THREE.Vector2(), fill: new THREE.Vector4(), line: new THREE.Vector4(), width: 1 }, `
			uniform sampler2D map; uniform vec2 texel; uniform vec4 fill, line; uniform float width;
			void main() {
				float inside = texture2D(map, vUv).a, most = 0.0;
				for (int i = 0; i < 24; i++) { float a = float(i) * 0.2618; most = max(most, texture2D(map, vUv + vec2(cos(a), sin(a)) * width * texel).a);
					most = max(most, texture2D(map, vUv + vec2(cos(a), sin(a)) * width * 0.5 * texel).a); }
				float edge = most * (1.0 - inside);
				float a = fill.a * inside + line.a * edge;
				gl_FragColor = vec4((fill.rgb * fill.a * inside + line.rgb * line.a * edge), a);
			}`, { transparent: true, blending: THREE.CustomBlending, blendSrc: THREE.OneFactor, blendDst: THREE.OneMinusSrcAlphaFactor });
		this.behind = new THREE.ShaderMaterial({
			uniforms: { depth: { value: null }, size: { value: new THREE.Vector2() } },
			vertexShader: 'void main() { gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
			fragmentShader: `uniform sampler2D depth; uniform vec2 size;
				void main() { if (gl_FragCoord.z > texture2D(depth, gl_FragCoord.xy / size).x + 0.00002) discard; gl_FragColor = vec4(1.0); }`,
			depthTest: false, depthWrite: false,
		});
	}

	target(name, w, h, options) {
		const old = this.targets.get(name);
		if (old && old.width === w && old.height === h) return old;
		old?.dispose();
		const made = new THREE.WebGLRenderTarget(w, h, { type: THREE.HalfFloatType, ...options });
		if (options?.deep) made.depthTexture = new THREE.DepthTexture(w, h, THREE.FloatType);
		this.targets.set(name, made);
		return made;
	}

	run(material, uniforms, target) {
		for (const key in uniforms) material.uniforms[key].value = uniforms[key];
		this.quad.material = material;
		this.renderer.setRenderTarget(target);
		this.renderer.render(this.flat, this.eye);
	}

	// Blurs to about `sigma` pixels in a small copy.
	soft(source, sigma, name) {
		const down = Math.max(1, Math.min(8, 2 ** Math.floor(Math.log2(Math.max(1, sigma / 3)))));
		const w = Math.max(1, Math.round(source.width / down)), h = Math.max(1, Math.round(source.height / down));
		const a = this.target(`${name}a`, w, h), b = this.target(`${name}b`, w, h);
		this.run(this.gauss, { map: source.texture, step: new THREE.Vector2(1 / source.width, 0), sigma }, a);
		this.run(this.gauss, { map: a.texture, step: new THREE.Vector2(0, 1 / source.height), sigma }, b);
		return b;
	}

	draw(scene, camera, { w, h, ratio, post, marks, light, exposure }) {
		const { renderer } = this;
		renderer.setSize(w, h, false);
		let image = this.target('main', w, h, { samples: 4, deep: true });
		renderer.setRenderTarget(image);
		renderer.setClearColor(0x000000, 1);
		renderer.clear();
		renderer.render(scene, camera);
		const depth = { depth: image.depthTexture, near: camera.near, far: camera.far };
		const k = h / 1080; // sizes of effects are for a screen 1080 pixels high
		const dof = post.DepthOfFieldEffect;
		if (dof && (dof.NearIntensity > 0 || dof.FarIntensity > 0)) {
			const next = this.target('dof', w, h);
			this.run(this.focus, { map: image.texture, ...depth, texel: new THREE.Vector2(1 / w, 1 / h), at: dof.FocusDistance, radius: dof.InFocusRadius,
				nearK: dof.NearIntensity, farK: dof.FarIntensity, size: 26 * k }, next);
			image = next;
		}
		if (post.BlurEffect?.Size > 0) image = this.soft(image, post.BlurEffect.Size * 0.6 * k, 'blur');
		// Neon shines a little even without a BloomEffect.
		const bloom = post.BloomEffect ?? { Intensity: 0.25, Size: 14, Threshold: 1.6 };
		const bright = this.target('bright', w, h);
		this.run(this.bright, { map: image.texture, threshold: Math.max(0.6, bloom.Threshold) }, bright);
		const halo = this.soft(bright, Math.max(1, bloom.Size) * 0.9 * k, 'bloom');
		const cc = post.ColorCorrectionEffect;
		const sun = light.sun.clone().multiplyScalar(5000).add(new THREE.Vector3().setFromMatrixPosition(camera.matrixWorld)).project(camera);
		const ahead = light.sun.clone().transformDirection(camera.matrixWorldInverse).z < 0 && light.sun.y > 0;
		this.run(this.last, {
			map: image.texture, bloom: halo.texture, bloomK: Math.min(2, bloom.Intensity) * 0.8, exposure, ...depth,
			tint: new THREE.Vector3(...(cc?.TintColor ?? [1, 1, 1])), bright: cc?.Brightness ?? 0, contrast: cc?.Contrast ?? 0, saturation: cc?.Saturation ?? 0,
			sun: new THREE.Vector3(sun.x / 2 + 0.5, sun.y / 2 + 0.5, ahead ? 1 : 0), rays: post.SunRaysEffect?.Intensity ?? 0, spread: post.SunRaysEffect?.Spread ?? 1, flat_: 0,
		}, null);
		for (const mark of marks) this.highlight(mark, camera, depth.depth, w, h, ratio);
		renderer.setRenderTarget(null);
	}

	highlight(mark, camera, depth, w, h, ratio) {
		if (!mark.meshes.length) return;
		const target = this.target('mark', w, h, { samples: 4, type: THREE.UnsignedByteType });
		const scene = new THREE.Scene();
		scene.matrixWorldAutoUpdate = false;
		let material = white;
		if (!mark.top) {
			material = this.behind;
			material.uniforms.depth.value = depth;
			material.uniforms.size.value.set(w, h);
		}
		for (const mesh of mark.meshes) {
			const copy = new THREE.Mesh(mesh.geometry, material);
			copy.matrixAutoUpdate = false;
			copy.matrixWorld.copy(mesh.matrixWorld);
			copy.frustumCulled = false;
			scene.add(copy);
		}
		const { renderer } = this;
		renderer.setRenderTarget(target);
		renderer.setClearColor(0x000000, 0);
		renderer.clear();
		renderer.render(scene, camera);
		renderer.autoClear = false;
		this.run(this.mark, {
			map: target.texture, texel: new THREE.Vector2(1 / w, 1 / h), width: 2.5 * ratio * Math.max(1, h / ratio / 900),
			fill: new THREE.Vector4(...mark.fc, 1 - mark.ft), line: new THREE.Vector4(...mark.oc, 1 - mark.ot),
		}, null);
		renderer.autoClear = true;
	}

	// Without effects, on nothing: for ViewportFrames.
	plain(scene, camera, w, h) {
		const { renderer } = this;
		renderer.setSize(w, h, false);
		const image = this.target('plain', w, h, { samples: 4 });
		renderer.setRenderTarget(image);
		renderer.setClearColor(0x000000, 0);
		renderer.clear();
		renderer.render(scene, camera);
		this.run(this.last, { map: image.texture, bloom: null, bloomK: 0, exposure: 1, tint: new THREE.Vector3(1, 1, 1), bright: 0, contrast: 0, saturation: 0, rays: 0, flat_: 1 }, null);
		renderer.setRenderTarget(null);
	}
}
