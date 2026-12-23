-- Forms: what the houses of the still life have in common. A recipe folder may keep helpers like this one next to it.
local Forms = {}

-- An arched door or window lying in the plane z = 0, standing on y = 0.
function Forms.arch(Shape, width: number, height: number, thick: number, colour, round: number?)
	local outline = {}
	local r = width / 2
	table.insert(outline, { r, 0 })
	for i = 0, 18 do
		local a = i / 18 * math.pi
		table.insert(outline, { math.cos(a) * r, height - r + math.sin(a) * r })
	end
	table.insert(outline, { -r, 0 })
	for _, p in outline do
		p[2] -= height / 2
	end
	return Shape.slab(outline, thick, { round = round or 0.12, steps = 1, colour = colour })
		:Move(0, height / 2, 0)
end

-- A door with a frame and a knob, its back at z = 0.
function Forms.door(Shape, width: number, height: number, colours)
	local door = Forms.arch(Shape, width * 1.3, height * 1.13, 0.5, colours.frame, 0.15):Minor()
	door:Add(Forms.arch(Shape, width, height, 0.34, colours.door):Move(0, 0, 0.2))
	door:Add(Shape.ball(width * 0.15, 2, 2):Paint(colours.knob):Minor(), width * 0.28, height * 0.45, 0.48)
	return door
end

function Forms.window(Shape, size: number, colours)
	local ring = {}
	for i = 0, 23 do
		local a = i / 24 * 2 * math.pi
		ring[i + 1] = { math.cos(a) * size / 2, math.sin(a) * size / 2, 0.1 }
	end
	local out = Shape.tube(ring, size * 0.12, { closed = true, sides = 6, colour = colours.frame }):Minor()
	out:Add(Shape.slab(Shape.Outline.circle(size * 0.48, 24), 0.2, { colour = colours.glass }):Minor())
	local bar = Shape.box(Vector3.new(size * 0.94, size * 0.11, 0.2), { colour = colours.frame }):Minor()
	out:Add(bar, 0, 0, 0.1)
	out:Add(bar:Turn(0, 0, 90), 0, 0, 0.12)
	return out
end

-- A ring to fly through, standing on its edge, as a tube of `count` points; bend(angle) -> radius, z.
function Forms.ring(count: number, bend)
	local points = {}
	for i = 0, count - 1 do
		local a = i / count * 2 * math.pi
		local r, z = bend(a)
		points[i + 1] = { math.cos(a) * r, math.sin(a) * r, z or 0 }
	end
	return points
end

-- Puts it on the front of a wall: at x, its foot at y, as deep as the wall is at `level` above that.
function Forms.hang(wall, thing, x: number, y: number, level: number, into: any?)
	local z, nx, _, nz = wall:Front(x, y + level)
	local turn = math.deg(math.atan2(nx, nz))
	local target = into or wall
	target:Add(thing:Turn(0, turn, 0), x, y, z + 0.05)
end

return Forms
