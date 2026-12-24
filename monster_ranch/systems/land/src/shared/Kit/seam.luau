-- What holds the Patchwork together: a stitch over the two rolls of a seam, and the button where four lands meet. Both stand on the
-- height of the border itself (the crease between the rolls), a stitch lies along x, across the seam.
local RED, DEEP = 0xFF5C62, 0xC92F48

local function yarn(Shape, points: { { number } }, thick: number, turns: number): any
	local thread = Shape.tube(points, thick, { sides = 8, smooth = 2, colour = RED, soft = 180 })
	-- two strands twisted around each other
	return thread:Paint(function(x, y, z)
		local wave = math.sin(x * turns + math.atan2(z, y - 2) * 2)
		return Shape.Colour.mix(RED, DEEP, math.clamp(wave * 1.6 - 0.5, 0, 1) * 0.75)
	end)
end

return {
	["toon/stitch"] = function(make)
		local Shape = make.Shape
		local thread = yarn(Shape, {
			{ -17, -2.5, 0 },
			{ -15.5, 1.8, 0 },
			{ -10.5, 4.3, 0 },
			{ 0, 4.7, 0 },
			{ 10.5, 4.3, 0 },
			{ 15.5, 1.8, 0 },
			{ 17, -2.5, 0 },
		}, 1.25, 0.9)
		return { make.Craft.piece(thread, "SmoothPlastic") }
	end,
	-- 46 across, sewn on with a cross.
	["toon/button"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local plate = Shape.lathe({
				{ 0, 5.4 },
				{ 15, 5.4 },
				{ 17.5, 6.2 },
				{ 19, 8 },
				{ 21.5, 8.4 },
				{ 23, 6.6 },
				{ 22.4, 3.4 },
				{ 20, 1 },
				{ 0, -4 },
			}, { sides = 36, smooth = 1, soft = 180, colour = 0x4FC3F7 })
			plate:Paint(function(x, y, z)
				return Shape.Colour.mix(0x2C8FE0, 0x7FE0FF, math.clamp((y - 1) / 7 + (x - z) / 160, 0, 1))
			end)
			local pieces =
				make.Craft.toon(plate, { unit = 26, line = 0.7, strokes = 0, shade = 0.24, shine = false })
			local out = pieces[1].shape
			for _, side in { -1, 1 } do
				for _, front in { -1, 1 } do
					out:Add(
						Shape.lathe(
							{ { 0, 0.3 }, { 2.6, 0.3 }, { 2.9, -0.4 } },
							{ sides = 12, colour = 0x1D3F78, open = true }
						),
						side * 5.4,
						5.5,
						front * 5.4
					)
				end
			end
			for _, turn in { 45, -45 } do
				local thread = yarn(Shape, {
					{ -7.6, 4, 0 },
					{ -6.6, 6.6, 0 },
					{ 0, 7.8 + turn / 90, 0 },
					{ 6.6, 6.6, 0 },
					{ 7.6, 4, 0 },
				}, 1.3, 1.1)
				out:Add(thread:Turn(0, turn, 0))
			end
			return pieces
		end,
	},
}
