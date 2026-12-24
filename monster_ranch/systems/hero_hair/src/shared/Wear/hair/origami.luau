--!native
-- A star of folded paper points around the head, one thin braid with a bell before her left shoulder.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Braid = require(Build.Braid)
local Mane = require(Build.Mane)
local Small = require(Build.Small)
local wide = Mane.wide

local function start(w: any, hair: any): any
	hair.ring = false
	Mane.fold(hair, w.colours.tip, -0.12)
	return Mane.set(
		hair,
		{ stiff = 0.85, tipMuch = 0, thick = 0.62, lines = {}, bones = 1, tip = w.colours.hair }
	)
end

return {
	id = "origami",
	slot = "hair",
	name = "Paper Star",
	set = "paperwind",
	tier = 2,
	channels = { "hair", "tip", "metal" },
	-- Slips of paper come off the folds.
	live = require(Live.Dust)({
		spot = "slip",
		sprite = "paper",
		colour = { 0xFFFFFF, 0xF4E9D2 },
		rate = 0.1,
		fast = 4,
		awake = 14,
		size = 0.26,
		gravity = 0.5,
		turn = 140,
		life = { 1.2, 2.2 },
		felt = { "star", "gift" },
		throw = 8,
	}),
	line = { front = 0.82, side = 0.22, shade = 0.42 },
	cap = { back = -0.5, lift = 0.1, cell = 0.24, ink = false, ring = 200 },
	back = function(w, hair)
		-- Where it comes loose: all along the lower edge.
		for i = 0, 5 do
			local a = math.rad(100 + i * 32.0)
			w:Spot("slip", "neck", w.M.head + V(math.sin(a) * 1.2, -0.5, -math.cos(a) * 1.2 + 0.1))
		end
		local lock = start(w, hair)
		local head = w.M.head
		-- The nape: short points in the shade.
		Mane.row(lock, "nape", {
			turns = { 122, 151, 180, 209, 238 },
			wide = wide("broad", 0.92),
			path = function(t)
				return {
					{ t, 2, 0.04 },
					{ t, -26, 0.14 },
					{ t + (t - 180) * 0.04, -44, 0.24 },
					{ t + (t - 180) * 0.08, -58, 0.46 },
				}
			end,
			options = { rings = 6, bones = 0 },
		})
		-- Points that stand out like the rays of a star. lean: degrees from straight up, seen from behind her; far: from the
		-- middle of the head to the tip; z, back: how far behind her its root and its tip are.
		local function ray(lean: number, far: number, z: number, back: number, size: number, bend: number?)
			local function out(degrees: number, r: number, depth: number): Vector3
				local a = math.rad(degrees)
				return head + V(math.sin(a) * r, math.cos(a) * r, depth)
			end
			local sweep = bend or 8
			local root = if z > 0.6 then 0.45 else 0.68
			lock("ray", { size * 0.72, size, size * 0.86, size * 0.52, 0 }, {
				out(lean - 6, root, z * 0.75),
				out(lean - 3, root + 0.36, z),
				out(lean + sweep * 0.3, root + 0.36 + (far - root - 0.36) * 0.45, z + (back - z) * 0.4),
				out(lean + sweep, far, back),
			}, {
				out = V(math.sin(math.rad(lean)) * 0.35, 0.5, if z < 0.4 then -1 else 1),
				lit = if z < 0.4 then -1 else nil,
			})
		end
		-- The first ring, seen from the front around the whole head.
		ray(-101, 1.56, 0.32, 0.52, 0.52, -8)
		ray(-76, 1.7, 0.26, 0.42, 0.62, -6)
		ray(-46, 1.84, 0.12, 0.34, 0.7, -4)
		ray(-14, 2.04, 0.02, 0.3, 0.78, 4)
		ray(20, 2.1, 0.02, 0.32, 0.8, 14)
		ray(54, 1.92, 0.12, 0.36, 0.72, 10)
		ray(82, 1.74, 0.26, 0.44, 0.62, 6)
		ray(106, 1.56, 0.32, 0.52, 0.52, 4)
		-- The second one between them, further behind.
		ray(-92, 1.5, 0.62, 1.0, 0.62, -6)
		ray(-60, 1.62, 0.62, 1.06, 0.76, -4)
		ray(-28, 1.7, 0.6, 1.1, 0.82, 0)
		ray(6, 1.76, 0.6, 1.12, 0.84, 4)
		ray(38, 1.72, 0.6, 1.1, 0.82, 6)
		ray(70, 1.6, 0.62, 1.06, 0.74, 6)
		ray(98, 1.5, 0.62, 1.0, 0.62, 4)
		-- And petals like a flower over the back of the head, the middle one on top.
		local PETAL = { 0.5, 0.92, 1, 0.68, 0 }
		for _, p in { { 116, 4, 0.92 }, { 244, 4, 0.92 }, { 148, -18, 0.95 }, { 212, -18, 0.95 } } do
			local t, low = p[1], p[2]
			local d = t - 180
			local size = {}
			for i, v in PETAL do
				size[i] = v * p[3]
			end
			lock("petal", size, {
				{ 180 + d * 0.3, 54, 0.14 },
				{ 180 + d * 0.6, 36, 0.4 },
				{ 180 + d * 0.86, 20 + low * 0.3, 0.5 },
				{ 180 + d, 8 + low * 0.7, 0.68 },
				{ 180 + d * 1.08, low, 1.02 },
			}, { rise = false })
		end
		lock("petal", PETAL, {
			{ 180, 60, 0.2 },
			{ 180, 45, 0.5 },
			{ 180, 29, 0.62 },
			{ 180, 14, 0.7 },
			{ 180, 2, 0.9 },
		}, { fold = 0.05, rise = false })
		-- Over the ears.
		for s = -1, 1, 2 do
			lock("side", wide("broad", 1.12), {
				{ 82 * s, 46, 0.08 },
				{ 91 * s, 24, 0.24 },
				{ 95 * s, 3, 0.3 },
				{ 101 * s, -14, 0.44 },
				{ 107 * s, -24, 0.7 },
			})
		end

		-- The braid: from behind her left ear, over the shoulder, to the waist.
		local path = {
			head + V(-0.98, -0.42, 0.02),
			head + V(-1.06, -0.86, -0.2),
			head + V(-1.02, -1.34, -0.36),
			head + V(-0.98, -1.82, -0.38),
			head + V(-0.99, -2.1, -0.36),
		}
		local shape, spine = Braid.make(w, {
			path = path,
			wide = { 0.25, 0.3, 0.29, 0.26, 0.2 },
			links = 6,
			rings = 4,
			out = V(-0.35, 0, -1),
			colour = function(t)
				return w.Colour.mix(w.colours.hair, w.colours.tip, 0.04 + 0.4 * t)
			end,
		})
		local chain = hair:Chain({
			name = "braid",
			path = { spine[1], spine[#spine // 3], spine[#spine * 2 // 3], spine[#spine] },
			bones = 4,
			stiff = 0.42,
			damp = 0.45,
			heavy = 0.7,
			wind = 0.7,
		})
		chain.kind = "tail"
		w:Put(shape, { name = "braid", finish = hair.finish, bind = chain, home = "neck", line = 0.024 })
		-- A band and the bell.
		local foot = spine[#spine]
		w:Put(
			w.Shape.new():Add(Small.bell(w, 0.2, w.colours.metal), CFrame.new(foot + V(0, 0.04, 0))),
			{ name = "bell", finish = "gold", bind = chain, home = "neck", far = true }
		)
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		for s = -1, 1, 2 do
			lock("side", wide("broad", 0.86), {
				{ 60 * s, 54, 0.08 },
				{ 74 * s, 30, 0.22 },
				{ 78 * s, 4, 0.22 },
				{ 75 * s, -22, 0.16 },
				{ 68 * s, -40, 0.1 },
			}, { fold = 0.35 })
		end
		-- The fringe: broad points like the petals behind, from the parting over her left eye.
		local part = -14
		lock("fringe", wide("broad", 0.94), {
			{ part + 14, 72, 0.12 },
			{ 42, 52, 0.26 },
			{ 61, 27, 0.24 },
			{ 68, 6, 0.17 },
			{ 65, -9, 0.11 },
		}, { fold = 0.42 })
		lock("fringe", wide("broad", 0.94), {
			{ part - 14, 72, 0.12 },
			{ -50, 52, 0.26 },
			{ -66, 27, 0.24 },
			{ -71, 6, 0.17 },
			{ -67, -9, 0.11 },
		}, { fold = 0.42 })
		lock("fringe", wide("broad", 1), {
			{ part + 6, 74, 0.14 },
			{ 18, 54, 0.31 },
			{ 37, 33, 0.3 },
			{ 46, 19, 0.2 },
			{ 48, 11, 0.13 },
		}, { fold = 0.42 })
		lock("fringe", wide("broad", 0.98), {
			{ part - 6, 74, 0.14 },
			{ -36, 54, 0.3 },
			{ -46, 33, 0.28 },
			{ -48, 19, 0.19 },
			{ -45, 11, 0.12 },
		}, { fold = 0.42 })
		lock("fringe", wide("broad", 1), {
			{ part, 74, 0.17 },
			{ -6, 54, 0.35 },
			{ 4, 33, 0.33 },
			{ 7, 15, 0.23 },
			{ 4, -2, 0.13 },
		}, { fold = 0.3 })
		for _, t in { { 22, 26 }, { -22, -19 } } do
			lock("wisp", wide("slim", 0.86), {
				{ part + t[1] * 0.3, 70, 0.22 },
				{ t[1] * 0.7, 48, 0.36 },
				{ t[1], 30, 0.32 },
				{ t[2], 13, 0.16 },
			})
		end
		-- The one that always stands up.
		lock("curl", { 0.24, 0.27, 0.22, 0.13, 0 }, {
			{ -22, 78, 0.12 },
			head + V(-0.42, 1.44, -0.5),
			head + V(-0.74, 1.66, -0.82),
			head + V(-0.98, 1.52, -1.1),
		}, { thick = 0.8, bones = 3, stiff = 0.45, fold = 0 })
	end,
}
