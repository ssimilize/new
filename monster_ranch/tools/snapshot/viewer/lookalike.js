// Stand-ins for pictures that are not on this PC: soft glow, ring, star, puff, disc; a grey check for the unknown.
export function lookalike(file) {
	const size = 128, half = size / 2;
	const canvas = new OffscreenCanvas(size, size);
	const ctx = canvas.getContext('2d');
	const glow = (stops) => {
		const g = ctx.createRadialGradient(half, half, 0, half, half, half);
		for (const [at, alpha] of stops) g.addColorStop(at, `rgba(255,255,255,${alpha})`);
		ctx.fillStyle = g;
		ctx.fillRect(0, 0, size, size);
	};
	const name = file.toLowerCase();
	if (name === '?') {
		for (let i = 0; i < 64; i++) {
			ctx.fillStyle = (i + (i >> 3)) & 1 ? '#a0a0a0' : '#d0d0d0';
			ctx.fillRect((i & 7) * 16, (i >> 3) * 16, 16, 16);
		}
	} else if (/shockwave|ring|vortex/.test(name)) glow([[0, 0], [0.6, 0], [0.82, 1], [1, 0]]);
	else if (/smoke|cloud|puff/.test(name)) {
		for (let i = 0; i < 14; i++) {
			const a = i * 2.4, r = 5 + i * 2, x = half + Math.cos(a) * r, y = half + Math.sin(a) * r;
			const g = ctx.createRadialGradient(x, y, 0, x, y, 32);
			g.addColorStop(0, 'rgba(255,255,255,.28)');
			g.addColorStop(1, 'rgba(255,255,255,0)');
			ctx.fillStyle = g;
			ctx.fillRect(0, 0, size, size);
		}
	} else if (/spark|star/.test(name)) {
		glow([[0, 0.9], [0.18, 0.35], [0.5, 0]]);
		ctx.fillStyle = '#fff';
		ctx.beginPath();
		for (let i = 0; i < 8; i++) {
			const a = (i * Math.PI) / 4, r = i & 1 ? 7 : half;
			ctx.lineTo(half + Math.sin(a) * r, half - Math.cos(a) * r);
		}
		ctx.fill();
	} else if (/circle|disc/.test(name)) {
		ctx.fillStyle = '#fff';
		ctx.arc(half, half, half - 1, 0, 7);
		ctx.fill();
	} else if (/square|blank|white/.test(name)) {
		ctx.fillStyle = '#fff';
		ctx.fillRect(0, 0, size, size);
	} else glow([[0, 1], [0.25, 0.7], [0.55, 0.22], [1, 0]]);
	return canvas;
}
