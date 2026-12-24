--!native
--[[
	One More: knitted by the people at the fires. She gets it after her first win there, one hand long, and for each fire in her longest
	row they knit one hand to it. This is the roll round her neck and nothing else; what hangs on it is as long as she has earned, and
	is moved by Build/OneMore. (In the wardrobe, where nobody asks how long, it has one short end.)
]]
local Build = script.Parent.Parent.Parent.Build
local Scarf = require(Build.Scarf)
local abs, max, min, floor = math.abs, math.max, math.min, math.floor

local WOOL, LIGHT, DEEP, CREAM = 0xF2674B, 0xFF9A7A, 0xB23A44, 0xFFF3DC

return {
	id = "onemore",
	slot = "neck",
	name = "One More",
	tier = 3,
	channels = {},
	row = true, -- as long as her row: Build/OneMore hangs on it
	make = function(w)
		local s = Scarf.new(w, { stiff = 0.3, wind = 0.8, heavy = 0.7 })
		s:Roll({
			cloth = { WOOL, CREAM },
			deep = DEEP,
			folds = false,
			paint = {
				{
					-- Knitted: V beside V, three rows of them round each turn.
					function(a, v, _, _, _, index)
						if index == 2 and abs(v) > 60 then
							return -1
						end
						local row = floor((v + 90) / 44)
						local high = ((v + 90) / 44) % 1 -- 0 at its point .. 1
						local u = ((a + (if row % 2 == 0 then 0 else 9)) / 18) % 1 - 0.5
						if v < -52 or v > 100 then
							return -1
						end
						return min(
							0.021 - 0.012 * (1 - high) - abs(abs(u) - 0.3 * high) * 0.16,
							0.05 * min(high - 0.06, 0.94 - high) * 4
						)
					end,
					LIGHT,
				},
			},
		})
		s:Tail(1, {
			cloth = WOOL,
			deep = DEEP,
			wide = 0.42,
			cells = { { 0, 0.05, 0.1, 0.15 }, 2 },
			few = 2,
			paint = {
				{
					function(_, d, u)
						return max(-1, 0.02 - abs((u * 26) % 1 - 0.5 - abs(d) * 2.4) * 0.05)
					end,
					LIGHT,
				},
			},
			folds = false,
		})
	end,
}
