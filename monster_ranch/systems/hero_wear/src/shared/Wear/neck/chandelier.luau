--!native
-- Chandelier Collar: cut stones all around her neck, the largest in front, small ones between them.
-- All places are read off the sheet (tools/cells.py gemqueen grid 3.4 0).
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local Gem = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Gem)

-- around in degrees, half as wide, above, below, how low it lies
local STONES = {
	{ 0, 0.175, 0.2, 0.31, -0.02 },
	{ 34, 0.16, 0.17, 0.25, 0.01 },
	{ 64, 0.155, 0.16, 0.22, 0.05 },
	{ 93, 0.155, 0.16, 0.2, 0.08 },
	{ 124, 0.155, 0.16, 0.2, 0.09 },
	{ 158, 0.155, 0.16, 0.2, 0.09 },
}

return {
	id = "chandelier",
	slot = "neck",
	name = "Chandelier Collar",
	set = "gemqueen",
	tier = 3,
	channels = { "metal" },
	make = function(w)
		local tone = Gem.tones(w)
		local other = { white = tone.pale, pale = tone.white, mid = tone.deep, deep = tone.mid }
		local bind = Skirt.close(w)
		-- The widest place of a stone on the slope from her neck to her shoulders.
		local function place(turn: number, rise: number, far: number): CFrame
			local a = math.rad(turn)
			local s, k = math.sin(a), math.cos(a)
			local wide, deep = 0.5 + far, (if k > 0 then 0.44 else 0.4) + far
			return CFrame.new(s * wide, 2.83 + rise, -k * deep)
				* CFrame.Angles(0, math.pi - math.atan2(s * deep, k * wide), 0)
				* CFrame.Angles(math.rad(-26 - 26 * s * s), 0, 0)
		end
		for i, one in STONES do
			for side = 1, -1, -2 do
				local turn = one[1] * side
				if turn == 0 and side < 0 then
					continue
				end
				Gem.put(w, {
					wide = one[2],
					up = one[3],
					down = one[4],
					top = 0.6,
					deep = 0.06,
					tone = if i % 2 == 0 and side > 0 then other else tone,
					at = place(turn, one[5], 0),
				}, { bind = bind, far = i % 2 == 1, line = 0.028 })
			end
		end
		-- The ring they hang on.
		local ring = w.Loft.make({
			{ 2.94, 0.45, 0.42, 0.395 },
			{ 3.0, 0.41, 0.39, 0.37 },
			{ 3.06, 0.325, 0.315, 0.32 },
			{ 3.05, 0.28, 0.275, 0.28 },
		}, {
			sides = if w.far then 10 else 22,
			bottom = false,
			top = false,
			crisp = 20,
			colour = function(row, degrees)
				return if (math.floor(degrees / 360 * 22) + row) % 2 == 0 then tone.pale else tone.mid
			end,
			lift = function(degrees)
				return -0.03 * math.cos(math.rad(degrees))
			end,
		})
		w:Put(ring, { name = "ring", finish = "night", sheet = false, bind = bind, line = 0.028, far = true })
	end,
}
