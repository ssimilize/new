--[[
	Trails: the eighteen ribbons a flyer can wear, two for each world. Looks only, bought for hearts; one worn at a time.
	Seen by the flyer on the way up and down and by everybody on the ground. Who sells them tells the flight who wears what:
	Flight:RegisterTrail(name, function(player) return id or nil end) on the server.

	name     what the shop says (Spanish and Portuguese in systems/flight, Text.luau); hearts: a proposal for the price
	colour   its colour in lists and for its particles
	ribbons  { colour, wide, at } bands behind the flyer: studs at size 1, `at` across; without: the plain ribbon
	loop     what drops off: the effect "trail.<loop>" of core/client/Stage/Tails.luau
	follow   { things, count, scale, string } things that fly along: names of the flight's Kit, in turn; string: tied to the feet;
	         face: degrees it looks aside, without it they tumble
]]

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

export type Ribbon = { colour: Color3, wide: number, at: number? }
export type Follow = {
	thing: string,
	count: number,
	scale: number,
	string: Color3?,
	colours: { Color3 }?,
	face: number?,
}
export type Trail = {
	id: string,
	name: string,
	world: string,
	hearts: number,
	colour: Color3,
	ribbons: { Ribbon }?,
	loop: string?,
	follow: Follow?,
}

local function band(hex: number, wide: number, at: number?): Ribbon
	return { colour = rgb(hex), wide = wide, at = at }
end

local List: { Trail } = {
	{
		id = "rainbow",
		name = "Rainbow road",
		world = "toon",
		hearts = 40,
		colour = rgb(0xFF5A6E),
		ribbons = {
			band(0xFF4D5E, 0.34, 0.68),
			band(0xFFB02E, 0.34, 0.34),
			band(0xFFF04D, 0.34, 0),
			band(0x4FDB6A, 0.34, -0.34),
			band(0x4AA8FF, 0.34, -0.68),
		},
	},
	{
		id = "ducks",
		name = "Duck parade",
		world = "toon",
		hearts = 90,
		colour = rgb(0xFFD02E),
		follow = { things = { "duck" }, count = 4, scale = 0.5, face = 25 },
	},
	{
		id = "bubbles",
		name = "Bubble bath",
		world = "jelly",
		hearts = 30,
		colour = rgb(0x8FE9FF),
		loop = "bubbles",
	},
	{
		id = "slime",
		name = "Slime drip",
		world = "jelly",
		hearts = 40,
		colour = rgb(0x7BEB4A),
		ribbons = { band(0x7BEB4A, 1.1) },
		loop = "slime",
	},
	{
		id = "mud",
		name = "Mud splash",
		world = "clay",
		hearts = 30,
		colour = rgb(0x9C6238),
		loop = "mud",
	},
	{
		id = "cans",
		name = "Just married",
		world = "clay",
		hearts = 90,
		colour = rgb(0xFFFFFF),
		loop = "hearts",
		follow = { things = { "boot", "pan", "boot" }, count = 3, scale = 0.5, string = rgb(0xFFF7E2) },
	},
	{
		id = "wool",
		name = "Loose thread",
		world = "plush",
		hearts = 30,
		colour = rgb(0xFF7FB0),
		ribbons = { band(0xFF7FB0, 0.22, 0.3), band(0xFFE9F2, 0.22, -0.3) },
		loop = "wool",
	},
	{
		id = "hearts",
		name = "Love letters",
		world = "plush",
		hearts = 40,
		colour = rgb(0xFF5C8A),
		loop = "hearts",
	},
	{
		id = "party",
		name = "Party popper",
		world = "foil",
		hearts = 40,
		colour = rgb(0xFFC93C),
		loop = "party",
	},
	{
		id = "balloons",
		name = "Birthday balloons",
		world = "foil",
		hearts = 90,
		colour = rgb(0xFF5A6E),
		follow = {
			things = { "balloon" },
			count = 4,
			scale = 0.55,
			string = rgb(0xFFFFFF),
			colours = { rgb(0xFF4D5E), rgb(0xFFC93C), rgb(0x4AA8FF), rgb(0x7BEB4A) },
			face = 0,
		},
	},
	{
		id = "paint",
		name = "Wet paint",
		world = "painted",
		hearts = 40,
		colour = rgb(0x3D7BFF),
		ribbons = { band(0x3D7BFF, 0.7, 0.3), band(0xFF5CA8, 0.7, -0.3) },
		loop = "paint",
	},
	{
		id = "petals",
		name = "Flower rain",
		world = "painted",
		hearts = 30,
		colour = rgb(0xFF9FC4),
		loop = "petals",
	},
	{
		id = "popcorn",
		name = "Popcorn",
		world = "film",
		hearts = 90,
		colour = rgb(0xFFE9A8),
		loop = "popcorn",
		follow = { things = { "popcorn" }, count = 4, scale = 0.55 },
	},
	{
		id = "rocket",
		name = "Rocket boots",
		world = "film",
		hearts = 60,
		colour = rgb(0xFF8A2E),
		ribbons = { band(0xFFD23C, 0.5) },
		loop = "rocket",
	},
	{
		id = "feathers",
		name = "Pillow fight",
		world = "fluff",
		hearts = 30,
		colour = rgb(0xFFFFFF),
		loop = "feathers",
	},
	{
		id = "snow",
		name = "First snow",
		world = "fluff",
		hearts = 40,
		colour = rgb(0xBFEBFF),
		ribbons = { band(0xDFF6FF, 0.5) },
		loop = "snow",
	},
	{
		id = "comet",
		name = "Comet tail",
		world = "moon",
		hearts = 60,
		colour = rgb(0x7FA8FF),
		ribbons = { band(0x7FA8FF, 1.2), band(0xFFFFFF, 0.45) },
		loop = "comet",
	},
	{
		id = "lanterns",
		name = "Sky lanterns",
		world = "moon",
		hearts = 90,
		colour = rgb(0xFFB347),
		follow = { things = { "skylantern" }, count = 4, scale = 0.5, face = 0 },
	},
}

local ById: { [string]: Trail } = {}
for _, trail in List do
	ById[trail.id] = trail
end

return { List = List, ById = ById }
