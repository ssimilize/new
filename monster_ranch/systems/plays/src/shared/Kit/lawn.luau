--[[
	  plays/lawn       the round lawn: mown like a sun, a soft striped roll around it. Its middle lies at the origin, y = 0 is the grass
	  plays/cushion    a fat round cushion, 12 across, 3.4 high, to come down on
	  plays/plinth     4.6 high: the best of the last match stands on it in gold
	  plays/lamp       a round lamp on a short stem, 5 high: twelve of them are the clock of a round
	  plays/lamp_on    its light, for the same place
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Plays.Config)
local Tint = require(ReplicatedStorage.Systems.Plays.Tint)
local Bits = require(ReplicatedStorage.Systems.Decor.Bits)

local LIGHT, DARK, HEART = 0x7EDB5A, 0x5CC247, 0xA6EC6B
local ROSE, CREAM = 0xFF6F91, 0xFFF3DC
local SIDES = 64

-- Rings of a turned body, each field with a colour of its own: tint(i, ring) for i = 0 .. SIDES - 1.
local function rings(Shape, profile, tint)
	local out = Shape.new()
	local Colour = Shape.Colour
	local rows = {}
	for n, at in profile do
		rows[n] = {}
		for i = 0, SIDES - 1 do
			local a = i / SIDES * 2 * math.pi
			rows[n][i] = if at[1] == 0 and i > 0
				then rows[n][0]
				else out:Vertex(math.sin(a) * at[1], at[2], math.cos(a) * at[1])
		end
	end
	for n = 1, #profile - 1 do
		for i = 0, SIDES - 1 do
			local k = (i + 1) % SIDES
			local a, b, c, d = rows[n][i], rows[n + 1][i], rows[n + 1][k], rows[n][k]
			local colour = Colour.of(tint(i, n))
			out:Triangle(a, b, c, colour, 0, 0)
			if profile[n][1] > 0 then
				out:Triangle(a, c, d, colour, 0, 0)
			end
		end
	end
	return out
end

return {
	["plays/lawn"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local R, D = Config.RIM, Config.RIDGE
			local grass = rings(
				Shape,
				{ { 0, 0 }, { 9, 0 }, { 10, 0 }, { 24, 0 }, { 38, 0 }, { R - 5, 0 } },
				function(i, n)
					if n == 1 then
						return HEART
					elseif n == 2 then
						return CREAM -- a white ring round the middle, where the thing stands
					end
					return if (math.floor(i / 4) + n) % 2 == 0 then LIGHT else DARK
				end
			)
			-- a fat striped roll, its height what Rules.floor says
			local roll = rings(Shape, {
				{ R - 5, -0.05 },
				{ R - 4, D * 0.12 },
				{ R - 2.6, D * 0.5 },
				{ R - 1, D * 0.92 },
				{ R + 1, D * 0.92 },
				{ R + 2.6, D * 0.5 },
				{ R + 4, D * 0.12 },
				{ R + 5, -0.05 },
			}, function(i)
				return if math.floor(i / 4) % 2 == 0 then ROSE else CREAM
			end)
			-- what holds it up where the land lies lower
			local foot = rings(Shape, {
				{ R + 5, 0 },
				{ R + 7, -0.5 },
				{ R + 10, -2.4 },
				{ R + 13, -5 },
				{ R + 13.5, -14 },
			}, function(_, n)
				return if n < 3 then DARK else 0x4BA63F
			end)
			return make.Craft.pieces(
				make.Craft.toon(
					grass:Add(foot),
					{ unit = 30, line = 0.2, strokes = 0, shade = 0, shine = false, treads = 0.3 }
				),
				make.Craft.toon(
					roll,
					{ unit = 20, line = 0.3, strokes = 0, shade = 0.12, shine = false, treads = 0.3 }
				)
			)
		end,
	},
	["plays/cushion"] = function(make)
		local Shape = make.Shape
		local cushion = Shape.lathe({
			{ 0, 3.1 },
			{ 1, 2.9 },
			{ 3.6, 3.5 },
			{ 5.4, 2.7 },
			{ 6, 1.7 },
			{ 5.4, 0.6 },
			{ 3.6, 0 },
			{ 0, 0 },
		}, {
			sides = 32,
			colour = 0x6C7BFF,
			wave = function(a, share)
				return if share < 0.75 then 1 + 0.025 * math.sin(a * 8) else 1
			end,
		})
		Tint(cushion, 0xFFD23F, function(x, _, z)
			return math.sin(math.atan2(x, z) * 4) > 0
		end)
		for i = 0, 3 do -- tassels
			local a = (i + 0.5) / 4 * 2 * math.pi
			cushion:Add(
				Shape.ball(Vector3.new(1.2, 1.2, 1.2), 2):Paint(ROSE),
				math.sin(a) * 6,
				1.7,
				math.cos(a) * 6
			)
		end
		cushion:Add(Shape.ball(Vector3.new(1.9, 1, 1.9), 2):Paint(ROSE), 0, 3.2, 0)
		return make.Craft.toon(cushion, { unit = 7, line = 0.16, strokes = 0, shade = 0.18 })
	end,
	["plays/plinth"] = function(make)
		local Shape = make.Shape
		local foot = Shape.lathe({
			{ 0, 4.6 },
			{ 4, 4.6 },
			{ 4.5, 4.2 },
			{ 4.1, 3.6 },
			{ 3.7, 3.05 },
			{ 3.75, 1.95 },
			{ 4, 1.6 },
			{ 5.4, 0.8 },
			{ 5.7, -1 },
		}, { sides = 24, colour = CREAM })
		Tint(foot, ROSE, function(_, y)
			return math.abs(y - 2.5) < 0.5
		end)
		for i = 0, 6 do -- a garland of buttons
			local a = i / 7 * 2 * math.pi
			foot:Add(
				Shape.ball(Vector3.new(0.9, 0.9, 0.5), 2):Paint(0xFFD23F):Turn(0, math.deg(a), 0),
				math.sin(a) * 3.8,
				2.5,
				math.cos(a) * 3.8
			)
		end
		return make.Craft.toon(foot, { unit = 9, line = 0.18, strokes = 0, shade = 0.16 })
	end,
	["plays/lamp"] = function(make)
		local Shape = make.Shape
		local lamp = Shape.tube(
			{ { 0, -2, 0 }, { 0.12, 1.4, 0 }, { 0, 3, 0 } },
			0.32,
			{ sides = 6, smooth = 1, colour = 0x7A4B8C }
		)
		lamp:Add(
			Shape.lathe({ { 0, 0.7 }, { 1.1, 0.35 }, { 1.2, 0 }, { 0, 0 } }, { sides = 12, colour = ROSE }),
			0,
			2.8,
			0
		)
		lamp:Add(Shape.ball(Vector3.new(2.1, 2.1, 2.1), 3):Paint(0x8E86A8), 0, 4.2, 0)
		return make.Craft.toon(lamp, { unit = 3, line = 0.11, strokes = 0, shade = 0.22 })
	end,
	["plays/lamp_on"] = function(make)
		local ball = make.Shape.ball(Vector3.new(2.34, 2.34, 2.34), 3):Paint(0xFFD23F):Move(0, 4.2, 0)
		return { make.Craft.lamp(ball, { depth = 0.3 }) }
	end,
	-- what the best wear: a rosette with two tails, 1 across, facing +z
	["plays/rosette"] = function(make)
		local Shape = make.Shape
		-- ten petals, turned in one piece: a wave for their edges, a colour for every second one
		local bow = Shape.lathe(
			{ { 0, 0.09 }, { 0.3, 0.1 }, { 0.46, 0.04 }, { 0.44, -0.04 }, { 0, -0.05 } },
			{
				sides = 40,
				colour = 0xFF9DB4,
				wave = function(a, share)
					return if share > 0.3 and share < 0.95 then 0.9 + 0.2 * math.abs(math.sin(a * 5)) else 1
				end,
			}
		)
		Tint(bow, ROSE, function(x, _, z)
			return math.floor((math.atan2(x, z) / (2 * math.pi) + 1) * 10) % 2 == 0
		end)
		bow:Turn(90, 0, 0):Move(0, 0, 0.05)
		bow:Add(Shape.ball(Vector3.new(0.6, 0.6, 0.2), 2):Paint(0xFFD23F), 0, 0, 0.14)
		bow:Add(Bits.badge(Shape, "star", 0.34, CREAM, 0.08), 0, 0, 0.24)
		for side = -1, 1, 2 do
			bow:Add(
				Shape.slab(
					{ { -0.13, 0 }, { -0.15, -0.6 }, { 0, -0.48 }, { 0.15, -0.6 }, { 0.13, 0 } },
					0.05,
					{ colour = 0xFF9DB4 }
				):Turn(0, 0, side * 16),
				side * 0.14,
				-0.3,
				-0.02
			)
		end
		return make.Craft.toon(bow, { unit = 0.8, line = 0.03, strokes = 0, shade = 0.16 })
	end,
}
