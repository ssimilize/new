--!strict
--[[
	Toys: what a player plays with by hand, and hats for pets. Bought with hearts, once and for ever; one hat fits every pet at
	every size, and all of them may wear it at the same time.

	  id       "<world>_<name>"; recipes <world>/toy_<name> and <world>/hat_<name>
	  Toys     kind "ball", "disc", "feather" or "spot". Of a ball: bounce 0 to 0.95, fall (1 = as things fall), roll seconds,
	           breaks = an effect where it lands (a snowball), then a new one is in the hand
	  Hats     hearts; the first of a world is a present when its page is full
]]

export type Toy = {
	id: string,
	world: string,
	name: string,
	hearts: number,
	kind: string,
	bounce: number,
	fall: number,
	roll: number,
	breaks: string?,
}
export type Hat = { id: string, world: string, name: string, hearts: number }

local Toys: { Toy } = {}
local Hats: { Hat } = {}

local function toy(world: string, id: string, name: string, hearts: number, kind: string, how: any?)
	local h = how or {}
	table.insert(Toys, {
		id = world .. "_" .. id,
		world = world,
		name = name,
		hearts = hearts,
		kind = kind,
		bounce = h.bounce or 0.6,
		fall = h.fall or 1,
		roll = h.roll or 1.2,
		breaks = h.breaks,
	})
end

toy("toon", "ball", "Laughing ball", 0, "ball", { bounce = 0.72 })
toy("toon", "disc", "Flying saucer pan", 3, "disc")
toy("jelly", "ball", "Jelly ball", 3, "ball", { bounce = 0.94, roll = 0.6 })
toy("clay", "ball", "Clay lump", 3, "ball", { bounce = 0.12, roll = 0.3 })
toy("plush", "ball", "Wool ball", 3, "ball", { bounce = 0.4, roll = 3 })
toy("plush", "feather", "Feather on a string", 5, "feather")
toy("foil", "ball", "Balloon ball", 4, "ball", { bounce = 0.85, fall = 0.22, roll = 0.8 })
toy("painted", "ball", "Paint ball", 4, "ball", { bounce = 0.3, breaks = "paint" })
toy("film", "spot", "The little spotlight", 6, "spot")
toy("film", "ball", "Bouncing bomb", 4, "ball", { bounce = 0.55, roll = 1.6, breaks = "smoke" })
toy("fluff", "ball", "Snowball", 3, "ball", { bounce = 0, breaks = "snow" })
toy("moon", "ball", "Little moon", 5, "ball", { bounce = 0.8, fall = 0.16, roll = 1 })

local function hat(world: string, id: string, name: string, hearts: number)
	table.insert(Hats, { id = world .. "_" .. id, world = world, name = name, hearts = hearts })
end

hat("toon", "party", "Party hat", 3)
hat("toon", "chef", "Chef's hat", 4)
hat("toon", "crown", "Paper crown", 6)
hat("toon", "propeller", "Propeller cap", 5)
hat("toon", "mushroom", "Mushroom cap", 4)
hat("jelly", "duck", "Rubber duck", 5)
hat("jelly", "shark", "Shark bite", 6)
hat("jelly", "pudding", "Pudding with a cherry", 4)
hat("clay", "pot", "Flower pot", 4)
hat("clay", "dino", "Dino hood", 6)
hat("clay", "volcano", "Tiny volcano", 6)
hat("plush", "nightcap", "Nightcap", 4)
hat("plush", "teapot", "Tea cosy", 5)
hat("plush", "bunny", "Bunny ears", 5)
hat("foil", "popcorn", "Popcorn bucket", 5)
hat("foil", "wizard", "Glitter wizard", 6)
hat("foil", "ferris", "Ferris wheel", 7)
hat("painted", "beret", "Painter's beret", 4)
hat("painted", "nest", "Bird's nest", 5)
hat("painted", "sun", "Sunflower", 4)
hat("film", "top", "Top hat with a rabbit", 6)
hat("film", "director", "Director's cap", 4)
hat("film", "light", "A bright idea", 6)
hat("fluff", "bobble", "Bobble hat", 4)
hat("fluff", "earmuffs", "Penguin earmuffs", 5)
hat("fluff", "cloud", "Private rain cloud", 6)
hat("moon", "helmet", "Goldfish helmet", 7)
hat("moon", "ufo", "Visitors", 6)
hat("moon", "antenna", "Star antennas", 4)

-- ─── The seasons ─────────────────────────────────────────────────────────────────────
-- Found on the road of a season (content/Seasons.luau), never sold: hearts 0, and not in the lists above.
local shelfToys, shelfHats = Toys, Hats
Toys, Hats = {}, {}
toy("lantern", "ball", "Moon on a leash", 0, "ball", { bounce = 0.86, fall = 0.2, roll = 1 })
hat("lantern", "lamp", "Bedside lamp", 0)
hat("lantern", "star", "Fallen star", 0)
hat("lantern", "jar", "Jar of fireflies", 0)
hat("lantern", "owl", "Owl, not awake", 0)
hat("lantern", "moon", "Moon in a nightcap", 0)
hat("lantern", "moth", "Moth in love", 0)
hat("lantern", "cake", "Moon cake", 0)
hat("lantern", "dragon", "Paper dragon", 0)
hat("lantern", "tower", "Lantern tower", 0)
toy("spring", "ball", "Dandelion", 0, "ball", { bounce = 0.35, fall = 0.18, roll = 0.6, breaks = "petals" })
hat("spring", "sprout", "First sprout", 0)
hat("spring", "can", "Watering can", 0)
hat("spring", "beehive", "Beehive", 0)
hat("spring", "frog", "Frog with an umbrella", 0)
hat("spring", "tulip", "Grumpy tulip", 0)
hat("spring", "ladybird", "Ladybird family", 0)
hat("spring", "worm", "Worm with a flat", 0)
hat("spring", "egg", "Almost hatched", 0)
hat("spring", "butterfly", "Butterfly bow", 0)
local SeasonToys, SeasonHats = Toys, Hats
-- What a friend came with (Friends:Join): never sold and on no road; from then on it hangs in her wardrobe.
Toys, Hats = {}, {}
hat("nest", "eggcap", "Cap from the egg", 0)
local OwnHats = Hats
Toys, Hats = shelfToys, shelfHats

local ById: { [string]: any } = {}
for _, row in Toys do
	ById[row.id] = row
end
for _, row in SeasonToys do
	ById[row.id] = row
end
local HatById: { [string]: Hat } = {}
for _, row in SeasonHats do
	HatById[row.id] = row
end
for _, row in OwnHats do
	HatById[row.id] = row
end
for _, row in Hats do
	HatById[row.id] = row
	assert(ById[row.id] == nil, "a toy and a hat share the id " .. row.id)
end

return {
	Toys = Toys,
	Hats = Hats,
	ById = ById,
	HatById = HatById,
	SeasonToys = SeasonToys,
	SeasonHats = SeasonHats,
}
