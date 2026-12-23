--!native
--[[
	Starfeather Wings: small round wings between the shoulder blades, below the hair: five broad long feathers, four that lie
	over them, and a row of soft scales on the arm. White with a crisp coloured end; awake the long ones are light. Four
	bones a side; every long feather has its own share of them, so they open like a hand.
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
		local awake = w.awake

		-- The arm of her right wing, seen from behind: out and up in one bow, then a little down. In the bind pose.
		local arm = {
			V(0.2, 2.58, 0.44),
			V(0.52, 2.98, 0.72),
			V(1.0, 3.36, 0.88),
			V(1.56, 3.54, 0.92),
			V(2.1, 3.46, 0.86),
		}
		local white, pink, gold = c.main, c.accent, c.metal
		local cream = mix(white, 0xFFFFFF, 0.45)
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
			local function bindAt(t: number): any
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
			-- way: degrees from straight down, outwards; depth: how far behind the arm; from: where the coloured end begins.
			local function feather(
				t: number,
				way: number,
				long: number,
				wide: number,
				depth: number,
				end_: any,
				under: number
			)
				local root = on(t) + V(0, 0, depth)
				local a = math.rad(way)
				local along = V(math.sin(a) * side, -math.cos(a), 0)
				local across = V(math.cos(a) * side, math.sin(a), 0)
				local path = {
					root - along * 0.1,
					root + along * long * 0.35 + across * long * 0.05 + V(0, 0, 0.07),
					root + along * long * 0.72 + across * long * 0.04 + V(0, 0, 0.09),
					root + along * long - across * long * 0.05 + V(0, 0, 0.03),
				}
				local base = end_.base or cream
				local shape = Lock.make({
					path = path,
					wide = { wide * 0.6, wide * 0.9, wide * 1.04, wide * 1.06, wide * 0.98 },
					thick = 0.26,
					out = V(0, 0, 1),
					rings = if long > 1 then 6 else 5,
					round = if long > 1 then 0.26 else 0.42,
					flat = true,
					across = if long > 1 then { -1, -0.5, 0.5, 1 } else { -1, 0, 1 },
					colour = base,
				})
				if end_.colour then
					-- The end is another colour, with a bowed edge; between them a thin light line.
					local from = long * end_.from
					local function far(x: number, y: number, z: number): number
						local d = V(x, y, z) - root
						local u = d:Dot(across) / wide
						return d:Dot(along) - from + 0.55 * wide * u * u
					end
					Cut.split(shape, far, end_.colour)
					Cut.line(shape, far, 0.05, end_.line or mix(end_.colour, 0xFFFFFF, 0.55))
				end
				w:Put(shape, {
					name = if end_.finish then "light" else "feather",
					bind = bindAt(t),
					home = "waist",
					finish = end_.finish,
					line = 0.024,
					thin = 1.8,
					tones = if end_.finish
						then nil
						else {
							-- What lies over it throws its shade on it, in a bow; the side that looks down is lilac.
							fine = false,
							drawn = function(x: number, y: number, z: number, _, _, nz: number): number
								local d = V(x, y, z) - root
								local u = d:Dot(across) / wide
								return math.max(under - 0.5 * wide * u * u - d:Dot(along), -0.35 * nz - 0.06)
							end,
							tint = function(colour: number): number
								return Cut.shade(colour, 0.62)
							end,
						},
				})
			end
			-- Long ones, from the tip inwards.
			local LONG = {
				{ 0.98, 78, 1.42, 0.56 },
				{ 0.87, 61, 1.66, 0.64 },
				{ 0.73, 46, 1.68, 0.68 },
				{ 0.58, 32, 1.5, 0.66 },
				{ 0.43, 19, 1.2, 0.6 },
			}
			for i, f in LONG do
				local more = if awake then 1.22 else 1
				feather(
					f[1],
					f[2],
					f[3] * more,
					f[4] * (if awake then 1.06 else 1),
					0.05 - 0.016 * i,
					if awake
						then {
							base = mix(gold, 0xFFFFFF, 0.35),
							from = 0.56,
							colour = pink,
							line = 0xFFFFFF,
							finish = "glow",
						}
						else { from = 0.68, colour = pink },
					0.8
				)
			end
			-- Those that lie over them, and the soft scales on the arm.
			for i, f in
				{
					{ 0.93, 74, 0.86, 0.5 },
					{ 0.77, 56, 0.94, 0.56 },
					{ 0.6, 40, 0.9, 0.56 },
					{ 0.43, 25, 0.76, 0.52 },
				}
			do
				feather(
					f[1],
					f[2],
					f[3],
					f[4],
					0.15 - 0.012 * i,
					{ from = 0.7, colour = mix(pink, white, 0.5) },
					0.42
				)
			end
			for i, t in { 0.94, 0.78, 0.61, 0.44, 0.28 } do
				feather(t, 70 - i * 11, 0.44, 0.44, 0.23 - 0.01 * i, {}, 0.12)
			end

			-- The arm itself: one soft roll, thickest at the bend.
			local rods = {}
			local thin = Lock.along(curve, 7)
			local THICK = { 0.12, 0.17, 0.2, 0.21, 0.2, 0.17, 0.13 }
			for i = 1, 6 do
				local p, q = thin[i], thin[i + 1]
				rods[i] = Field.rod(
					{ p.X, p.Y + 0.03, p.Z + 0.08 },
					{ q.X, q.Y + 0.03, q.Z + 0.08 },
					THICK[i],
					THICK[i + 1]
				)
			end
			local form = Field.join(0.05, table.unpack(rods))
			local low, high = 0.05, 2.36
			local roll = w.Skin.over(
				form,
				{ if side > 0 then low else -high, 2.35, 0.2, if side > 0 then high else -low, 3.86, 1.3 },
				0.13,
				{ colour = cream }
			)
			w:Put(roll, { name = "wingarm", bind = chain, home = "waist", line = 0.024, thin = 2.2 })
			-- One star at the bend, solid gold.
			local at = on(0.66)
			local star = Patch.on(form, {
				at = at + V(0, 0.05, 0.8),
				way = V(0, 0, -1),
				outline = Patch.star(0.2, 0.5, 5),
				lift = 0.05,
				bevel = 0.8,
				flat = true,
				colour = if awake then c.glow else gold,
			})
			w:Put(star, {
				name = "wingstar",
				finish = if awake then "glow" else "gold",
				bind = bindAt(0.66),
				home = "waist",
				line = 0.018,
			})
		end
	end,
}
