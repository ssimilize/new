--[[
	The bridge over the south brook of Toon Meadows: the first place of the game where somebody is in the way.

	  toon/bridge    44 long along z, 20 wide, its walkway 5 over the brook; origin = the ground under its middle

	It has given in a little in the middle, because of who likes to sit there.
]]
local PLANK, DARK, ROPE, RED = 0xF2A65A, 0xC9713A, 0xFFF3DC, 0xFF5A66
local LONG, WIDE = 44, 20

local function high(z: number): number
	local k = z / (LONG / 2)
	return 5.4 * (1 - k * k) ^ 0.6 - 1.1 * math.exp(-(z / 7) ^ 2)
end

return {
	["toon/bridge"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local bridge = Shape.new()
			local count = 9
			for i = 1, count do
				local z = (i - (count + 1) / 2) * (LONG / count)
				local a, b = high(math.max(-21.9, z - 1.9)), high(math.min(21.9, z + 1.9))
				local crooked = math.sin(i * 12.9) * 2.4
				local plank = Shape.box(
					Vector3.new(WIDE + math.sin(i * 5.3) * 1.2, 0.95, LONG / count - 0.45),
					{ round = if i % 2 == 0 then 0.28 else 0 }
				)
					:Paint(if i % 3 == 0 then DARK else PLANK)
					:Turn(math.deg(math.atan2(a - b, 3.8)), crooked * 0.6, crooked * 0.5)
				bridge:Add(plank, 0, (a + b) / 2 - 0.35, z)
			end
			for _, side in { -1, 1 } do
				local x = side * (WIDE / 2 - 0.6)
				-- Two beams below carry it.
				local beam = {}
				for i = -2, 2 do
					local z = i * 10.6
					table.insert(beam, { x * 0.82, high(z) - 1.35, z })
				end
				bridge:Add(Shape.tube(beam, 0.75, { sides = 5, smooth = 1, colour = DARK }))
				-- Posts with red knobs, and a thick rope that hangs through; in the middle it is pushed outward.
				local rope = {}
				for i = -2, 2 do
					local z = i * 10
					local out = if i == 0 then side * 2.6 else 0
					local foot = high(z)
					local post = Shape.tube(
						{ { 0, -1.4, 0 }, { out * 0.5, 2.6, 0 }, { out, 5.4, 0 } },
						0.72,
						{ sides = 6, smooth = 1, colour = PLANK }
					)
					bridge:Add(post, x, foot, z)
					bridge:Add(Shape.ball(Vector3.new(2.1, 1.9, 2.1), 1):Paint(RED), x + out, foot + 6, z)
					table.insert(rope, { x + out, foot + 4.6, z })
					if i < 2 then
						local next = z + 5
						table.insert(
							rope,
							{ x + (if i == -1 or i == 0 then side * 1.3 else 0), high(next) + 2.9, next }
						)
					end
				end
				bridge:Add(Shape.tube(rope, 0.42, { sides = 5, smooth = 2, colour = ROPE }))
			end
			return make.Craft.toon(
				bridge,
				{ unit = 12, line = 0.2, strokes = 0, shine = false, shade = 0.22 }
			)
		end,
	},
}
