-- The stars the pets grazed together: nine sizes, from a handful to a hill. The one on top has a face.
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local RADIUS = { 1.5, 2.3, 3.2, 4.2, 5.2, 6.3, 7.5, 8.9, 10.6 }
local HIGH = { 0.5, 1.1, 1.9, 2.8, 3.7, 4.7, 5.8, 7.2, 9 }
local COUNT = { 3, 5, 6, 7, 8, 9, 10, 11, 12 }

local function star(Shape: any, size: number, colour: any): any
	return Shape.slab(Shape.Outline.star(5, size, size * 0.56), size * 0.42, { colour = colour })
end

local recipes = {}
for index = 1, 9 do
	recipes["toon/pile_" .. index] = function(make)
		local Shape = make.Shape
		local radius, high = RADIUS[index], HIGH[index]
		local size = 0.85 + 0.2 * index
		local pile, light = Shape.new(), Shape.new()
		if index > 1 then
			local mound = Shape.lathe({
				{ 0, high * 0.96 },
				{ radius * 0.4, high * 0.78 },
				{ radius * 0.78, high * 0.36 },
				{ radius, -0.1 },
			}, {
				sides = 9,
				colour = 0xFFC93C,
				wave = function(a)
					return 1 + 0.07 * math.sin(a * 3 + index) + 0.05 * math.sin(a * 5)
				end,
			})
			pile:Add(mound)
		end
		for i = 0, COUNT[index] - 1 do
			local share = (i + 0.7) / COUNT[index]
			local a = i * 2.4 + index
			local r = radius * (0.35 + 0.62 * share)
			local y = high * (1 - (r / radius) ^ 1.7) + size * 0.22
			local colour = if i % 4 == 1 then 0xFFE778 elseif i % 7 == 3 then 0xFFF3C4 else Ink.GOLD
			local big = size * (0.85 + 0.3 * math.sin(i * 5) ^ 2)
			local function lay(shape: any, one: any)
				one:Turn(0, 0, i * 25):Turn(-90 + 52 * (r / radius), 0, 0):Turn(0, 90 - math.deg(a), 0)
				shape:Add(one, math.cos(a) * r, y, math.sin(a) * r)
			end
			lay(pile, star(Shape, big, colour))
			-- A few have a core of light. The stars themselves stay solid: as light they would melt into one yellow blob.
			if i % 4 == 1 then
				lay(
					light,
					Shape.slab(Shape.Outline.star(5, big * 0.5, big * 0.28), big * 0.5, { colour = 0xFFE778 })
				)
			end
		end
		-- She stands on top and laughs.
		local top = size * 1.15
		local y = (if index == 1 then 0.2 else high * 0.96) + top * 0.72
		pile:Add(star(Shape, top, Ink.GOLD):Turn(-8, 0, 7), 0, y, 0)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.disc(Shape, top * 0.15, top * 0.27, Ink.INK, 8), side * top * 0.22, top * 0.1, 0)
			face:Add(
				Ink.disc(Shape, top * 0.2, top * 0.12, 0xFF9A5A, 6):Minor(),
				side * top * 0.4,
				-top * 0.08,
				0
			)
		end
		face:Add(Ink.mouth(Shape, top * 0.32, top * 0.2, { points = 6 }), 0, -top * 0.02, 0)
		local pieces = make.Craft.toon(
			pile,
			{ unit = radius * 1.4, line = 0.07 + 0.016 * index, strokes = 0, shine = false, shade = 0.13 }
		)
		pieces[1].shape:Add(face:Turn(-8, 0, 7), 0, y, top * 0.25)
		table.insert(pieces, make.Craft.piece(light, "Neon"))
		return pieces
	end
end
return recipes
