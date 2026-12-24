--!native
--[[
	Lost Luggage: a satchel of dark leather with a flap, two straps with brass buckles, and a rolled mat on top for whoever does not find
	the way out before evening. Measured on the sheet (hero_wear/tools/cells.py yellowrooms grid 3.4 0).
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Lay = require(HeroWear.Build.Lay)
local Mech = require(HeroWear.Build.Mech)
local Wallpaper = require(HeroWear.Build.Wallpaper)

local V = Vector3.new

local INK = 0.036
local Z = 0.88 -- the middle of the satchel
local STRAP = 0.315 -- where the two straps lie
local MAT = V(0, 2.96, 0.98)

return {
	id = "lostluggage",
	slot = "pack",
	name = "Lost Luggage",
	set = "yellowrooms",
	tier = 3,
	channels = { "metal", "second" },
	make = function(w)
		local Cut, Loft, mix = w.Cut, w.Loft, w.Colour.mix
		local abs, min, max, sqrt, atan2 = math.abs, math.min, math.max, math.sqrt, math.atan2
		local t = Wallpaper.tints(w)
		local leather, done = Lay.night(w, t.leather)
		local belt = mix(t.strap, leather, 0.35)
		local edge = mix(leather, w.ink, 0.6)

		-- ── The satchel ──
		local ROWS = {
			{ 1.845, 0.55, 0.36, 0.35, 0, Z, 4.5 },
			{ 1.857, 0.62, 0.42, 0.4, 0, Z, 5 },
			{ 1.93, 0.655, 0.45, 0.425, 0, Z, 5 },
			{ 2.225, 0.665, 0.455, 0.435, 0, Z, 5 },
			{ 2.24, 0.67, 0.455, 0.48, 0, Z, 5 },
			{ 2.5, 0.675, 0.455, 0.485, 0, Z, 5 },
			{ 2.68, 0.66, 0.45, 0.465, 0, Z, 5 },
			{ 2.755, 0.62, 0.42, 0.42, 0, Z, 4.5 },
			{ 2.785, 0.52, 0.33, 0.34, 0, Z, 4 },
		}
		local bag = Loft.make(if w.far then { ROWS[2], ROWS[4], ROWS[6], ROWS[9] } else ROWS, {
			sides = if w.far then 12 else 24,
			crisp = 50,
			colour = leather,
		})
		local function behind(rule: any): any
			return function(x, y, z)
				return if z < Z + 0.2 then -0.3 else rule(x, y)
			end
		end
		-- The flap: open above, round corners below.
		local flap = Mech.box(0, 2.75, 0.598, 0.51, 0.13)
		if not w.far then
			Cut.line(bag, behind(flap), 0.03, w.ink)
			-- Its edge is stitched.
			Cut.split(
				bag,
				behind(function(x, y)
					return 0.0045 - abs(flap(x, y) - 0.05)
				end),
				edge
			)
			Cut.split(bag, function(x, y, z)
				local u = (x + y + z) / 0.055
				return min(
					0.007 - abs(flap(x, y) - 0.05),
					if z < Z + 0.2 then -0.3 else 0.017 - abs(u - math.floor(u) - 0.5) * 0.055
				)
			end, mix(leather, t.brass, 0.42))
			-- The sides are sewn on: a seam at each corner.
			Cut.split(bag, function(x, _, z)
				return if abs(x) < 0.57 then -0.3 else 0.006 - abs(z - Z - 0.27)
			end, edge)
		else
			Cut.split(
				bag,
				behind(function(_, y)
					return 0.022 - abs(y - 2.24)
				end),
				w.ink
			)
		end
		-- Two straps: from the mat over the edge, and down through the buckles.
		local tab = Mech.box(0, 2.235, 0.076, 0.3, 0.045)
		local function straps(x: number, y: number): number
			local u = abs(x) - STRAP
			return max(tab(u, y), min(0.076 - abs(u), y - 2.66))
		end
		Lay.on(w, bag, function(x, y, z)
			return if z < Z + 0.02 then -0.3 else straps(x, y)
		end, belt, 0.026)
		if not w.far then
			Cut.split(
				bag,
				behind(function(x, y)
					return max(0.0065 - abs(y - 2.02) - (if abs(abs(x) - STRAP) < 0.07 then 0 else 1), -0.3)
				end),
				w.ink
			)
		end
		w:Put(bag, {
			name = "satchel",
			bind = "waist",
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- Below, her left side, and what the flap throws.
					local thrown = if z > Z + 0.2 then min(2.222 - y, y - 2.185) else -1
					return max(1.985 - y, -x - 0.58, thrown, y - 2.74)
				end,
			},
		})

		-- ── The buckles ──
		local buckles = w.Shape.new()
		local h, q = 0.022, 0.026
		for side = 1, -1, -2 do
			local function row(y: number, more: number): any
				return { y, 0.092 + more, 0.084 + more, 0.084 + more, 0, 0, 7 }
			end
			buckles:Add(
				Loft.make({ row(-h, q), row(h, q), row(h, -q * 0.6), row(-h, -q * 0.6) }, {
					sides = if w.far then 4 else 8,
					bottom = false,
					top = false,
					crisp = 40,
					colour = mix(t.brass, leather, 0.12),
				}),
				CFrame.new(STRAP * side, 2.205, Z + 0.49)
					* CFrame.Angles(math.rad(90), 0, 0)
					* CFrame.Angles(0, if w.far then math.rad(45) else 0, 0)
			)
		end
		if not w.far then
			w:Put(buckles, {
				name = "buckle",
				bind = "waist",
				line = 0.026,
				far = false,
				thin = false,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number): number
						return max(2.13 - y, STRAP - 0.075 - abs(x))
					end,
				},
			})
		end

		-- ── The mat ──
		local cream = w.colours.second
		local r = 0.178
		local function mat(x: number, more: number, k: number?): any
			return { x, (r + more) * (k or 1), (r + more) * (k or 1), (r + more) * (k or 1) }
		end
		local S0, S1 = STRAP - 0.076, STRAP + 0.076
		local rows = if w.far
			then { mat(-0.73, 0), mat(-S1, 0), mat(-S0, 0), mat(S0, 0), mat(S1, 0), mat(0.73, 0) }
			else {
				mat(-0.735, 0, 0.72),
				mat(-0.72, 0, 0.9),
				mat(-0.675, 0),
				mat(-S1, 0),
				mat(-S1 + 0.004, 0.024),
				mat(-S0 - 0.004, 0.024),
				mat(-S0, 0),
				mat(S0, 0),
				mat(S0 + 0.004, 0.024),
				mat(S1 - 0.004, 0.024),
				mat(S1, 0),
				mat(0.675, 0),
				mat(0.72, 0, 0.9),
				mat(0.735, 0, 0.72),
			}
		local set = CFrame.new(MAT) * CFrame.Angles(0, 0, math.rad(-90))
		local roll = w.Shape.new():Add(
			Loft.make(rows, {
				sides = if w.far then 7 else 14,
				crisp = 60,
				colour = function(row)
					if w.far then
						return if row == 2 or row == 4 then belt else cream
					end
					return if (row >= 4 and row <= 6) or (row >= 8 and row <= 10) then belt else cream
				end,
			}),
			set
		)
		if not w.far then
			local thin = mix(cream, w.ink, 0.62)
			Cut.split(roll, function(x, _, _)
				return 0.017 - min(abs(abs(x) - S0), abs(abs(x) - S1))
			end, w.ink)
			-- Rolled up: a spiral at both ends, and the edge of the mat along its back.
			Cut.split(roll, function(x, y, z)
				if abs(x) < 0.7 then
					return -0.3
				end
				local a, b = y - MAT.Y, z - MAT.Z
				local far = sqrt(a * a + b * b)
				local u = far / 0.058 - atan2(a, b * math.sign(x)) / (2 * math.pi)
				return min(0.0085 - abs(u - math.floor(u) - 0.5) * 0.058, 0.15 - far)
			end, thin)
			Cut.split(roll, function(x, y, z)
				return if z < MAT.Z
						or abs(x) > 0.69
						or abs(abs(x) - STRAP) < 0.09
					then -0.3
					else 0.006 - abs(y - MAT.Y + 0.09)
			end, thin)
		end
		w:Put(roll, {
			name = "mat",
			bind = "waist",
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, _: number): number
					return if abs(x) > 0.72 then MAT.Y - 0.1 - y else MAT.Y - 0.055 - y
				end,
			},
		})
		done()
	end,
}
