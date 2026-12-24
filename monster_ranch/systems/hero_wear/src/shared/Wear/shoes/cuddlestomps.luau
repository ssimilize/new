--!native
-- Cuddle Stomps: padded monster feet with three big claws of cream felt. They could flatten a town of cardboard.
local Egg = require(script.Parent.Parent.Parent.Build.Egg)
local Foot = require(script.Parent.Parent.Parent.Build.Foot)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local V = Vector3.new

local INK = 0.036

return {
	id = "cuddlestomps",
	slot = "shoes",
	name = "Cuddle Stomps",
	set = "tinyterror",
	tier = 2,
	channels = { "main", "second" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local X = 0.468 -- (its ink stays off the middle: Build/Foot)
		local foot = Field.column({
			{ 0.02, 0.36, 0.53, 0.41, X, 0, 2.4 },
			{ 0.1, 0.4, 0.59, 0.46, X, 0, 2.4 },
			{ 0.24, 0.415, 0.61, 0.475, X, 0, 2.35 },
			{ 0.38, 0.4, 0.57, 0.46, X, 0, 2.3 },
			{ 0.5, 0.35, 0.47, 0.41, X, 0, 2.2 },
			{ 0.6, 0.27, 0.34, 0.33, X },
			{ 0.68, 0.18, 0.22, 0.22, X },
		}, 0.08)
		local upper = w.Skin.over(
			foot,
			{ X - 0.5, -0.02, -0.75, X + 0.5, 0.78, 0.6 },
			if w.far then 0.2 else 0.15,
			{ colour = c.main }
		)
		-- Pads under the sole, where the sky sees them.
		if not w.far then
			local PADS = {
				{ 0, 0.12, 0.17, 0.14 },
				{ -0.2, -0.16, 0.075, 0.095 },
				{ 0, -0.24, 0.08, 0.1 },
				{ 0.2, -0.16, 0.075, 0.095 },
			}
			Cut.split(upper, function(x, y, z)
				if y > 0.05 then
					return -0.1
				end
				local best = -0.3
				for _, o in PADS do
					best = math.max(
						best,
						(1 - math.sqrt(((x - X - o[1]) / o[3]) ^ 2 + ((z - o[2]) / o[4]) ^ 2)) * o[3]
					)
				end
				return best
			end, c.second)
		end
		local leg = w.Figure.bind("righthip"):Inverse()
		local follow = Foot.bind(w)
		w:Put(upper, {
			name = "foot",
			on = "leg",
			at = leg,
			bind = follow,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return math.max(
						0.13 + 0.02 * math.sin(z * 9) - y,
						X - 0.3 - x,
						y - 0.56,
						z - 0.33 + 0.2 * y
					)
				end,
			},
		})
		local claws = Egg.make(w, {
			{
				at = V(X - 0.27, 0.225, -0.49),
				r = { 0.122, 0.205, 0.13 },
				turn = CFrame.Angles(math.rad(10), math.rad(-12), 0),
				top = 0.9,
			},
			{
				at = V(X + 0.005, 0.245, -0.57),
				r = { 0.15, 0.228, 0.145 },
				turn = CFrame.Angles(math.rad(10), 0, 0),
				top = 0.9,
			},
			{
				at = V(X + 0.285, 0.225, -0.44),
				r = { 0.13, 0.208, 0.15 },
				turn = CFrame.Angles(math.rad(8), math.rad(30), 0),
				top = 0.9,
			},
		}, { colour = c.second, sides = if w.far then 5 else 9, rings = if w.far then 3 else 5 })
		w:Put(claws, {
			name = "claws",
			on = "leg",
			at = leg,
			bind = follow,
			line = INK,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(_, y: number, z: number): number
					return 0.11 - y + 0.12 * (z + 0.5)
				end,
			},
		})
		w:Cover(Field.pair(Field.grow(foot, 0.03)))
	end,
}
