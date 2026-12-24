-- What burns at night on a thing of another kit (client/Lamps), its middle at 0.
return {
	-- The round window of a cottage with somebody at home: a pane of light, the cross of the frame before it, looks to +x.
	["toon/window_light"] = function(make)
		local Shape = make.Shape
		local pane = Shape.lathe({ { 0, 0.12 }, { 1.78, 0.02 } }, { sides = 8, colour = 0xFFD873 })
			:Turn(0, 0, -90)
		local frame = Shape.new()
		for _, turn in { 0, 90 } do
			frame:Add(
				Shape.box(Vector3.new(0.24, 0.42, 3.62), { colour = 0x8A5A2E }):Turn(turn, 0, 0),
				0.08,
				0,
				0
			)
		end
		return {
			make.Craft.piece(pane, "Neon", { light = true }),
			make.Craft.piece(frame, "SmoothPlastic"),
		}
	end,
}
