--!strict
--[[
	Hem: what everybody sews on the land that lies folded behind the border (design/wild/NUMBERS.md 20.15, 21.21, 21.27). On its first roll
	a pattern is printed, pale, as on cloth for cross-stitch: sixteen small pictures, eight on each side of the needle. Every stitch fills the
	next place of it in the colour of whoever sewed, first the pictures, then the ground between them; when all is sewn it begins again and
	the oldest stitch goes. All servers sew at the same cloth.

		Hem.land() -> land id | nil                  the next one that opens; nil when none is folded
		Hem.CELLS, Hem.BLOCKS, Hem.BLOCK             places: so many blocks of so many
		Hem.blank() -> { string }                    one string for each block, one letter for each place, "." = nothing yet
		Hem.sew(blocks, n, colours) -> n, { [block] = true }     colours = { 1..12 } one after the other; changes blocks
		Hem.thread(user id) -> 1..12                 her colour, for ever          Hem.THREADS[i] = Color3
		Hem.place(i) -> block, cell                  of the i-th stitch            Hem.printed(block, cell) -> boolean
		Hem.spot(land, block, cell) -> CFrame        there on the cloth: x along the border, y up the cloth, z out of it; studs of the world
		Hem.at(land, block, column, row) -> CFrame   the same between and beside the places, from 0, 0 on
		Hem.under(land, from, way, reach) -> Vector3 | nil      what a finger touches of it; way = a unit vector
		Hem.near(land, x, z) -> studs, block         from there to the pictures, and the nearest of them
		Hem.PITCH                                    studs from stitch to stitch
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Fold = require(script.Parent.Fold)

local COLS, ROWS = 13, 9
local SIDES = 8 -- pictures on each side of the needle
local PITCH = 4.6
local FIRST = 116 -- studs from the gate to the first picture: the needle, its thread and the button have their place
local FOOT = 9 -- studs up the cloth to the lowest row
local BETWEEN = 1.5 -- places between two pictures

local PICTURES = {
	{ -- heart
		"...........",
		"..##...##..",
		".####.####.",
		".#########.",
		".#########.",
		"..#######..",
		"...#####...",
		"....###....",
		".....#.....",
	},
	{ -- star
		".....#.....",
		".....#.....",
		"....###....",
		"###########",
		"..#######..",
		"...#####...",
		"...#####...",
		"..##...##..",
		".#.......#.",
	},
	{ -- a kitten that looks
		".#.......#.",
		".##.....##.",
		".#########.",
		".##.###.##.",
		".##.###.##.",
		".####.####.",
		"..#.#.#.#..",
		"...#...#...",
		"....###....",
	},
	{ -- flower
		"....###....",
		"..#.###.#..",
		".####.####.",
		".###...###.",
		"..#.###.#..",
		"....#.#....",
		".##..#..##.",
		"..##.#.##..",
		".....#.....",
	},
	{ -- mushroom
		"...#####...",
		".##.###.##.",
		".##########",
		"###.###.###",
		"###########",
		"....###....",
		"....###....",
		"....###....",
		"...#####...",
	},
	{ -- moon
		"....####...",
		"..###......",
		".###.....#.",
		".##.....###",
		".##......#.",
		".##........",
		".###.....#.",
		"..####.###.",
		"....####...",
	},
	{ -- fish
		"...........",
		"...####...#",
		".#######.##",
		"##.########",
		"###########",
		".#######.##",
		"...####...#",
		"...........",
		".#..#..#..#",
	},
	{ -- butterfly
		"##.......##",
		"###.#.#.###",
		"####.#.####",
		".####.####.",
		"..###.###..",
		".####.####.",
		"####.#.####",
		"##...#...##",
		".....#.....",
	},
	{ -- crown
		"...........",
		"#....#....#",
		"##..###..##",
		"###.###.###",
		"###########",
		"#.##.#.##.#",
		"###########",
		"...........",
		"###########",
	},
	{ -- a paw
		"...##.##...",
		"...##.##...",
		"##.......##",
		"##.#####.##",
		"..#######..",
		".#########.",
		".#########.",
		"..###.###..",
		"...........",
	},
	{ -- sun
		".....#.....",
		".#...#...#.",
		"..#.###.#..",
		"...#####...",
		"##.#####.##",
		"...#####...",
		"..#.###.#..",
		".#...#...#.",
		".....#.....",
	},
	{ -- house
		".....#..##.",
		"....###.##.",
		"...######..",
		"..#######..",
		".#########.",
		"..#.###.#..",
		"..#.#.#.#..",
		"..###.###..",
		"..###.###..",
	},
	{ -- a cloud and its rain
		"....###....",
		"..#######..",
		".#########.",
		"###########",
		"...........",
		"..#..#..#..",
		".#..#..#...",
		"..#..#..#..",
		".#..#..#...",
	},
	{ -- cherries
		"......###..",
		".....#.##..",
		"....#.#....",
		"...#...#...",
		"..#.....#..",
		".###...###.",
		"#####.#####",
		"#####.#####",
		".###...###.",
	},
	{ -- a key
		"..###......",
		".#...#.....",
		".#.#.######",
		".#...#..#.#",
		"..###...#.#",
		"...........",
		"#.#.#.#.#.#",
		".#.#.#.#.#.",
		"...........",
	},
	{ -- smile
		"...#####...",
		".##.....##.",
		"#...#.#...#",
		"#...#.#...#",
		"#.........#",
		"#.#.....#.#",
		"#..#####..#",
		".##.....##.",
		"...#####...",
	},
}

local Hem = {
	BLOCKS = 2 * SIDES,
	BLOCK = COLS * ROWS,
	CELLS = 2 * SIDES * COLS * ROWS,
	COLS = COLS,
	ROWS = ROWS,
	PITCH = PITCH,
	THREADS = {} :: { Color3 },
}
for i, hex in
	{
		0xFF4F6D,
		0xFF8A2B,
		0xFFD02E,
		0x9BE03A,
		0x2FC46B,
		0x20CDBE,
		0x35AFFF,
		0x4F6BFF,
		0x9A5BFF,
		0xE95BE0,
		0xFF8FC2,
		0xFFFFFF,
	}
do
	Hem.THREADS[i] = Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end
local LETTERS = "abcdefghijkl"

function Hem.land(): string?
	for _, id in Lands.NEXT do
		if not Lands.open(id) then
			return id
		end
	end
	return nil
end

function Hem.blank(): { string }
	return table.create(Hem.BLOCKS, string.rep(".", Hem.BLOCK))
end

-- Row 1 is the lowest; a picture is written from its top.
function Hem.printed(block: number, cell: number): boolean
	local col, row = (cell - 1) % COLS, (cell - 1) // COLS
	return col >= 1
		and col <= 11
		and string.sub(PICTURES[(block - 1) % #PICTURES + 1][ROWS - row], col, col) == "#"
end

-- First the pictures, one after the other, row by row from below as one sews; then what lies between them.
local order: { { number } } = {}
for _, pictures in { true, false } do
	for block = 1, Hem.BLOCKS do
		for row = 0, ROWS - 1 do
			for col = 1, COLS do
				local cell = row * COLS + (if row % 2 == 0 then col else COLS + 1 - col)
				if Hem.printed(block, cell) == pictures then
					table.insert(order, { block, cell })
				end
			end
		end
	end
end

function Hem.place(i: number): (number, number)
	local at = order[(i - 1) % Hem.CELLS + 1]
	return at[1], at[2]
end

function Hem.thread(user: number): number
	return user * 7 % #Hem.THREADS + 1
end

function Hem.sew(blocks: { string }, n: number, colours: { number }): (number, { [number]: boolean })
	local touched = {}
	for _, colour in colours do
		n += 1
		local block, cell = Hem.place(n)
		local text = blocks[block]
		blocks[block] = string.sub(text, 1, cell - 1)
			.. string.sub(LETTERS, colour, colour)
			.. string.sub(text, cell + 1)
		touched[block] = true
	end
	return n, touched
end

-- The colour that lies there, or nil.
function Hem.colour(text: string, cell: number): Color3?
	local at = string.find(LETTERS, string.sub(text, cell, cell), 1, true)
	return at and Hem.THREADS[at]
end

-- The border on which one can see it: the way along it, and the way into the folded land.
local function border(land: string): (any, number, number)
	for _, seam in Lands.SEAMS do
		if (seam.a == land and Lands.open(seam.b)) or (seam.b == land and Lands.open(seam.a)) then
			local out = if seam.b == land then 1 else -1
			return seam, if seam.along == "z" then out else 0, if seam.along == "x" then out else 0
		end
	end
	error(land .. " lies beside no open land")
end

local BEGINS = 14 -- studs into the fold: there the cloth is still flat
type Way = { long: { number }, at: { Vector3 } }
local ways: { [string]: Way } = {}

-- The cloth over one place of the border, from its foot up over the roll: how long it is until here, and where that is.
local function way(land: string, seam: any, ox: number, oz: number, along: number): Way
	along = math.floor(along * 10 + 0.5) / 10
	local key = land .. along
	local known = ways[key]
	if known then
		return known
	end
	-- the right hand of whoever looks at it
	local x, z = seam.x - oz * along, seam.z + ox * along
	local made: Way = { long = {}, at = {} }
	local long = 0
	for d = BEGINS, 80 do
		local fx, fz = x + ox * d, z + oz * d
		local at = Vector3.new(fx, Fold.Height(fx, fz), fz)
		local before = made.at[#made.at]
		long += if before then (at - before).Magnitude else 0
		table.insert(made.at, at)
		table.insert(made.long, long)
	end
	ways[key] = made
	return made
end

-- On the cloth: so far along the border from the gate, so far up from its foot; and which way is up there.
local function lies(land: string, along: number, high: number): (Vector3, Vector3)
	local seam, ox, oz = border(land)
	local it = way(land, seam, ox, oz, along)
	local n = 2
	while n < #it.long and it.long[n] < high do
		n += 1
	end
	local a, b = it.at[n - 1], it.at[n]
	return a:Lerp(b, (high - it.long[n - 1]) / (it.long[n] - it.long[n - 1])), (b - a).Unit
end

-- Where the first column of a picture is. The first one is the left one, on both sides of the needle.
local function left(block: number): number
	local far = FIRST + ((block - 1) // 2) * (COLS + BETWEEN) * PITCH
	return if block % 2 == 1 then far else -far - (COLS - 1) * PITCH
end

function Hem.at(land: string, block: number, col: number, row: number): CFrame
	local _, ox, oz = border(land)
	local at, up = lies(land, left(block) + col * PITCH, FOOT + row * PITCH)
	local right = Vector3.new(-oz, 0, ox)
	local back = right:Cross(up).Unit
	return CFrame.fromMatrix(at, right, up, back)
end

function Hem.spot(land: string, block: number, cell: number): CFrame
	return Hem.at(land, block, (cell - 1) % COLS, (cell - 1) // COLS)
end

-- What a finger touches: the first place of the cloth on this ray, and only where a picture is.
function Hem.under(land: string, from: Vector3, way_: Vector3, reach: number): Vector3?
	local seam, ox, oz = border(land)
	local STEP = 4
	local last = 0
	for t = STEP, reach, STEP do
		local p = from + way_ * t
		local deep = (p.X - seam.x) * ox + (p.Z - seam.z) * oz
		if deep > BEGINS and p.Y < Fold.Height(p.X, p.Z) then
			local low, high = last, t
			for _ = 1, 6 do
				local mid = (low + high) / 2
				local q = from + way_ * mid
				if q.Y < Fold.Height(q.X, q.Z) then
					high = mid
				else
					low = mid
				end
			end
			p = from + way_ * high
			local along = (p.X - seam.x) * -oz + (p.Z - seam.z) * ox
			deep = (p.X - seam.x) * ox + (p.Z - seam.z) * oz
			if deep > BEGINS and deep < 74 then
				for block = 1, Hem.BLOCKS do
					local off = along - left(block)
					if off > -PITCH and off < COLS * PITCH then
						return p
					end
				end
			end
			return nil
		end
		last = t
	end
	return nil
end

function Hem.near(land: string, x: number, z: number): (number, number)
	local best, which = 1e9, 1
	for block = 1, Hem.BLOCKS do
		local at = Hem.spot(land, block, (ROWS // 2) * COLS + COLS // 2 + 1).Position
		local far = math.sqrt((at.X - x) ^ 2 + (at.Z - z) ^ 2)
		if far < best then
			best, which = far, block
		end
	end
	return best, which
end

return Hem
