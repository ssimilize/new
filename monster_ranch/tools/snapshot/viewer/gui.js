// The interface, painted on a canvas from the boxes and lines that scripts/runtime/GuiLayout.luau worked out.
import { list, toLinear, toSrgb, numberAt, colorAt } from './assets.js';

const css = (c, a = 1) => `rgba(${c.map((v) => Math.round(Math.min(1, Math.max(0, v)) * 255)).join()},${Math.min(1, Math.max(0, a))})`;
const WHITE = [1, 1, 1];
const TOP = 58; // positions count from below the top bar

const blank = (w, h) => new OffscreenCanvas(Math.max(1, Math.ceil(w)), Math.max(1, Math.ceil(h)));

function gradientAt(g, t) {
	const c = [1, 2, 3].map((k) => 0);
	let i = 1;
	while (i < g.c.length - 1 && g.c[i][0] < t) i++;
	const a = g.c[i - 1], b = g.c[Math.min(i, g.c.length - 1)];
	const u = b[0] > a[0] ? Math.min(1, Math.max(0, (t - a[0]) / (b[0] - a[0]))) : 1;
	for (let k = 0; k < 3; k++) c[k] = toSrgb(toLinear(a[k + 1]) * (1 - u) + toLinear(b[k + 1]) * u); // blends in linear light
	return [c, 1 - Math.min(1, Math.max(0, numberAt(g.t, t)))];
}

// Colour stops of a gradient over `periods` repeats before and after the first run, as [place 0..1, css colour].
function stopsOf(g, color, alpha, before, after) {
	const keys = new Set();
	for (let i = 0; i <= 24; i++) keys.add(i / 24);
	for (const k of [...g.c, ...g.t]) keys.add(k[0]);
	const sorted = [...keys].sort((a, b) => a - b), out = [], total = before + 1 + after;
	for (let n = -before; n <= after; n++) {
		const flip = g.tile === 'Mirror' && n & 1;
		for (const key of flip ? [...sorted].reverse() : sorted) {
			const [c, a] = gradientAt(g, n !== 0 && g.tile === 'Clamp' ? (n < 0 ? 0 : 1) : key);
			out.push([(n + before + (flip ? 1 - key : key)) / total, css(c.map((v, k) => v * color[k]), a * alpha)]);
		}
	}
	return out;
}

// Fills the path that is ready in ctx: colour times gradient, over a box in the same coordinates.
function fill(ctx, color, alpha, g, x, y, w, h) {
	if (!g) {
		ctx.fillStyle = css(color, alpha);
		ctx.fill();
		return;
	}
	const cx = x + w / 2 + g.o[0], cy = y + h / 2 + g.o[1], turn = (g.r * Math.PI) / 180, s = Math.max(g.s, 0.001);
	const many = g.tile === 'Clamp' ? 0 : Math.min(24, Math.ceil((1 / s + Math.hypot(...g.o) / Math.max(1, Math.min(w, h))) / 1) + 1);
	const put = (paint, stops) => {
		for (const [at, c] of stops) paint.addColorStop(Math.min(1, Math.max(0, at)), c);
		ctx.fillStyle = paint;
	};
	ctx.save();
	if (g.k === 'Linear') {
		const dx = Math.cos(turn), dy = Math.sin(turn), half = ((Math.abs(w * dx) + Math.abs(h * dy)) / 2) * s, reach = half * (1 + 2 * many);
		put(ctx.createLinearGradient(cx - dx * reach, cy - dy * reach, cx + dx * reach, cy + dy * reach), stopsOf(g, color, alpha, many, many));
	} else if (g.k === 'Conical') {
		// Clockwise from the right; a sweep below a full turn leaves the rest to the tile mode.
		const sweep = Math.min(1, s), stops = stopsOf(g, color, alpha, 0, g.tile === 'Clamp' ? 0 : Math.ceil(1 / sweep) - 1);
		const runs = g.tile === 'Clamp' ? 1 : Math.ceil(1 / sweep);
		put(ctx.createConicGradient(turn, cx, cy), stops.map(([at, c]) => [at * runs * sweep, c]).filter(([at]) => at <= 1.0001));
	} else {
		ctx.translate(cx, cy);
		ctx.rotate(turn);
		const round = Math.max(w, h) / 2;
		ctx.scale(g.k === 'Radial' ? round : w / 2, g.k === 'Radial' ? round : h / 2);
		put(ctx.createRadialGradient(0, 0, 0, 0, 0, s * (1 + many)), stopsOf(g, color, alpha, 0, many));
	}
	ctx.fill();
	ctx.restore();
}

function round(ctx, x, y, w, h, radii) {
	ctx.beginPath();
	if (radii?.some((r) => r > 0)) ctx.roundRect(x, y, Math.max(0, w), Math.max(0, h), radii.map((r) => Math.max(0, r)));
	else ctx.rect(x, y, Math.max(0, w), Math.max(0, h));
}

// The box around nodes and all that hangs in them, with room for outlines, shadows and turns.
function extent(nodes, box) {
	for (const node of nodes) {
		const [x, y, w, h] = node.b, turn = node.rot ? (Math.hypot(w, h) - Math.min(w, h)) / 2 : 0;
		let more = 4 + turn;
		for (const s of list(node.strokes)) more = Math.max(more, turn + s.w * 2 + 4);
		for (const s of list(node.shadows)) more = Math.max(more, turn + s.blur * 1.5 + Math.abs(s.o[0]) + Math.abs(s.o[1]) + Math.abs(s.sp[0]) + 4);
		if (node.ps || node.path) more += 200;
		box[0] = Math.min(box[0], x - more);
		box[1] = Math.min(box[1], y - more);
		box[2] = Math.max(box[2], x + w + more);
		box[3] = Math.max(box[3], y + h + more);
		if (!node.clip) extent(list(node.kids), box);
	}
}

export class Gui {
	constructor(assets, world, ratio) {
		Object.assign(this, { assets, world, ratio });
		this.tinted = new Map();
	}

	// ── Layers ──

	overlay(ctx, shot, boards) {
		for (const board of boards) if (board.top) this.hang(ctx, shot, board);
		for (const layer of list(shot.gui)) {
			ctx.setTransform(this.ratio, 0, 0, this.ratio, 0, TOP * this.ratio);
			this.layer(ctx, layer);
		}
		ctx.setTransform(1, 0, 0, 1, 0, 0);
	}

	layer(ctx, layer) {
		const kids = list(layer.kids);
		if (layer.sibling) this.kids(ctx, kids, 0);
		else {
			// Global: everything in one row by ZIndex, each still turned and cut by what it hangs in.
			const all = [];
			const walk = (nodes, above) => {
				for (const node of nodes) {
					all.push({ node, above });
					if (!node.group) walk(list(node.kids), [...above, node]);
				}
			};
			walk(kids, []);
			all.sort((a, b) => a.node.z - b.node.z);
			for (const { node, above } of all) {
				ctx.save();
				let turned = 0;
				for (const parent of above) turned = this.enter(ctx, parent, turned);
				this.node(ctx, node, turned, false);
				ctx.restore();
			}
		}
	}

	// Pictures of SurfaceGuis (whole) and BillboardGuis (the part on the screen); world.js puts them into the world.
	boards(shot) {
		return list(shot.worldGuis).map((layer) => {
			const [, , w, h] = layer.b;
			if (w < 0.5 || h < 0.5) return null;
			if (layer.face !== undefined) {
				const k = Math.min(2, 2048 / Math.max(w, h)), canvas = blank(w * k, h * k), ctx = canvas.getContext('2d');
				ctx.setTransform(k, 0, 0, k, 0, 0);
				this.layer(ctx, layer);
				return { canvas, layer };
			}
			const { cf, fov } = shot.cam, [x, y, z] = layer.at.map((v, i) => v - cf[i]);
			const along = (i) => x * cf[3 + i] + y * cf[6 + i] + z * cf[9 + i];
			const depth = -along(2), [width, height] = this.assets.scene.size;
			if (depth <= 0.1) return null;
			const f = height / 2 / Math.tan((fov * Math.PI) / 360) / depth;
			const left = width / 2 + along(0) * f + layer.shift[0] * w - w / 2, top = height / 2 - along(1) * f - layer.shift[1] * h - h / 2;
			const box = [Infinity, Infinity, -Infinity, -Infinity];
			extent(list(layer.kids), box);
			const x0 = Math.max(0, Math.floor(left + box[0])), y0 = Math.max(0, Math.floor(top + box[1]));
			const x1 = Math.min(width, Math.ceil(left + box[2])), y1 = Math.min(height, Math.ceil(top + box[3]));
			if (!(x1 > x0 && y1 > y0)) return null;
			const k = this.ratio, canvas = blank((x1 - x0) * k, (y1 - y0) * k), ctx = canvas.getContext('2d');
			ctx.setTransform(k, 0, 0, k, (left - x0) * k, (top - y0) * k);
			this.layer(ctx, layer);
			return { canvas, layer, top: layer.top, rect: [x0, y0, x1 - x0, y1 - y0], depth, perStud: f };
		}).filter(Boolean);
	}

	hang(ctx, shot, board) {
		ctx.setTransform(this.ratio, 0, 0, this.ratio, 0, 0);
		ctx.drawImage(board.canvas, ...board.rect);
	}

	// ── One object ──

	// Turns and cuts the canvas the way `node` does to its children; returns how far everything is turned.
	enter(ctx, node, turned) {
		const [x, y, w, h] = node.b;
		if (node.rot) {
			ctx.translate(x + w / 2, y + h / 2);
			ctx.rotate((node.rot * Math.PI) / 180);
			ctx.translate(-x - w / 2, -y - h / 2);
			turned += node.rot;
		}
		// The engine cuts at the plain rectangle, and not at all once something is turned.
		if (node.clip && Math.abs(turned % 360) < 0.01) {
			ctx.beginPath();
			ctx.rect(x, y, w, h);
			ctx.clip();
		}
		return turned;
	}

	kids(ctx, nodes, turned) {
		const order = nodes.map((node, i) => [node, i]).sort((a, b) => a[0].z - b[0].z || a[1] - b[1]);
		for (const [node] of order) this.node(ctx, node, turned, true);
	}

	node(ctx, node, turned, deep) {
		if (node.path) return this.path(ctx, node);
		if (node.ps) return this.particles(ctx, node);
		if (node.group) return this.group(ctx, node, turned);
		ctx.save();
		if (node.rot) {
			const [x, y, w, h] = node.b;
			ctx.translate(x + w / 2, y + h / 2);
			ctx.rotate((node.rot * Math.PI) / 180);
			ctx.translate(-x - w / 2, -y - h / 2);
		}
		this.body(ctx, node);
		ctx.restore();
		if (deep) {
			const kids = list(node.kids);
			if (kids.length) {
				ctx.save();
				this.kids(ctx, kids, this.enter(ctx, node, turned));
				ctx.restore();
			}
		}
		if (node.bar) this.bar(ctx, node);
	}

	body(ctx, node) {
		const [x, y, w, h] = node.b;
		const shadows = list(node.shadows).sort((a, b) => a.z - b.z);
		for (const s of shadows) if (!s.inset && !s.text) this.shadow(ctx, node, s);
		const strokes = list(node.strokes).sort((a, b) => a.z - b.z);
		if (node.border && !node.corner && node.bt < 1) {
			const [size, color, mode] = node.border, out = mode === 'Inset' ? 0 : mode === 'Middle' ? size / 2 : size;
			ctx.fillStyle = css(color, 1 - node.bt);
			ctx.beginPath();
			ctx.rect(x - out, y - out, w + 2 * out, h + 2 * out);
			ctx.rect(x - out + size, y - out + size, w + 2 * out - 2 * size, h + 2 * out - 2 * size);
			ctx.fill('evenodd');
		}
		if (node.bt < 1 && w > 0 && h > 0) {
			round(ctx, x, y, w, h, node.corner);
			fill(ctx, node.bg, 1 - node.bt, node.grad, x, y, w, h);
		}
		if (node.view) {
			const k = this.ratio, small = this.world.viewport(node.view, Math.max(1, Math.round(w * k)), Math.max(1, Math.round(h * k)));
			ctx.save();
			round(ctx, x, y, w, h, node.corner);
			ctx.clip();
			ctx.globalAlpha *= 1 - node.view.t;
			ctx.drawImage(this.tint(small, node.view.c), x, y, w, h);
			ctx.restore();
		}
		if (node.img) this.image(ctx, node);
		for (const s of shadows) if (s.inset && !s.text) this.shadow(ctx, node, s);
		for (const s of strokes) if (!(s.text && node.text)) this.border(ctx, node, s);
		if (node.text) this.text(ctx, node, strokes.filter((s) => s.text), shadows.filter((s) => s.text));
	}

	border(ctx, node, s) {
		const [x, y, w, h] = node.b, e = { Outer: s.w / 2, Center: 0, Inner: -s.w / 2 }[s.at] + s.off;
		if (s.w <= 0) return;
		const soft = s.join === 'Round' && e > 0 ? e : 0;
		const radii = (node.corner ?? [0, 0, 0, 0]).map((r) => (r > 0 ? Math.max(0, r + e) : soft));
		const outer = radii.map((r) => (r > 0 ? r + s.w / 2 : 0)), inner = radii.map((r) => Math.max(0, r - s.w / 2)), o = e + s.w / 2, i = e - s.w / 2;
		// A ring as one path, so gradients and see-through colours have no seams.
		const ring = new Path2D();
		ring.roundRect(x - o, y - o, w + 2 * o, h + 2 * o, outer);
		if (w + 2 * i > 0 && h + 2 * i > 0) ring.roundRect(x - i, y - i, w + 2 * i, h + 2 * i, inner);
		if (!s.grad) {
			ctx.fillStyle = css(s.c, 1 - s.t);
			ctx.fill(ring, 'evenodd');
			return;
		}
		ctx.save();
		ctx.clip(ring, 'evenodd');
		ctx.beginPath();
		ctx.rect(x - o - 1, y - o - 1, w + 2 * o + 2, h + 2 * o + 2);
		fill(ctx, s.c, 1 - s.t, s.grad, x, y, w, h);
		ctx.restore();
	}

	shadow(ctx, node, s) {
		const [x, y, w, h] = node.b, k = this.scaleOf(ctx), alpha = 1 - s.t, blur = s.blur / 2;
		const radii = node.corner ?? [0, 0, 0, 0], grow = Math.min(s.sp[0], s.sp[1]);
		const soft = (paint, box) => {
			// Drawn apart and then blurred, because a filter works in pixels of the canvas.
			const pad = s.blur * 1.5 + 2, [bx, by, bw, bh] = box;
			const pictures = blank((bw + 2 * pad) * k, (bh + 2 * pad) * k), c = pictures.getContext('2d');
			c.setTransform(k, 0, 0, k, (pad - bx) * k, (pad - by) * k);
			paint(c, pad);
			ctx.save();
			if (blur > 0) ctx.filter = `blur(${blur * k}px)`;
			ctx.drawImage(pictures, bx - pad, by - pad, pictures.width / k, pictures.height / k);
			ctx.restore();
		};
		if (s.inset) {
			ctx.save();
			round(ctx, x, y, w, h, node.corner);
			ctx.clip();
			soft((c, pad) => {
				const far = pad + Math.abs(s.o[0]) + Math.abs(s.o[1]) + 10;
				c.beginPath();
				c.rect(x - far, y - far, w + 2 * far, h + 2 * far);
				const iw = w - 2 * s.sp[0], ih = h - 2 * s.sp[1];
				if (iw > 0 && ih > 0) c.roundRect(x + s.sp[0] + s.o[0], y + s.sp[1] + s.o[1], iw, ih, radii.map((r) => Math.max(0, r - grow)));
				c.clip('evenodd');
				c.beginPath();
				c.rect(x - far, y - far, w + 2 * far, h + 2 * far);
				fill(c, s.c, alpha, s.grad, x, y, w, h);
			}, [x, y, w, h]);
			ctx.restore();
			return;
		}
		const box = [x - s.sp[0] + s.o[0], y - s.sp[1] + s.o[1], w + 2 * s.sp[0], h + 2 * s.sp[1]];
		if (box[2] <= 0 || box[3] <= 0) return;
		ctx.save();
		if (!s.behind) {
			const cut = new Path2D();
			cut.rect(x - 4000, y - 4000, w + 8000, h + 8000);
			cut.roundRect(x, y, w, h, radii);
			ctx.clip(cut, 'evenodd');
		}
		soft((c) => {
			round(c, ...box, radii.map((r) => (r > 0 ? Math.max(0, r + grow) : 0)));
			fill(c, s.c, alpha, s.grad, ...box);
		}, box);
		ctx.restore();
	}

	scaleOf(ctx) {
		const m = ctx.getTransform();
		return Math.hypot(m.a, m.b) || 1;
	}

	// ── Pictures ──

	tint(canvas, color) {
		if (color.every((v) => v > 0.999)) return canvas;
		const key = color.map((v) => Math.round(v * 255)).join();
		let known = this.tinted.get(canvas);
		if (!known) this.tinted.set(canvas, (known = new Map()));
		if (!known.has(key)) {
			const out = blank(canvas.width, canvas.height), ctx = out.getContext('2d');
			ctx.drawImage(canvas, 0, 0);
			ctx.globalCompositeOperation = 'multiply';
			ctx.fillStyle = css(color);
			ctx.fillRect(0, 0, out.width, out.height);
			ctx.globalCompositeOperation = 'destination-in';
			ctx.drawImage(canvas, 0, 0);
			known.set(key, out);
		}
		return known.get(key);
	}

	image(ctx, node) {
		const [x, y, w, h] = node.b, i = node.img;
		const source = this.assets.canvas(i.img);
		if (!source || w <= 0 || h <= 0) return;
		if (!node.grad) {
			ctx.save();
			round(ctx, x, y, w, h, node.corner);
			ctx.clip();
			ctx.globalAlpha *= 1 - i.t;
			this.lay(ctx, this.tint(source, i.c), i, x, y, w, h);
			ctx.restore();
			return;
		}
		// With a gradient: picture times colours, keeping the picture's own see-through places.
		const k = this.scaleOf(ctx), layer = blank(w * k, h * k), c = layer.getContext('2d');
		c.setTransform(k, 0, 0, k, -x * k, -y * k);
		this.lay(c, source, i, x, y, w, h);
		const paint = blank(w * k, h * k), p = paint.getContext('2d');
		p.setTransform(k, 0, 0, k, -x * k, -y * k);
		p.beginPath();
		p.rect(x, y, w, h);
		fill(p, i.c, 1, { ...node.grad, t: [[0, 0, 0], [1, 0, 0]] }, x, y, w, h);
		p.globalCompositeOperation = 'multiply';
		p.setTransform(1, 0, 0, 1, 0, 0);
		p.drawImage(layer, 0, 0);
		p.globalCompositeOperation = 'destination-in';
		p.drawImage(layer, 0, 0);
		const see = blank(w * k, h * k), s = see.getContext('2d');
		s.setTransform(k, 0, 0, k, -x * k, -y * k);
		s.beginPath();
		s.rect(x, y, w, h);
		fill(s, WHITE, 1, { ...node.grad, c: [[0, 1, 1, 1], [1, 1, 1, 1]] }, x, y, w, h);
		p.drawImage(see, 0, 0);
		ctx.save();
		round(ctx, x, y, w, h, node.corner);
		ctx.clip();
		ctx.globalAlpha *= 1 - i.t;
		ctx.drawImage(paint, x, y, w, h);
		ctx.restore();
	}

	lay(ctx, source, i, x, y, w, h) {
		const [sx, sy, sw, sh] = i.rect ?? [0, 0, source.width, source.height];
		ctx.imageSmoothingEnabled = !i.pixelated;
		ctx.imageSmoothingQuality = 'high';
		if (i.mode === 'Slice' && i.slice) {
			const [x0, y0, x1, y1] = i.slice, k = i.sliceScale;
			const left = x0 * k, top = y0 * k, right = (sw - x1) * k, bottom = (sh - y1) * k;
			// Corners that do not fit are squeezed, as in the engine.
			const fx = Math.min(1, w / Math.max(left + right, 0.01)), fy = Math.min(1, h / Math.max(top + bottom, 0.01));
			const xs = [x, x + left * fx, x + w - right * fx, x + w], ys = [y, y + top * fy, y + h - bottom * fy, y + h];
			const us = [0, x0, x1, sw], vs = [0, y0, y1, sh];
			for (let r = 0; r < 3; r++) for (let c = 0; c < 3; c++) {
				const uw = us[c + 1] - us[c], vh = vs[r + 1] - vs[r], dw = xs[c + 1] - xs[c], dh = ys[r + 1] - ys[r];
				if (uw > 0 && vh > 0 && dw > 0 && dh > 0) ctx.drawImage(source, sx + us[c], sy + vs[r], uw, vh, xs[c], ys[r], dw + (c < 2 ? 0.3 : 0), dh + (r < 2 ? 0.3 : 0));
			}
		} else if (i.mode === 'Tile' && i.tile && i.tile[0] > 0.5 && i.tile[1] > 0.5) {
			ctx.save();
			ctx.beginPath();
			ctx.rect(x, y, w, h);
			ctx.clip();
			const k = this.scaleOf(ctx), cell = blank(i.tile[0] * k, i.tile[1] * k), c = cell.getContext('2d');
			c.imageSmoothingEnabled = !i.pixelated;
			c.imageSmoothingQuality = 'high';
			c.drawImage(source, sx, sy, sw, sh, 0, 0, cell.width, cell.height);
			const paint = ctx.createPattern(cell, 'repeat');
			paint.setTransform(new DOMMatrix([i.tile[0] / cell.width, 0, 0, i.tile[1] / cell.height, x, y]));
			ctx.fillStyle = paint;
			ctx.fillRect(x, y, w, h);
			ctx.restore();
		} else if (i.mode === 'Fit') {
			const k = Math.min(w / sw, h / sh);
			ctx.drawImage(source, sx, sy, sw, sh, x + (w - sw * k) / 2, y + (h - sh * k) / 2, sw * k, sh * k);
		} else if (i.mode === 'Crop') {
			const k = Math.max(w / sw, h / sh), cw = w / k, ch = h / k;
			ctx.drawImage(source, sx + (sw - cw) / 2, sy + (sh - ch) / 2, cw, ch, x, y, w, h);
		} else ctx.drawImage(source, sx, sy, sw, sh, x, y, w, h);
	}

	// ── Text ──

	letters(ctx, node, each) {
		const [x, y] = node.b;
		ctx.textBaseline = 'alphabetic';
		ctx.fontKerning = 'none';
		ctx.textRendering = 'geometricPrecision';
		for (const line of list(node.text.lines)) for (const run of list(line.runs)) {
			if (!run.text) continue;
			ctx.font = this.assets.font(run.file, run.em);
			each(run, x + run.x, y + line.base, line, y + line.y);
		}
	}

	text(ctx, node, strokes, shadows) {
		const [x, y, w, h] = node.b, text = node.text, k = this.scaleOf(ctx), alpha = 1 - text.t;
		// Draws letters (or their outline) apart in white, then lays a gradient over them or blurs them.
		const apart = (paint, color, a, grad, blur = 0) => {
			const pad = 40, layer = blank((w + 2 * pad) * k, (h + 2 * pad) * k), c = layer.getContext('2d');
			c.setTransform(k, 0, 0, k, (pad - x) * k, (pad - y) * k);
			c.fillStyle = c.strokeStyle = '#fff';
			paint(c);
			c.globalCompositeOperation = 'source-in';
			c.beginPath();
			c.rect(x - pad, y - pad, w + 2 * pad, h + 2 * pad);
			fill(c, color, a, grad, x, y, w, h);
			ctx.save();
			if (blur > 0) ctx.filter = `blur(${blur * k}px)`;
			ctx.drawImage(layer, x - pad, y - pad, layer.width / k, layer.height / k);
			ctx.restore();
		};
		const plain = (c) => this.letters(c, node, (run, px, py) => c.fillText(run.text, px, py));
		for (const s of shadows) {
			apart((c) => {
				c.translate(s.o[0], s.o[1]);
				plain(c);
			}, s.c, 1 - s.t, s.grad, s.blur / 2);
		}
		this.letters(ctx, node, (run, px, py, line, top) => {
			if (!run.mark) return;
			ctx.fillStyle = css(run.mark.color, 1 - (run.mark.transparency ?? 0));
			ctx.fillRect(px, top, run.w, line.h);
		});
		const outline = (c, width, join) => {
			c.lineWidth = width * 2;
			c.lineJoin = (join ?? 'Round').toLowerCase();
			c.miterLimit = 3;
			this.letters(c, node, (run, px, py) => c.strokeText(run.text, px, py));
			if (alpha < 1) {
				c.globalCompositeOperation = 'destination-out'; // the outline does not show through see-through letters
				plain(c);
				c.globalCompositeOperation = 'source-over';
			}
		};
		if (text.st < 1) apart((c) => outline(c, 1), text.sc, 1 - text.st);
		for (const s of strokes) if (s.w > 0) apart((c) => outline(c, s.w, s.join), s.c, 1 - s.t, s.grad);
		this.letters(ctx, node, (run, px, py) => {
			if (!run.stroke) return;
			ctx.strokeStyle = css(run.stroke.color, 1 - run.stroke.transparency);
			ctx.lineWidth = run.stroke.thickness * 2;
			ctx.lineJoin = 'round';
			ctx.strokeText(run.text, px, py);
		});
		const ink = (c, own) => this.letters(c, node, (run, px, py) => {
			if (own) c.fillStyle = css(run.c ?? text.c, (1 - (run.t ?? 0)) * alpha);
			c.fillText(run.text, px, py);
			const thin = Math.max(1, run.size / 16);
			if (run.u) c.fillRect(px, py + run.size * 0.09, run.w, thin);
			if (run.s) c.fillRect(px, py - run.size * 0.24, run.w, thin);
		});
		if (alpha <= 0) return;
		if (node.grad) apart((c) => ink(c, false), text.c, alpha, node.grad);
		else ink(ctx, true);
	}

	// ── The rest ──

	group(ctx, node, turned) {
		const [x, y, w, h] = node.b;
		if (w <= 0 || h <= 0 || node.group.t >= 1) return;
		const k = this.scaleOf(ctx), layer = blank(w * k, h * k), c = layer.getContext('2d');
		c.setTransform(k, 0, 0, k, -x * k, -y * k);
		c.save();
		round(c, x, y, w, h, node.corner);
		c.clip();
		this.body(c, { ...node, strokes: [], shadows: list(node.shadows).filter((s) => s.inset) });
		this.kids(c, list(node.kids), 0);
		c.restore();
		ctx.save();
		this.enter(ctx, { ...node, clip: false }, turned);
		ctx.globalAlpha *= 1 - node.group.t;
		this.body(ctx, { ...node, bt: 1, img: null, text: null, border: null, strokes: [], shadows: list(node.shadows).filter((s) => !s.inset) });
		ctx.drawImage(this.tint(layer, node.group.c), x, y, layer.width / k, layer.height / k);
		for (const s of list(node.strokes)) this.border(ctx, node, s);
		ctx.restore();
	}

	bar(ctx, node) {
		const [x, y, w, h] = node.b, b = node.bar;
		ctx.fillStyle = css(b.c, 1 - b.t);
		if (b.ch > b.wh + 0.5) {
			const long = Math.max(b.w, (h * b.wh) / b.ch);
			ctx.fillRect(b.left ? x : x + w - b.w, y + ((h - long) * b.y) / (b.ch - b.wh), b.w, long);
		}
		if (b.cw > b.ww + 0.5) {
			const long = Math.max(b.w, (w * b.ww) / b.cw);
			ctx.fillRect(x + ((w - long) * b.x) / (b.cw - b.ww), y + h - b.w, long, b.w);
		}
	}

	path(ctx, node) {
		const [x, y, w, h] = node.b, p = node.path, points = list(p.pts);
		if (points.length < 2) return;
		const k = this.scaleOf(ctx), pad = p.w + 200, layer = blank((w + 2 * pad) * k, (h + 2 * pad) * k), c = layer.getContext('2d');
		c.setTransform(k, 0, 0, k, pad * k, pad * k);
		c.beginPath();
		c.moveTo(...points[0][0]);
		const go = (a, b) => c.bezierCurveTo(a[0][0] + a[2][0], a[0][1] + a[2][1], b[0][0] + b[1][0], b[0][1] + b[1][1], ...b[0]);
		for (let i = 1; i < points.length; i++) go(points[i - 1], points[i]);
		if (p.closed && points.length > 2) {
			go(points.at(-1), points[0]);
			c.closePath();
		}
		c.lineWidth = p.w;
		c.lineJoin = 'round';
		c.strokeStyle = '#fff';
		c.stroke();
		c.globalCompositeOperation = 'source-in';
		c.beginPath();
		c.rect(-pad, -pad, w + 2 * pad, h + 2 * pad);
		fill(c, p.c, 1 - p.t, node.grad, 0, 0, w, h);
		ctx.drawImage(layer, x - pad, y - pad, layer.width / k, layer.height / k);
	}

	particles(ctx, node) {
		const e = node.ps, source = this.assets.canvas(e.img);
		if (!source) return;
		for (const [x, y, t, rot, seed] of list(e.list)) {
			const size = numberAt(e.s, t, seed), squash = numberAt(e.q, t, seed), color = colorAt(e.c, t).map((v) => Math.min(1, toSrgb(v * (e.br ?? 1))));
			const w = size * (squash > 0 ? 1 / (1 + squash) : 1 - squash), h = size * (squash > 0 ? 1 + squash : 1 / (1 - squash));
			ctx.save();
			ctx.translate(x, y);
			ctx.rotate((rot * Math.PI) / 180);
			ctx.globalAlpha *= 1 - Math.min(1, Math.max(0, numberAt(e.t, t, seed)));
			if ((e.blend ?? 0) > 0.5) ctx.globalCompositeOperation = 'lighter';
			ctx.drawImage(this.tint(source, color.map((v) => Math.round(v * 16) / 16)), -w / 2, -h / 2, w, h);
			ctx.restore();
		}
	}
}
