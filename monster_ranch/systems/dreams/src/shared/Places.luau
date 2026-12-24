--[[
	Places: where a dream is: nine lands and fifteen dream worlds. A row names the pieces of a finished world kit by what they are for; the rooms
	(client/World/Room) need nothing else. No code for a new place.

	  world    whose sky, light and colours (content/Worlds.ById); the pieces are "<world>/<name>"
	  floor    colours of the ground: { tile, other tile }; wall = { base, stripe }; edge = the colour of rims, the water and the paper
	  tall     something high that stands about: lamps, towers     near   small things of a room      far   what floats outside
	  toy      what one makes big: bridge, cushion, weight          folk   who marches                  nap   who sleeps in a hush
	  guard    who stands in the way                                 boat   what floats on a river
	  Places.of(line) -> place row: what a family dreams of when it falls asleep first
]]

local List: { any } = {
	{
		id = "halls",
		floor = { 0xFFEBA6, 0xFFDA6E },
		wall = { 0xFFD95C, 0xFFF3C4 },
		edge = 0xFFF6DC,
		water = 0x5AD8D0,
		tall = { "lamp" },
		near = { "plant", "chair", "nook" },
		far = { "hall", "stair", "spill", "room_pool" },
		toy = "chair",
		folk = { "sock_berry", "sock_lagoon", "sock_violet" },
		nap = "sock_violet",
		guard = "sock_right",
		boat = "duck",
	},
	{
		id = "sugar",
		floor = { 0xFFE3B0, 0xF6B8C8 },
		wall = { 0xF7A8C0, 0xFFF1DC },
		edge = 0xFFF8EC,
		water = 0x7A4526,
		tall = { "pops", "cone" },
		near = { "cupcake", "macaroons", "dollop" },
		far = { "castle", "cliff", "hill", "tier" },
		toy = "cookie",
		folk = { "guard", "guard", "captain" },
		nap = "cupcake",
		guard = "king",
		boat = "boat",
	},
}

local ById: { [string]: any } = {}
for _, row in List do
	row.world = row.world or row.id
	ById[row.id] = row
end

-- Who dreams of what. The first cat of the game dreams of yellow rooms.
local OF: { [string]: string } = {
	staticat = "halls",
	budling = "meadow",
	inklet = "comic",
	cometkit = "mecha",
	bubblin = "deep",
	jellow = "jelly",
	tempestray = "pirate",
	gulperling = "kaiju",
	pebblet = "clay",
	mudpuff = "sugar",
	castlet = "castle",
	scarabit = "temple",
	mochibun = "sugar",
	pengling = "plush",
	drizzlet = "shrine",
	tinselkit = "toys",
	nullkit = "pixel",
	lodebug = "mecha",
	brassling = "toys",
	lanternling = "foil",
	mossbun = "painted",
	silklet = "shrine",
	prismite = "neon",
	aurowl = "academy",
	batterfly = "film",
	boolet = "halls",
	wyrmlet = "castle",
	eclipsette = "neon",
	cindlet = "kaiju",
	yetikit = "fluff",
	frostfly = "academy",
	floelet = "deep",
	gravitoad = "moon",
	twinklet = "toon",
	orbiton = "pixel",
	dawnling = "temple",
}

local Places = { List = List, ById = ById, OF = OF }

function Places.of(line: string): any
	return ById[OF[line]] or List[#line % #List + 1] -- a place that is not built yet
end

return Places
