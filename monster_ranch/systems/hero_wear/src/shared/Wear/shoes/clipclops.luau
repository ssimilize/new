--!native
-- Clip-Clop Sandals: white split-toe socks in wooden sandals on two bars, red straps in a V.
-- All places are read off the sheet (tools/cells.py foxlantern grid).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local V = Vector3.new

local INK = 0.034

return {
	id = "clipclops",
	slot = "shoes",
	name = "Clip-Clop Sandals",
	set = "foxlantern",
	tier = 2,
	channels = { "main", "accent", "metal", "second" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local X = 0.315
		local wood = w.Colour.mix(c.metal, c.second, 0.34)
		local worn = {
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = INK,
		}
		local function put(shape: any, name: string, tones: any)
			local o: any = table.clone(worn)
			o.name, o.tones = name, tones
			o.thin = if w.far and name == "bar" then false else nil
			w:Put(shape, o)
		end

		local sock = Field.column({
			{ 0.28, 0.215, 0.44, 0.33, X, 0, 2.3 },
			{ 0.33, 0.238, 0.475, 0.345, X, 0, 2.35 },
			{ 0.39, 0.24, 0.475, 0.35, X, 0, 2.3 },
			{ 0.44, 0.228, 0.43, 0.345, X, 0, 2.2 },
			{ 0.49, 0.212, 0.35, 0.335, X, 0, 2.1 },
			{ 0.55, 0.2, 0.27, 0.325, X },
			{ 0.62, 0.19, 0.225, 0.31, X },
			{ 0.7, 0.185, 0.205, 0.29, X },
			{ 0.76, 0.17, 0.19, 0.27, X },
		}, 0.05)
		-- The strap: from between the toes over the foot down to the board, on both sides.
		local rows = {}
		for _, side in { -1, 1 } do
			local last: Vector3? = nil
			for _, p in
				w.Lock.soft({
					V(X, 0.42, -0.42),
					V(X + side * 0.07, 0.48, -0.36),
					V(X + side * 0.15, 0.5, -0.27),
					V(X + side * 0.22, 0.45, -0.17),
					V(X + side * 0.26, 0.37, -0.06),
					V(X + side * 0.26, 0.28, 0.0),
				}, 3)
			do
				local at = w.Patch.onto(sock, p)
				if last then
					local d = at - last
					table.insert(rows, { last.X, last.Y, last.Z, d.X, d.Y, d.Z, d:Dot(d) })
				end
				last = at
			end
		end
		local function strap(x: number, y: number, z: number): number
			local best = 1e9
			for _, o in rows do
				local px, py, pz = x - o[1], y - o[2], z - o[3]
				local t = math.clamp((px * o[4] + py * o[5] + pz * o[6]) / o[7], 0, 1)
				px, py, pz = px - o[4] * t, py - o[5] * t, pz - o[6] * t
				best = math.min(best, px * px + py * py + pz * pz)
			end
			return 0.054 - math.sqrt(best)
		end
		local foot = w.Skin.over(
			Lay.swell(w, sock, strap, 0.022),
			{ X - 0.35, 0.24, -0.6, X + 0.35, 0.8, 0.5 },
			0.08,
			{ colour = c.main }
		)
		-- Between the toes.
		Cut.line(foot, function(x, y, z)
			return if z < -0.3 and y < 0.45 then x - X else 1
		end, 0.024, w.ink)
		Cut.split(foot, function(_, y, _)
			return math.max(0.335 - y, y - 0.558)
		end, w.ink)
		Lay.on(w, foot, strap, c.accent, INK)
		put(foot, "sock", {
			tint = Lay.tone,
			drawn = function(x: number, y: number, z: number): number
				-- Under the trousers, along the inside and over the board.
				return math.max(
					y - 0.6 + 0.12 * math.abs(x - X),
					0.13 - x,
					0.362 - y,
					if z > -0.25 then 0.04 - math.abs(strap(x, y + 0.02, z)) - 0.03 else -1
				)
			end,
		})

		local board = Loft.make({
			{ 0.17, 0.27, 0.51, 0.375, X, 0, 5 },
			{ 0.185, 0.295, 0.54, 0.4, X, 0, 5 },
			{ 0.295, 0.295, 0.54, 0.4, X, 0, 5 },
			{ 0.31, 0.28, 0.525, 0.385, X, 0, 5 },
		}, { sides = if w.far then 12 else 28, crisp = 50, colour = wood })
		put(board, "board", {
			tint = Lay.tone,
			drawn = function(_: number, y: number, _: number): number
				return 0.2 - y
			end,
		})
		local under = Lay.tone(wood)
		for _, one in { { -0.27, 0.205 }, { 0.2, 0.125 } } do
			local bar = Loft.make({
				{ 0.0, 0.225, one[2], one[2], X, one[1], 6 },
				{ 0.18, 0.225, one[2], one[2], X, one[1], 6 },
			}, { sides = if w.far then 6 else 20, top = false, crisp = 50, colour = under })
			Cut.split(bar, function(_, y, _)
				return y - 0.138
			end, w.ink)
			put(bar, "bar", {
				tint = Lay.tone,
				drawn = function(_: number, y: number, _: number): number
					return y - 0.11
				end,
			})
		end
		w:Cover(Field.pair(Field.grow(sock, 0.09)))
		w:Cover(Field.pair(Field.box(X, 0.15, -0.08, 0.34, 0.2, 0.6, 0.02)))
	end,
}
