--!strict
--[[
	Twin: the twin egg (way 21). As wide as a house, two hearts in it, too heavy for one. One on the left, one on the right, both of one
	size: it lifts and goes where they go, 150 studs to its nest. Three gates each want another size. If nobody else is about, a child of the
	village takes the other side; it becomes what you become, a beat later.

		Twin.gates(most) -> { size, size, size }            most = the largest size BOTH can be
		Twin.long(path) -> studs, { s of each point }       path = { { x, z } }
		Twin.at(path, s) -> x, z, dx, dz                    a point so many studs along it, and which way it goes there
		Twin.along(x, z, ex, ez, dx, dz) -> ahead, side     somebody from the egg: how far ahead, how far to the right (- = left)
		Twin.holds(ahead, side, half) -> boolean            is this one at the egg? half = half as wide as its body

	A row of global.Chords.twins: [id] = { land, line, stuff, path, gates = { { s, size, open } }, s = studs along it, a, b = hand | false,
		phase = "waits" | "carried" | "tilts" | "nest", at }
		hand = { user = n | false, side = -1 | 1, size, child = true? }; the child stands opposite of `a`
]]
type Path = { { x: number, z: number } }

local Twin = {
	WAY = "twinEgg",
	STEPS = { 40, 38, 38, 34 }, -- from the egg to each gate, and to the nest
	ROOM = 13,
	HALF = 9, -- the egg is 18 wide
	HAND = 12, -- so many studs from its skin one still holds it
	SPEED = 15, -- studs a second, at most
	STOP = 11, -- so far before a gate it waits until the sizes are right
	BEAT = 1.6, -- seconds the sizes may differ
	BACK = 5, -- studs it rolls back then
	TILTS = 1.2,
	LATE = 0.8, -- the child changes its size so much later
	ALONE = 90, -- nobody else so near who could help
	COMES = 1.5, -- seconds at the egg until the child is there
	HATCHES = 3.6,
	TOLD = 5, -- seconds before a gate until a finger shows the size
}

function Twin.gates(most: number): { number }
	return if most >= 2 then { 0, 2, 1 } elseif most == 1 then { 0, 1, 0 } else { 0, 0, 0 }
end

function Twin.long(path: Path): (number, { number })
	local all, list = 0, { 0 }
	for n = 2, #path do
		all += math.sqrt((path[n].x - path[n - 1].x) ^ 2 + (path[n].z - path[n - 1].z) ^ 2)
		list[n] = all
	end
	return all, list
end

function Twin.at(path: Path, s: number): (number, number, number, number)
	local left = math.max(0, s)
	for n = 1, #path - 1 do
		local a, b = path[n], path[n + 1]
		local dx, dz = b.x - a.x, b.z - a.z
		local d = math.max(1e-3, math.sqrt(dx * dx + dz * dz))
		if left <= d or n == #path - 1 then
			local k = math.min(1, left / d)
			return a.x + dx * k, a.z + dz * k, dx / d, dz / d
		end
		left -= d
	end
	return path[1].x, path[1].z, 0, 1
end

function Twin.along(x: number, z: number, ex: number, ez: number, dx: number, dz: number): (number, number)
	local rx, rz = x - ex, z - ez
	return rx * dx + rz * dz, rz * dx - rx * dz
end

function Twin.holds(ahead: number, side: number, half: number): boolean
	local far = math.sqrt(ahead * ahead + side * side)
	return far <= Twin.HALF + Twin.HAND + half and math.abs(side) >= 3
end

return Twin
