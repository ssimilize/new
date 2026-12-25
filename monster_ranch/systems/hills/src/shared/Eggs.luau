--[[
	Eggs: Uncle Floe's Hollow as numbers, in the frame of shared/Hollow (+z is the way out). Eggs that other people forgot. He has stood on one for
	ninety years; whoever sits still on another keeps it warm, and it opens. Pure, but for `open`.

		Eggs.List                  six: { x, z, turn }; each lies in a nest, EGG.high over the floor, EGG.r wide
		Eggs.open                  [i] = true: that one is empty, there is nothing left to stand on (only the client changes it, on its own screen)
		Eggs.on(x, z, more?) -> i | nil     which one she sits on; more = studs beside it that count as well (a horse has a belly)
		Eggs.CHAIR                 his rocking chair; Eggs.SEATS where the hatched ones sit in it, in its frame
		Eggs.WARM                  seconds it takes
		Eggs.push, Throws, Shy, Crumbs, ROOF, KINDS     as in shared/Covers
]]

type Any = any

local Eggs = {
	WALL = 57.4,
	ROOF = 40,
	TALL = 26,
	WARM = 4.5,
	EGG = { r = 5.2, high = 7.4 },
	open = {} :: { [number]: boolean },
	List = {
		{ x = -17, z = 14, turn = 25 },
		{ x = 18, z = 11, turn = -30 },
		{ x = -29, z = -12, turn = 70 },
		{ x = 0, z = -8, turn = 0 },
		{ x = 29, z = -14, turn = -75 },
		{ x = 2, z = 24, turn = 180 },
	},
	CHAIR = { x = 0, z = -42, r = 12 },
	SEATS = {
		Vector3.new(-5.6, 8.4, 1),
		Vector3.new(-1.9, 8.4, 2.4),
		Vector3.new(1.9, 8.4, 2.4),
		Vector3.new(5.6, 8.4, 1),
		Vector3.new(-3.2, 8.4, -2.2),
		Vector3.new(3.2, 8.4, -2.2),
	},
	KINDS = { "hatch1", "hatch2", "hatch3", "hatch4", "hatch5", "hatch6" },
}

function Eggs.on(x: number, z: number, more: number?): number?
	for i, egg in Eggs.List do
		if not Eggs.open[i] and (x - egg.x) ^ 2 + (z - egg.z) ^ 2 < (Eggs.EGG.r + (more or 0)) ^ 2 then
			return i
		end
	end
	return nil
end

function Eggs.height(x: number, z: number): number
	local i = Eggs.on(x, z)
	if not i then
		return 0
	end
	local egg = Eggs.List[i]
	local d = ((x - egg.x) ^ 2 + (z - egg.z) ^ 2) / Eggs.EGG.r ^ 2
	return Eggs.EGG.high * (1 - d) ^ 0.5
end

function Eggs.push(x: number, z: number, r: number): (number, number, number)
	local dx, dz = x - Eggs.CHAIR.x, z - Eggs.CHAIR.z
	local far, most = math.sqrt(dx * dx + dz * dz), Eggs.CHAIR.r + math.min(r, 6)
	if far >= most or far < 0.01 then
		return x, z, 0
	end
	return Eggs.CHAIR.x + dx / far * most, Eggs.CHAIR.z + dz / far * most, most - far
end

function Eggs.over(): boolean
	return false
end

-- Drifts of down: they throw one up. In the form of Hollow.things.
Eggs.Throws = {
	{ x = -36, z = 25, r = 8.6, high = 5.2, throw = 60, turn = 0 },
	{ x = 37, z = 22, r = 8.6, high = 5.2, throw = 60, turn = 70 },
	{ x = -46, z = -2, r = 7.4, high = 4.8, throw = 64, turn = 140 },
	{ x = 47, z = -2, r = 7.4, high = 4.8, throw = 64, turn = 210 },
}
Eggs.Shy = { { x = -23, z = -36 }, { x = 23, z = -36 } }
Eggs.Crumbs = {
	{ "eggs/globe", -41, -25, 40, 1 },
	{ "eggs/mitten", 14, 37, 30, 1 },
	{ "eggs/mitten", 20, 39, 65, 1 },
	{ "eggs/skis", 47, 13, -75, 1 },
	{ "eggs/books", 40, -28, -40, 1 },
	{ "covers/cup", 14, -33, -20, 1 },
} :: { Any }

function Eggs.names(): { string }
	local out, seen = {}, {}
	local function want(name: string)
		if not seen[name] then
			seen[name] = true
			table.insert(out, name)
		end
	end
	for _, name in { "dome", "floor", "nest", "chair", "lantern", "flame", "crack", "shell", "drift" } do
		want("eggs/" .. name)
	end
	for i = 1, #Eggs.List do
		want("eggs/egg" .. i)
		want("eggs/hatch" .. i)
	end
	for _, row in Eggs.Crumbs do
		want(row[1])
	end
	return out
end

return Eggs
