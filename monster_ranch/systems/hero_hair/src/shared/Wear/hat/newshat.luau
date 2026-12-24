--!native
--[[
	Yesterday's News: a hat folded out of a newspaper, askew, its tip bent over. Somebody has doodled a face on it, and the doodle
	blinks. Ink was spilt on its corner: there a drop grows, hangs, falls. Page: design/hero/lands/toon.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Press = require(Build.Press)
local Small = require(Build.Small)
local Fold = require(Systems.HeroWear.Build.Fold)
local Wet = require(Systems.HeroWear.Build.Wet)
local V = Vector3.new
local abs, max, min, sqrt, sin = math.abs, math.max, math.min, math.sqrt, math.sin

local SET = CFrame.new(-0.02, 0.6, 0.05) * CFrame.Angles(math.rad(9), 0, 0) * CFrame.Angles(0, 0, math.rad(9))

-- The rim, looked at from above, her right first; the front sheet is one wide panel, there the face is.
local RIM = {
	V(1.24, 0.06, 0.02),
	V(0.66, -0.03, -0.96),
	V(-0.66, -0.03, -0.96),
	V(-1.24, 0.06, 0.02),
	V(-0.6, -0.03, 0.96),
	V(0.6, -0.03, 0.96),
}
local HIGH = {
	V(0.34, 1.1, 0),
	V(0.19, 1.13, -0.24),
	V(-0.2, 1.13, -0.24),
	V(-0.35, 1.1, 0),
	V(-0.18, 1.12, 0.24),
	V(0.18, 1.12, 0.24),
}
local TIP = V(0.5, 1.4, -0.06)

-- The face: eyes { x, y, wide, high }, on the front sheet.
local EYES = { { -0.21, 0.7, 0.088, 0.125 }, { 0.2, 0.72, 0.096, 0.135 } }
local function sheet(y: number): number -- how far in front the sheet is at that height
	return -0.96 + (y + 0.03) / 1.16 * 0.72
end

-- Blinks: twice in a row now and then. Out of the clock alone.
local function lids(s: any): number
	local t = s.time % 5.3
	local function one(at: number): number
		return max(0, 1 - abs(t - at) / 0.1)
	end
	return if max(one(1.1), one(1.42), one(3.9)) > 0.35 then 1 else 0
end

local DOWN = V(0, -1, 0)
local ACTS = {
	{ "hat", V(0.02, 0.6, 0.06), Act.loose({ much = 1.1 }) },
	{
		"lids",
		SET * V(0, 0.7, sheet(0.7)),
		function(s)
			return CFrame.new(
				(SET * CFrame.Angles(math.rad(32), 0, 0)):VectorToWorldSpace(V(0, 0, -0.075)) * lids(s)
			)
		end,
		"hat",
	},
	{
		"drip",
		SET * RIM[1],
		function(s)
			-- It grows out of the corner, hangs, trembles, falls to her feet; the next one is already on its way.
			local t = s.time % 4.4
			if t < 2.7 then
				return CFrame.new(DOWN * (-0.2 + 0.2 * Act.soft(t / 2.7)))
			elseif t < 3.3 then
				return CFrame.new(DOWN * (0.022 * sin((t - 2.7) * 26) * (t - 2.7) / 0.6 + 0.03 * (t - 2.7)))
			elseif t < 3.95 then
				return CFrame.new(DOWN * (11 * (t - 3.3) ^ 2 + 0.02))
			end
			return CFrame.new(DOWN * -0.2)
		end,
		"hat",
	},
}

return {
	id = "newshat",
	slot = "hat",
	name = "Yesterday's News",
	set = "stillwet",
	tier = 3,
	channels = { "main", "metal", "second", "accent", "glow" },
	make = function(w)
		local act = Act.new(w, ACTS)
		local c, mix = w.colours, w.Colour.mix
		local far = w.far
		local ink = Wet.colours(w)
		local back = SET:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			if p.Y < 0.02 then
				local free = 0.02 - p.Y
				return if free > 0.22
					then -1
					else 0.3 - free * 3 - (1.05 - min(sqrt(p.X * p.X * 0.8 + p.Z * p.Z), 1.05)) * 3
			end
			-- A pyramid with six sides.
			local t = min(p.Y / 1.12, 1)
			local wide, deep = 1.16 * (1 - t) + 0.24 * t, 0.9 * (1 - t) + 0.14 * t
			return max(abs(p.Z) - deep, abs(p.X) / wide + abs(p.Z) / deep * 0.55 - 1.02, p.Y - 1.2)
		end)
		local place = Small.at(w, V(0, 0, 0), SET)
		local function put(thing: any, name: string, o: any)
			local own = table.clone(place)
			own.name, own.far, own.bind = name, true, act.hat
			for k, v in o do
				own[k] = v
			end
			if getmetatable(thing) == Fold then
				thing:Put(own)
			else
				w:Put(thing, own)
			end
		end

		-- ── What was poured over its corner and over the tip ──
		local run, shine = Wet.run(w, nil, {
			{
				{ { 0.52, 1.38, -0.06 }, { 0.36, 1.16, -0.16 }, { 0.42, 0.86, -0.36 }, { 0.46, 0.62, -0.5 } },
				{ 0.17, 0.12, 0.05, 0.062 },
			},
			{ { { 0.3, 1.2, -0.2 }, { 0.17, 0.98, -0.32 } }, { 0.09, 0.045 } },
			{ { { 0.4, 1.2, 0.05 }, { 0.62, 0.8, 0.02 }, { 0.8, 0.52, -0.06 } }, { 0.13, 0.05, 0.062 } },
			{ { { 0.4, 1.2, 0.12 }, { 0.34, 0.8, 0.42 } }, { 0.12, 0.05 } },
		})
		local text = mix(c.main, w.ink, 0.42)
		local red = c.accent
		local function face(x: number, y: number): number?
			for i, one in EYES do
				local a, b = (x - one[1]) / one[3], (y - one[2]) / one[4]
				local r = sqrt(a * a + b * b)
				if r < 1 then
					-- White of the paper, a pupil that looks at whatever she looks at, a light in it.
					local p, q = x - one[1] - 0.012, y - one[2] + 0.03
					local d = sqrt(p * p + (q * 0.8) ^ 2)
					if d < 0.052 then
						return if (p - 0.018) ^ 2 + (q - 0.026) ^ 2 < 0.00026 then 0xFFFFFF else ink
					end
					return if r > 0.84 then ink else 0xFFFFFF
				end
				-- Brows, drawn with one stroke each, one of them up.
				local u = x - one[1]
				local brow = one[2]
					+ one[4]
					+ (if i == 1 then 0.045 else 0.085)
					- u * u * 3
					+ (if i == 1 then 0.25 * u else -0.12 * u)
				if abs(u) < 0.1 and abs(y - brow) < 0.017 * (1 - abs(u) * 5) + 0.004 then
					return ink
				end
			end
			-- A crooked grin with one tooth, and a red cheek of the same pencil that marks mistakes.
			local u = x + 0.02
			local grin = 0.46 + u * u * 1.5 + 0.05 * u
			if abs(u) < 0.2 then
				if abs(y - grin) < 0.0125 + 0.008 * sin(u * 9 + 1.4) then
					return ink
				end
				if u > 0.03 and u < 0.1 and y < grin and y > grin - 0.062 then
					return if u < 0.04 or u > 0.09 or y < grin - 0.052 then ink else 0xFFFFFF
				end
			end
			for side = -1, 1, 2 do
				local a, b = x - side * 0.36, y - 0.53
				if abs(a) < 0.06 and abs(b) < 0.045 and (a * 1.0 + b) * 26 % 1 < 0.42 then
					return red
				end
			end
			return nil
		end
		-- Lines of print nobody reads any more: a headline, columns, one picture.
		local function news(p: number, q: number, seed: number): number?
			local row = math.floor(q / 0.075)
			local v = q / 0.075 - row
			local wide = 0.2
			local column = math.floor(p / wide)
			local u = p / wide - column
			local n = math.noise(row * 0.71 + seed, column * 1.37, 0.5)
			if v < 0.42 and u > 0.08 and u < 0.94 + min(n, 0) * 1.1 then
				return text
			end
			return nil
		end

		local hat = Fold.new(w, {
			paper = c.main,
			print = c.metal,
			dots = mix(c.metal, c.accent, 0.62),
			step = 0.075,
			over = Wet.on(w, run, shine),
			draw = function(_, x, y, z, front, panel, p, q)
				if far or not front then
					return nil
				end
				if panel.name == "face" then
					return face(x, y)
				elseif panel.name == "news" then
					return if y > 0.42 and y < 1.02 then news(p, q, panel.index) else nil
				elseif panel.name == "band" then
					-- Its number and the price: three strokes and a star, in blue pencil.
					local u = x + 0.42
					local best = abs(u) - 0.0
					if z < -0.8 and y > 0.09 and y < 0.24 then
						best = min(abs(u), abs(u - 0.05), abs(u - 0.1))
						if best < 0.009 then
							return mix(c.glow, c.second, 0.3)
						end
					end
				end
				return nil
			end,
		})
		local axis = V(0, 0, 0)
		local n = #RIM
		for i = 1, n do
			local j = i % n + 1
			local name = if i == 2 then "face" else "news"
			hat:Panel({ RIM[i], RIM[j], HIGH[j], HIGH[i] }, { from = axis, name = name })
			hat:Panel({ HIGH[i], HIGH[j], TIP }, { from = V(0.2, 0, 0) })
		end
		-- The rim turned up: broad in front and behind, folded to a corner at both sides.
		local low, high = {}, {}
		local UP = { 0.2, 0.36, 0.3, 0.24, 0.34, 0.34 }
		for i, p in RIM do
			local out = V(p.X, 0, p.Z)
			low[i] = p + out * 0.028
			high[i] = p + out * (if i == 1 or i == 4 then 0.06 else 0.045) + V(0, UP[i], 0)
		end
		for i = 1, n do
			local j = i % n + 1
			hat:Panel(
				{ RIM[i], RIM[j], low[j], low[i] },
				{ from = V(0, 9, 0), along = V(1, 0, 0), back = true }
			)
			hat:Panel({ low[i], low[j], high[j], high[i] }, { from = axis, back = true, name = "band" })
		end
		put(hat, "paper", { line = 0.034 })

		-- ── The lids: two scraps of the same paper that lie behind the eyes and jump in front of them ──
		if not far then
			local lid = w.Shape.new()
			local owner = lid:Part("box")
			local tilt = CFrame.Angles(math.rad(32), 0, 0)
			local flat = Fold.tone(c.main, 0)
			for _, one in EYES do
				local middle = V(one[1], one[2], sheet(one[2]) + 0.055)
				local first = lid:Vertex(middle.X, middle.Y, middle.Z)
				local ids = {}
				for i = 1, 14 do
					local a = i * math.pi / 7
					local p = middle
						+ tilt:VectorToWorldSpace(
							V(math.cos(a) * (one[3] + 0.012), sin(a) * (one[4] + 0.022), 0)
						)
					ids[i] = lid:Vertex(p.X, p.Y, p.Z)
				end
				for i = 1, 14 do
					lid:Triangle(first, ids[i % 14 + 1], ids[i], flat, 1, owner)
				end
			end
			w.Cut.split(lid, function(x, y)
				local one = if x < 0 then EYES[1] else EYES[2]
				local u = x - one[1]
				return min(0.016 - abs(y - one[2] + 0.05 - u * u * 6), 0.078 - abs(u))
			end, ink)
			put(lid, "lids", { bind = act.lids, line = false, tones = false, thin = false })
		end

		-- ── The corner where the ink gathers, and what falls from it ──
		local corner = RIM[1]
		local glob = w.Skin.over(
			w.Field.join(
				0.07,
				w.Field.egg(corner.X + 0.01, corner.Y + 0.0, corner.Z, 0.075, 0.062, 0.1),
				w.Field.rod(
					{ corner.X - 0.02, corner.Y + 0.05, 0.03 },
					{ corner.X - 0.13, corner.Y + 0.17, 0.06 },
					0.06,
					0.03
				)
			),
			{ corner.X - 0.25, corner.Y - 0.1, -0.15, corner.X + 0.15, corner.Y + 0.25, 0.2 },
			if far then 0.1 else 0.05,
			{ colour = ink }
		)
		Wet.paint(w, glob)
		put(glob, "ink", { line = false, tones = false, finish = "satin" })
		if not far then
			-- (A drop hangs down, not down the hat.)
			local spot = SET * corner
			local drop = Wet.drop(w, V(spot.X + 0.02, spot.Y - 0.02, spot.Z), 0.17, 0.055)
			local own = Small.at(w, V(0, 0, 0))
			own.name, own.bind, own.line, own.tones, own.thin, own.finish =
				"drop", act.drip, false, false, false, "satin"
			w:Put(drop, own)
		end

		-- ── A pencil behind the rim, chewed at its end ──
		local pen = CFrame.new(-1.02, 0.3, -0.42)
			* CFrame.Angles(0, math.rad(-32), 0)
			* CFrame.Angles(math.rad(-58), 0, math.rad(12))
		local wood, lead = 0xF2C48C, c.accent
		local pencil = w.Loft.make({
			{ -0.52, 0.004 },
			{ -0.44, 0.022 },
			{ -0.32, 0.055 },
			{ 0.32, 0.055 },
			{ 0.33, 0.062 },
			{ 0.41, 0.062 },
			{ 0.42, 0.052 },
			{ 0.5, 0.048 },
		}, {
			sides = 6,
			crisp = 30,
			colour = function(row)
				return if row == 1
					then lead
					elseif row == 2 then wood
					elseif row == 3 then red
					elseif row < 7 then c.metal
					else mix(red, 0xFFFFFF, 0.55)
			end,
		})
		put(pencil, "pencil", { at = place.at * pen, line = 0.026 })
	end,
}
