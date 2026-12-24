--[[
	Light that lies on the water, and what hangs in the canes. A light is skins over each other, each smaller than the one below, so that it
	has no edge. y is up, the water is at 0.
]]
local Goo = require(game:GetService("ReplicatedStorage").Systems.WorldJelly.Goo)

type Any = any

local V = Vector3.new

local function flat(
	make: Any,
	from: (number) -> number,
	to: (number) -> number,
	y: number,
	colour: Any,
	clear: number
): Any
	local shape = make.Shape.sheet(1, 1, {
		cells = { 40, 1 },
		thick = 0.08,
		colour = colour,
		at = function(u, v)
			local a = -u * 2 * math.pi
			local r = from(a) + (to(a) - from(a)) * v
			return math.sin(a) * r, y, math.cos(a) * r
		end,
	})
	return make.Craft.piece(shape, "Neon", { transparency = clear })
end

return {
	-- Under a lamp: 60 across.
	["jelly/night_pool"] = function(make: Any)
		local pieces = {}
		for n = 0, 4 do
			pieces[n + 1] = flat(make, function()
				return 0
			end, function(a)
				return 30 * (1 - n * 0.18) * (1 + 0.04 * math.sin(a * 5 + n))
			end, n * 0.1, 0xFFFFFF, 0.88)
		end
		return pieces
	end,

	-- What shines from under Medusa: from her hem out over the lagoon, in waves like her scallops.
	["jelly/night_glow"] = {
		landmark = true,
		make = function(make: Any)
			local pieces = {}
			for n = 0, 5 do
				pieces[n + 1] = flat(make, function()
					return 96
				end, function(a)
					return (216 - n * 16) * (1 + 0.035 * math.abs(math.sin(a * 8)))
				end, n * 0.1, if n % 2 == 0 then 0x6FFFF0 else 0xFF8AD8, 0.88)
			end
			return pieces
		end,
	},

	-- A kitten of light, asleep over the crook of a cane, 5 long: its middle is where it hangs.
	["jelly/light_kitten"] = function(make: Any)
		local Shape = make.Shape
		local body = Shape.ball(V(3, 2.3, 4.4), 3):Paint(0xFFE9A8):Soft(180)
		body:Add(Shape.ball(V(2.7, 2.4, 2.4), 3):Paint(0xFFF3C8), 0, 0.2, 2.6)
		for _, side in { -1, 1 } do
			body:Add(
				Shape.lathe(
					{ { 0, 0 }, { 0.62, 0 }, { 0.36, 0.8 }, { 0, 1.15 } },
					{ sides = 8, colour = 0xFFD98A }
				)
					:Turn(0, 0, -side * 16),
				side * 0.8,
				1.1,
				2.6
			)
			for _, z in { 1.3, -1.4 } do -- the paws hang down
				body:Add(Shape.ball(V(0.8, 2, 0.9), 2):Paint(0xFFF3C8), side * 1.1, -1.4, z)
			end
		end
		body:Add(
			Shape.tube({ { 0, 0, -2 }, { 0.4, -1.4, -2.8 }, { 0, -2.8, -2.6 }, { -0.7, -3.4, -2.2 } }, 0.36, {
				sides = 6,
				smooth = 2,
				cap = "round",
				colour = 0xFFD98A,
			})
		)
		local solid = Shape.new()
		Goo.look(
			body,
			solid,
			Shape,
			{ y = 0.3, apart = 0.6, size = 0.5, wide = 0.6, low = 0.8, mood = "sleep" }
		)
		body:Add(solid)
		return { make.Craft.piece(body, "Neon", { light = true }) }
	end,
}
