--!native
--[[
	Pocket Pedestals: golden strap sandals; under each of them sticks a piece of the pedestal she used to stand on, and at each
	heel two golden leaves play wing. All places are read off the sheet (tools/cells.py laurel grid 3.4 0).
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Marble = require(Build.Marble)
local Laurel = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Laurel)
local V = Vector3.new

local INK = 0.034

return {
	id = "pedestals",
	slot = "shoes",
	name = "Pocket Pedestals",
	set = "laurel",
	tier = 3,
	channels = { "metal", "glow", "main", "tip" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local c = w.colours
		local stone, done = Lay.night(w, c.main)
		local marble = Marble.tone(w, stone)
		local gold = c.metal
		local light, dark = mix(gold, c.glow, 0.75), mix(gold, 0xB05A00, 0.42)
		local function tint(colour: number): number
			return if colour == gold or colour == light then dark else marble(colour)
		end
		local X, LEG = 0.362, 0.29
		local worn = { on = "leg", at = w.Figure.bind("righthip"):Inverse(), bind = "limb" }
		local function put(shape: any, name: string, line: any, tones: any, more: any?)
			local o: any = table.clone(worn)
			o.name, o.line, o.tones = name, line, tones
			for key, value in more or {} do
				o[key] = value
			end
			w:Put(shape, o)
		end

		-- ── Foot and leg, one skin; the straps lie on it ──
		local foot = Field.column({
			{ 0.33, 0.24, 0.52, 0.25, X, 0, 2.4 },
			{ 0.4, 0.258, 0.56, 0.275, X, 0, 2.4 },
			{ 0.47, 0.256, 0.54, 0.275, X - 0.004, 0, 2.35 },
			{ 0.55, 0.244, 0.46, 0.265, X - 0.012, 0, 2.25 },
			{ 0.63, 0.226, 0.34, 0.25, X - 0.03, 0, 2.1 },
			{ 0.72, 0.208, 0.25, 0.232, X - 0.05 },
			{ 0.84, 0.198, 0.212, 0.216, LEG + 0.005 },
			{ 1.0, 0.205, 0.214, 0.218, LEG },
			{ 1.06, 0.207, 0.216, 0.22, LEG },
		}, 0.03)
		-- The broad strap leans over the instep, a second one runs from the heel up to the ankle.
		local function broad(_: number, y: number, z: number): number
			local far = 0.93 * (z + 0.27) + 0.36 * (y - 0.45)
			return math.min(0.108 - math.abs(far), 0.7 - y)
		end
		local function heel(_: number, y: number, z: number): number
			local far = 0.68 * (z - 0.15) + 0.73 * (y - 0.42)
			return math.min(0.07 - math.abs(far), 0.72 - y)
		end
		-- Two families of straps cross before, beside and behind the leg.
		local function cross(x: number, y: number, z: number): number
			if y < 0.6 or y > 1.04 then
				return -0.2
			end
			local a = math.atan2(x - LEG, -z)
			-- Straight from crossing to crossing.
			local up = 0.16 * math.asin(math.sin(2 * a)) / (math.pi / 2)
			local steep = 0.72
			return 0.034 - math.min(math.abs(y - 0.865 - up), math.abs(y - 0.865 + up)) * steep
		end
		local form = Lay.swell(w, Lay.swell(w, foot, broad, 0.03), heel, 0.018)
		local skin = w.Skin.over(
			form,
			{ X - 0.4, 0.3, -0.68, X + 0.4, 1.12, 0.42 },
			if w.far then 0.18 else 0.15,
			{ colour = c.skin }
		)
		if not w.far then
			local rose = Cut.shade(Cut.skin(c.skin), 0.3)
			for i, off in { -0.06, 0.04, 0.13 } do
				Cut.split(skin, function(x, y, z)
					return if z < -0.4
						then math.min(0.011 - math.abs(x - X - off), 0.47 - 0.015 * i - y)
						else -0.3
				end, rose)
			end
			Lay.on(w, skin, cross, gold, 0.02)
		end
		Lay.on(w, skin, heel, gold, INK * 0.9)
		Lay.on(w, skin, broad, gold, INK)
		put(
			skin,
			"foot",
			if w.far
				then 0.025
				else function(_, y, _)
					return INK * math.clamp((1.05 - y) / 0.04, 0, 1)
				end,
			{
				tint = tint,
				drawn = function(x: number, y: number, z: number): number
					local strap = broad(x, y, z)
					if strap > 0 then
						return math.max(X - 0.2 - x, 0.04 - (0.93 * (z + 0.27) + 0.36 * (y - 0.45) + 0.108))
					end
					-- What the straps throw on her foot, the inner side of the leg, the shade of the golden band.
					return math.max(
						broad(x, y + 0.03, z + 0.035),
						heel(x, y + 0.035, z - 0.02),
						if y > 0.7 then LEG - 0.135 - x else 0.415 - y,
						y - 0.985
					)
				end,
			},
			{ thin = if w.far then false else nil }
		)

		-- ── The golden band below the knee ──
		local band = Loft.make({
			{ 1.02, 0.2, 0.21, 0.21, LEG },
			{ 1.0, 0.232, 0.242, 0.246, LEG },
			{ 1.02, 0.24, 0.25, 0.254, LEG },
			{ 1.095, 0.243, 0.253, 0.257, LEG },
			{ 1.112, 0.238, 0.248, 0.252, LEG },
			{ 1.134, 0.234, 0.244, 0.248, LEG },
			{ 1.134, 0.2, 0.21, 0.214, LEG },
		}, {
			sides = if w.far then 6 else 14,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { w.ink, gold, gold, light, w.ink, w.ink },
			lift = function(degrees)
				return -0.02 * math.cos(math.rad(degrees))
			end,
		})
		put(band, "band", INK, {
			tint = tint,
			drawn = function(x: number, y: number): number
				return math.max(LEG - 0.13 - x, 1.03 - y)
			end,
		}, { far = true })

		-- ── The golden sole ──
		local sole = Loft.make({
			{ 0.295, 0.268, 0.585, 0.298, X, 0, 2.7 },
			{ 0.375, 0.268, 0.585, 0.298, X, 0, 2.7 },
			{ 0.39, 0.25, 0.565, 0.28, X, 0, 2.7 },
		}, {
			sides = if w.far then 8 else 16,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { gold, w.ink },
		})
		put(sole, "sole", INK, {
			tint = tint,
			drawn = function(x: number, y: number): number
				return math.max(0.325 - y, X - 0.2 - x)
			end,
		}, { far = false })

		-- ── A piece of the pedestal ──
		local block = Loft.make({
			{ 0.0, 0.27, 0.58, 0.31, X, 0, 2.9 },
			{ 0.045, 0.308, 0.645, 0.36, X, 0, 2.9 },
			{ 0.255, 0.312, 0.65, 0.365, X, 0, 2.9 },
			{ 0.3, 0.295, 0.63, 0.345, X, 0, 2.9 },
			{ 0.31, 0.25, 0.57, 0.29, X, 0, 2.9 },
		}, {
			sides = if w.far then 8 else 18,
			top = false,
			crisp = 55,
			colour = { stone, stone, stone, w.ink },
		})
		if not w.far then
			-- Where it broke off: cracks run up from the ground, from before, from outside and from behind.
			local before = Marble.strokes({
				{
					-1,
					{
						{ -X - 0.13, 0.0 },
						{ -X - 0.08, 0.05 },
						{ -X - 0.12, 0.09 },
						{ -X - 0.06, 0.13 },
						{ -X - 0.1, 0.2 },
					},
					{ 0.024, 0.02, 0.013, 0.011, 0.002 },
					true,
				},
				{
					-1,
					{ { -X - 0.02, 0.0 }, { -X - 0.06, 0.06 }, { -X - 0.08, 0.05 } },
					{ 0.012, 0.01, 0.008 },
					true,
				},
				{
					1,
					{ { X + 0.13, 0.03 }, { X + 0.08, 0.1 }, { X + 0.12, 0.14 }, { X + 0.08, 0.2 } },
					{ 0.006, 0.014, 0.011, 0.002 },
					true,
				},
			})
			local beside = Cut.strokes({
				{
					{ V(-0.27, 0.0, 0), V(-0.24, 0.08, 0), V(-0.3, 0.12, 0), V(-0.28, 0.21, 0) },
					{ 0.028, 0.016, 0.012, 0.002 },
					true,
				},
				{ { V(-0.24, 0.08, 0), V(-0.18, 0.05, 0), V(-0.16, 0.0, 0) }, { 0.012, 0.01, 0.012 }, true },
			})
			Cut.split(block, function(x, y, z, a, _, k)
				if y < 0.004 then
					return -0.3
				end
				return if a
						and k
						and math.abs(a) > math.abs(k)
					then (if a > 0 then beside(z, y, 0) else -0.3)
					else before(x, y, z)
			end, w.ink)
			-- Below: what is written under a pedestal. A leaf of gold, pressed into the stone.
			Cut.split(block, function(x, y, z)
				if y > 0.02 then
					return -0.3
				end
				local t = (z + 0.42) / 0.5
				return if t < 0 or t > 1
					then -0.05
					else 0.16 * math.sin(math.pi * t) ^ 0.8 * (0.6 + 0.4 * t) - math.abs(x - X)
			end, gold)
			Cut.split(block, function(x, y, z)
				return if y > 0.02 or z < -0.36 or z > 0.16 then -0.3 else 0.013 - math.abs(x - X)
			end, dark)
		end
		put(block, "pedestal", INK, {
			tint = tint,
			drawn = function(x: number, y: number, z: number): number
				-- A cut stone has corners in its shade as well.
				local step = if math.abs(x - X) > 0.2 then 0.17 else 0.1
				return if y < 0.004 then -1 else math.max(step - y - 0.03 * math.abs(z + 0.1), X - 0.24 - x)
			end,
		}, { thin = false })

		-- ── Two leaves at each outer heel ──
		local OUT = V(0.62, 0, 0.785).Unit
		local at = CFrame.fromMatrix(V(LEG + 0.195, 0.66, 0.1), OUT, Vector3.yAxis, OUT:Cross(Vector3.yAxis))
		local colours = { (Laurel.colours(w)) }
		local LEAVES = {
			{
				z = 0.03,
				lit = { { 0, 0.05 }, { 0.1, 0.17 }, { 0.24, 0.24 }, { 0.38, 0.28 }, { 0.53, 0.34 } },
				dark = { { 0, 0 }, { 0.16, 0.0 }, { 0.33, 0.04 }, { 0.46, 0.13 }, { 0.53, 0.34 } },
			},
			{
				z = -0.02,
				lit = { { 0, 0.02 }, { 0.12, 0.05 }, { 0.26, 0.06 }, { 0.4, 0.05 }, { 0.54, 0.07 } },
				dark = { { 0, -0.03 }, { 0.12, -0.1 }, { 0.27, -0.12 }, { 0.43, -0.07 }, { 0.54, 0.07 } },
			},
		}
		for _, one in LEAVES do
			put(
				Laurel.leaf(w, {
					frame = at * CFrame.new(0, 0, one.z),
					lit = one.lit,
					dark = one.dark,
					deep = 0.085,
					bow = 0.03,
					along = { 0, 0.22, 0.5, 0.78, 1 },
					colours = colours[1],
				}),
				"wing",
				if w.far then 0.02 else 0.03,
				false,
				{ far = true, thin = false, bind = "limb" }
			)
		end
		w:Cover(Field.pair(Field.both(0, Field.grow(foot, 0.09), Field.plane(0, 1, 0, 1.03))))
		done()
	end,
}
