--!native
--[[
	Heel Wings: high cream boots, folded over at the top into two round points with a raspberry line, a golden star in front, a bow
	printed under each sole and at each heel, outside, a small golden wing of three feathers that flutters when she jumps and flies.
	All places come from the shape sketch (build/tailor/ribbonvow/SKETCH.md).
]]
local Build = script.Parent.Parent.Parent.Build
local Foot = require(Build.Foot)
local Lay = require(Build.Lay)
local Wings = game:GetService("ReplicatedStorage").Systems.HeroWings.Build
local Puff = require(Wings.Puff)
local Star = require(Wings.Star)

local V = Vector3.new
local INK = 0.034
local X = 0.335
local ROOT = V(X + 0.2, 0.4, 0.17)

return {
	id = "heelwings",
	slot = "shoes",
	name = "Heel Wings",
	set = "ribbonvow",
	tier = 3,
	channels = { "second", "main", "metal" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local abs, max, min = math.abs, math.max, math.min
		local c = w.colours
		local berry, done = Lay.night(w, c.main)
		local cream = c.second

		-- The fold at the top: two round points in front, a notch between them.
		local function points(degrees: number): number
			local a = abs((degrees + 180) % 360 - 180)
			return if a < 90
				then 0.075 * math.sin(math.rad(a * 2)) ^ 0.7 - 0.02 * math.cos(math.rad(a))
				else 0
		end
		-- An arch before the heel.
		local function arch(degrees: number): number
			local a = abs((degrees + 180) % 360 - 180)
			return 0.05 * math.exp(-((a - 97) / 13) ^ 2)
		end
		local ROWS = {
			{ 0.012, 0.21, 0.47, 0.29, X, 0, 2.4 },
			{ 0.03, 0.247, 0.525, 0.325, X, 0, 2.4 },
			{ 0.1, 0.255, 0.54, 0.335, X, 0, 2.4 },
			{ 0.108, 0.24, 0.52, 0.32, X, 0, 2.4 },
			{ 0.17, 0.25, 0.54, 0.328, X, 0, 2.35 },
			{ 0.25, 0.25, 0.525, 0.325, X, 0, 2.3 },
			{ 0.33, 0.24, 0.46, 0.312, X, 0, 2.2 },
			{ 0.4, 0.228, 0.365, 0.297, X - 0.004, 0, 2.1 },
			{ 0.47, 0.22, 0.29, 0.283, X - 0.008, 0, 2 },
			{ 0.56, 0.217, 0.26, 0.27, X - 0.014, 0, 2 },
			{ 0.63, 0.222, 0.262, 0.268, X - 0.018, 0, 2 },
			{ 0.632, 0.247, 0.287, 0.293, X - 0.018, 0, 2 },
			{ 0.7, 0.262, 0.302, 0.306, X - 0.02, 0, 2 },
			{ 0.745, 0.266, 0.306, 0.31, X - 0.02, 0, 2 },
			{ 0.745, 0.228, 0.265, 0.27, X - 0.02, 0, 2 },
			{ 0.62, 0.2, 0.225, 0.235, X - 0.02, 0, 2 },
		}
		local rows, first, cuff = ROWS, 3, 12
		if w.far then
			rows = { ROWS[2], ROWS[3], ROWS[6], ROWS[8], ROWS[11], ROWS[13], ROWS[14], ROWS[15] }
			first, cuff = 1, 6
		end
		local count = #rows
		local boot = Loft.make(rows, {
			sides = if w.far then 10 else 20,
			top = w.far,
			crisp = 58,
			colour = function(row)
				if row <= first then
					return berry
				elseif not w.far and row == cuff - 1 then
					return w.ink
				elseif row == (if w.far then cuff else cuff + 1) then
					return berry
				end
				return cream
			end,
			lift = function(degrees, i)
				if i <= 2 and not w.far then
					return arch(degrees)
				elseif i >= cuff + 1 and i < count then
					return points(degrees)
				end
				return 0
			end,
		})
		if not w.far then
			-- Between sole and boot; the bow under the sole.
			Cut.split(boot, function(_, y)
				return 0.012 - abs(y - 0.106)
			end, w.ink)
			-- Under the fold.
			Cut.split(boot, function(_, y)
				return 0.013 - abs(y - 0.627)
			end, w.ink)
			local wing = Cut.poly({
				{ 0.02, 0.02 },
				{ 0.1, 0.085 },
				{ 0.155, 0.07 },
				{ 0.165, 0 },
				{ 0.155, -0.07 },
				{ 0.1, -0.085 },
				{ 0.02, -0.02 },
			})
			local ends = Cut.poly({
				{ 0.01, -0.02 },
				{ 0.05, -0.03 },
				{ 0.115, -0.17 },
				{ 0.075, -0.155 },
				{ 0.045, -0.19 },
			})
			Cut.split(boot, function(x, y, z)
				if y > 0.026 then
					return -0.3
				end
				local u, v = abs(x - X), -z - 0.23
				return max(wing(u, v), ends(u, v), 0.036 - math.sqrt(u * u + v * v))
			end, cream)
		end
		local place, follow = w.Figure.bind("righthip"):Inverse(), Foot.bind(w)
		w:Put(boot, {
			name = "boot",
			on = "leg",
			at = place,
			bind = follow,
			line = INK,
			far = true,
			thin = if w.far then false else 1.5,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					if y < 0.026 then
						return -1
					elseif y < 0.106 then
						return max(0.045 - y, X - 0.19 - x)
					end
					return max(
						0.165 - y,
						X - 0.165 - x - 0.05 * (y - 0.3),
						-- Under the fold, and two creases at the ankle.
						min(y - 0.585, 0.632 - y),
						if z > 0 then 0.014 - abs(y - 0.43 - 0.2 * (z - 0.2)) - 0.03 * abs(x - X) else -1
					)
				end,
			},
		})
		w:Put(
			Puff.at(
				Star.make(w, { r = 0.1, deep = 0.075, gold = c.metal }),
				CFrame.new(X - 0.012, 0.53, -0.325) * CFrame.Angles(math.rad(16), 0, math.rad(6))
			),
			{
				name = "star",
				on = "leg",
				at = place,
				bind = follow,
				finish = "gold",
				line = 0.026,
				far = false,
				thin = false,
				tones = false,
			}
		)

		-- ── The wings ──
		local chains = {}
		for side = 1, -1, -2 do
			local m = V(side, 1, 1)
			chains[side] = w:Chain({
				name = "heel",
				kind = "own",
				side = side,
				above = if side > 0 then "rightankle" else "leftankle",
				points = { ROOT * m, (ROOT + V(0.2, 0.15, 0.2)) * m },
				from = { 0 },
				move = function(_, s: any): CFrame
					local own, t = s.own, s.time
					-- She jumps: the air comes from above all at once. Two strokes.
					if s.jolt.Y < -60 and t - (own.at or -9) > 0.7 then
						own.at = t
					end
					local since = t - (own.at or -9)
					local hop = if since < 0.5 then math.sin(since / 0.5 * 4 * math.pi) * 30 else 0
					local fly = 13 * math.sin(t * 17 + s.side) * s.flat
					local rest = 3 * math.sin(t * 2.1 + s.side) * (1 - s.flat)
					return s.side == 1 and w.Move.turn(0, hop + fly + rest, 0)
						or w.Move.turn(0, -(hop + fly + rest), 0)
				end,
			})
		end
		local OUT = V(0.72, 0, 0.7).Unit
		local at = CFrame.fromMatrix(ROOT, OUT, Vector3.yAxis, OUT:Cross(Vector3.yAxis))
		-- { long, half as wide, turned up, how far out of the plane }
		local FEATHERS = { { 0.27, 0.058, 8, 0.03 }, { 0.32, 0.062, 38, 0.012 }, { 0.36, 0.066, 68, -0.006 } }
		local dark = Cut.shade(c.metal, 0.8)
		for i, one in FEATHERS do
			local long, half = one[1], one[2]
			local feather = Puff.make({
				line = if w.far
					then {
						{ 0, -half * 0.5 },
						{ long * 0.75, -half },
						{ long, 0 },
						{ long * 0.72, half },
						{ 0, half * 0.5 },
					}
					else {
						{ -0.02, -half * 0.45 },
						{ long * 0.4, -half * 0.95 },
						{ long * 0.8, -half },
						{ long * 0.97, -half * 0.45 },
						{ long, half * 0.25 },
						{ long * 0.82, half * 0.95 },
						{ long * 0.4, half },
						{ -0.02, half * 0.45 },
					},
				deep = 0.055,
				rim = 0.5,
				steps = {},
				middle = { long * 0.55, 0 },
				colour = c.metal,
			})
			Cut.split(feather, function(x, y)
				return -half * 0.35 - y + 0.02 * math.sin(x * 9)
			end, dark)
			w:Put(Puff.at(feather, at * CFrame.new(0, 0, one[4]) * CFrame.Angles(0, 0, math.rad(one[3]))), {
				name = "wing",
				pair = true,
				bind = function(x: number, _, _, to: { number }): number
					to[1], to[2] = chains[if x > 0 then 1 else -1].bones[1], 1
					return 1
				end,
				finish = "gold",
				line = if w.far then 0.016 else 0.026,
				far = i > 1,
				thin = false,
				tones = false,
			})
		end
		w:Cover(
			Field.pair(Field.column({ { -0.1, 0.34, 0.66, 0.44, X }, { 0.69, 0.33, 0.6, 0.44, X } }, 0.01))
		)
		done()
	end,
}
