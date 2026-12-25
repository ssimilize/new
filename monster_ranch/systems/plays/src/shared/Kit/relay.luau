--[[
	  plays/track      the running track: a ring of terracotta with white lines and arrows, flat on y = 0
	  plays/mast       a mast with four rungs, 32 high: the flag climbs it by a quarter with every lap
	  plays/flag_a, flag_b      the flag of a team, its pole side at the origin, 11 long
	  plays/here       a fat arrow that points down, 2 high, its tip at the origin
	  plays/thistle, plays/hurdle, plays/puddle, plays/blocks      what lies in the way; they stand on y = 0, across the track = x
]]
local Tint = require(game:GetService("ReplicatedStorage").Systems.Plays.Tint)
local CREAM, ROSE, WOOD, RED, GREEN = 0xFFF3DC, 0xFF6F91, 0xC47C3C, 0xE8654A, 0x58B947
local TEAMS = { a = { 0x2F7DF6, 0x9CCBFF }, b = { 0xFF7A2F, 0xFFD08A } }
local SIDES = 72

local function flag(make, colours)
	local Shape = make.Shape
	-- a pennant that waves, with a paw on it
	local cloth = Shape.sheet(11, 7, {
		cells = { 10, 5 },
		thick = 0.35,
		colour = colours[1],
		at = function(u, v)
			local slim = 1 - 0.55 * u
			return u * 11, (v - 0.5) * 7 * slim, math.sin(u * 7) * 0.9 * u
		end,
	})
	Tint(cloth, colours[2], function(x, y)
		return math.abs(y) < 0.7 * (1 - 0.05 * x)
	end)
	cloth:Add(Shape.ball(Vector3.new(1.6, 1.6, 1.6), 2):Paint(0xFFD23F))
	return make.Craft.toon(cloth, { unit = 8, line = 0.18, strokes = 0, shade = 0.12 })
end

return {
	["plays/track"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local ring = Shape.lathe(
				{ { 32, 0 }, { 41, 0 }, { 50, 0 } },
				{ sides = SIDES, colour = 0xF08A5D, open = true }
			)
			local lines = Shape.new()
			for _, r in { 32.2, 41, 49.8 } do
				lines:Add(
					Shape.lathe(
						{ { r - 0.35, 0.03 }, { r + 0.35, 0.03 } },
						{ sides = SIDES, colour = CREAM, open = true }
					)
				)
			end
			for i = 0, 11 do -- which way one runs
				local a = (i + 0.5) / 12 * 2 * math.pi
				for side = -1, 1, 2 do
					lines:Add(
						Shape.slab(
							{ { -1.4, -1 }, { 0, 1 }, { 1.4, -1 }, { 0.6, -1 }, { 0, 0 }, { -0.6, -1 } },
							0.05,
							{
								round = 0,
								steps = 1,
								colour = CREAM,
							}
						)
							:Turn(-90, 0, 0)
							:Turn(0, math.deg(a) - 90, 0),
						math.sin(a) * (41 + side * 4.5),
						0.04,
						math.cos(a) * (41 + side * 4.5)
					)
				end
			end
			-- where the light goes over: a chequered field before each flag
			for team = 0, 1 do
				for i = 0, 5 do
					for k = 0, 1 do
						local x = 33.6 + i * 3
						lines:Add(
							Shape.box(Vector3.new(1.5, 0.04, 3), {})
								:Paint(if (i + k) % 2 == 0 then CREAM else 0x3A2140),
							(k - 0.5) * 1.5,
							0.05,
							(if team == 0 then 1 else -1) * x
						)
					end
				end
			end
			return {
				make.Craft.piece(ring:Bare(), "SmoothPlastic", { tile = false }),
				make.Craft.piece(lines:Bare(), "SmoothPlastic", { tile = false }),
			}
		end,
	},
	["plays/mast"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mast = Shape.tube(
				{ { 0, -2, 0 }, { 0.15, 14, 0 }, { 0, 32, 0 } },
				0.75,
				{ sides = 10, smooth = 1, colour = CREAM }
			)
			mast:Split(function(_, y)
				return math.sin(y * 0.98)
			end, ROSE)
			for i = 0, 3 do -- the four heights
				mast:Add(
					Shape.lathe(
						{ { 0.6, 0.45 }, { 1.7, 0.25 }, { 1.7, -0.25 }, { 0.6, -0.45 } },
						{ sides = 16, colour = 0xFFD23F }
					),
					0,
					4 + 26 * (i + 1) / 4 - 3.9,
					0
				)
			end
			mast:Add(
				Shape.lathe(
					{ { 0, 1.8 }, { 3.2, 1 }, { 3.8, 0 }, { 0, 0 } },
					{ sides = 20, smooth = 1, colour = 0x7A4B8C }
				)
			)
			mast:Add(Shape.ball(Vector3.new(3.2, 3.2, 3.2), 3):Paint(0xFFD23F), 0, 33.2, 0)
			return make.Craft.toon(mast, { unit = 14, line = 0.22, strokes = 0, shade = 0.16 })
		end,
	},
	["plays/flag_a"] = function(make)
		return flag(make, TEAMS.a)
	end,
	["plays/flag_b"] = function(make)
		return flag(make, TEAMS.b)
	end,
	["plays/here"] = function(make)
		local Shape = make.Shape
		local arrow = Shape.slab({
			{ 0, 0 },
			{ -0.95, 0.95 },
			{ -0.42, 0.95 },
			{ -0.42, 2 },
			{ 0.42, 2 },
			{ 0.42, 0.95 },
			{ 0.95, 0.95 },
		}, 0.55, { round = 0.16, steps = 2, colour = 0xFFD23F })
		return make.Craft.toon(arrow, { unit = 2, line = 0.07, strokes = 0, shade = 0.12 })
	end,
	["plays/thistle"] = function(make)
		local Shape = make.Shape
		local bush = Shape.new()
		for i = 0, 4 do
			local a = i / 5 * 2 * math.pi
			local x, z = math.sin(a) * 0.9, math.cos(a) * 0.9
			local high = 2.6 + (i % 3) * 0.5
			bush:Add(
				Shape.tube(
					{ { x * 0.3, 0, z * 0.3 }, { x * 0.8, high * 0.6, z * 0.8 }, { x * 1.2, high, z * 1.2 } },
					0.16,
					{
						sides = 4,
						smooth = 1,
						colour = GREEN,
					}
				)
			)
			bush:Add(Shape.ball(Vector3.new(1, 0.9, 1), 2):Paint(0x7ACF5B), x * 1.2, high + 0.2, z * 1.2)
			bush:Add(
				Shape.lathe({ { 0.62, 0.8 }, { 0.5, 0.25 }, { 0.32, 0 } }, {
					sides = 10,
					colour = 0xD65BE0,
					wave = function(at)
						return 1 + 0.22 * math.sin(at * 5)
					end,
				}),
				x * 1.2,
				high + 0.45,
				z * 1.2
			)
			bush:Add(
				Shape.slab(
					{ { 0, 0 }, { -0.5, 0.8 }, { 0, 2.1 }, { 0.5, 0.8 } },
					0.14,
					{ round = 0, steps = 1, colour = GREEN }
				):Turn(48, math.deg(a) + 36, 0),
				math.sin(a + 0.6) * 0.3,
				0.1,
				math.cos(a + 0.6) * 0.3
			)
		end
		return make.Craft.toon(bush, { unit = 3, line = 0.08, strokes = 0, shade = 0.16 })
	end,
	["plays/hurdle"] = function(make)
		local Shape = make.Shape
		-- across the track: along z of the ring's own direction, 18 wide
		-- a round bar in six colours, one body
		local along = {}
		for k = 0, 6 do
			table.insert(along, { 0, 3.4, -9 + k * 3 })
		end
		local bar = Shape.tube(along, 0.72, { sides = 9, smooth = 1, cap = "flat", colour = CREAM })
		Tint(bar, RED, function(_, _, z)
			return math.floor((z + 9) / 3) % 2 == 0
		end)
		for side = -1, 1, 2 do
			bar:Add(
				Shape.tube(
					{ { 0, 0, side * 8.4 }, { 0, 4.4, side * 8.4 } },
					0.45,
					{ sides = 7, cap = "flat", colour = WOOD }
				)
			)
			bar:Add(
				Shape.tube(
					{ { -1.8, 0.3, side * 8.4 }, { 1.8, 0.3, side * 8.4 } },
					0.4,
					{ sides = 6, cap = "flat", colour = WOOD }
				)
			)
			bar:Add(Shape.ball(Vector3.new(1.3, 1.3, 1.3), 2):Paint(0xFFD23F), 0, 4.9, side * 8.4)
		end
		return make.Craft.toon(bar, { unit = 8, line = 0.14, strokes = 0, shade = 0.14 })
	end,
	["plays/puddle"] = function(make)
		local Shape = make.Shape
		local function lake(scale, y)
			return Shape.lathe({ { 0, y }, { 3 * scale, y }, { 5.4 * scale, y - 0.02 } }, {
				sides = 30,
				open = true,
				colour = 0xFFFFFF,
				wave = function(a)
					return 1 + 0.09 * math.sin(a * 3 + 0.6) + 0.05 * math.sin(a * 5)
				end,
			})
		end
		local mud = lake(1.08, 0.08):Paint(0x9A5F36)
		mud:Add(lake(0.96, 0.12):Paint(0x59C2F5))
		mud:Add(lake(0.5, 0.15):Paint(0x8FDCFF), -0.8, 0, 0.6)
		-- a duck of paper has got lost in it
		local duck = Shape.ball(Vector3.new(1.5, 0.9, 2), 2):Paint(0xFFD93B):Move(1.4, 0.5, 1)
		duck:Add(Shape.ball(Vector3.new(0.95, 0.95, 0.95), 2):Paint(0xFFD93B), 1.4, 1.25, 1.75)
		duck:Add(Shape.ball(Vector3.new(0.5, 0.2, 0.5), 1):Paint(0xFF8A2A), 1.4, 1.15, 2.3)
		duck:Add(Shape.ball(Vector3.new(0.15, 0.18, 0.1), 1):Paint(0x241726), 1.15, 1.42, 2.14)
		duck:Add(Shape.ball(Vector3.new(0.15, 0.18, 0.1), 1):Paint(0x241726), 1.65, 1.42, 2.14)
		return make.Craft.pieces(
			{ make.Craft.piece(mud:Bare(), "SmoothPlastic", { tile = false }) },
			make.Craft.toon(duck, { unit = 2, line = 0.05, strokes = 0, shade = 0.12 })
		)
	end,
	["plays/blocks"] = function(make)
		local Shape = make.Shape
		local tower = Shape.new()
		local colours = { 0x3E9BFF, 0xFFD23F, 0xFF6F91, 0x5CC247, 0xFF8A2A, 0x9A6BFF }
		local rows = { { 3, 2.6 }, { 2, 2.6 }, { 2, 2.4 }, { 1, 2.6 } }
		local y, n = 0, 0
		for r, row in rows do
			for i = 1, row[1] do
				n += 1
				tower:Add(
					Shape.box(Vector3.new(row[2], row[2], row[2]), { round = 0.26, steps = 1 })
						:Paint(colours[(n - 1) % #colours + 1])
						:Turn(0, (n * 37) % 30 - 15, 0),
					((n * 7) % 3 - 1) * 0.2,
					y + row[2] / 2,
					(i - (row[1] + 1) / 2) * (row[2] + 0.35)
				)
			end
			y += row[2]
			local _ = r
		end
		tower:Add(
			Shape.lathe({ { 0, 2.8 }, { 1.1, 0.7 }, { 1.7, 0 }, { 0, 0 } }, { sides = 14, colour = RED }),
			0,
			y,
			0
		)
		return make.Craft.toon(tower, { unit = 8, line = 0.16, strokes = 0, shade = 0.14 })
	end,
}
