--[[
	Light that lies on the water, and what hangs in the canes. A light is skins over each other, each smaller than the one below, so that it
	has no edge. y is up, the water is at 0.
]]
local Face = require(script.Parent.Face)
local Night = require(script.Parent.Night)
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

local function heart(n: number): (Any) -> Any
	return function(make: Any)
		local at = Night.HEARTS[n]
		local pieces = {}
		for k = 0, 8 do
			local wide = at.r * (1 - k * 0.105)
			local shape = make.Shape.sheet(1, 1, {
				cells = { 32, 4 },
				thick = 0.08,
				colour = at.colour,
				at = function(u, v)
					local a = -u * 2 * math.pi
					local r = wide * v * (1 + 0.05 * math.sin(a * 3 + k))
					local x, z = math.sin(a) * r, math.cos(a) * r
					return x, Face.skin(at.x + x, at.z + z) - Face.skin(at.x, at.z) + 0.5 + k * 0.1, z
				end,
			})
			pieces[k + 1] = make.Craft.piece(shape, "Neon", { transparency = 0.91 })
		end
		return pieces
	end
end

return {
	-- Under a lamp: 60 across.
	["jelly/night_pool"] = function(make: Any)
		local pieces = {}
		for n = 0, 3 do
			pieces[n + 1] = flat(make, function()
				return 0
			end, function(a)
				return 30 * (1 - n * 0.23) * (1 + 0.04 * math.sin(a * 5 + n))
			end, n * 0.12, 0xFFFFFF, 0.86)
		end
		return pieces
	end,

	-- What shines from under Medusa: from her hem out over the lagoon, in waves like her scallops.
	["jelly/night_glow"] = {
		landmark = true,
		make = function(make: Any)
			local pieces = {}
			for n = 0, 7 do
				pieces[n + 1] = flat(make, function()
					return 96
				end, function(a)
					return (222 - n * 13.5) * (1 + 0.035 * math.abs(math.sin(a * 8)))
				end, n * 0.08, if n % 2 == 0 then 0x6FFFF0 else 0xFF8AD8, 0.9)
			end
			return pieces
		end,
	},

	-- One of the lights in her: skins over each other that follow her body, so that it has no edge. Its middle is its middle.
	["jelly/night_heart_1"] = heart(1),
	["jelly/night_heart_2"] = heart(2),
	["jelly/night_heart_3"] = heart(3),

	-- A kitten of light, 5 long, asleep on the crook of a cane, a paw down on each side. Amber, not yellow: as Neon a bright colour burns
	-- out to a white lump without a face (film of 24 Dec 2026). What is drawn on it does not shine.
	["jelly/light_kitten"] = function(make: Any)
		local Shape = make.Shape
		local body = Shape.ball(V(2.9, 2.3, 4.6), 4):Paint(0xD9821C):Soft(180)
		body:Add(Shape.ball(V(2.8, 2.4, 2.4), 4):Paint(0xEDA63A), 0, 0.3, 2.6)
		for _, side in { -1, 1 } do
			body:Add(
				Shape.lathe(
					{ { 0, 0 }, { 0.62, 0 }, { 0.36, 0.8 }, { 0, 1.15 } },
					{ sides = 14, colour = 0xC96A12 }
				)
					:Turn(0, 0, -side * 16),
				side * 0.8,
				1.1,
				2.6
			)
			for _, z in { 1.3, -1.4 } do -- the paws hang down
				body:Add(Shape.ball(V(0.85, 2.1, 0.95), 3):Paint(0xEDA63A), side * 1.3, -1.1, z)
			end
		end
		body:Add(
			Shape.tube({ { 0, 0, -2 }, { 0.4, -1.4, -2.8 }, { 0, -2.8, -2.6 }, { -0.7, -3.4, -2.2 } }, 0.36, {
				sides = 10,
				smooth = 4,
				cap = "round",
				colour = 0xC96A12,
			})
		)
		local solid = Shape.new()
		Goo.look(
			body,
			solid,
			Shape,
			{ y = 0.3, apart = 0.6, size = 0.5, wide = 0.6, low = 0.8, mood = "sleep" }
		)
		return { make.Craft.piece(body, "Neon", { light = true }), make.Craft.piece(solid, "SmoothPlastic") }
	end,
}
