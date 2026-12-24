--!native
--[[
	Quiet Pleats: very wide trousers of old Japan. While she stands they are a skirt with five deep pleats in front and a broad one
	behind; when she walks one sees that they are two. They hang from the same rule as the coat over them (hero_wings Build/Haori).
	Measures: build/tailor/moonpatrol/SKETCH.md.
]]
local Haori = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Haori)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034
local HEM, SPLIT = 0.62, 1.15
-- { y, half wide of both legs together, front, back }
local ROWS = {
	{ HEM, 0.845, 0.665, 0.69 },
	{ 0.665, 0.843, 0.663, 0.687 },
	{ 0.9, 0.8, 0.63, 0.66 },
	{ 1.15, 0.725, 0.575, 0.615 },
	{ 1.4, 0.66, 0.525, 0.56 },
	{ 1.65, 0.59, 0.475, 0.5 },
	{ 1.86, 0.52, 0.425, 0.435 },
	{ 2.0, 0.455, 0.39, 0.385 },
}
-- Where a pleat begins: shares of the half width, in front and behind.
local FRONT, BACK = { 0.29, 0.6 }, { 0.36 }

return {
	id = "quietpleats",
	slot = "bottom",
	name = "Quiet Pleats",
	set = "moonpatrol",
	tier = 3,
	channels = { "second", "metal" },
	seat = "own", -- the lines of the pleats answer for it
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local abs, min, max = math.abs, math.min, math.max
		local slate = w.colours.second
		local dark = Lay.tone(Lay.tone(slate))
		local pale = mix(slate, w.colours.metal, 0.5)
		local X0, POWER = 0.012, 2 / 2.2

		-- The way around one half, from the middle in front over her right side to the middle behind, then back along the inside.
		local ring = {}
		local function add(degrees: number, deep: number?)
			table.insert(ring, { math.rad(degrees), deep or 0 })
		end
		local far = w.far
		add(0, if far then 0 else 0.7)
		if not far then
			add(4)
		end
		for _, share in FRONT do
			local a = math.deg(math.asin(share))
			add(a - 1)
			if not far then
				add(a + 0.5, 1)
				add(a + 5)
			end
		end
		for _, a in if far then { 90, 140 } else { 52, 72, 90, 110, 132 } do
			add(a)
		end
		for _, share in BACK do
			local a = 180 - math.deg(math.asin(share))
			if not far then
				add(a - 5)
				add(a - 0.5, 1)
			end
			add(a + 1)
		end
		if not far then
			add(172)
		end
		add(180)
		local many = #ring
		-- Its inside, closed above the split: { y, thinner }.
		local list = {
			{ 1.3, 0.16, true },
			{ HEM + 0.07, 0.034, true },
			{ HEM + 0.012, 0.034, true },
		}
		local inner = #list
		for i, row in ROWS do
			if not far or i ~= 2 and i ~= 5 then
				table.insert(list, { row[1], 0, false, i })
			end
		end
		local flat = {}
		for i = 1, #list do
			flat[i] = { i, 1 }
		end
		local shape = Loft.make(flat, {
			sides = many + 1,
			top = false,
			crisp = 50,
			colour = function(row)
				if row < inner then
					return dark
				end
				return if row == inner or list[row][4] == 1 and not far then pale else slate
			end,
		})
		local function at(y: number): (number, number, number)
			local i = 2
			while i < #ROWS and ROWS[i][1] < y do
				i += 1
			end
			local p, q = ROWS[i - 1], ROWS[i]
			local t = math.clamp((y - p[1]) / (q[1] - p[1]), 0, 1)
			return p[2] + (q[2] - p[2]) * t, p[3] + (q[3] - p[3]) * t, p[4] + (q[4] - p[4]) * t
		end
		for r, one in list do
			local y, less = one[1], one[2]
			local wide, front, back = at(y)
			local open = math.clamp((SPLIT + 0.1 - y) / 0.3, 0, 1)
			for i = 1, many + 1 do
				local n = (r - 1) * (many + 1) + i
				local x, z
				-- (Above the split both halves lie over each other: nothing shows between them.)
				local gap = less + (X0 + 0.02) * open - 0.012 * (1 - open)
				if i > many then
					x, z = gap, 0 -- the inside of the leg
				else
					local a, notch = ring[i][1], ring[i][2]
					local s, k = math.sin(a), math.cos(a)
					local pull = 1 - 0.055 * notch * math.clamp((2.0 - y) / 1.2, 0, 1)
					x = max((wide - less) * abs(s) ^ POWER * pull, gap)
					local deep = (if k > 0 then front else back) - less
					z = -math.sign(k) * deep * abs(k) ^ POWER * pull
				end
				shape.x[n], shape.y[n], shape.z[n] = x, y, z
			end
		end
		-- The lid inside.
		local middle = #list * (many + 1) + 1
		shape.x[middle], shape.y[middle], shape.z[middle] = 0.3, 1.3, 0
		shape:Touch()

		-- Studs from the nearest pleat, above 0 on the side of it that lies deeper.
		local function pleat(x: number, y: number, z: number): number
			local wide = at(y)
			local best = 1
			for _, share in if z < 0 then FRONT else BACK do
				local s = share ^ POWER
				local d = (x - s * wide) * 1.12
				if abs(d) < abs(best) then
					best = d
				end
			end
			return best
		end
		local function low(y: number): number
			return math.clamp((1.96 - y) / 1.2, 0, 1)
		end
		local function outside(x: number, z: number, a: number?, k: number?): boolean
			-- (Its inner wall and what looks at the other leg carry no pleats.)
			return (a or 0) * (x - 0.2) + (k or 0) * z > 0.02
		end
		if not far then
			Cut.split(shape, function(x, y, z, a, _, k)
				if not outside(x, z, a, k) or y < HEM + 0.045 then
					return -0.3
				end
				local d = pleat(x, y, z)
				return min(d, 0.012 + 0.07 * low(y) - d)
			end, Lay.tone(slate))
		end
		Cut.split(shape, function(x, y, z, a, _, k)
			if not outside(x, z, a, k) then
				return -0.3
			end
			-- (The middle one is where both halves meet: a line on both, or they flicker there.)
			local line = max((if far then 0.026 else 0.0135) - abs(pleat(x, y, z)), 0.013 - x)
			return min(line, 1.97 - y)
		end, w.ink)
		if not far then
			Cut.split(shape, function(_, y)
				return 0.009 - abs(y - HEM - 0.052)
			end, mix(slate, w.ink, 0.75))
		end
		local hang, index, soft = Haori.hang(w, SPLIT), w.Figure.INDEX, w.Bind.soft
		-- Below the knee the cloth goes with the shin for the most part: it is wide, and swings a little less.
		local function follow(x: number, y: number, z: number, out: { number }): number
			hang(x, y, z, out)
			local shin = soft(1.16, 0.8, y) * (if z < 0 then 0.62 else 0.55)
			out[9], out[10] = index.rightknee, out[6] * shin
			out[11], out[12] = index.leftknee, out[8] * shin
			out[6] *= 1 - shin
			out[8] *= 1 - shin
			return 6
		end
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = follow,
			line = INK,
			far = true,
			thin = if far then false else 0.6,
			tones = {
				tint = function(colour: number): number
					return mix(colour, Cut.shade(colour, 1), 0.5)
				end,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if not outside(x, z, a, k) then
						return -1
					end
					-- Under the coat, and along the inside of each leg below the split.
					return max(
						y - Haori.HEM + 0.085 + 0.02 * math.sin(x * 11),
						0.075 - x - 0.25 * max(0, y - 0.9)
					)
				end,
			},
		})
		-- Closed inside, above the hem: whoever looks up into them, when she sits or flies, sees cloth in the shade and no shell.
		w:Put(
			Loft.make({
				{ 0.78, 0.375, 0.57, 0.59, 0.42 },
				{ 0.82, 0.34, 0.52, 0.54, 0.42 },
			}, { sides = if far then 8 else 14, crisp = 60, colour = Lay.tone(dark) }),
			{
				name = "floor",
				pair = true,
				bind = follow,
				line = false,
				far = true,
				thin = false,
				tones = false,
			}
		)
		local whole = {}
		for i, row in ROWS do
			whole[i] = { row[1], row[2], row[3], row[4] }
		end
		local form = Field.column(whole, 0.02)
		w:Cover(function(x, y, z)
			return max(form(x, y, z) - 0.02, 1.0 - y)
		end)
		-- A shirt is tucked in.
		w:Cover(Field.both(0, Field.grow(form, 0.13), Field.plane(0, 1, 0, 2.05)))
	end,
}
