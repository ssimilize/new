--!native
--[[
	Starfeather Wings: three rows of thick soft feathers that end in light, on a rounded arm with small stars. Four main bones
	a side; every long feather has its own share of the tip bones, so they open like a hand.
]]
local V = Vector3.new

return {
	id = "starfeather",
	slot = "wings",
	name = "Starfeather Wings",
	set = "stormstar",
	tier = 4,
	channels = { "main", "accent", "metal", "glow" },
	make = function(w)
		local Lock, Patch, Cut, Bind, Field = w.Lock, w.Patch, w.Cut, w.Bind, w.Field
		local c = w.colours
		local mix = w.Shape.Colour.mix

		-- The arm of her right wing, seen from behind: out and up, then a long bow down. Every place in the bind pose.
		local arm = {
			V(0.16, 2.62, 0.5),
			V(0.62, 3.1, 0.82),
			V(1.24, 3.86, 1.04),
			V(2.02, 4.4, 1.12),
			V(2.86, 4.52, 1.06),
		}
		for side = 1, -1, -2 do
			local function m(p: Vector3): Vector3
				return V(p.X * side, p.Y, p.Z)
			end
			local points = {}
			for i, p in arm do
				points[i] = m(p)
			end
			local chain = w:Chain({
				name = if side > 0 then "rightwing" else "leftwing",
				kind = "wing",
				above = "waist",
				points = points,
				side = side,
				stiff = 0.9,
				damp = 0.7,
				heavy = 0.1,
				wind = 0.3,
			})
			local curve = Lock.soft(points, 8)
			local places = Lock.along(curve, 41)
			local function on(t: number): Vector3
				local at = t * 40 + 1
				local i = math.clamp(math.floor(at), 1, 40)
				return places[i] + (places[i + 1] - places[i]) * (at - i)
			end
			-- A feather hangs stiffly on the bone its root sits on, softly mixed with the next.
			local function bindAt(t: number): Any
				local at = math.clamp(t, 0, 0.999) * 4
				local i = math.floor(at)
				local share = at - i
				local a, b = chain.bones[i + 1], chain.bones[math.min(i + 2, 4)]
				return function(_: number, _: number, _: number, out: { number }): number
					local s = Bind.soft(0.35, 1, share) * 0.6
					out[1], out[2], out[3], out[4] = a, 1 - s, b, s
					return 2
				end
			end
			-- way: degrees from straight down, outwards. A soft S, the round side to the back.
			local function feather(
				t: number,
				way: number,
				long: number,
				wide: number,
				depth: number,
				tones: Any,
				finish: string?
			)
				local root = on(t) + V(0, 0, depth)
				local a = math.rad(way)
				local along = V(math.sin(a) * side, -math.cos(a), 0)
				local across = V(math.cos(a) * side, math.sin(a), 0)
				local path = {
					root - along * 0.12,
					root + along * long * 0.35 + across * long * 0.05 + V(0, 0, 0.1),
					root + along * long * 0.72 + across * long * 0.03 + V(0, 0, 0.12),
					root + along * long - across * long * 0.1 + V(0, 0, 0.0),
				}
				local shape = Lock.make({
					path = path,
					wide = { wide * 0.55, wide * 0.95, wide * 1.05, wide * 0.86, 0 },
					thick = 0.3,
					out = V(0, 0, 1),
					rings = if long > 1 then 5 else 4,
					flat = true,
					across = { -1, 1 },
					lines = if long > 1 then { 0 } else nil,
					lineWide = 0.05,
					lineTo = 0.8,
					colour = function(s)
						local share = math.clamp((s - tones[3]) / (1 - tones[3]), 0, 1)
						return mix(tones[1], tones[2], share * share * (3 - 2 * share))
					end,
					line = tones[4] or Cut.shade(tones[1], 0.6),
				})
				w:Put(shape, {
					name = if finish then "light" else "feather",
					bind = bindAt(t),
					home = "waist",
					finish = finish,
					line = if finish then false else 0.022,
				})
			end
			local white, gold, pink = c.main, c.metal, c.accent
			-- Long ones: from the hand inwards, each a little shorter.
			local LONG = {
				{ 0.995, 100, 1.5, 0.44 },
				{ 0.96, 82, 1.95, 0.5 },
				{ 0.89, 65, 2.25, 0.54 },
				{ 0.8, 49, 2.3, 0.56 },
				{ 0.69, 35, 2.15, 0.56 },
				{ 0.56, 23, 1.86, 0.54 },
				{ 0.42, 13, 1.5, 0.52 },
				{ 0.29, 5, 1.12, 0.46 },
			}
			for i, f in LONG do
				if w.awake then
					-- Awake they are light itself, and a third longer.
					feather(
						f[1],
						f[2],
						f[3] * 1.34,
						f[4] * 0.96,
						-0.05 - 0.012 * i,
						{ c.glow, pink, 0.3, mix(c.glow, 0xFFFFFF, 0.7) },
						"glow"
					)
				else
					feather(f[1], f[2], f[3], f[4], -0.05 - 0.012 * i, { mix(white, pink, 0.12), pink, 0.35 })
				end
			end
			-- The middle row: gold at the tips.
			for i = 1, 6 do
				local t = 0.95 - (i - 1) * 0.128
				feather(t, 88 - i * 13, 1.32 - i * 0.07, 0.48, 0.05, { white, gold, 0.42 })
			end
			-- Small ones that cover the arm.
			for i = 1, 6 do
				local t = 0.94 - (i - 1) * 0.15
				feather(t, 84 - i * 12, 0.7 - i * 0.03, 0.42, 0.13, { white, white, 0.5 })
			end

			-- The arm itself.
			local bow = {}
			for i, place in Lock.along(curve, 6) do
				bow[i] = place + V(0, 0, 0.07)
			end
			local arms = Lock.make({
				path = bow,
				wide = { 0.2, 0.34, 0.34, 0.3, 0.24, 0.1 },
				thick = 0.95,
				flat = true,
				rings = 8,
				out = V(0, 0, 1),
				colour = gold,
				across = { -1, -0.5, 0.5, 1 },
			})
			w:Put(arms, { name = "wingarm", finish = "gold", bind = chain, home = "waist" })
			local rods = {}
			local thin = Lock.along(curve, 7)
			for i = 1, 6 do
				local p, q = thin[i], thin[i + 1]
				rods[i] = Field.rod({ p.X, p.Y, p.Z + 0.07 }, { q.X, q.Y, q.Z + 0.07 }, 0.16, 0.15)
			end
			local form = Field.join(0.05, table.unpack(rods))
			-- Stars along it, bright ones.
			for i, t in { 0.3, 0.55, 0.8 } do
				local at = on(t)
				local star = Patch.on(form, {
					at = at + V(0, 0.0, 0.8),
					way = V(0, 0, -1),
					outline = Patch.star(0.17 - i * 0.012, 0.5, 5),
					lift = 0.05,
					bevel = 0.8,
					flat = true,
					colour = c.glow,
				})
				w:Put(star, { name = "wingstar", finish = "glow", bind = bindAt(t), home = "waist" })
			end
		end
	end,
}
