-- What Plush Hills got after its budget was full (WorldPlush has 72,000 triangles): the things of its games.
local Plush = require(game:GetService("ReplicatedStorage").Systems.WorldPlush.Plush) :: any

local BUTTER, LILAC, CREAM = Plush.BUTTER, Plush.LILAC, Plush.CREAM

return {
	-- The headboard of the bed, one field of it, 236 wide and 178 high: padded, with buttons where the seams cross, and a roll along
	-- its curved top. Looks to +z; what stands beside it carries on.
	["plush/headboard"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local top = {
				{ -118, 112 },
				{ -98, 146 },
				{ -54, 168 },
				{ 0, 176 },
				{ 54, 168 },
				{ 98, 146 },
				{ 118, 112 },
			}
			local edge = { { -118, 0 } }
			for _, point in top do
				table.insert(edge, point)
			end
			table.insert(edge, { 118, 0 })
			local board = Shape.slab(edge, 22, { puff = 12, rings = 1, colour = 0xF7A8C4 }):Soft(180)
			local WIDE = 78 -- from button to button
			local function lines(way: number)
				return function(x: number, y: number): number
					local across = (x * 0.707 + way * (y - 30) * 0.707) / WIDE / 0.707
					return (across - math.round(across)) * WIDE * 0.707
				end
			end
			local pieces = Plush.craft(make, board, {
				unit = 120,
				grain = 1.6,
				fine = 0.7,
				depth = 0.07,
				stitch = 0.13,
				seams = { lines(1), lines(-1) },
				thread = 0xFFE9F1,
			})
			local more = Shape.new()
			for row = 0, 3 do
				for col = -1, 1 do
					local x, y = (col + (row % 2) * 0.5) * WIDE, 30 + row * WIDE / 2
					if math.abs(x) < 104 and y < 158 - math.abs(x) * 0.3 then
						more:Add(
							Plush.button(
								Shape,
								17,
								if (row + col) % 2 == 0 then BUTTER else Plush.MINT,
								Plush.RED
							),
							x,
							y,
							17
						)
					end
				end
			end
			local roll = {}
			for i, point in top do
				roll[i] = { point[1], point[2] + 4, 0 }
			end
			more:Add(Plush.limb(Shape, roll, 15, LILAC, 9))
			for _, side in { -1, 1 } do
				more:Add(Plush.pompom(Shape, 38, CREAM, 3, 2), side * 118, 114, 0)
			end
			return make.Craft.pieces(pieces, Plush.plain(make, more))
		end,
	},
}
