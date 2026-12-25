-- Trees of Toon Meadows for the open world: a grove with somebody at home, and the leaves one climbs the beanstalk on. The old tower keeps
-- its own (world_toon: grove, leaf), it has to be cheaper with triangles.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

local RED, GREEN, LIME = 0xFF5A5F, 0x7FE65C, 0xCBF76A

local function toon(make, shape: any, unit: number, line: number, shade: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = shade })
end

return {
	-- Five trees and a cottage in their middle: 80 wide, 40 high, front +z. The oldest one sleeps, the youngest looks who comes.
	["toon/copse"] = {
		most = 5200, -- it is five trees and a house
		make = function(make)
			local Shape = make.Shape
			local mix = Shape.Colour.mix
			local grove, face = Shape.new(), Shape.new()
			local BARK, DARK = 0xB5703F, 0x8A4F2C
			-- { x, z, the height of the trunk, the radius of the crown, its colour, how tall the crown is for its width }
			for i, tree in
				{
					{ -27, 4, 13, 13, 0x57B84E, 1 },
					{ -7, -20, 14, 10.5, 0x7ED454, 1.5 },
					{ 19, -12, 15, 14, 0x3FA45C, 0.95 },
					{ 36, 8, 9, 8.5, 0x9BE05E, 1.05 },
					{ -13, 24, 7, 6.6, 0x7ED454, 1 },
				}
			do
				local x, z, up, r, tone, tall = tree[1], tree[2], tree[3], tree[4], tree[5], tree[6]
				local lean = (i % 3 - 1) * 1.6
				grove:Add(
					Shape.tube({ { 0, -1, 0 }, { lean, up * 0.5, 0 }, { 0, up + r * 0.4, 0 } }, function(t)
						return r * (0.2 + 0.24 * math.max(0, 0.3 - t))
					end, { sides = 6, smooth = 0, colour = if i % 2 == 0 then DARK else BARK }),
					x,
					0,
					z
				)
				local puffs = {
					{ 0, 0, 0, r * 0.78 },
					{ r * 0.5, -r * 0.16, r * 0.16, r * 0.58 },
					{ -r * 0.52, -r * 0.1, -r * 0.14, r * 0.6 },
					{ -r * 0.1, r * 0.42 * tall, -r * 0.05, r * 0.62 },
				}
				local crown = Shape.bunch(puffs, { detail = if i == 1 then 2 else 1, colour = tone })
				local low, top = mix(tone, 0x1F7A5C, 0.45), mix(tone, 0xF0F78E, 0.45)
				crown:Paint(function(px, py, pz)
					local h = py / r + 0.12 * math.sin(px * 1.1 + i) + 0.1 * math.sin(pz * 1.3)
					return if h < -0.28 then low elseif h > 0.52 then top else Shape.Colour.of(tone)
				end)
				local y = up + r * 0.8
				local drawn = Shape.new()
				if i == 1 then -- asleep since the last thunderstorm
					for _, side in { -1, 1 } do
						Ink.on(
							crown,
							Ink.line(Shape, { { -1.7, 0.5 }, { 0, -0.5 }, { 1.7, 0.5 } }, 0.55),
							side * 3.4,
							0.6,
							drawn
						)
						Ink.on(crown, Ink.disc(Shape, 2.4, 1.6, Ink.CHEEK, 9), side * 5.6, -1.9, drawn)
					end
					Ink.on(
						crown,
						Ink.line(Shape, { { -1.4, 0.4 }, { 0, -0.5 }, { 1.4, 0.4 } }, 0.5),
						0,
						-2.6,
						drawn
					)
				elseif i == 5 then
					for _, side in { -1, 1 } do
						Ink.on(
							crown,
							Ink.eye(Shape, 2.3, { look = { 0.4, 0.5 }, points = 9 }),
							side * 1.7,
							0.6,
							drawn
						)
					end
					Ink.on(crown, Ink.mouth(Shape, 1.8, 1.3), 0, -1.7, drawn)
				end
				for n = 1, 3 do -- fruit, and it is another one on every tree
					if i == 3 or i == 4 then
						local around = n * 1.3 - 2 + i
						grove:Add(
							Shape.ball(Vector3.new(2.5, 2.5, 2.5), 1):Paint(if i == 3 then RED else 0xFFB43C),
							x + math.sin(around) * r * 0.93,
							y - r * 0.25 + n,
							z + math.cos(around) * r * 0.93
						)
					end
				end
				grove:Add(crown, x, y, z)
				face:Add(drawn, x, y, z)
			end
			-- The cottage: somebody is at home.
			local cx, cz = 7, 14
			grove:Add(
				Shape.box(Vector3.new(12, 11, 10), { round = 0.8, steps = 1, colour = 0xFFF3DC }),
				cx,
				5,
				cz
			)
			grove:Add(
				Shape.box(Vector3.new(2.4, 6, 2.4), { round = 0.3, steps = 1, colour = 0xE07B5A }),
				cx + 3.4,
				15.5,
				cz - 1
			)
			local roof = Shape.lathe(
				{ { 0, 9.5 }, { 1.4, 8.4 }, { 5.6, 3.4 }, { 10.6, -0.6 }, { 9.8, -1.6 }, { 0, -1 } },
				{
					sides = 4,
					colour = 0xF2564F,
				}
			):Turn(0, 45, 0)
			roof:Paint(function(_, py)
				return if py % 3.2 < 0.7 then 0xC93B48 else 0xF2564F
			end)
			grove:Add(roof, cx, 11, cz)
			local front = cz + 5.05
			face:Add(Ink.disc(Shape, 4.2, 6.6, 0x7A4326, 12), cx - 2.2, 3.4, front)
			face:Add(Ink.disc(Shape, 3.3, 5.7, 0xE8884A, 12), cx - 2.2, 3.4, front + 0.12)
			face:Add(Ink.disc(Shape, 0.7, 0.7, Ink.GOLD, 7), cx - 1.1, 3.2, front + 0.24)
			face:Add(Ink.disc(Shape, 3.8, 3.8, 0x7A4326, 10), cx + 3, 5.6, front)
			face:Add(Ink.disc(Shape, 3, 3, 0xFFE98A, 10), cx + 3, 5.6, front + 0.12)
			local pieces = toon(make, grove, 34, 0.55, 0.24)
			pieces[1].shape:Add(face) -- drawn on it: no line around a line
			return pieces
		end,
	},

	-- A leaf as big as a tennis court, its stem at the origin, along +z: up from the stalk, level where one stands, and the tip hangs.
	-- 48 long, 27 wide, folded a little along its rib; 6.5 over the origin in the middle (systems/toon Stalk reckons with that).
	["toon/leaf_big"] = function(make)
		local Shape = make.Shape
		local function high(u: number): number
			return 6.5 * (1 - (1 - math.min(u / 0.34, 1)) ^ 2) - 8 * math.max(0, (u - 0.62) / 0.38) ^ 2
		end
		local big = Shape.sheet(1, 1, {
			cells = { 8, 6 },
			thick = 1.1,
			soft = 50,
			at = function(u, v)
				local across = (v - 0.5) * 2
				local half = 1.3 + 12.4 * math.sin(math.pi * math.clamp(u, 0, 1) ^ 0.74) ^ 0.72
				local wave = 0.5 * math.sin(u * 17) * across * across
				return across * half, high(u) + math.abs(across) * half * 0.13 + wave, 2 + 46 * u
			end,
		}):Paint(function(x, _, z)
			local side = math.abs(x)
			local vein = math.abs((z - side * 0.8) % 9.2 - 4.6) -- ribs run out and forward
			return if side < 0.9 or (vein < 0.55 and side > 1) then LIME else GREEN
		end)
		big:Add(
			Shape.tube(
				{ { 0, -3.4, -7 }, { 0, -0.8, 0 }, { 0, 3.4, 8 }, { 0, 5, 18 }, { 0, 5.2, 30 } },
				function(t)
					return 1.9 * (1 - 0.75 * t)
				end,
				{ sides = 6, smooth = 1, colour = LIME }
			)
		)
		return make.Craft.toon(big, { unit = 26, line = 0.5, strokes = 0, shine = false, shade = 0.26 })
	end,
}
