--!strict
--[[
	Lands: the Patchwork (DESIGN.md 3). Nine lands of 1,300 x 1,300 studs, sewn together; x east, north is -z, the middle of
	Toon Meadows is 0, 0. The colours, skies and names are those of content/Worlds, by the same id.

	  at      place in the patchwork: { east, south }, -1 to 1       x, z   its middle in studs
	  stuff   what hatches here is made of it (content/Stuffs)
	  homes   the family at home on each of its four floors: { kitten, horse, house, hill }
	  neighbours   { north?, east?, south?, west? } = land ids

		Lands.at(x, z) -> land id of the ground there (nearest one outside the map)
		Lands.SEAMS     { { id, a, b, x, z, along = "x" | "z" } }: twelve borders, a seesaw stands on each
		Lands.SITES     { { id, x, z } }: 24 places for a ranch, on a square just inside the border of Toon Meadows, each on
		                its own low hill
		Lands.BEDS      { { id, land, x, z, y? } }: where a ranch that walks lies down in the other eight lands, 145 x 145, level (y: the
		                height it is levelled at; none: the page of the land has done it), found with systems/land/tools/beds
		Lands.dream(slot) -> x, z: the middle of a dream, far outside the map
		Lands.open(id) -> boolean     whether one can go there in this build. The others lie folded under cloud behind their seam until
		                their Saturday (design/wild/NUMBERS.md 14): there is nothing in them, and nobody is sent there
		Lands.NEXT      the order in which they open
		Lands.choose({ id }?)         opens these lands and folds the others; nothing: all nine (specs, tools, pictures). Whoever has asked
		                for a height before it must call Ground.Forget()
]]

local Worlds = require(script.Parent.Worlds)

export type Land = {
	id: string,
	name: string,
	stuff: string,
	at: { number },
	x: number,
	z: number,
	homes: { string },
	neighbours: { [string]: string },
}
export type Seam = { id: string, a: string, b: string, x: number, z: number, along: string }

local SIDE = 1300

local function land(id: string, stuff: string, east: number, south: number, homes: { string }): Land
	return {
		id = id,
		name = Worlds.ById[id].name,
		stuff = stuff,
		at = { east, south },
		x = east * SIDE,
		z = south * SIDE,
		homes = homes,
		neighbours = {},
	}
end

local List: { Land } = {
	land("toon", "ink", 0, 0, { "budling", "staticat", "inklet", "cometkit" }),
	land("jelly", "jelly", 0, 1, { "bubblin", "jellow", "gulperling", "tempestray" }),
	land("clay", "clay", -1, 1, { "scarabit", "mudpuff", "castlet", "pebblet" }),
	land("plush", "plush", -1, 0, { "mochibun", "tinselkit", "pengling", "drizzlet" }),
	land("foil", "foil", -1, -1, { "lodebug", "brassling", "nullkit", "lanternling" }),
	land("painted", "paint", 1, 0, { "silklet", "mossbun", "aurowl", "prismite" }),
	land("film", "film", 1, 1, { "batterfly", "boolet", "eclipsette", "wyrmlet" }),
	land("fluff", "fluff", 0, -1, { "frostfly", "cindlet", "yetikit", "floelet" }),
	land("moon", "moon", 1, -1, { "twinklet", "gravitoad", "dawnling", "orbiton" }),
}

local ById: { [string]: Land } = {}
local cells: { [string]: Land } = {}
for _, row in List do
	ById[row.id] = row
	cells[row.at[1] .. " " .. row.at[2]] = row
end

local SEAMS: { Seam } = {}
for _, row in List do
	local x, z = row.at[1], row.at[2]
	local east, south = cells[(x + 1) .. " " .. z], cells[x .. " " .. (z + 1)]
	if east then
		row.neighbours.east, east.neighbours.west = east.id, row.id
		table.insert(SEAMS, {
			id = row.id .. "_" .. east.id,
			a = row.id,
			b = east.id,
			x = row.x + SIDE / 2,
			z = row.z,
			along = "z",
		})
	end
	if south then
		row.neighbours.south, south.neighbours.north = south.id, row.id
		table.insert(SEAMS, {
			id = row.id .. "_" .. south.id,
			a = row.id,
			b = south.id,
			x = row.x,
			z = row.z + SIDE / 2,
			along = "x",
		})
	end
end

local SITES: { { id: string, x: number, z: number } } = {}
local OFF = 552 -- distance of their square from the middle; the roads to the four seams pass between them
for _, side in { { 0, -1 }, { 1, 0 }, { 0, 1 }, { -1, 0 } } do
	for _, along in { -407, -262, -117, 117, 262, 407 } do
		table.insert(SITES, {
			id = "s" .. (#SITES + 1),
			x = side[1] * OFF + (if side[1] == 0 then along else 0),
			z = side[2] * OFF + (if side[2] == 0 then along else 0),
		})
	end
end

-- From the middle of the land: x, z, y. Four each; Clay has two and Painted three, there is no more level ground without a wall or a river.
local LEVEL: { [string]: { { number } } } = {
	jelly = { { -520, -210 }, { 520, -210 }, { -420, -540, 16 }, { 480, -540, 21 } },
	clay = { { 520, 270 }, { 508, -506 } },
	plush = { { -478, 520 }, { 538, 540 }, { -200, -520, 27 }, { 520, -320, 30 } },
	foil = { { -535, 535 }, { 535, -535 }, { 520, 380, 27 }, { -350, 520, 51 } },
	painted = { { -530, -315 }, { 110, 540 }, { 560, 320, 23 } },
	film = { { -530, -530 }, { 530, -530, 18 }, { -540, 300, 17 }, { 340, -480, 19 } },
	fluff = { { -535, -340 }, { 535, -340 }, { -480, 540, 17 }, { 520, -540, 18 } },
	moon = { { -520, 500 }, { -535, -490 }, { 0, 540, 20 }, { -540, -300, 19 } },
}
local BEDS: { { id: string, land: string, x: number, z: number, y: number? } } = {}
for _, row in List do
	for i, at in LEVEL[row.id] or {} do
		table.insert(BEDS, {
			id = "b_" .. row.id .. "_" .. i,
			land = row.id,
			x = row.x + at[1],
			z = row.z + at[2],
			y = at[3],
		})
	end
end

local Lands = {
	OPEN = {} :: { [string]: boolean },
	FIRST = { "toon", "plush", "jelly" }, -- the first release
	NEXT = { "painted", "fluff", "clay", "foil", "film", "moon" },
	List = List,
	ById = ById,
	SEAMS = SEAMS,
	SITES = SITES,
	BEDS = BEDS,
	BED = 145, -- studs across the level ground under it
	SITE = 100, -- studs across a ranch
	SIDE = SIDE,
	HALF = SIDE * 1.5, -- the map ends here, both ways
	SEAM = 40, -- how wide a border is
	OLD = 3, -- Hills asleep in each land: g_<land>_1 to 3
	DREAMS = 8,
	DAY = 1425, -- seconds of a day, 24 minutes less a quarter of one. Sixty are a quarter of an hour short of a real day (D169, core/tests/Clock.spec)
}

function Lands.open(id: string): boolean
	return Lands.OPEN[id] == true
end

function Lands.choose(ids: { string }?)
	table.clear(Lands.OPEN)
	for _, row in List do
		if not ids or table.find(ids, row.id) then
			Lands.OPEN[row.id] = true
		end
	end
end

Lands.choose(Lands.FIRST)

function Lands.at(x: number, z: number): string
	local east = math.clamp(math.floor(x / SIDE + 0.5), -1, 1)
	local south = math.clamp(math.floor(z / SIDE + 0.5), -1, 1)
	return cells[east .. " " .. south].id
end

function Lands.dream(slot: number): (number, number)
	return 8000, -7000 + 2000 * (slot - 1)
end

return Lands
