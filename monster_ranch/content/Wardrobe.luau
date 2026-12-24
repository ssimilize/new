--!strict
--[[
	Wardrobe: where in the open world each piece of clothing is earned (design/wild/HERO.md 4). Every piece has exactly one source,
	no source rolls dice, nothing comes twice and nothing is ever missed for good. systems/hero_studio gives them; its spec `wardrobe`
	proves all of this and plays two weeks of evenings.

		Wardrobe.List       { source }     source = { id, kind, land?, place?, line?, key?, pieces = { path } }
		Wardrobe.ById[id]                  "tailor/toon" "dream/neon" "hill/g_toon_2" "sewn/toon/hole1" "friend/budling" "wonder/toon" "shop"
		Wardrobe.Sets[set]                 the source that has the clothes of a set: a tailor, a dream or the shop
		Wardrobe.free(path, slot, tier, set?)   everybody has it from the start
		Wardrobe.COMING[path]              has its place already, but lane wear has not sewn it yet: nobody is promised it
		Wardrobe.FINALE[slot]              of a set: comes by itself when all the rest of it is there

	kind      who gives it                                     when
	"tailor"  the tailor of a land                             for STUFF[tier] units of the land's stuff; one shows the next piece of each of his sets; one a day from all tailors
	"dream"   a dream world                                    on floors 3, 6, 9 ...: the next piece one lacks from there
	"hill"    one of the 27 Hills (key = its body)             the first time one has helped it: one Hill, one back
	"sewn"    a piece of a land's patch (content/Hearts)       when Story sews it: champions, mouse holes, the land's own game, silver
	"friend"  a family (line)                                  its first friend teaches a face
	"wonder"  the wonder of a land, once a week                seen: the next of its two
	"sky"     a weather she made herself (design/wild/CLOUDS.md) "sky/<coat>": the first time; "sky/thanks10": so many thanks for it
	"camp"    the people at the fires (systems/folk Camps)     her first win there: the scarf that grows
	"shop"    the shops of the folk                            STARS each, one a week; six at a time, tomorrow it begins elsewhere in the list

	A new set is a word in TAILORS, DREAMS or at the shop; a new piece without a set is a word in one of the other tables. The spec names what
	has no place. Who one is costs nothing: skins, colours, plain faces and every natural kind of hair are free.
]]

export type Source = {
	id: string,
	kind: string,
	land: string?,
	place: string?,
	line: string?,
	key: string?,
	n: number?, -- "sky": thanks
	sets: { string }?,
	pieces: { string },
}

local Hearts = require(script.Parent.Hearts)
local Lands = require(script.Parent.Lands)

local Wardrobe = {
	STUFF = { 20, 20, 30, 45, 60 }, -- units of the land's stuff, by tier
	STARS = 1000,
	WAITS = 3, -- the tailors together sew one piece a day for a player, the shop sells one a week; so many wait at most (NUMBERS.md 20)
	SHELF = 6, -- looks a shop shows at a time
	EVERY = 3, -- floors of a dream from piece to piece
	FINALE = { aura = true, entrance = true, awakening = true },
	COMING = {} :: { [string]: boolean },
	List = {} :: { Source },
	ById = {} :: { [string]: Source },
	Sets = {} :: { [string]: Source },
}

-- ─── Whole sets ──────────────────────────────────────────────────────────────────────

-- In the order he sews them. The outfit made of the land itself (lane wear) goes in front of the others when it is there.
local TAILORS: { { any } } = {
	{ "toon", "stillwet", "paperwind", "stormstar" },
	{ "jelly", "wobble", "grandvoyage" },
	{ "clay", "byhand", "surge" },
	{ "plush", "readyornot", "stitches" },
	{ "foil", "dontletgo", "pilotzero" },
	{ "painted", "nearlydone", "lanternmoth" },
	{ "film", "taketwo", "shadowking" },
	{ "fluff", "tumbledry", "sixwings" },
	{ "moon", "fallsup", "firstcheese", "moonwitch" },
}

local DREAMS: { { string } } = {
	{ "shrine", "foxlantern" },
	{ "kaiju", "tinyterror" },
	{ "neon", "encore" },
	{ "comic", "comet" },
	{ "temple", "laurel" },
	{ "halls", "yellowrooms" },
	{ "castle", "dragonlord" },
	{ "toys", "windup" },
	{ "sugar", "toasted" },
	{ "mecha", "cometunit" },
	{ "pirate", "crosswind" },
	{ "pixel", "streamcat" },
	{ "meadow", "hatched" },
	{ "academy", "nightschool" },
	{ "deep", "moonpatrol" },
}

-- ─── One place, one piece ────────────────────────────────────────────────────────────

-- What one wears on one's back is the Hill's: three in each land, g_<land>_1 to 3.
local HILLS: { [string]: { string } } = {
	toon = { "wings/goodwind", "tail/foxbrush", "wings/highfive" },
	jelly = { "wings/deepglide", "tail/koitail", "wings/skimmer" },
	clay = { "tail/imptail", "wings/kilnheart", "cape/laststand" },
	plush = { "tail/giftbow", "wings/sweetswirl", "tail/squirreltail" },
	foil = { "wings/summerslice", "wings/quarterpast", "tail/broomtail" },
	painted = { "wings/monarch", "wings/lateoctober", "wings/rosewindow" },
	film = { "wings/nightshift", "wings/foureyes", "wings/afterdark" },
	fluff = { "cape/snowcapelet", "wings/cottonweather", "wings/firstfrost" },
	moon = { "wings/bluehour", "wings/moonlit", "tail/comettail" },
}

--[[
	The patch of a land, piece by piece (content/Hearts); most pieces of it give no clothes.
	champion1..3   what one sees on them: a hat, a scarf, a thing in the hand. In Toon, Jelly and Plush the very one they wear
	hole1..6       finds: things for the hand, companions, the hat of the hat thief
	game, shape    the land's own game teaches a dance, the picture of the whole land a pose
	baron, wrong1  a way to stand, walk or fly
	turned1..3     silver: the same champion under the turned rule of a week has something else for her
	silver         kin12, kin24: thread, which is fabric        ride: its own Hill called and ridden, its greatest back
]]
local SEWN: { [string]: { [string]: any } } = { -- a list: all of them with the one patch
	toon = {
		champion1 = "hat/onepeg",
		champion2 = "hat/ontheminute",
		champion3 = "hat/neverfell",
		turned1 = "hat/berryberet",
		turned2 = "hand/flag",
		turned3 = "hand/carrot",
		hole1 = "hand/duck",
		hole2 = "friend/crane",
		hole5 = "hat/sharkhood",
		game = "dance/washer",
		shape = "pose/heart",
		baron = { "hat/undies", "pose/flex" }, -- his own small underpants
		wrong1 = "idle/standguard",
		kin12 = "fabric/comic",
		ride = "wings/thousandwishes",
	},
	jelly = {
		champion1 = "hat/deephere",
		champion2 = "cape/slowrunner",
		champion3 = "hand/oneintheair",
		turned1 = "glasses/heartshades",
		turned2 = "hand/icecream",
		turned3 = "hand/yoyo",
		hole1 = "friend/jelly",
		hole3 = "hand/stormjar",
		hole5 = "friend/teawhale",
		game = "dance/jelly",
		shape = "pose/float",
		baron = "fly/flyswim",
		kin12 = "fabric/candy",
		ride = "wings/nearlybroken",
	},
	clay = {
		champion1 = "hand/balloon",
		champion2 = "hand/hammer",
		champion3 = "hat/sunbrim",
		hole1 = "friend/ember",
		hole3 = "hand/key",
		hole5 = "friend/pocketdragon",
		game = "go/wheel",
		shape = "pose/power",
		baron = "idle/standproud",
		wrong1 = "pose/kick",
		kin12 = "fabric/lava",
		kin24 = "fabric/beetle",
		ride = "tail/wolftail",
	},
	plush = {
		champion1 = "neck/comehereyou",
		champion2 = "hat/othersock",
		champion3 = "hand/notafraid",
		turned1 = "hand/toothbrush",
		turned2 = "glasses/moonwire",
		turned3 = "hand/umbrella",
		hole1 = "friend/mallow",
		hole3 = "hand/surprise",
		hole5 = "friend/gulpling",
		game = "dance/sockslide",
		shape = "pose/nap",
		baron = "go/bunny",
		kin12 = "fabric/patchwork",
		ride = "cape/surprise",
	},
	foil = {
		champion1 = "hand/foampaw",
		champion2 = "hand/mic",
		champion3 = "hand/lantern",
		hole1 = "hand/magnet",
		hole3 = "hand/sparkler",
		hole5 = "friend/disco",
		game = "dance/seesaw",
		shape = "pose/headstand",
		baron = "go/plane",
		kin12 = "fabric/silver",
		kin24 = "fabric/gold",
		ride = "wings/sundaybest",
	},
	painted = {
		champion1 = "hand/brush",
		champion2 = "hat/toadcap",
		champion3 = "hand/fan",
		hole1 = "hand/pinwheel",
		hole3 = "friend/mailsnail",
		hole5 = "friend/tome",
		game = "dance/eggroll",
		shape = "pose/gather",
		baron = "idle/standshy",
		kin12 = "fabric/rainbow",
		ride = "cape/thousandfeathers",
	},
	film = {
		champion1 = "glasses/starshades",
		champion2 = "hat/frogcap",
		champion3 = "hand/starwand",
		hole1 = "hand/camera",
		hole3 = "friend/badidea",
		hole5 = "friend/smallproblem",
		game = "go/march",
		shape = "pose/heroland",
		baron = "idle/standcool",
		kin12 = "fabric/holo",
		ride = "cape/nightlining",
	},
	fluff = {
		champion1 = "hand/bubblewand",
		champion2 = "glasses/neonvisor",
		champion3 = "hand/fish",
		hole1 = "friend/cloudcat",
		hole3 = "hair/cloudhair",
		hole5 = "hair/fluffcat",
		game = "dance/penguins",
		shape = "pose/hush",
		baron = "go/dream",
		kin12 = "fabric/ice",
		ride = "wings/northernlights",
	},
	moon = {
		champion1 = "glasses/skygoggles",
		champion2 = "glasses/pixelshades",
		champion3 = "hand/lollipop",
		hole1 = "friend/moon",
		hole3 = "friend/satellite",
		hole5 = "hand/comet",
		hole6 = "hand/galaxy",
		game = "dance/starshuffle",
		shape = "pose/archer",
		baron = "fly/flyplane",
		kin12 = "fabric/galaxy",
		ride = "cape/stardust",
	},
}

-- The first friend of a family teaches how to look like it.
local FRIENDS: { [string]: string } = {
	budling = "pupils/flower",
	staticat = "pupils/bolt",
	inklet = "makeup/royal",
	cometkit = "marks/sparkles",
	bubblin = "mouth/bubble",
	jellow = "makeup/neon",
	gulperling = "eyes/blank",
	tempestray = "marks/wave",
	scarabit = "marks/golden",
	mudpuff = "mouth/moustache",
	castlet = "eyes/gold",
	pebblet = "marks/scales",
	mochibun = "pupils/paw",
	tinselkit = "eyes/button",
	pengling = "mouth/beak",
	drizzlet = "makeup/pearls",
	lodebug = "pupils/gear",
	brassling = "pupils/clock",
	nullkit = "eyes/screen",
	lanternling = "marks/circuit",
	silklet = "marks/butterfly",
	mossbun = "eyes/blossom",
	aurowl = "brows/feathers",
	prismite = "marks/rainbow",
	batterfly = "pupils/spiral",
	boolet = "mouth/stitched",
	eclipsette = "eyes/twocolour",
	wyrmlet = "eyes/dragon",
	frostfly = "pupils/snow",
	cindlet = "pupils/flame",
	yetikit = "brows/curls",
	floelet = "eyes/crystal",
	twinklet = "brows/stars",
	gravitoad = "marks/third",
	dawnling = "marks/sun",
	orbiton = "pupils/moon",
}

-- ─── More than once ──────────────────────────────────────────────────────────────────

-- The wonder of a land comes back every week (design/wild/CALENDAR.md 2): the first piece, another week the second.
local WONDERS: { [string]: { string } } = {
	toon = { "trail/bean", "entrance/anvil" },
	jelly = { "trail/bubbles", "steps/whale" },
	clay = { "steps/sand", "trail/shoes" },
	plush = { "trail/wool", "trail/wrap" },
	foil = { "trail/sushi", "entrance/cannon" },
	painted = { "trail/paste", "entrance/letter" },
	film = { "trail/ghosts", "trail/coat" },
	fluff = { "steps/ice", "trail/penguins" },
	moon = { "entrance/saucer", "trail/ants" },
}

-- A great weather she has wrung out of a cloud (content/Coats): the first of each is a scarf of it. And what the thanks of others bring.
local SKY =
	{ "rainbow", "golden", "shadow", "aurora", "frost", "ember", "candy", "thunder", "comet", "prism" }
local THANKS: { { any } } = {
	{ 10, "cape/raincape" },
	{ 30, "hand/thunderdrum" },
	{ 100, "hat/weathercrown" },
}
-- A piece with a place that lane wear has not sewn yet: ["slot/id"] = true. The spec says when it is there and has to leave this list.
local COMING: { [string]: boolean } = {}

local SHOP = {
	"fabric/stars",
	"marks/gem",
	"hair/duskfall",
	"marks/bolt",
	"fabric/hearts",
	"brows/flames",
	"hair/wavehair",
	"marks/honey",
	"pupils/pixel",
	"fabric/paws",
	"hair/moontails",
	"makeup/frost",
	"marks/snow",
	"hair/blazehair",
	"marks/flames",
	"eyes/galaxy",
	"hair/stormhair",
	"hair/starfallhair",
}

-- ─── All of it ───────────────────────────────────────────────────────────────────────

-- Who one is: a face and a head of hair as people have them, nobody has to earn. (Tier 1 of everything else is free too.)
-- And a wardrobe of everyday clothes for the first evening, though they belong to sets.
local FREE = {
	["top/nova"] = true,
	["top/hatchlingtee"] = true,
	["top/matchshirt"] = true,
	["top/openshirt"] = true,
	["top/purrhoodie"] = true,
	["bottom/rolledup"] = true,
	["bottom/lastminute"] = true,
	["shoes/courtsqueaks"] = true,
	["shoes/cloudclickers"] = true,
}
local PLAIN = { eyes = 2, pupils = 2, brows = 2, mouth = 2, marks = 2, makeup = 2, hair = 2 }
function Wardrobe.free(path: string, slot: string, tier: number, set: string?): boolean
	return FREE[path] or tier <= (if set then 1 else PLAIN[slot] or 1)
end

local List: { Source } = {}
local ById: { [string]: Source } = {}
local Sets: { [string]: Source } = {}
local function source(row: Source)
	assert(not ById[row.id], "Wardrobe: twice " .. row.id)
	table.insert(List, row)
	ById[row.id] = row
	for _, set in row.sets or {} do
		assert(not Sets[set], "Wardrobe: two have the set " .. set)
		Sets[set] = row
	end
end

for _, row in TAILORS do
	source({
		id = "tailor/" .. row[1],
		kind = "tailor",
		land = row[1],
		sets = table.move(row, 2, #row, 1, {}),
		pieces = {},
	})
end
for _, row in DREAMS do
	source({ id = "dream/" .. row[1], kind = "dream", place = row[1], sets = { row[2] }, pieces = {} })
end
for _, land in Lands.List do
	for n, path in HILLS[land.id] do
		local key = "g_" .. land.id .. "_" .. n
		source({ id = "hill/" .. key, kind = "hill", land = land.id, key = key, pieces = { path } })
	end
	for _, list in { Hearts.List, Hearts.Silver } :: { { any } } do
		for _, piece in list do
			local path = SEWN[land.id][piece.id]
			if path then
				source({
					id = "sewn/" .. land.id .. "/" .. piece.id,
					kind = "sewn",
					land = land.id,
					key = piece.id,
					pieces = if type(path) == "table" then path else { path },
				})
			end
		end
	end
	for _, line in land.homes do
		source({
			id = "friend/" .. line,
			kind = "friend",
			land = land.id,
			line = line,
			pieces = { FRIENDS[line] },
		})
	end
	source({ id = "wonder/" .. land.id, kind = "wonder", land = land.id, pieces = WONDERS[land.id] })
end
for _, coat in SKY do
	source({ id = "sky/" .. coat, kind = "sky", key = coat, pieces = { "neck/" .. coat .. "scarf" } })
end
for _, row in THANKS do
	source({ id = "sky/thanks" .. row[1], kind = "sky", n = row[1], pieces = { row[2] } })
end
-- The people at the fires knit it for her; it grows by a hand for each fire in a row (HeroWear Build/OneMore).
source({ id = "camp", kind = "camp", pieces = { "neck/onemore" } })
source({
	id = "shop",
	kind = "shop",
	sets = { "setpoint", "ribbonvow", "limitbreaker", "pawcorps", "gemqueen" },
	pieces = SHOP,
})

Wardrobe.List, Wardrobe.ById, Wardrobe.Sets, Wardrobe.COMING = List, ById, Sets, COMING

return Wardrobe
