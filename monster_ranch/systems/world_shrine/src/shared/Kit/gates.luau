-- The red gates: a large one for the row up the sky, and the light that runs along it when somebody comes.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Feast = require(script.Parent.Parent.Feast)

local WIDE, HIGH, THICK = 54, 58, 5

return Far.Recipes(
	Skin.matte({
		-- 54 studs between its feet, 58 high; the middle of its opening is 28 over its foot.
		["shrine/gate"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local gate, hooks = Feast.gate(Shape, WIDE, HIGH, THICK)
				local rope, hung = Feast.rope(Shape, WIDE * 0.47, HIGH * 0.74, 2.6, 1, 4)
				gate:Add(rope)
				local pieces = make.Craft.toon(gate, {
					unit = 20,
					line = 0.42,
					strokes = 0,
					shine = false,
					shade = 0.32,
					ink = Feast.INK,
				})
				pieces[1].shape:Add(Feast.crest(Shape, HIGH, THICK))
				pieces[1].shape:Add(hung)
				local light = Shape.new()
				for side = -1, 1, 2 do
					local lamp, cap = Feast.lantern(Shape, 7, { ribs = 2, sides = 8, mark = Feast.LACQUER })
					local x, y = side * hooks[2][1], hooks[2][2] - 5.2
					light:Add(lamp, x, y, 0)
					pieces[1].shape:Add(cap:Minor(), x, y, 0)
				end
				return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
			end,
		},
	}),
	{},
	{ ["shrine/gate"] = 0.012 }
)
