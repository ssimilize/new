-- The mouse hole: its entrance, a room of the burrow, the wall between two, and what is in the wrong size in there. Studs as Kinds/Hole.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Hole)

local EARTH, DEEP, PALE, ROOT, LEAF = 0xB9784A, 0x8A5234, 0xE0A877, 0x9A6B3E, 0x7BD36B
local L, W, T, D = Plan.LONG, Plan.WIDE, Plan.TALL, Plan.DOOR

return {
	-- A little hill with a round black hole, two roots like brows, and a lamp (the client lets it blink at 0, 5.4, 5.2). 11 wide, front +z.
	["toon/task_hole"] = function(make)
		local Shape = make.Shape
		local hill = Shape.ball(Vector3.new(13, 9, 11), 2, 2.4):Paint(LEAF):Move(0, 0.4, 0)
		hill:Split(function(_, y)
			return 0.9 - y
		end, EARTH)
		hill:Flat(0)
		local pieces = make.Craft.toon(hill, { unit = 8, line = 0.24, strokes = 1, shade = 0.24 })
		local face = Shape.new()
		face:Add(Ink.disc(Shape, 5.4, 5.4, DEEP, 14):Turn(-14, 0, 0), 0, 2.3, 5.25)
		face:Add(Ink.disc(Shape, 4.5, 4.5, Ink.INK, 14):Turn(-14, 0, 0), 0, 2.2, 5.45)
		for _, side in { -1, 1 } do
			face:Add(
				Shape.tube(
					{ { 0, 5, 5 }, { side * 2, 5.4, 5.2 }, { side * 3.4, 3.6, 5.4 }, { side * 3.6, 0, 6 } },
					function(u)
						return 0.55 - 0.25 * u
					end,
					{ sides = 5, smooth = 2, colour = ROOT }
				)
			)
		end
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- One room, seen from inside: a round tunnel, a trodden floor, roots and pebbles. From z = 0 to LONG.
	["toon/task_burrow"] = function(make)
		local Shape = make.Shape
		local profile = {}
		for i = 0, 6 do
			profile[i + 1] = { W / 2 + 0.6 + 0.9 * math.sin(i * 1.9), -0.5 + i * (L + 1) / 6 }
		end
		local tunnel = Shape.lathe(profile, { sides = 12, smooth = 1, open = true, colour = EARTH })
			:Turn(90, 0, 0)
			:Scale(1, T / W * 1.12, 1)
			:Move(0, T * 0.42, 0)
		tunnel:Split(function(x, y, z)
			return math.sin(y * 1.1 + math.sin(z * 0.3 + x * 0.2) * 1.4) - 0.72
		end, PALE)
		tunnel:Flip()
		tunnel:Add(
			Shape.box(Vector3.new(W + 2, 1, L + 1), { colour = DEEP }):Split(function(x, _, z)
				return 4.6 + math.sin(z * 0.4) - math.abs(x)
			end, PALE),
			0,
			-0.5,
			L / 2
		)
		for i = 0, 6 do
			local side = if i % 2 == 0 then 1 else -1
			local z = 4 + i * 5.2
			tunnel:Add(Shape.tube({
				{ side * W * 0.5, T * 0.7, z },
				{ side * W * (0.36 - 0.05 * math.sin(i)), T * 0.42, z + 1.5 },
				{ side * W * 0.4, T * 0.14, z + 0.4 },
				{ side * W * 0.34, 0, z + 2.2 },
			}, function(u)
				return 0.75 - 0.5 * u
			end, { sides = 5, smooth = 1, colour = ROOT }))
			tunnel:Add(
				Shape.ball(1 + 0.6 * math.abs(math.sin(i * 2.3)), 0):Paint(0xCFC3B8),
				-side * W * 0.38,
				0.2,
				z + 1
			)
		end
		return { make.Craft.piece(tunnel, "SmoothPlastic") }
	end,

	-- The wall at the end of a room, with the way through it in the middle; it stands at z = 0, 1.6 thick.
	["toon/task_burrow_wall"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local function box(x0: number, x1: number, y0: number, y1: number)
			out:Add(
				Shape.box(Vector3.new(x1 - x0, y1 - y0, 1.6), { colour = DEEP }),
				(x0 + x1) / 2,
				(y0 + y1) / 2,
				0
			)
		end
		box(-W / 2 - 1, -D / 2, 0, T + 1)
		box(D / 2, W / 2 + 1, 0, T + 1)
		box(-D / 2, D / 2, D, T + 1)
		out:Add(Shape.tube({
			{ -D / 2 - 0.2, 0, 0 },
			{ -D / 2 - 0.4, D * 0.7, 0 },
			{ 0, D + 0.7, 0 },
			{ D / 2 + 0.4, D * 0.7, 0 },
			{ D / 2 + 0.2, 0, 0 },
		}, 1, { sides = 6, smooth = 2, colour = PALE }))
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,

	-- Roots that have grown over the way: they hang from y = 0 down to -DOOR and are drawn up when it opens.
	["toon/task_roots"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = -2, 2 do
			local x = i * 1.15
			out:Add(Shape.tube({
				{ x, 0.4, 0 },
				{ x + 0.5 * math.sin(i * 2), -1.8, 0.3 },
				{ x - 0.4 * math.sin(i * 3), -3.6, -0.2 },
				{ x + 0.2, -D - 0.2, 0.1 },
			}, function(u)
				return 0.48 - 0.2 * u
			end, { sides = 5, smooth = 2, colour = if i % 2 == 0 then ROOT else 0xB98A55 }))
		end
		return make.Craft.toon(out, { unit = 5, line = 0.1, strokes = 0, shade = 0.2 })
	end,

	-- A carrot that has grown through from above, 8 high, its root down.
	["toon/task_carrot"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 6.2 }, { 2, 5.9 }, { 2.7, 4.6 }, { 2.4, 2.8 }, { 1.4, 1 }, { 0.4, 0 } },
			{ sides = 9, smooth = 1, colour = 0xFF8A3D }
		)
		out:Split(function(_, y, z)
			return math.sin(y * 3.1 + z * 0.6) - 0.82
		end, 0xE0662A)
		for i = 0, 3 do
			local a = i * 1.6
			out:Add(
				Shape.slab(Shape.Outline.leaf(2.6, 1, 2), 0.25, { colour = LEAF })
					:Turn(-20, 0, 0)
					:Turn(0, math.deg(a), 0),
				math.sin(a) * 0.6,
				7,
				math.cos(a) * 0.6
			)
		end
		local pieces = make.Craft.toon(out, { unit = 5, line = 0.16, strokes = 0, shade = 0.24 })
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Ink.eye(Shape, 1.3, { look = { -side * 0.3, -0.2 }, points = 8 }):Turn(0, side * 18, 0),
				side * 0.85,
				4.4,
				2.5
			)
		end
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- A mushroom that shines, 8 high; its cap glows by itself.
	["toon/task_glowcap"] = function(make)
		local Shape = make.Shape
		local stem = Shape.lathe(
			{ { 0.9, 5.4 }, { 0.8, 3 }, { 1.2, 0.8 }, { 1.5, 0 } },
			{ sides = 8, smooth = 1, colour = Ink.CREAM }
		)
		local cap = Shape.lathe(
			{ { 0, 8 }, { 2, 7.5 }, { 3.4, 5.8 }, { 3.2, 4.9 }, { 0.9, 5.2 } },
			{ sides = 10, smooth = 1, colour = 0xFFE066 }
		)
		local pieces = make.Craft.toon(stem, { unit = 5, line = 0.15, strokes = 0, shade = 0.2 })
		table.insert(pieces, make.Craft.piece(cap, "Neon"))
		return pieces
	end,

	-- A crumb of cake, 8 high.
	["toon/task_crumb"] = function(make)
		local Shape = make.Shape
		local out = Shape.ball(Vector3.new(8, 7, 7), 1, 3):Paint(0xF2B65A):Move(0, 3.6, 0)
		out:Lumps(0.5, 0.6)
		out:Split(function(_, y)
			return y - 5.4
		end, 0xFFF3DC)
		out:Add(Shape.ball(1.5, 1):Paint(0xE8365A), 0.4, 7.3, 0.3)
		return make.Craft.toon(out, { unit = 5, line = 0.18, strokes = 0, shade = 0.22 })
	end,
}
