--[[
	Covers: Granny Bun's Hollow as numbers, in the frame of shared/Hollow (+z is the way out). She is always cold: in the middle lie nine blankets, one
	from each land, one over the other, and under the last three who were thought lost. Whoever takes the corner of the uppermost and runs pulls it
	off. Pure, but for `left`.

		Covers.left                    how many still lie there; 9 on the server, the client counts down on its own screen
		Covers.mound(x, z, left) -> y  how high the heap is there with so many blankets
		Covers.height(x, z) -> y       boards, and the heap as it is now
		Covers.CORNERS                 [n] = { x, z }: where the corner of blanket n lies; 9 is the uppermost
		Covers.HOOKS                   [n] = CFrame: where it hangs afterwards, front +z
		Covers.PULL                    so far from its corner it comes off
		Covers.LOST                    three: { recipe, x, z, turn, scale }
		Covers.OVEN                    { x, z, r }; Covers.push keeps her out of it
		Covers.Throws, Shy, Crumbs, ROOF, KINDS     as in shared/Wash
]]

type Any = any

local MANY, WIDE, EACH = 9, 25, 1.4

local Covers = {
	WALL = 57.4,
	ROOF = 40,
	MANY = MANY,
	WIDE = WIDE,
	left = MANY,
	PULL = 13,
	KINDS = { "bun" },
	TALL = 22,
	OVEN = { x = 0, z = -46, r = 11 },
	CORNERS = {} :: { { x: number, z: number } },
	HOOKS = {} :: { CFrame },
	LOST = {
		{ "plush/bunny", -6.5, 1.5, -14, 0.5 },
		{ "plush/owl", 0, -2, 0, 0.55 },
		{ "plush/mouse", 6.5, 1.5, 14, 0.55 },
	} :: { Any },
}

for n = 1, MANY do
	-- Never the next one right beside the last: she runs once round the heap.
	local a = math.rad(35 + n * 130)
	Covers.CORNERS[n] = { x = math.sin(a) * (WIDE + 2.5), z = math.cos(a) * (WIDE + 2.5) }
	-- Along the wall from one side of the way out to the other, but for the oven.
	local k = n + (if n > 4 then 0.75 else 0) - 5.375
	local b = math.rad(k * 26.5)
	Covers.HOOKS[n] = CFrame.new(math.sin(b) * 51.5, 22, -math.cos(b) * 51.5)
		* CFrame.Angles(0, -b, 0)
		* CFrame.Angles(math.rad(4), 0, 0)
end

function Covers.mound(x: number, z: number, left: number): number
	local far = math.sqrt(x * x + z * z) / WIDE
	if left <= 0 or far >= 1 then
		return 0
	end
	local u = 1 - far
	local dome = u * u * (3 - 2 * u)
	-- Lumps: somebody lies under it.
	local lumps = 1.1 * math.exp(-((x + 6.5) ^ 2 + z * z) / 16)
		+ 1.4 * math.exp(-(x * x + (z + 2) ^ 2) / 16)
		+ 1.1 * math.exp(-((x - 6.5) ^ 2 + z * z) / 16)
	return dome * (1.6 + left * EACH) + lumps * math.min(1, u * 3)
end

function Covers.height(x: number, z: number): number
	return Covers.mound(x, z, Covers.left)
end

-- Round the oven.
function Covers.push(x: number, z: number, r: number): (number, number, number)
	local dx, dz = x - Covers.OVEN.x, z - Covers.OVEN.z
	local far, most = math.sqrt(dx * dx + dz * dz), Covers.OVEN.r + 1.5 + math.min(r, 6)
	if far >= most or far < 0.01 then
		return x, z, 0
	end
	return Covers.OVEN.x + dx / far * most, Covers.OVEN.z + dz / far * most, most - far
end

function Covers.over(): boolean
	return false
end

-- Heaps of buns: they throw one up. In the form of Hollow.things.
Covers.Throws = {
	{ x = -35, z = 27, r = 8.4, high = 5.4, throw = 60, turn = 0 },
	{ x = 36, z = 26, r = 8.4, high = 5.4, throw = 60, turn = 50 },
	{ x = -42, z = -8, r = 8, high = 5.2, throw = 64, turn = 110 },
	{ x = 42, z = -10, r = 8, high = 5.2, throw = 64, turn = 170 },
}
Covers.Shy = { { x = -22, z = -37 }, { x = 22, z = -37 } }
Covers.Crumbs = {
	{ "covers/slipper", -17, 33, 30, 1 },
	{ "covers/slipper", -22, 36, 60, 1 },
	{ "covers/bottle", 24, -26, -40, 1 },
	{ "covers/cup", 13, -38, -20, 1 },
	{ "covers/cushion", 47, 10, -70, 1 },
	{ "covers/cushion", -47, 9, 60, 1 },
	{ "covers/cushion", 17, 38, 200, 0.8 },
} :: { Any }

function Covers.names(): { string }
	local out, seen = {}, {}
	local function want(name: string)
		if not seen[name] then
			seen[name] = true
			table.insert(out, name)
		end
	end
	for _, name in { "walls", "roof", "floor", "moon", "oven", "eyes", "eyes_glad", "corner", "bun" } do
		want("covers/" .. name)
	end
	for n = 1, MANY do
		want("covers/cover" .. n)
		want("covers/flat" .. n)
	end
	for _, row in Covers.LOST do
		want(row[1])
	end
	for _, row in Covers.Crumbs do
		want(row[1])
	end
	return out
end

return Covers
