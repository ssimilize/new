--!native
--[[
	Cockpit Boots: big rounded boots for heavy pedals: a cream shell, a slate gap to bend in at the ankle, a thick lilac sole with two notches. A
	mint lamp sits outside of each ankle and a grip at the heel, to hang them up by. Under the sole an arrow and four studs: this way, please.
	Measures: design/hero/anime/pilotzero.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Foot = require(Build.Foot)
local Lay = require(Build.Lay)
local Pilot = require(Build.Pilot)
local Puff = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Puff)
local V = Vector3.new

local INK = 0.036
local X = 0.41
local SOLE = 0.17
local abs, max, min, sqrt, rad = math.abs, math.max, math.min, math.sqrt, math.rad

return {
	id = "cockpitboots",
	slot = "shoes",
	name = "Cockpit Boots",
	set = "pilotzero",
	tier = 2,
	channels = { "main", "second", "accent", "glow" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local far = w.far
		local p, done = Pilot.paint(w)
		local tint = Pilot.tint(w)
		local at = w.Figure.bind("righthip"):Inverse()
		local bind = Foot.bind(w)

		-- ── The foot ──
		local rows = {
			{ 0.012, 0.29, 0.68, 0.4, X, 0, 2.5 },
			{ 0.045, 0.345, 0.755, 0.455, X, 0, 2.5 },
			{ 0.15, 0.36, 0.78, 0.475, X, 0, 2.5 },
			{ 0.2, 0.345, 0.755, 0.46, X, 0, 2.45 },
			{ 0.31, 0.342, 0.75, 0.455, X, 0, 2.35 },
			{ 0.4, 0.325, 0.71, 0.42, X, 0, 2.25 },
			-- from here on it runs forward into the toe
			{ 0.455, 0.305, 0.62, 0.33, X, -0.06, 2.2 },
			{ 0.51, 0.285, 0.48, 0.26, X, -0.17, 2.1 },
			{ 0.565, 0.245, 0.35, 0.25, X, -0.26, 2 },
			{ 0.605, 0.17, 0.225, 0.19, X, -0.31, 2 },
			{ 0.624, 0.085, 0.11, 0.1, X, -0.32, 2 },
		}
		if far then
			rows = { rows[1], rows[3], rows[5], rows[7], rows[9], rows[11] }
		end
		local shoe = Loft.make(rows, { sides = if far then 10 else 20, crisp = 100, colour = p.cream })
		Lay.on(w, shoe, function(_, y)
			return SOLE + 0.012 - y
		end, p.lilac, 0.032)
		if not far then
			-- Two notches in the sole, at both sides.
			Cut.split(shoe, function(_, y, z)
				if y < 0.03 then
					return -0.1
				end
				return min(0.034 - abs(abs(z + 0.14) - 0.17), 0.115 - y)
			end, w.ink)
			-- The toe cap: a line across, and a glint on it.
			Cut.split(shoe, function(x, y, z)
				return if y < SOLE + 0.02 then -0.1 else 0.0125 - abs(z + 0.44 - 0.35 * (x - X) ^ 2)
			end, w.ink)
			Cut.split(shoe, function(x, y, z)
				return if z > -0.5 or y < 0.3
					then -0.3
					else (1 - sqrt(((x - X - 0.12) / 0.075) ^ 2 + ((y - 0.475) / 0.032) ^ 2)) * 0.032
			end, p.pale)
			-- Under it: an arrow to the front, four round studs.
			local arrow = Cut.poly({
				{ 0, 0.47 },
				{ 0.17, 0.27 },
				{ 0.07, 0.27 },
				{ 0.07, 0.0 },
				{ -0.07, 0.0 },
				{ -0.07, 0.27 },
				{ -0.17, 0.27 },
			})
			Cut.split(shoe, function(x, y, z)
				if y > 0.02 then
					return -0.1
				end
				return arrow(x - X, -z)
			end, p.mint)
			Cut.split(shoe, function(x, y, z)
				if y > 0.02 then
					return -0.1
				end
				local u, v = abs(x - X), z
				return max(
					0.052 - sqrt((u - 0.16) ^ 2 + (v - 0.17) ^ 2),
					0.052 - sqrt((u - 0.2) ^ 2 + (v + 0.13) ^ 2)
				)
			end, p.slate)
		end
		w:Put(shoe, {
			name = "shoe",
			on = "leg",
			at = at,
			bind = bind,
			finish = "satin",
			line = INK,
			far = true,
			thin = if far then false else nil,
			tones = {
				tint = tint,
				shine = 0,
				drawn = function(x: number, y: number, z: number): number
					local a = abs(x)
					if y < SOLE + 0.012 then
						return max(0.075 - y, 0.13 - a)
					end
					return max(
						0.255 + 0.03 * math.cos((a - X) * 7) - y,
						0.135 - a,
						min(y - 0.385, z + 0.1, 0.5 - y)
					)
				end,
			},
		})

		-- ── The shaft: a slate gap, over it a cream ring ──
		local M = 0.345
		local shaft = {
			{ 0.32, 0.255, 0.285, 0.3, M + 0.02 },
			{ 0.405, 0.24, 0.27, 0.285, M + 0.01 },
			{ 0.44, 0.24, 0.27, 0.285, M + 0.005 },
			{ 0.436, 0.285, 0.315, 0.33, M },
			{ 0.46, 0.302, 0.332, 0.347, M },
			{ 0.59, 0.306, 0.336, 0.352, M },
			{ 0.63, 0.29, 0.32, 0.336, M },
			{ 0.632, 0.24, 0.265, 0.28, M },
		}
		if far then
			shaft = { shaft[1], shaft[3], shaft[5], shaft[6], shaft[8] }
		end
		-- (Never nearer to the other leg than its ink.)
		for _, row in shaft do
			row[2] = min(row[2], row[5] - 0.045)
		end
		local pipe = Loft.make(shaft, {
			sides = if far then 8 else 14,
			bottom = false,
			top = false,
			crisp = 60,
			colour = function(row)
				return if row < (if far then 2 else 3)
					then p.slate
					elseif not far and row == 3 then w.ink
					else p.cream
			end,
		})
		w:Put(pipe, {
			name = "shaft",
			on = "leg",
			at = at,
			bind = bind,
			finish = "satin",
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = tint,
				shine = 0,
				drawn = function(x: number, y: number): number
					return max(min(0.495 - y, y - 0.436), 0.13 - abs(x))
				end,
			},
		})
		-- ── The lamp outside of the ankle, the grip at the heel ──
		local lamp = Loft.make(
			{ { -0.05, 0.085 }, { 0.022, 0.085 }, { 0.03, 0.062 }, { 0.046, 0.045 }, { 0.052, 0 } },
			{
				sides = if far then 6 else 10,
				bottom = false,
				top = false,
				crisp = 50,
				colour = { p.slate, p.slate, p.mint, p.mint },
			}
		)
		w:Put(Puff.at(lamp, CFrame.new(M + 0.312, 0.53, 0.02) * CFrame.Angles(0, 0, rad(-90))), {
			name = "lamp",
			on = "leg",
			at = at,
			bind = bind,
			finish = "glow",
			line = if far then false else 0.026,
			far = true,
			thin = false,
		})
		if not far then
			local Sweep = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Sweep)
			local grip = Sweep.make({
				path = {
					V(X, 0.24, 0.41),
					V(X, 0.27, 0.55),
					V(X, 0.37, 0.585),
					V(X, 0.45, 0.52),
					V(X, 0.43, 0.34),
				},
				wide = 0.052,
				deep = 0.03,
				out = V(0, -1, 0),
				sides = 6,
				rings = 7,
				ends = { 0, 0 },
				colour = p.slate,
			})
			w:Put(grip, {
				name = "grip",
				on = "leg",
				at = at,
				bind = function(x, _, _, out)
					-- All of it goes with the foot.
					out[1], out[2] = w.Figure.INDEX[if x > 0 then "rightankle" else "leftankle"], 1
					return 1
				end,
				line = 0.026,
				thin = false,
				tones = { tint = tint },
			})
		end
		w:Cover(Field.pair(Field.column({
			{ 0, 0.38, 0.77, 0.5, X },
			{ 0.45, 0.35, 0.7, 0.46, X },
			{ 0.6, 0.3, 0.4, 0.4, 0.36 },
		}, 0.02)))
		done()
	end,
}
