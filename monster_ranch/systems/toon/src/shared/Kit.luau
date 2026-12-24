-- What the toys of Toon Meadows need that no pack has. "toon/dent": a paw print, 5 across, pressed into the grass (origin on the ground).
return {
	["toon/dent"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local function pad(x: number, z: number, wide: number, long: number, turn: number)
			out:Add(
				Shape.lathe({ { 0, 0.09 }, { 0.38, 0.09 }, { 0.5, 0.02 }, { 0.5, -0.4 } }, {
					sides = 14,
					soft = 40,
					colour = 0xFFFFFF,
					open = true,
				})
					:Scale(wide, 1, long)
					:Turn(0, turn, 0),
				x,
				0,
				z
			)
		end
		pad(0, 0.75, 3.1, 2.5, 0)
		for i, x in { -1.95, -0.72, 0.72, 1.95 } do
			local outer = i == 1 or i == 4
			pad(x, if outer then -0.75 else -1.6, 1.05, 1.35, if outer then x * 9 else x * 4)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
}
