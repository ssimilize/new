--!native
--[[
	Deck Sandals: brown leather, two broad straps crossed over the foot, one round the heel, thick soles of two layers. A compass
	rose is pressed into each sole: whoever loses her way in the sand only has to look at her own steps.
	Places come from the shape sketch of the set (build/tailor/grandvoyage/SKETCH.md).
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Stud = require(Build.Stud)
local V = Vector3.new

local INK = 0.034
local X, LEG = 0.362, 0.29
local abs, max, min, sqrt = math.abs, math.max, math.min, math.sqrt

return {
	id = "decksandals",
	slot = "shoes",
	name = "Deck Sandals",
	set = "grandvoyage",
	tier = 2,
	channels = { "metal", "second", "glow" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local c = w.colours
		local leather, done = Lay.night(w, mix(mix(c.metal, w.ink, 0.55), 0x7A4B2C, 0.72))
		local pale = mix(mix(c.second, leather, 0.45), c.metal, 0.3)
		local worn = { on = "leg", at = w.Figure.bind("righthip"):Inverse(), bind = "limb" }
		local function put(shape: any, name: string, line: any, tones: any, more: any?)
			local o: any = table.clone(worn)
			o.name, o.line, o.tones = name, line, tones
			for key, value in more or {} do
				o[key] = value
			end
			w:Put(shape, o)
		end

		-- ── Foot and calf, one skin; the straps lie on it ──
		local foot = Field.column({
			{ 0.13, 0.235, 0.51, 0.25, X, 0, 2.4 },
			{ 0.2, 0.258, 0.56, 0.278, X, 0, 2.4 },
			{ 0.28, 0.256, 0.54, 0.278, X - 0.004, 0, 2.35 },
			{ 0.37, 0.245, 0.45, 0.266, X - 0.012, 0, 2.25 },
			{ 0.46, 0.228, 0.335, 0.25, X - 0.03, 0, 2.1 },
			{ 0.56, 0.21, 0.255, 0.232, X - 0.05 },
			{ 0.7, 0.203, 0.216, 0.222, LEG + 0.005 },
			{ 0.86, 0.212, 0.218, 0.226, LEG + 0.01 },
			{ 0.94, 0.215, 0.22, 0.228, LEG + 0.02 },
		}, 0.03)
		local K = 0.62
		local function cross(x: number, y: number, z: number): number
			if y > 0.56 or z > 0.06 then
				return -0.2
			end
			local a, b = z + 0.315, K * (x - X)
			return 0.06 - min(abs(a - b), abs(a + b)) / sqrt(1 + K * K)
		end
		local function heel(_: number, y: number, z: number): number
			return 0.045 - abs(y - 0.455 - 0.06 * z)
		end
		local form = Lay.swell(w, Lay.swell(w, foot, cross, 0.034), heel, 0.03)
		local skin = w.Skin.over(
			form,
			{ X - 0.4, 0.1, -0.68, X + 0.4, 0.96, 0.42 },
			if w.far then 0.18 else 0.145,
			{ colour = c.skin }
		)
		if not w.far then
			local rose = Cut.shade(Cut.skin(c.skin), 0.3)
			for i, off in { -0.075, 0.025, 0.115 } do
				Cut.split(skin, function(x, y, z)
					return if z < -0.4 then min(0.011 - abs(x - X - off), 0.27 - 0.015 * i - y) else -0.3
				end, rose)
			end
		end
		Lay.on(w, skin, heel, leather, INK)
		Lay.on(w, skin, cross, leather, INK)
		if not w.far then
			-- The strap that lies on top goes from outside in front to inside behind: its two edges cross the other one.
			Cut.split(skin, function(x, y, z)
				if y > 0.56 or z > 0.06 then
					return -0.2
				end
				local far = abs(z + 0.315 + K * (x - X)) / sqrt(1 + K * K)
				local under = 0.06 - abs(z + 0.315 - K * (x - X)) / sqrt(1 + K * K)
				return min(0.012 - abs(far - 0.06), under + 0.01)
			end, w.ink)
			-- A buckle beside the ankle.
			Cut.split(skin, function(x, y, z)
				local up = y - 0.455 - 0.06 * z
				local box = max(abs(z - 0.03) - 0.052, abs(up) - 0.066)
				return if x < X then -0.2 else -box
			end, w.ink)
			Cut.split(skin, function(x, y, z)
				local up = y - 0.455 - 0.06 * z
				local box = max(abs(z - 0.03) - 0.04, abs(up) - 0.054)
				return if x < X then -0.2 else 0.011 - abs(box + 0.011)
			end, c.metal)
			Cut.split(skin, function(x, y, z)
				local up = y - 0.455 - 0.06 * z
				local box = max(abs(z - 0.03) - 0.018, abs(up) - 0.032)
				return if x < X then -0.2 else -box
			end, leather)
		end
		put(
			skin,
			"foot",
			if w.far
				then 0.025
				else function(_, y, _)
					return INK * math.clamp((0.93 - y) / 0.04, 0, 1)
				end,
			{
				tint = Lay.bare(w),
				drawn = function(x: number, y: number, z: number): number
					if cross(x, y, z) > 0 then
						return max(X - 0.18 - x, 0.215 - y)
					elseif heel(x, y, z) > 0 then
						return max(LEG - 0.1 - x, 0.43 + 0.06 * z - y)
					end
					-- What the straps throw on her foot, the inner side of the leg, the shade of the rolled cloth.
					return max(
						cross(x, y + 0.03, z + 0.035),
						heel(x, y + 0.035, z),
						if y > 0.52 then LEG - 0.13 - x else 0.205 - y,
						y - 0.68
					)
				end,
			},
			{ thin = if w.far then false else nil }
		)
		if not w.far then
			-- The rivet where they cross.
			local at = V(X, 0.468, -0.352)
			local rivet = Stud.make(w, { { at = at, out = V(0, 0.75, -0.66), r = 0.044, high = 0.035 } }, {
				colour = c.metal,
				light = mix(c.metal, c.glow, 0.7),
				sides = 10,
			})
			put(rivet, "rivet", 0.024, false, { thin = false, far = false })
		end

		-- ── The sole: dark leather above, light below ──
		local OUTLINE = 2.6
		local sole = Loft.make(
			if w.far
				then {
					{ 0.0, 0.27, 0.58, 0.31, X, 0, OUTLINE },
					{ 0.085, 0.285, 0.605, 0.33, X, 0, OUTLINE },
					{ 0.17, 0.28, 0.6, 0.325, X, 0, OUTLINE },
				}
				else {
					{ 0.0, 0.25, 0.565, 0.295, X, 0, OUTLINE },
					{ 0.022, 0.279, 0.6, 0.325, X, 0, OUTLINE },
					{ 0.082, 0.284, 0.607, 0.332, X, 0, OUTLINE },
					{ 0.094, 0.281, 0.603, 0.329, X, 0, OUTLINE },
					{ 0.16, 0.281, 0.603, 0.329, X, 0, OUTLINE },
					{ 0.176, 0.27, 0.59, 0.317, X, 0, OUTLINE },
					{ 0.18, 0.225, 0.54, 0.27, X, 0, OUTLINE },
				},
			{
				sides = if w.far then 8 else 20,
				crisp = 60,
				top = false,
				colour = if w.far
					then { pale, leather }
					else { pale, pale, w.ink, leather, leather, leather },
			}
		)
		if not w.far then
			-- The rose under her sole.
			local long, short = Cut.poly(Cut.star(0.24, 0.3, 4)), Cut.poly(Cut.star(0.15, 0.42, 4, 45))
			local function below(rule: any): any
				return function(x, y, z)
					return if y > 0.012 then -0.3 else rule(x - X, z + 0.13)
				end
			end
			Cut.split(
				sole,
				below(function(u, v)
					return 0.011 - abs(sqrt(u * u + v * v) - 0.165)
				end),
				leather
			)
			Cut.split(sole, below(short), leather)
			Cut.split(
				sole,
				below(function(u, v)
					return long(u, v) + 0.014
				end),
				w.ink
			)
			Cut.split(sole, below(long), leather)
			-- Half of each point is light.
			Cut.split(
				sole,
				below(function(u, v)
					local lit = if abs(u) > abs(v) then u * v else -u * v
					return min(long(u, v), if lit > 0 then 0.1 else -0.1)
				end),
				c.metal
			)
		end
		put(sole, "sole", INK, {
			tint = Lay.tone,
			drawn = function(x: number, y: number): number
				if y < 0.012 then
					return -1
				end
				return max(X - 0.22 - x, if y < 0.088 then 0.034 - y else 0.112 - y)
			end,
		}, { far = true, thin = false })
		w:Cover(Field.pair(Field.both(0, Field.grow(foot, 0.09), Field.plane(0, 1, 0, 0.9))))
		done()
	end,
}
