--!native
--[[
	Broken Light: the scarf of her first last light. It is cut, not sewn: a ring of facets, and behind it panes of glass on a thread, each a
	little smaller than the one before. Out of the last pane of the short end comes all that was in the white.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Scarf = require(Build.Scarf)
local Weather = require(Build.Weather)
local Small = require(Systems.HeroHair.Build.Small)
local abs, floor, max, rad = math.abs, math.floor, math.max, math.rad

local PALE = { 0xFFFFFF, 0xFFD3F3, 0xCFE6FF, 0xFFF4C9, 0xD6FFF0, 0xE2D6FF }
local CLEAR = { 0xFF9DF0, 0x9CC4FF, 0x8FF0DC, 0xFFE58A, 0xC7A4FF, 0xFFB3C8 }

return {
	id = "prismscarf",
	slot = "neck",
	name = "Broken Light",
	tier = 5,
	channels = {},
	make = function(w)
		local s = Scarf.new(w, { stiff = 0.26, damp = 0.3, heavy = 0.7, wind = 0.9 })
		s:Roll({
			cloth = function(row, degrees)
				return if (row + floor(degrees / 30)) % 4 == 0
					then CLEAR[(row + floor(degrees / 30) * 2) % 6 + 1]
					else PALE[(row * 2 + floor(degrees / 30) * 5) % 6 + 1]
			end,
			sides = 12,
			crisp = 5,
			folds = false,
			tones = false,
			line = 0.03,
		})
		for n = 1, 2 do
			local many = if w.far then 3 elseif n == 1 then 7 else 4
			-- The thread they hang on.
			s:Tail(n, {
				cloth = 0xFFFFFF,
				wide = 0.07,
				thick = 0.03,
				tones = false,
				folds = false,
				line = 0.02,
				cells = { { 0, 0.2, 0.4, 0.6, 0.8, 1 }, 1 },
			})
			for i = 1, many do
				local u = 0.1 + 0.88 * (i - 0.4) / many
				local r = (if n == 1 then 0.36 else 0.3)
					* (1 - 0.42 * (i - 1) / math.max(many - 1, 1))
					* (if w.far then 1.3 else 1)
				local lean = if i % 2 == 0 then 0.22 else -0.18
				local pane = Small.slab(w, {
					{ lean * r, 0.92 * r },
					{ 0.62 * r, 0.18 * r },
					{ -lean * r, -0.98 * r },
					{ -0.62 * r, -0.12 * r },
				}, {
					thick = 0.09,
					rim = 0.34,
					side = 0xFFFFFF,
					border = CLEAR[(i + n * 2) % 6 + 1],
					face = PALE[(i * 2 + n) % 6 + 1],
					middle = { 0.08 * r, 0.1 * r },
				})
				if not w.far then
					-- A window of light goes across every pane, at one slant.
					w.Cut.split(pane, function(x, y)
						return max(
							0.035 * r / 0.3 - abs(x + y * 0.55 + 0.02),
							0.011 - abs(x + y * 0.55 - 0.1 * r / 0.3)
						)
					end, 0xFFFFFF)
				end
				s:Put(
					pane,
					"pane",
					n,
					u,
					{ far = true, line = 0.028, turn = CFrame.Angles(0, 0, rad(-6 + 12 * (i % 2))) }
				)
			end
		end
		if not w.far then
			-- What comes out of it.
			for i, colour in Weather.RAINBOW do
				local a, b = rad(-26 + 9.5 * (i - 1)), rad(-26 + 9.5 * i)
				local long = 0.86 + 0.05 * (i % 2)
				s:Put(
					Small.slab(w, {
						{ 0, 0 },
						{ -math.cos(a) * long, math.sin(a) * -long },
						{ -math.cos(b) * long, math.sin(b) * -long },
					}, {
						thick = 0.03,
						side = colour,
						border = colour,
						face = colour,
						middle = { -math.cos((a + b) / 2) * long * 0.6, -math.sin((a + b) / 2) * long * 0.6 },
					}),
					"spectrum",
					2,
					1,
					{ finish = "flame", line = false }
				)
			end
		end
		s:Pin("prism")
	end,
}
