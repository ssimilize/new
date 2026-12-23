--!native
-- Long: a parted fringe, two locks that frame the face, and a high tail held by a star, that swings to the hips.
local V = Vector3.new

return {
	id = "starfall",
	slot = "hair",
	name = "Starfall Tail",
	tier = 2,
	channels = { "hair", "tip", "metal" },
	make = function(w)
		local hair = w.Hair.new(w, { ringAt = 42 })
		local head = w.M.head
		local c = w.colours
		-- The hair is combed up to the tail: the cap itself is seen at the back and gets strands.
		hair:Cap({ front = 0.74, back = -0.46, lift = 0.13, side = 0.02, cell = 0.18, shade = 0.3 })
		local function lock(name: string, wide: any, path: any, options: any?)
			local one = options or {}
			one.name, one.wide, one.path = name, wide, path
			one.thick = one.thick or 0.5
			one.lines = one.lines or { 0.25 }
			one.bones = one.bones or 2
			hair:Lock(one)
		end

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
				ink = if math.abs(i) <= 2 then 0.02 else false,
			})
		end

		-- The fringe: parted a little left of the middle, long at the sides.
		local BANG = { 0.32, 0.52, 0.52, 0.34, 0 }
		lock(
			"fringe",
			BANG,
			{ { -8, 74, 0.1 }, { 14, 54, 0.26 }, { 38, 32, 0.26 }, { 53, 14, 0.18 }, { 60, 2, 0.12 } },
			{ stiff = 0.9, lines = { 0.2, -0.4 } }
		)
		lock(
			"fringe",
			BANG,
			{ { -14, 74, 0.1 }, { -36, 54, 0.25 }, { -52, 32, 0.25 }, { -60, 14, 0.18 }, { -63, 0, 0.12 } },
			{ stiff = 0.9, lines = { -0.2, 0.42 } }
		)
		lock(
			"fringe",
			{ 0.3, 0.46, 0.44, 0.27, 0 },
			{ { -10, 74, 0.12 }, { 0, 54, 0.3 }, { 16, 35, 0.3 }, { 28, 21, 0.2 }, { 30, 13, 0.13 } },
			{ stiff = 0.9 }
		)
		lock(
			"fringe",
			{ 0.28, 0.42, 0.4, 0.24, 0 },
			{ { -13, 74, 0.12 }, { -22, 54, 0.3 }, { -30, 36, 0.3 }, { -36, 22, 0.2 }, { -35, 14, 0.13 } },
			{ stiff = 0.9, lines = { -0.25 } }
		)
		lock(
			"fringe",
			{ 0.2, 0.32, 0.32, 0.2, 0 },
			{ { -12, 73, 0.14 }, { -10, 52, 0.33 }, { -4, 33, 0.32 }, { 2, 16, 0.22 }, { 1, 3, 0.12 } },
			{ stiff = 0.85, lines = {} }
		)

		-- The two that frame the face: down to the chest, curling in at the end.
		for side = -1, 1, 2 do
			lock("frame", { 0.32, 0.5, 0.5, 0.42, 0.3, 0 }, {
				{ 54 * side, 60, 0.08 },
				{ 66 * side, 32, 0.2 },
				{ 70 * side, -4, 0.18 },
				head + V(0.93 * side, -0.86, -0.34),
				head + V(0.86 * side, -1.42, -0.52),
				head + V(0.62 * side, -1.78, -0.5),
			}, { rings = 9, bones = 4, stiff = 0.4, heavy = 0.5, lines = { 0.2 * side }, tipFrom = 0.5 })
			lock("frame", { 0.28, 0.44, 0.42, 0.26, 0 }, {
				{ 74 * side, 52, 0.08 },
				{ 90 * side, 22, 0.19 },
				{ 93 * side, -14, 0.15 },
				head + V(0.96 * side, -0.9, 0.02),
				head + V(0.92 * side, -1.24, -0.1),
			}, { rings = 6, bones = 3, stiff = 0.45, heavy = 0.45, lines = {} })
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
				rings = 11,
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
			local at = knot + V(0.3 * side, 0.16, 0.05)
			local plate = w.Field.ball(at.X, at.Y, at.Z, 0.1)
			w:Put(
				w.Patch.on(plate, {
					at = at + V(0.6 * side, 0.1, -0.1),
					way = V(-side, -0.15, 0.2),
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
}
