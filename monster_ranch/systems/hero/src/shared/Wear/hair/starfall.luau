--!native
-- Long: a parted fringe, two locks that frame the face, and a high tail held by a star, that swings to the hips.
local V = Vector3.new

local function locks(hair: any): (string, any, any, any?) -> ()
	return function(name, wide, path, options)
		local one = options or {}
		one.name, one.wide, one.path = name, wide, path
		one.thick = one.thick or 0.5
		one.lines = one.lines or { 0.25 }
		one.bones = one.bones or 2
		one.thin = one.thin or if name == "fringe" then 1 else 2.2
		one.ring = name ~= "under" and name ~= "nape"
		hair:Lock(one)
	end
end

return {
	id = "starfall",
	slot = "hair",
	name = "Starfall Tail",
	tier = 2,
	channels = { "hair", "tip", "metal" },
	line = { front = 0.74, side = 0.02, shade = 0.3 },
	-- The hair is combed up to the tail: the cap itself is seen at the back and gets strands.
	cap = { back = -0.46, lift = 0.13, cell = 0.215, ring = 42 },
	back = function(w, hair)
		local c, lock = w.colours, locks(hair)
		-- Combed strands: flat locks that lie on the cap and meet at the knot.
		local KNOT = { 180, 52 }
		for i = -4, 4 do
			local turn = 180 + i * 30
			local low = if math.abs(i) >= 3 then 4 else -20 + math.abs(i) * 5
			lock("comb", { 0.34, 0.58, 0.62, 0.5, 0 }, {
				{ KNOT[1] + i * 9, KNOT[2] + 4, 0.15 },
				{ turn - i * 5, 38 - math.abs(i) * 1.5, 0.15 },
				{ turn, 10, 0.13 },
				{ turn, low - 8, 0.08 },
				{ turn - i * 1.5, low - 24, 0.03 },
			}, {
				thick = 0.22,
				bones = 0,
				lines = { 0 },
				rings = 5,
				tipMuch = 0,
				ink = false, -- it lies so close that its outline would break through as black slashes
			})
		end

		-- The nape: soft short ends that hang over the hair line, from ear to ear. No bare skin from behind.
		for i = -3, 3 do
			local turn = 180 + i * 25
			local low = 0.12 * math.abs(i)
			local at = w.Hair.at(turn, -34, 0.09)
			lock("nape", { 0.3, 0.52, 0.46, 0.26, 0 }, {
				{ turn - i * 3, 4, 0.1 },
				{ turn - i, -18, 0.13 },
				at,
				at + V(math.sign(i) * 0.04, -0.3 + low, 0.07),
				at + V(math.sign(i) * 0.1, -0.5 + low, 0.02),
			}, {
				thick = 0.34,
				bones = 1,
				stiff = 0.8,
				lines = {},
				rings = 5,
				tipMuch = 0.6,
			})
		end

		-- The tail: out of the knot, up, over and down in a long S. All its locks hang on one row of bones.
		local knot = w.Hair.at(KNOT[1], KNOT[2], 0.1)
		local spine = {
			knot,
			knot + V(0.05, 0.42, 0.42),
			knot + V(0.16, 0.12, 1.02),
			knot + V(0.1, -0.8, 1.12),
			knot + V(-0.1, -1.75, 0.92),
			knot + V(0.02, -2.6, 1.06),
			knot + V(0.3, -3.15, 1.4),
		}
		local chain = hair:Chain({
			name = "tail",
			path = spine,
			bones = 6,
			stiff = 0.14,
			damp = 0.35,
			heavy = 0.6,
			wind = 1.2,
		})
		-- across, depth: where in the bundle; long: how much of the way; wide
		local LOCKS = {
			{ 0, 0.1, 1, 0.78, 0.22 },
			{ 0.26, 0.0, 0.86, 0.62, -0.25 },
			{ -0.28, 0.0, 0.9, 0.64, 0.25 },
			{ 0.14, -0.16, 0.74, 0.56, 0.2 },
			{ -0.14, -0.18, 0.66, 0.54, -0.2 },
		}
		local whole = w.Lock.soft(spine, 8)
		for _, one in LOCKS do
			local path = w.Lock.along(whole, 13)
			local count = math.floor(12 * one[3] + 0.5) + 1
			local own = {}
			for i = 1, count do
				local t = (i - 1) / (count - 1)
				local open = math.sin(math.min(1, t * 1.6) * math.pi / 2) * (1 + 0.5 * t)
				local swing = 0.12 * t * t * math.sign(one[1] + 0.001)
				-- Depth goes away from the back of the head, whatever way the tail runs.
				own[i] = path[i] + V(one[1] * open + swing, 0, one[2] * open)
			end
			lock("tail", { one[4] * 0.42, one[4] * 0.86, one[4], one[4] * 0.94, one[4] * 0.62, 0 }, own, {
				chain = chain,
				rings = 9,
				thick = 0.56,
				lines = { one[5], -one[5] * 1.6 },
				tipFrom = 0.42,
				out = V(0, 0.6, -0.8),
			})
		end

		-- What holds it: a thick band and a big star.
		local band = w.Skin.over(
			w.Field.egg(knot.X + 0.01, knot.Y + 0.1, knot.Z + 0.12, 0.25, 0.2, 0.2),
			{ knot.X - 0.3, knot.Y - 0.15, knot.Z - 0.12, knot.X + 0.32, knot.Y + 0.35, knot.Z + 0.38 },
			0.12,
			{ colour = c.accent }
		)
		w:Put(band, { name = "band", bind = "neck" })
		for side = -1, 1, 2 do
			-- Turned halfway to the front, so it is a star from there too.
			local at = knot + V(0.3 * side, 0.24, -0.04)
			local plate = w.Field.ball(at.X, at.Y, at.Z, 0.1)
			w:Put(
				w.Patch.on(plate, {
					at = at + V(0.5 * side, 0.12, -0.45),
					way = V(-0.72 * side, -0.16, 0.66),
					outline = w.Patch.star(0.27, 0.52, 5, 10 * side),
					lift = 0.07,
					dome = 0.03,
					bevel = 0.8,
					rings = 2,
					flat = true,
					colour = c.metal,
				}),
				{ name = "star", finish = "gold", bind = "neck", line = 0.018 }
			)
		end
	end,
	front = function(w, hair)
		local head, lock = w.M.head, locks(hair)
		-- The fringe: parted a little left of the middle, long at the sides. Behind it a second row, so that no cap is seen.
		for _, one in
			{
				{ 34, 60, 0.13, 30 },
				{ 12, 62, 0.13, 24 },
				{ -12, 62, 0.13, 24 },
				{ -36, 60, 0.13, 28 },
				{ 54, 56, 0.12, 14 },
				{ -56, 56, 0.12, 14 },
			}
		do
			local turn = one[1]
			lock("under", { 0.34, 0.6, 0.56, 0.3, 0 }, {
				{ turn * 0.7, one[2] + 8, 0.06 },
				{ turn * 0.9, 50, one[3] },
				{ turn, 36, one[3] },
				{ turn * 1.04, one[4], 0.1 },
				{ turn * 1.06, one[4] - 9, 0.07 },
			}, { thick = 0.3, bones = 0, stiff = 1, lines = {}, tipMuch = 0.35, ink = false, rings = 4 })
		end
		local BANG = { 0.34, 0.6, 0.62, 0.42, 0 }
		lock(
			"fringe",
			BANG,
			{ { -8, 74, 0.1 }, { 16, 54, 0.27 }, { 40, 31, 0.27 }, { 55, 10, 0.19 }, { 61, -8, 0.12 } },
			{ stiff = 0.9, lines = { 0.2, -0.4 } }
		)
		lock(
			"fringe",
			BANG,
			{ { -14, 74, 0.1 }, { -38, 54, 0.26 }, { -54, 31, 0.26 }, { -62, 10, 0.18 }, { -65, -10, 0.12 } },
			{ stiff = 0.9, lines = { -0.2, 0.42 } }
		)
		lock(
			"fringe",
			{ 0.3, 0.54, 0.54, 0.34, 0 },
			{ { -10, 74, 0.12 }, { 2, 54, 0.32 }, { 19, 34, 0.32 }, { 32, 18, 0.22 }, { 35, 7, 0.14 } },
			{ stiff = 0.9 }
		)
		lock(
			"fringe",
			{ 0.28, 0.5, 0.5, 0.3, 0 },
			{ { -13, 74, 0.12 }, { -23, 54, 0.32 }, { -32, 35, 0.32 }, { -39, 18, 0.22 }, { -39, 8, 0.14 } },
			{ stiff = 0.9, lines = { -0.25 } }
		)
		lock(
			"fringe",
			{ 0.22, 0.42, 0.44, 0.27, 0 },
			{ { -12, 73, 0.14 }, { -11, 52, 0.36 }, { -6, 32, 0.35 }, { 1, 14, 0.24 }, { 2, 0, 0.13 } },
			{ stiff = 0.85, lines = { 0.15 } }
		)
		lock(
			"fringe",
			{ 0.1, 0.18, 0.18, 0.1, 0 },
			{ { -12, 72, 0.16 }, { -16, 52, 0.38 }, { -17, 34, 0.37 }, { -14, 19, 0.26 }, { -17, 9, 0.16 } },
			{ stiff = 0.8, lines = {}, rings = 5 }
		)

		-- The two that frame the face: down to the chest, curling in at the end.
		for side = -1, 1, 2 do
			-- Narrow, and well behind the eye: from the side one still sees her face.
			lock("frame", { 0.26, 0.38, 0.36, 0.33, 0.25, 0 }, {
				{ 60 * side, 60, 0.08 },
				{ 74 * side, 32, 0.2 },
				{ 79 * side, -4, 0.19 },
				head + V(0.98 * side, -0.86, -0.2),
				head + V(0.9 * side, -1.42, -0.42),
				head + V(0.64 * side, -1.78, -0.46),
			}, { rings = 9, bones = 4, stiff = 0.4, heavy = 0.5, lines = { 0.2 * side }, tipFrom = 0.5 })
			lock("frame", { 0.28, 0.44, 0.42, 0.26, 0 }, {
				{ 74 * side, 52, 0.08 },
				{ 97 * side, 22, 0.19 },
				{ 101 * side, -14, 0.15 },
				head + V(0.96 * side, -0.9, 0.14),
				head + V(0.92 * side, -1.24, 0.04),
			}, { rings = 6, bones = 3, stiff = 0.45, heavy = 0.45, lines = {} })
		end
	end,
}
