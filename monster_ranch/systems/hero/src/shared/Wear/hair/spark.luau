--!native
-- Short and wild: everything grows from one whorl and is blown to one side like the tail of a comet.
local V = Vector3.new

-- Strong until late, then a quick sharp end.
local BROAD = { 0.36, 0.58, 0.6, 0.42, 0 }
local SLIM = { 0.2, 0.3, 0.28, 0.16, 0 }

local function locks(hair: any): (string, any, any, any?) -> ()
	return function(name, wide, path, options)
		local one = options or {}
		one.name, one.wide, one.path = name, wide, path
		one.thick = one.thick or 0.5
		one.lines = one.lines or { 0.25 }
		one.bones = one.bones or 2
		hair:Lock(one)
	end
end

return {
	id = "spark",
	slot = "hair",
	name = "Comet Crest",
	tier = 1,
	channels = { "hair", "tip" },
	-- The hair line over the face belongs to the front, the cap to the back.
	line = { front = 0.74, side = 0.3, shade = 0.36 },
	cap = { back = -0.5, lift = 0.1, cell = 0.24, ink = false },
	back = function(w, hair)
		local head, lock = w.M.head, locks(hair)
		-- The nape, under everything.
		for i = -2, 2 do
			local turn = 180 + i * 30
			lock("nape", { 0.5, 0.68, 0.6, 0 }, {
				{ turn, 6, 0.04 },
				{ turn, -22, 0.16 },
				{ turn + i * 3, -42, 0.2 },
				{ turn + i * 4, -62, 0.32 },
			}, { dark = 0.45, rings = 4, bones = 0, lines = {} })
		end
		-- The back: five that flick outwards.
		for i = -2, 2 do
			local turn = 180 + i * 38
			local more = 0.06 * math.abs(i)
			lock("back", { 0.6, 0.78, 0.7, 0.42, 0 }, {
				{ 180 + i * 34, 40, 0.06 },
				{ turn, 20, 0.24 },
				{ turn + i * 2, 0, 0.36 },
				{ turn + i * 3, -14 + i * 2, 0.56 + more },
				{ turn + i * 3, -20, 0.86 + more },
			}, { lines = { if i % 2 == 0 then 0.25 else -0.25 }, stiff = 0.7 })
		end
		-- The sides: over the ears.
		for side = -1, 1, 2 do
			lock("side", { 0.44, 0.62, 0.54, 0.3, 0 }, {
				{ 84 * side, 50, 0.06 },
				{ 98 * side, 30, 0.22 },
				{ 104 * side, 8, 0.28 },
				{ 106 * side, -10, 0.42 },
				{ 108 * side, -17, 0.7 },
			}, { lines = { 0.2 * side }, stiff = 0.7 })
		end

		-- The crown: a fan from ear to ear, all blown towards her right, and a second one behind it. lean: degrees from
		-- straight up as one looks at her back; far: how far the tip is from the middle of the head.
		local function spike(
			lean: number,
			far: number,
			z: number,
			back: number,
			wide: number,
			line: number,
			bend: number?
		)
			local function out(degrees: number, r: number, depth: number): Vector3
				local a = math.rad(degrees)
				return head + V(math.sin(a) * r, math.cos(a) * r, depth)
			end
			local sweep = bend or 14
			lock("crown", { wide * 0.8, wide, wide * 0.82, wide * 0.5, 0 }, {
				out(lean - 6, 0.72, z * 0.7),
				out(lean - 4, 1.02, z),
				out(lean + sweep * 0.3, 1.02 + (far - 1.02) * 0.45, z + (back - z) * 0.4),
				out(lean + sweep, far, back),
			}, {
				out = V(math.sin(math.rad(lean)) * 0.35, 0.5, if z < 0.4 then -1 else 1),
				lines = { line },
				rings = 6,
				stiff = 0.85,
				tipFrom = 0.5,
				thick = 0.6,
			})
		end
		spike(-80, 1.62, 0.3, 0.55, 0.66, 0.2, -10)
		spike(-54, 1.72, 0.12, 0.46, 0.72, -0.2, -6)
		spike(-30, 1.92, 0.04, 0.4, 0.74, 0.2, 0)
		spike(-6, 2.08, -0.02, 0.36, 0.78, -0.2, 8)
		spike(20, 2.16, -0.02, 0.36, 0.78, 0.2, 14)
		spike(48, 1.96, 0.08, 0.44, 0.74, -0.2, 16)
		spike(78, 1.74, 0.3, 0.6, 0.68, 0.2, 14)
		spike(-62, 1.5, 0.75, 1.35, 0.76, 0.2, -4)
		spike(-22, 1.62, 0.7, 1.4, 0.84, -0.2, 4)
		spike(22, 1.68, 0.7, 1.4, 0.84, 0.2, 10)
		spike(64, 1.56, 0.75, 1.35, 0.76, -0.2, 10)
	end,
	front = function(w, hair)
		local head, lock = w.M.head, locks(hair)
		-- One before each ear.
		for side = -1, 1, 2 do
			-- Behind the eye: from the side one still sees her face.
			lock("side", { 0.3, 0.42, 0.37, 0.22, 0 }, {
				{ 66 * side, 56, 0.06 },
				{ 83 * side, 30, 0.2 },
				{ 87 * side, 0, 0.2 },
				{ 82 * side, -28, 0.14 },
				{ 74 * side, -44, 0.1 },
			}, { lines = { -0.2 * side }, stiff = 0.7 })
		end

		-- The fringe: from the parting above her left eye. The tips stay off the eyes.
		local top = -22
		lock(
			"fringe",
			{ 0.34, 0.5, 0.46, 0.28, 0 },
			{ { top + 14, 70, 0.1 }, { 40, 50, 0.24 }, { 62, 24, 0.22 }, { 70, 2, 0.16 }, { 66, -14, 0.1 } },
			{ lines = { -0.2 }, stiff = 0.85 }
		)
		lock("fringe", { 0.34, 0.5, 0.46, 0.28, 0 }, {
			{ top - 14, 70, 0.1 },
			{ -58, 50, 0.22 },
			{ -72, 24, 0.2 },
			{ -74, 0, 0.14 },
			{ -68, -18, 0.1 },
		}, { lines = { 0.2 }, stiff = 0.85 })
		lock(
			"fringe",
			BROAD,
			{ { top + 6, 72, 0.12 }, { 12, 52, 0.28 }, { 34, 32, 0.28 }, { 46, 18, 0.18 }, { 50, 11, 0.12 } },
			{ lines = { 0.22, -0.4 }, stiff = 0.9 }
		)
		lock("fringe", BROAD, {
			{ top - 6, 72, 0.12 },
			{ -36, 52, 0.26 },
			{ -46, 32, 0.26 },
			{ -48, 18, 0.18 },
			{ -44, 11, 0.12 },
		}, { lines = { -0.2, 0.42 }, stiff = 0.9 })
		lock(
			"fringe",
			{ 0.34, 0.54, 0.54, 0.36, 0 },
			{ { top, 72, 0.14 }, { -10, 52, 0.32 }, { 2, 32, 0.32 }, { 6, 13, 0.22 }, { 2, -3, 0.12 } },
			{ lines = { 0.2, -0.36 }, stiff = 0.9 }
		)
		lock(
			"wisp",
			SLIM,
			{ { top + 4, 68, 0.2 }, { 6, 48, 0.36 }, { 20, 30, 0.34 }, { 25, 17, 0.22 }, { 23, 11, 0.14 } },
			{ stiff = 0.8, lines = {}, rings = 7 }
		)
		lock("wisp", SLIM, {
			{ top - 2, 68, 0.2 },
			{ -22, 46, 0.34 },
			{ -24, 28, 0.32 },
			{ -20, 16, 0.2 },
			{ -17, 11, 0.12 },
		}, { stiff = 0.8, lines = {}, rings = 7 })
		-- The stubborn one.
		lock("curl", { 0.12, 0.17, 0.15, 0.09, 0 }, {
			{ -30, 80, 0.1 },
			head + V(-0.42, 1.36, -0.62),
			head + V(-0.7, 1.52, -0.95),
			head + V(-0.8, 1.36, -1.22),
		}, { thick = 0.7, bones = 3, stiff = 0.45, rings = 8, tipFrom = 0.4, lines = {} })
	end,
}
