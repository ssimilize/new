-- The most dreadful monster of all, 44 wide: boxes, tape and two lamps. One flies through its mouth. The upper half has the edge of the
-- mouth at y = 0, the lower one too, so that the jaw can fall open. Seen from behind it is plain cardboard on sticks.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Bay = require(script.Parent.Parent.Bay)
local Skin = require(script.Parent.Parent.Skin)

local V = Vector3.new
local sin = math.sin

local NIGHT, SCALES = 0x1B4A68, 0x2A7A8C -- its paint

-- A row of teeth of its own: large, no two alike. They hang from y = 0.
local function fangs(Shape: any, wide: number, list: { number }, thick: number): any
	local out = Shape.new()
	local step = wide / #list
	for i, long in list do
		out:Add(
			Bay.board(Shape, {
				{ -step * 0.46, 0.6 },
				{ -step * 0.4, -long * 0.42 },
				{ step * 0.04 * sin(i * 3), -long },
				{ step * 0.42, -long * 0.38 },
				{ step * 0.46, 0.6 },
			}, thick, Bay.CREAM),
			(i - (#list + 1) / 2) * step,
			0,
			0.12 * (i % 2)
		)
	end
	return out
end

-- Paint in front, bare cardboard behind.
local function bare(board: any): any
	return board:Paint(function(_, _, _, _, _, nz, colour)
		return if nz < -0.5 then Bay.BOARD else colour
	end)
end

return Far.Recipes(
	Skin.matte({
		["kaiju/mask"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local head = Shape.new()
				-- Forehead and temples: three boards, folded back at the sides.
				head:Add(bare(Bay.board(Shape, {
					{ 17, 3 },
					{ 17, 20 },
					{ 12, 25 },
					{ -12, 25 },
					{ -17, 20 },
					{ -17, 3 },
				}, 1.2, NIGHT)))
				for side = -1, 1, 2 do
					local temple = Bay.board(
						Shape,
						{ { 0, -9 }, { 9, -4 }, { 11, 12 }, { 5, 22 }, { 0, 21 } },
						1.2,
						SCALES
					)
					if side < 0 then
						temple:Mirror("x"):Outward()
					end
					head:Add(bare(temple:Turn(0, side * 38, 0)), side * 16.8, 0, 0.2)
					-- Horns, rolled out of paper, rings painted on them.
					local horn = Shape.tube(
						{ { 0, 0, 0 }, { side * 6, 3, 0 }, { side * 10, 9.5, 0.6 }, { side * 9, 16.5, 2 } },
						{ 3.7, 3.1, 2, 0.2 },
						{ sides = 9, smooth = 2, cap = "point", colour = Bay.CREAM }
					)
					horn:Split(function(x, y)
						return sin((math.abs(x) + y) * 0.72) - 0.4
					end, Bay.RED)
					head:Add(horn, side * 14, 20, -1)
					-- Brows: two planks that say it all.
					head:Add(
						Bay.board(
							Shape,
							{ { -7, -1.5 }, { 7, -2 }, { 7.6, 2.2 }, { -6.4, 1.6 } },
							1.6,
							Bay.RED
						)
							:Turn(0, 0, side * 24),
						side * 8.6,
						19.4,
						3
					)
				end
				-- Boards along the crown.
				for i = -2, 2 do
					local size = 9 - 1.6 * math.abs(i)
					head:Add(
						bare(Bay.board(Shape, {
							{ size * 0.42, -2 },
							{ size * 0.5, size * 0.46 },
							{ 0, size },
							{ -size * 0.5, size * 0.46 },
							{ -size * 0.42, -2 },
						}, 1, if i % 2 == 0 then Bay.RED else SCALES)),
						i * 5.6,
						25 - 0.5 * i * i,
						-0.8
					)
				end
				-- The snout: a box that comes far out over the mouth.
				local snout = Shape.box(V(26, 8.6, 11), { colour = SCALES })
				snout:Split(function(_, y)
					return y - 2.2
				end, NIGHT)
				head:Add(snout, 0, 5.2, 6)
				head:Add(fangs(Shape, 25, { 6, 8.4, 5, 5.4, 8.8, 6.2 }, 0.9), 0, 1.2, 11.2)
				for side = -1, 1, 2 do
					head:Add(fangs(Shape, 10, { 5, 6.6 }, 0.9):Turn(0, side * 90, 0), side * 12.8, 1.2, 6)
					head:Add(fangs(Shape, 7, { 5.4, 4 }, 0.9):Turn(0, side * 38, 0), side * 19.6, -4.6, -2.4)
				end
				local pieces = make.Craft.toon(head, Bay.look(24, 0.42, { shade = 0.18 }))
				local face = pieces[1].shape
				-- What holds it together, and which side is up.
				face:Add(Bay.tape(Shape, 9, 2.4, 32), -9.6, 9.2, 11.62)
				face:Add(Bay.tape(Shape, 8, 2.4, -12), 13.4, 22, 0.7)
				face:Add(Bay.tape(Shape, 8, 2.2, 84):Turn(0, 180, 0), 6, 14, -0.7)
				face:Add(Bay.arrows(Shape, 9):Turn(0, 180, 0), -6, 13, -0.7)
				for side = -1, 1, 2 do
					face:Add(
						Bay.disc(Shape, 4.2, 3, Bay.INK, 10):Turn(0, 0, side * 22):Minor(),
						side * 5,
						6.9,
						11.6
					)
					face:Add(
						Bay.disc(Shape, 12.4, 9.6, Bay.INK, 16):Turn(0, 0, side * 16):Minor(),
						side * 8.4,
						14,
						0.75
					)
				end
				local light = Shape.new()
				for side = -1, 1, 2 do
					light:Add(
						Bay.disc(Shape, 10.6, 7.8, 0xFFB22E, 16)
							:Paint(function(x, y)
								return Shape.Colour.mix(
									0xFFE27A,
									0xFF5A2C,
									math.clamp(math.sqrt(x * x / 28 + y * y / 15), 0, 1)
								)
							end)
							:Turn(0, 0, side * 16),
						side * 8.4,
						14,
						0.95
					)
					face:Add(
						Bay.leaf(Shape, { { -0.9, 0 }, { 0, -3.4 }, { 0.9, 0 }, { 0, 3.4 } }, Bay.INK),
						side * 7.6,
						13.8,
						1.15
					)
				end
				return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
			end,
		}, -- Half a sun of cardboard, 80 across, rays painted on it: its straight side is x = 0, it goes to +x. Two of them hang behind the mask.
		["kaiju/burst"] = function(make)
			local Shape = make.Shape
			local RAYS = 10
			local function fan(size: number, z: number, colour: (number) -> any, back: boolean?)
				local out = Shape.new()
				local middle = out:Vertex(0, 0, z)
				local last = nil
				for i = 0, RAYS * 2 do
					local a = (i / (RAYS * 2) - 0.5) * math.pi
					-- Points and notches in turn, the way scissors go.
					local r = size * (if i % 2 == 1 then 1 else 0.84)
					local here = out:Vertex(math.cos(a) * r, sin(a) * r, z)
					if last then
						local of = Shape.Colour.of(colour(i))
						if back then
							out:Triangle(middle, here, last, of, -1, 0)
						else
							out:Triangle(middle, last, here, of, -1, 0)
						end
					end
					last = here
				end
				return out:Calm(0.95)
			end
			local out = fan(41.4, -0.5, function()
				return Bay.INK
			end)
			out:Add(fan(41.4, -0.7, function()
				return Bay.BOARD
			end, true)) -- Its front is light, painted darker than it shall look: one half hangs upside down, and lit by the sun it was the darker one.
			local light = fan(40, 0, function(i)
				return if (i + 1) // 2 % 2 == 0 then 0xBDB4A2 else 0x1C858C
			end)
			light:Add(fan(21, 0.5, function()
				return 0xC4932A
			end))
			for i = -1, 1 do
				out:Add(Bay.tape(Shape, 9, 2.6, 90 + i * 14), 2.2, i * 12, 0.9)
			end
			return {
				make.Craft.piece(out:Plain("ball"), "SmoothPlastic", { tile = false }),
				make.Craft.piece(light, "Neon", { light = true }),
			}
		end,
		-- A cloud cut out of a box, 10 across, faces +z: the blast of a sneeze, the steam of an engine, what the crew stands on.
		["kaiju/puff"] = function(make)
			local Shape = make.Shape
			local function cloud(more: number): { { number } }
				local line = {}
				for i, lobe in
					{
						{ 3.1, -1.3, 1.9 },
						{ 2.7, 1.2, 2.1 },
						{ 0, 2.3, 2.5 },
						{ -2.8, 1, 2 },
						{ -3, -1.3, 1.9 },
						{ 0, -1.9, 2 },
					}
				do
					local toward = math.atan2(lobe[2], lobe[1])
					for k = -2, 2 do
						local a = toward + k * 0.46
						line[(i - 1) * 5 + k + 3] = {
							lobe[1] + math.cos(a) * (lobe[3] + more),
							lobe[2] + math.sin(a) * (lobe[3] + more),
						}
					end
				end
				return line
			end
			local out = Bay.leaf(Shape, cloud(0.34), Bay.INK):Move(0, 0, -0.1)
			out:Add(Bay.leaf(Shape, cloud(0.34), Bay.BOARD):Turn(0, 180, 0), 0, 0, -0.5)
			local light = Bay.leaf(Shape, cloud(0), Bay.CREAM)
			light:Paint(function(x, y)
				return Shape.Colour.mix(0x6FA0AC, 0xB9B39F, math.clamp((y + x * 0.35 + 3.6) / 4.6, 0, 1))
			end)
			-- Two curls, drawn with a pen: a large white thing without them is a hole in the picture.
			for _, curl in { { -2.5, -1, 0.95, 2.4 }, { 1.2, 0.7, 1.9, -0.9 } } do
				local line = {}
				for k = 0, 5 do
					local a = curl[4] + k / 5 * 3.6
					line[k + 1] = { math.cos(a) * curl[3], math.sin(a) * curl[3] }
					line[12 - k] = {
						math.cos(a) * (curl[3] - 0.36 * sin(k / 5 * math.pi) - 0.02),
						math.sin(a) * (curl[3] - 0.36 * sin(k / 5 * math.pi) - 0.02),
					}
				end
				for k = 1, 5 do
					light:Add(
						Bay.leaf(Shape, { line[k], line[k + 1], line[12 - k], line[13 - k] }, 0x2E6478),
						curl[1],
						curl[2],
						0.08
					)
				end
			end
			return {
				make.Craft.piece(out:Plain("ball"), "SmoothPlastic", { tile = false }),
				make.Craft.piece(light, "Neon", { light = true }),
			}
		end,
		["kaiju/mask_jaw"] = function(make)
			local Shape = make.Shape
			local jaw = Shape.new()
			jaw:Add(bare(Bay.board(Shape, {
				{ 19, 0 },
				{ -19, 0 },
				{ -16.4, -8 },
				{ -8, -12 },
				{ 8, -12 },
				{ 16.4, -8 },
			}, 1.2, NIGHT)))
			local lip = Shape.box(V(30, 3.4, 9), { colour = SCALES })
			jaw:Add(lip, 0, -1.8, 4.6)
			jaw:Add(fangs(Shape, 29, { 5, 7.4, 4.6, 4.2, 4.6, 7, 5.4 }, 0.9):Turn(0, 0, 180), 0, -0.2, 8.6)
			for side = -1, 1, 2 do
				jaw:Add(
					fangs(Shape, 8, { 4, 5.4 }, 0.9):Turn(0, 0, 180):Turn(0, side * 90, 0),
					side * 14.8,
					-0.2,
					4.4
				)
				-- The sticks by which it is held up.
				jaw:Add(
					Shape.tube(
						{ { side * 12, -6, -1.4 }, { side * 13, -34, -3 } },
						0.8,
						{ sides = 5, colour = Bay.EDGE }
					)
				)
			end
			-- Its tongue: the red carpet of the hall next door.
			local tongue = Shape.slab(
				Shape.Outline.smooth({ { -4.6, 0 }, { 4.6, 0 }, { 5, -10 }, { 0, -15 }, { -5, -10 } }, 1),
				0.8,
				{ colour = 0xFF5A72 }
			)
			jaw:Add(tongue:Turn(-16, 0, 6), 1, -0.4, 9.4)
			local pieces = make.Craft.toon(jaw, Bay.look(24, 0.42, { shade = 0.18 }))
			local face = pieces[1].shape
			face:Add(Bay.line(Shape, { { 1.1, -0.6, 10.7 }, { 2, -11, 13.4 } }, 1.1, 0xA81F42))
			face:Add(Bay.tape(Shape, 9, 2.4, -24), -10, -7.2, 0.72)
			face:Add(Bay.arrows(Shape, 7):Turn(0, 180, 0), 4, -6, -0.7)
			return pieces
		end,
	}),
	{},
	{ ["kaiju/mask"] = 0.003 }
)
