--!native
--[[
	Shrunk in the Wash: knitted trousers that were two sizes larger this morning: a cable down each side, a rolled hem of wool over the
	knee. Below it striped stockings, the only pair the dryer has left her. Page: design/hero/lands/fluff.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Fluff = require(Build.Fluff)
local Tights = require(Build.Tights)
local atan2, abs, sin, floor, max = math.atan2, math.abs, math.sin, math.floor, math.max

local X = 0.31
local KNEE = 1.0

return {
	id = "shrunk",
	slot = "bottom",
	name = "Shrunk in the Wash",
	set = "tumbledry",
	tier = 3,
	channels = { "second", "main", "accent" },
	make = function(w)
		local c, mix, far = w.colours, w.Colour.mix, w.far
		local ink = w.ink
		Fluff.soft(w, function()
			local wool = c.second
			local light, shade, deep = mix(wool, 0xFFFFFF, 0.42), mix(wool, ink, 0.2), mix(wool, ink, 0.9)
			local STITCH, HIGH = if far then 0.16 else 0.082, if far then 0.15 else 0.076
			Tights.put(w, {
				colour = wool,
				paint = function(shape: any)
					w.Cut.split(shape, function()
						return 1
					end, function(x, y, z)
						local turn = atan2(abs(x) - X, -z)
						local u = turn * 0.29
						if y < KNEE then
							-- The stockings: rings, and a line under each.
							local k = (y - 0.05) / 0.2
							local d = k - floor(k)
							return if d < 0.09 then deep elseif d < 0.5 then c.accent else c.main
						end
						-- The cable at the outside: two ropes that change places.
						local side = u - 0.42
						local wave = 0.055 * sin(y * 15)
						local over = sin(y * 15 + math.pi / 2) > 0
						local a, b = abs(side - wave), abs(side + wave)
						local near, other = if over then a else b, if over then b else a
						if max(abs(side) - 0.12, 0) == 0 and not far then
							if near < 0.036 then
								return light
							elseif near < 0.05 then
								return deep
							elseif other < 0.036 then
								return light
							elseif other < 0.05 then
								return deep
							elseif abs(side) > 0.108 then
								return deep
							end
							return shade
						end
						-- Knitted: rows of small Vs.
						local n = u / STITCH
						local p = abs(n - floor(n) - 0.5) * 2 -- 0 in the middle of a stitch, 1 between two
						local v = (y - p * STITCH * 0.55) / HIGH
						local q = v - floor(v)
						return if q < 0.24
							then deep
							elseif q < 0.42 then shade
							elseif p < 0.16 then shade
							else wool
					end)
				end,
			})
			-- What is left of the length: rolled up over each knee.
			local hem = Fluff.new(w, {
				{ -0.1, 0.24 },
				{ -0.09, 0.32 },
				{ -0.01, 0.365 },
				{ 0.08, 0.325 },
				{ 0.1, 0.24 },
			}, { size = 0.23, seed = 4, deep = 0.035 })
			local roll =
				hem:Loft({ sides = if far then 8 else 20, colour = c.main, bottom = false, top = false })
			hem:Paint(roll, { colour = c.main })
			local at = w.Figure.bind("righthip"):Inverse() * CFrame.new(X, KNEE + 0.02, 0)
			w:Put(roll, {
				name = "hem",
				on = "leg",
				at = at,
				bind = "limb",
				line = 0.03,
				thin = false,
				far = true,
				tones = false,
			})
		end)
	end,
}
