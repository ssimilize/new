--!native
-- Humbug Stockings: a short bell of a skirt with a scalloped border of cream; below it dark shorts and stockings striped like
-- humbugs. All places are read off the sheet (tools/cells.py moonwitch grid 6 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)

local Seat = require(game:GetService("ReplicatedStorage").Packages.Wear).Seat

local INK = 0.034

return {
	id = "humbugs",
	slot = "bottom",
	name = "Humbug Stockings",
	set = "moonwitch",
	tier = 3,
	channels = { "main", "second", "tip" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local cloth, done = Lay.night(w, c.main)
		local cream = c.second
		local violet = w.Colour.mix(c.main, c.tip or c.accent, 0.46)

		-- ── The skirt ──
		local HEM = 1.265
		local ROWS = {
			{ 2.16, 0.42, 0.375, 0.325 },
			{ 1.98, 0.485, 0.43, 0.385 },
			{ 1.8, 0.555, 0.5, 0.435 },
			{ 1.55, 0.655, 0.605, 0.495 },
			{ HEM, 0.745, 0.7, 0.54 },
		}
		local last = ROWS[#ROWS]
		-- Nine scallops, one in the middle of the front; at her sides it hangs a little higher.
		local function rise(degrees: number): number
			local up = 0.075 * math.sin(math.rad(degrees)) ^ 2
			return up + (if w.far then 0.02 else 0.08 * (1 - math.abs(math.cos(math.rad(degrees * 4.5)))))
		end
		local skirt, over = Skirt.make(w, {
			rows = ROWS,
			inner = if w.far then { 3, 5 } else { 3, 4, 5 },
			sides = if w.far then 18 else 72,
			colour = cloth,
			inside = Lay.tone(cloth),
			thick = 0.03,
			lift = function(degrees, i)
				return rise(degrees) * math.clamp((2.1 - ROWS[i][1]) / (2.1 - HEM), 0, 1) ^ 2
			end,
		})
		local function up(x: number, y: number, z: number): number
			local a = math.deg(math.atan2(x / last[2], -z / (if z < 0 then last[3] else last[4])))
			return y - HEM - rise(a)
		end
		Cut.split(skirt, function(x, y, z, a, _, k)
			return if Skirt.inside(x, z, a, k) then -0.3 else 0.145 - up(x, y, z)
		end, cream)
		if Seat.near(cloth) then
			-- In a colour somebody could take for skin it shows how it is sewn: a line over the border, gathers down from the waist.
			local function outer(rule: any): any
				return function(x, y, z, a, _, k)
					return if Skirt.inside(x, z, a, k) then -0.3 else rule(x, y, z)
				end
			end
			Cut.split(
				skirt,
				outer(function(x, y, z)
					return 0.017 - math.abs(up(x, y, z) - 0.145)
				end),
				w.ink
			)
			Cut.split(
				skirt,
				outer(function(x, y, z)
					local turn = math.deg(math.atan2(x, -z)) / 20
					local off = math.abs(turn - math.floor(turn) - 0.5) * 20
					return math.min(0.013 - math.rad(off) * math.sqrt(x * x + z * z), up(x, y, z) - 0.15)
				end),
				w.ink
			)
		end
		w:Put(skirt, {
			name = "skirt",
			thin = if w.far then false else 1.2, -- (from afar so few already: thinned again its border would tear)
			line = INK,
			bind = Skirt.bind(w, 1.98, HEM),
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if Skirt.inside(x, z, a, k) then
						return -1
					end
					-- What the edges of a cape throw, or a shirt that hangs over it.
					local cape = if z < 0 then math.abs(x) - 0.4 + 0.5 * (y - 1.9) else y - 1.5
					return math.min(cape, y - 1.62)
				end,
			},
		})
		w:Cover(Field.both(0, Field.grow(over, 0.05), Field.plane(0, -1, 0, -1.55)))

		-- ── Shorts and stockings, one piece ──
		local X = 0.3
		local hips = Field.column({
			{ 1.36, 0.42, 0.33, 0.3 },
			{ 1.55, 0.46, 0.35, 0.33 },
			{ 1.8, 0.44, 0.345, 0.32 },
			{ 1.98, 0.39, 0.33, 0.3 },
			{ 2.06, 0.36, 0.3, 0.28 },
		}, 0.1)
		local leg = Field.column({
			{ 0.5, 0.198, 0.21, 0.205, X },
			{ 0.76, 0.205, 0.222, 0.215, X },
			{ 1.0, 0.222, 0.242, 0.23, X },
			{ 1.22, 0.235, 0.262, 0.245, X },
			{ 1.33, 0.262, 0.295, 0.28, X },
			{ 1.45, 0.265, 0.32, 0.29, X },
			{ 1.65, 0.24, 0.3, 0.26, X },
		}, 0.05)
		local one = Field.both(0.03, Field.join(0.06, hips, leg), Field.plane(-1, 0, 0, 0.002))
		local legs = w.Skin.over(
			one,
			{ -0.06, 0.44, -0.5, 0.75, 2.2, 0.5 },
			if w.far then 0.24 else 0.13,
			{ colour = cream }
		)
		Cut.split(legs, function(x, y, _)
			-- The stripes hang through a little in the middle.
			local v = y - 0.035 * math.min(((x - X) / 0.22) ^ 2, 1.2) + 0.02
			return 0.064 - math.abs((v - 1.04 + 0.125) % 0.25 - 0.125)
		end, violet)
		local SHORTS = 1.31
		Cut.split(legs, function(_, y, _)
			return y - SHORTS + INK / 2
		end, w.ink)
		Cut.split(legs, function(_, y, _)
			return y - SHORTS - INK / 2
		end, cloth)
		w:Put(legs, {
			name = "trousers",
			thin = if w.far then false else nil,
			pair = true,
			bind = "half",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, _: number): number
					return math.max(math.min(y - 1.2, 1.32 - y), 0.12 - x + 0.1 * (1 - y), 0.75 - y)
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.06, hips, Field.pair(leg)), 0.08))
		w:Cover(
			Field.pair(Field.column({ { 1.0, 0.42, 0.42, 0.42, X }, { 1.7, 0.42, 0.42, 0.42, X } }, 0.02))
		)
		w:Cover(Field.both(0, Field.grow(hips, 0.26), Field.plane(0, 1, 0, 2.05)))
		done()
	end,
}
