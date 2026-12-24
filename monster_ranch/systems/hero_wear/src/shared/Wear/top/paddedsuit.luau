--!native
--[[
	Pilot's Leave: the padded suit of somebody who steers a giant robot: cream cushions in front, lilac shoulders and back, slate sides and
	sleeves with a strip of light down each. On the chest a golden lamp; behind a spine of slate plates and two sockets, where the arms of
	the robot hands plug in. The robot itself is on holiday. Measures: design/hero/anime/pilotzero.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Pilot = require(Build.Pilot)
local Sleeve = require(Build.Sleeve)
local Stud = require(Build.Stud)
local Torso = require(Build.Torso)
local Puff = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Puff)
local V = Vector3.new

local INK = 0.034
local abs, max, min, sqrt, rad = math.abs, math.max, math.min, math.sqrt, math.rad
-- The seams between the cushions of the belly; the uppermost one runs under the chest.
local SEAMS = { 2.06, 2.225, 2.39 }
local ROWS = {
	{ 1.82, 0.4, 0.34, 0.34 },
	{ 1.88, 0.452, 0.385, 0.38 },
	{ 1.98, 0.472, 0.418, 0.405 },
	{ SEAMS[1], 0.455, 0.396, 0.388 },
	{ 2.14, 0.485, 0.432, 0.414 },
	{ SEAMS[2], 0.468, 0.408, 0.396 },
	{ 2.31, 0.5, 0.446, 0.424 },
	{ SEAMS[3], 0.482, 0.422, 0.404 },
	{ 2.52, 0.512, 0.456, 0.43 },
	{ 2.68, 0.497, 0.428, 0.41 },
	{ 2.84, 0.448, 0.358, 0.365 },
	{ 2.955, 0.36, 0.28, 0.305 },
	{ 3.0, 0.27, 0.22, 0.26 },
}
local SLEEVE = {
	{ -1.2, 0.17, 0.18, 0.18 },
	{ -1.12, 0.186, 0.196, 0.196 },
	{ -0.9, 0.198, 0.212, 0.21 },
	{ -0.7, 0.207, 0.224, 0.22 },
	{ -0.54, 0.212, 0.232, 0.226 },
	{ -0.25, 0.212, 0.238, 0.23 },
	{ 0.0, 0.192, 0.22, 0.21 },
	{ 0.1, 0.145, 0.168, 0.163 },
	{ 0.17, 0.06, 0.07, 0.07 },
}
local CAP = {
	{ -0.17, 0.245, 0.262, 0.262, 0.03 },
	{ -0.215, 0.302, 0.325, 0.325, 0.045 },
	{ -0.105, 0.327, 0.352, 0.352, 0.042 },
	{ 0.0, 0.306, 0.33, 0.33, 0.03 },
	{ 0.1, 0.25, 0.27, 0.27, 0.012 },
	{ 0.17, 0.155, 0.17, 0.17, 0 },
	{ 0.2, 0.05, 0.055, 0.055, 0 },
}

return {
	id = "paddedsuit",
	slot = "top",
	name = "Pilot's Leave",
	set = "pilotzero",
	tier = 4,
	channels = { "main", "second", "accent", "metal", "glow" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local far = w.far
		local p, done = Pilot.paint(w)
		local tint = Pilot.tint(w)
		local bind = Torso.bind(w)

		-- ── The body: cushions in front, slate sides, a lilac back and yoke ──
		local rows = ROWS
		if far then
			rows = { ROWS[1], ROWS[2], ROWS[6], ROWS[9], ROWS[11], ROWS[12], ROWS[13] }
		end
		local body = Loft.make(rows, {
			sides = if far then 12 else 24,
			bottom = false,
			top = false,
			crisp = 100,
			colour = p.lilac,
		})
		-- Studs around her from the middle of the front, and from the middle of her side.
		local function around(x: number, z: number): number
			return math.atan2(abs(x), -z) * 0.46
		end
		local SIDE = 0.775
		local function wedge(x: number, y: number, z: number): number
			return 0.075 + 0.075 * math.clamp((y - 1.95) / 0.7, 0, 1) - abs(around(x, z) - SIDE)
		end
		-- The lower edge of the yoke: a flat point in front, straight behind.
		local function yoke(x: number, y: number, z: number): number
			return if z < 0 then y - 2.715 - 0.17 * abs(x) else y - 2.93
		end
		local function front(x: number, y: number, z: number): number
			return min(SIDE - around(x, z), -yoke(x, y, z))
		end
		Lay.on(w, body, front, p.cream, INK)
		Lay.on(w, body, function(x, y, z)
			return min(wedge(x, y, z), 2.86 - y)
		end, p.slate, INK)
		-- (Below the belt line everything ends in ink.)
		local function seam(x: number, y: number, z: number): number
			local best = -0.3
			for _, one in SEAMS do
				local bow = if z < 0 then 0.045 * x * x / 0.2 else 0
				best = max(best, 0.0135 - abs(y - one - bow))
			end
			return best
		end
		if not far then
			Cut.split(body, function(x, y, z)
				return min(seam(x, y, z), -wedge(x, y, z))
			end, w.ink)
			-- Behind: a seam from each shoulder down to the waist, beside the spine.
			Cut.split(body, function(x, y, z)
				return if z < 0 or y > 2.9 then -0.3 else min(0.0115 - abs(abs(x) - 0.2), y - 2.39)
			end, w.ink)
			-- What the chest plate throws, and its line: it lies flush.
			Cut.split(body, function(x, y, z)
				return if z > 0 then -0.3 else 0.305 - sqrt(x * x + (y - 2.52) ^ 2)
			end, w.ink)
		end
		Sleeve.line(w, body, SLEEVE)
		-- The spine: five slate plates, painted ink below them.
		local PLATES = {}
		for n = 0, 4 do
			PLATES[n + 1] = { 2.03 + 0.187 * n, 0.098 + 0.011 * n }
		end
		if not far then
			Cut.split(body, function(x, y, z)
				if z < 0 then
					return -0.3
				end
				local best = -0.3
				for _, one in PLATES do
					best = max(best, Pilot.pad(x, y - one[1], one[2] + 0.03, 0.098, 0.04))
				end
				return best
			end, w.ink)
			for side = -1, 1, 2 do
				Cut.split(body, function(x, y, z)
					return if z < 0 then -0.3 else 0.195 - sqrt((x - 0.34 * side) ^ 2 + (y - 2.62) ^ 2)
				end, w.ink)
			end
		end
		w:Put(body, {
			name = "suit",
			bind = bind,
			line = INK,
			far = true,
			thin = if far then false else nil,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number, z: number): number
					local under = -0.3
					for _, one in SEAMS do
						-- Each cushion is dark at its lower edge.
						under = max(under, min(y - one, one + 0.05 - y) + 0.0)
					end
					local plate = if z < 0 then 0.33 - sqrt((x - 0.02) ^ 2 + (y - 2.485) ^ 2) else -1
					return max(
						under,
						1.94 - y,
						plate,
						-x - 0.4,
						if z < 0 then min(yoke(x, y + 0.045, z), -yoke(x, y, z)) else y - 2.86
					)
				end,
			},
		})
		local under = {}
		for n = 2, 12 do
			table.insert(under, ROWS[n])
		end
		w:Cover(Field.grow(Field.column(under, 0.02), 0.1))

		-- ── The chest plate and its lamp ──
		local CHEST = CFrame.new(0, 2.52, -0.425) * CFrame.Angles(rad(-86), 0, 0)
		local disc = Loft.make({
			{ -0.03, 0.268 },
			{ 0.05, 0.27 },
			{ 0.082, 0.248 },
			{ 0.084, 0.188 },
			{ 0.084, 0.13 },
		}, {
			sides = if far then 9 else 22,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { p.cream, p.cream, p.cream, p.slate },
		})
		if not far then
			Cut.split(disc, function(x, y, z)
				local r = sqrt(x * x + z * z)
				return if y < 0.07 then -0.3 else 0.012 - abs(r - 0.193)
			end, w.ink)
		end
		w:Put(Puff.at(disc, CHEST), {
			name = "chest",
			bind = "waist",
			finish = "satin",
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number): number
					return 2.52 - 0.17 - y - 0.45 * x
				end,
			},
		})
		local light = mix(p.gold, 0xFFFFFF, 0.8)
		local lamp = Loft.make(
			{ { 0.07, 0.15 }, { 0.115, 0.138 }, { 0.15, 0.095 }, { 0.168, 0.04 }, { 0.17, 0 } },
			{
				sides = if far then 7 else 18,
				bottom = false,
				top = false,
				crisp = 100,
				colour = {
					mix(p.gold, w.ink, 0.12),
					p.gold,
					mix(p.gold, 0xFFFFFF, 0.22),
					mix(p.gold, 0xFFFFFF, 0.36),
				},
			}
		)
		w:Put(Puff.at(lamp, CHEST), {
			name = "lamp",
			bind = "waist",
			finish = "glow",
			line = false,
			far = true,
			thin = false,
		})
		if not far then
			-- Its glint, one hard one.
			w:Put(
				w.Shape.new():Add(w.Shape.ball(0.034, 1):Paint(light), CFrame.new(0.055, 2.585, -0.565)),
				{ name = "glint", bind = "waist", finish = "glow", line = false, thin = false }
			)
		end

		-- ── The spine and the two sockets ──
		if not far then
			local spine = w.Shape.new()
			for _, one in PLATES do
				local y, half = one[1], one[2]
				local deep = Field.column(ROWS, 0.02)
				local z = 0.36
				while deep(0, y, z) < 0 do
					z += 0.004
				end
				spine:Add(
					Loft.make({
						{ -0.02, half, 0.07, 0.07, 0, 0, 4 },
						{ 0.03, half, 0.07, 0.07, 0, 0, 4 },
						{ 0.052, half * 0.78, 0.046, 0.046, 0, 0, 4 },
					}, {
						sides = 10,
						bottom = false,
						crisp = 60,
						colour = { p.slate, p.slate, mix(p.slate, 0xFFFFFF, 0.2) },
					}),
					CFrame.new(0, y, z) * CFrame.Angles(rad(90), 0, 0)
				)
			end
			spine:Touch()
			w:Put(spine, {
				name = "spine",
				bind = bind,
				finish = "satin",
				line = false,
				thin = false,
				tones = { tint = tint, shine = 0 },
			})
		end
		local plug = Loft.make({
			{ -0.1, 0.165 },
			{ 0.05, 0.165 },
			{ 0.075, 0.145 },
			{ 0.07, 0.1 },
			{ -0.0, 0.085 },
		}, {
			sides = if far then 7 else 10,
			bottom = false,
			crisp = 60,
			colour = { p.slate, p.slate, p.slate, w.ink },
		})
		w:Put(
			Puff.at(
				plug,
				CFrame.new(0.33, 2.62, 0.345) * CFrame.Angles(0, rad(24), 0) * CFrame.Angles(rad(90), 0, 0)
			),
			{
				name = "socket",
				pair = true,
				bind = "waist",
				finish = "satin",
				line = if far then false else 0.03,
				far = true,
				thin = false,
				tones = { tint = tint, shine = 0 },
			}
		)

		-- ── The sleeves: slate, a strip of light down the outside ──
		local sleeves = SLEEVE
		if far then
			sleeves = { SLEEVE[1], SLEEVE[4], SLEEVE[6], SLEEVE[8], SLEEVE[9] }
		end
		local sleeve = Loft.make(sleeves, {
			sides = if far then 8 else 14,
			bottom = false,
			crisp = 100,
			colour = p.slate,
		})
		if not far then
			-- Padding at the elbow: two seams.
			Cut.split(sleeve, function(x, y, z)
				if abs(z) < 0.075 and x > 0 then
					return -0.1
				end
				return 0.0115 - min(abs(y + 0.54), abs(y + 0.72))
			end, w.ink)
			Cut.split(sleeve, function(x, y, z)
				return if x < 0 then -0.3 else min(0.052 - abs(z), -0.24 - y)
			end, w.ink)
		end
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			far = true,
			thin = if far then false else nil,
			tones = {
				tint = tint,
				drawn = Lay.own(w, "arm", function(x, y, z)
					return max(-x - 0.1, min(-0.2 - y, y + 0.3), z - 0.15)
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, -1.12, 0 }, 0.31, 0.24),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		-- The strip itself: a flat rod in the cloth, it glows.
		local strip = w.Shape.new()
		do
			local owner = strip:Part("ball")
			local HEIGHTS = if far then { -1.1, -0.62, -0.26 } else { -1.1, -0.9, -0.72, -0.62, -0.52, -0.26 }
			local form = Field.column(SLEEVE, 0.02)
			local half = if far then 0.042 else 0.028
			for _, y in HEIGHTS do
				local x = 0.15
				while form(x, y, 0) < 0.008 do
					x += 0.004
				end
				for _, one in
					{ { -0.02, half * 1.05 }, { 0.006, half }, { 0.006, -half }, { -0.02, -half * 1.05 } }
				do
					strip:Vertex(x + one[1], y, one[2])
				end
			end
			for i = 0, #HEIGHTS - 2 do
				for j = 1, 3 do
					local a, b = i * 4 + j, i * 4 + 4 + j
					strip:Quad(a, b, b + 1, a + 1, p.mint, 0.5, owner)
				end
			end
			strip:Touch()
			strip:Flip()
		end
		w:Put(strip, {
			name = "strip",
			on = "arm",
			bind = "limb",
			finish = "glow",
			line = false,
			far = true,
			thin = false,
		})

		-- ── The shoulder plates ──
		local caps = CAP
		if far then
			caps = { CAP[2], CAP[3], CAP[5], CAP[7] }
		end
		local edge = if far then 1 else 2
		local cap = Loft.make(caps, {
			sides = if far then 8 else 14,
			bottom = false,
			crisp = 70,
			colour = function(row)
				return if row < edge then p.lilac else p.cream
			end,
			-- Longer outside than under her arm.
			lift = function(degrees, i)
				return if i <= (if far then 1 else 3) then -0.075 * math.sin(rad(degrees)) else 0
			end,
		})
		if not far then
			Cut.split(cap, function(x, y)
				return 0.0125 - abs(y + 0.12 + 0.23 * x)
			end, w.ink)
			Cut.split(cap, function(_, y, z)
				-- A glint in front.
				return 0.02 - abs((z + 0.2) * 0.8 + (y - 0.05) * 0.6) - max(0, abs(y - 0.03) - 0.05)
			end, p.pale)
		end
		w:Put(cap, {
			name = "cap",
			on = "arm",
			bind = "limb",
			finish = "satin",
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = tint,
				drawn = Lay.own(w, "arm", function(x, y, z)
					return max(-0.13 - y - 0.23 * x, 0.06 - x - 0.35 * y + 0.2 * z)
				end),
			},
		})
		if not far then
			w:Put(
				Stud.make(
					w,
					{ { at = V(0.35, -0.045, 0), out = V(1, 0.22, 0), r = 0.052, high = 0.032 } },
					{ colour = p.gold }
				),
				{
					name = "rivet",
					on = "arm",
					bind = "limb",
					finish = "gold",
					line = 0.022,
					thin = false,
					tones = false,
				}
			)
		end
		done()
	end,
}
