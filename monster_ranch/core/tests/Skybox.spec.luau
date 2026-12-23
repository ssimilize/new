-- How a painted sky is folded into the six faces of a skybox. The engine's own way round was measured in Studio with a sky
-- of compass lines (design/engine-facts.md); no headless picture can show a fault here, so the numbers stand in this file.
local Canvas = require("../client/Stage/Sky/Canvas")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Color3 = t.Roblox.Color3

	describe("Painted sky", function()
		it("turns the faces overhead and underfoot so that they fit the walls", function()
			local canvas = Canvas.new(512)
			local dark, light = Color3.new(), Color3.new(1, 1, 1)
			canvas:Sweep({ { -90, dark }, { 90, dark } })
			canvas:Line({ 90, -80, 90, 80 }, 14, light) -- one stripe towards +X, from below to above
			local side = 128
			local faces = canvas:Faces(side)
			local function lit(face: string, x: number, y: number): boolean
				local wide = if face == "Up" or face == "Down" then side // 2 else side
				local at = (math.floor(y * (wide - 1) + 0.5) * wide + math.floor(x * (wide - 1) + 0.5)) * 4
				return buffer.readu8(faces[face], at) > 128
			end
			-- The wall towards +X (the engine calls it Left) has the stripe from edge to edge, the others have none.
			for y = 0, 1, 0.25 do
				expect(lit("Left", 0.5, y)).toBe(true)
				for _, other in { "Front", "Back", "Right" } do
					expect(lit(other, 0.5, y)).toBe(false)
				end
			end
			-- { face, the edge the stripe reaches } as x, y of the picture
			for _, row in { { "Up", 0.5, 0 }, { "Down", 0.5, 1 } } do
				local face, x, y = row[1] :: string, row[2] :: number, row[3] :: number
				expect(lit(face, x, y)).toBe(true)
				expect(lit(face, x, 1 - y)).toBe(false)
				expect(lit(face, 0, 0.5)).toBe(false)
				expect(lit(face, 1, 0.5)).toBe(false)
			end
		end)
	end)
end
