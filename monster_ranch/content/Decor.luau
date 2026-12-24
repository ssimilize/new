--# selene: allow(mixed_table)
--!strict
--[[
	Decor: every toy a ranch can be built from. A new row needs its recipes (systems/decor/src/shared/Works/<world>.luau)
	and what it does (systems/decor/src/shared/Acts/<world>.luau).

	  id      the world's id, "_" and the name; it is saved, so it never changes
	  hearts  its price (`Decor:Hearts`), never Robux
	  size    radius of the ground it needs, in studs
	  parts   what it is put together from: { recipe, x, y, z, turn, tilt, roll, scale, as = name of the part, colour }. The recipe
	          is "<world>/decor_" and this name; angles in degrees; the part is called after its recipe without `as`
]]

local replicated = game:GetService("ReplicatedStorage")

export type Part = { [any]: any }
export type Row = { id: string, name: string, world: string, hearts: number, size: number, parts: { Part } }

local List: { Row } = {}
local world = "toon"

local function row(id: string, name: string, hearts: number, size: number, parts: { Part })
	table.insert(List, {
		id = world .. "_" .. id,
		name = name,
		world = world,
		hearts = hearts,
		size = size,
		parts = parts,
	})
end

-- ─── Toon Meadows ────────────────────────────────────────────────────────────────────
row("bouncer", "Boing mushroom", 1, 5, { { "bouncer" }, { "bouncer_cap", 0, 3.6, 0, as = "cap" } })
row("slide", "Tongue slide", 5, 9, { { "slide" } })
row("piano", "Piano for paws", 3, 7, {
	{ "piano" },
	{ "piano_key", -4.6, 0.75, 0.4, as = "key1" },
	{ "piano_key", -3.05, 0.75, 0.4, as = "key2" },
	{ "piano_key", -1.5, 0.75, 0.4, as = "key3" },
	{ "piano_key", 0.05, 0.75, 0.4, as = "key4" },
	{ "piano_key", 1.6, 0.75, 0.4, as = "key5" },
	{ "piano_key", 3.15, 0.75, 0.4, as = "key6" },
	{ "piano_key", 4.7, 0.75, 0.4, as = "key7" },
})
row("fountain", "Spitting frog", 3, 5, { { "fountain" }, { "water", 0, 1, 0 } })
row("swing", "Cloud swing", 3, 6, { { "swing", 0, 11, 0 }, { "swing_seat", 0, 10, 0, as = "seat" } })
row("box", "Box of boo", 2, 4, {
	{ "box" },
	{ "box_duck", 0, 0.6, 0, 0, 0, 0, 0.5, as = "duck" },
	{ "box_lid", 0, 3.9, -2.5, as = "lid" },
})
row("bowl", "Bottomless bowl", 2, 4, { { "bowl" }, { "berries", 0, 1.8, 0 } })
row("cannon", "Hat cannon", 3, 5, { { "cannon" }, { "cannon_barrel", 0, 3, 0.2, 0, -28, as = "barrel" } })
row("sign", "Dizzy signpost", 1, 3, {
	{ "sign" },
	{ "sign_arrow", 0, 5.65, 0, 100, 0, 0, 0.85, as = "arrow1" },
	{ "sign_arrow", 0, 3.65, 0, -120, 0, 0, 0.75, as = "arrow2" },
	{ "sign_arrow", 0, 1.9, 0, 20, 0, 0, 0.65, as = "arrow3" },
})
row("tree", "Sneezing tree", 2, 5, { { "tree" }, { "tree_crown", 0, 7.2, 0, as = "crown" } })
row(
	"hole",
	"Portable holes",
	2,
	6,
	{ { "hole", -3.4, 0, 1.4, as = "a" }, { "hole", 3.4, 0, -1.4, as = "b" } }
)
row("snail", "Snail bus", 4, 7, { { "snail" } })
row("gong", "Good-morning gong", 2, 5, { { "gong" }, { "gong_sun", 0, 7, 0, as = "sun" } })

-- ─── Jelly Lagoon ────────────────────────────────────────────────────────────────────
world = "jelly"
row("pudding", "Wobble pudding", 1, 5, { { "pudding" }, { "cherry", 0, 4.6, 0 } })
row("whale", "Bubble whale", 2, 6, { { "whale" } })
row("carousel", "Jellyfish carousel", 6, 7, { { "carousel" }, { "carousel_top", 0, 8.4, 0, as = "top" } })
row("choir", "Gummy-bear choir", 3, 6, {
	{ "bear1", -3.9, 0, 0.6, 16 },
	{ "bear2", -1.3, 0, -0.2, 5 },
	{ "bear3", 1.3, 0, -0.2, -5 },
	{ "bear4", 3.9, 0, 0.6, -16 },
})
row("soda", "Hiccup soda", 2, 4, { { "soda" } })
row("xylo", "Lollipop xylophone", 3, 7, {
	{ "xylo" },
	{ "lolly", -5, 0.8, 0, 0, 0, 0, 1.12, as = "pop1", colour = 0xFF4F7B },
	{ "lolly", -2.8, 0.8, 0, 0, 0, 0, 1, as = "pop2", colour = 0xFF9F2E },
	{ "lolly", -0.75, 0.8, 0, 0, 0, 0, 0.9, as = "pop3", colour = 0xFFE14D },
	{ "lolly", 1.1, 0.8, 0, 0, 0, 0, 0.8, as = "pop4", colour = 0x7BE04A },
	{ "lolly", 2.8, 0.8, 0, 0, 0, 0, 0.72, as = "pop5", colour = 0x4DB8FF },
	{ "lolly", 4.4, 0.8, 0, 0, 0, 0, 0.64, as = "pop6", colour = 0xB07BFF },
})
row("slime", "Slime slide", 5, 8, { { "slime" } })
row("aqua", "Sea in a dome", 4, 5, {
	{ "aqua" },
	{ "fish", 1.6, 4.2, 0.9, 120, as = "fish1" },
	{ "fish", -1.5, 3.8, 1.2, -60, 0, 0, 0.8, as = "fish2" },
	{ "fish", 0.2, 5.2, -1, 200, 0, 0, 0.65, as = "fish3" },
})
row(
	"gumball",
	"Gumball machine",
	3,
	4,
	{ { "gumball" }, { "gum", 0, 0.9, 2.9, as = "gum", colour = 0xFF4FA0 } }
)
row("arch", "Wobble arch", 2, 7, { { "arch" } })
row("octo", "Hugging octopus", 4, 7, {
	{ "octo" },
	{ "octo_arm", 0.9, 1.4, 1.1, 35, as = "arm1" },
	{ "octo_arm", 1.4, 1.4, 0, 90, as = "arm2" },
	{ "octo_arm", 0.9, 1.4, -1.1, 145, as = "arm3" },
	{ "octo_arm", -0.9, 1.4, -1.1, 215, as = "arm4" },
	{ "octo_arm", -1.4, 1.4, 0, 270, as = "arm5" },
	{ "octo_arm", -0.9, 1.4, 1.1, 325, as = "arm6" },
})
row("clam", "Hiccup clam", 2, 5, {
	{ "clam" },
	{ "clam_lid", 0, 1.8, -3.9, 0, -38, as = "lid" },
	{ "pearl", 0, 2.7, 0.9 },
})

-- ─── Clay Canyon ─────────────────────────────────────────────────────────────────────
world = "clay"
row("wheel", "Dizzy potter's wheel", 2, 5, { { "wheel" }, { "wheel_top", 0, 2, 0, as = "top" } })
row("drums", "Pot drums", 2, 6, {
	{ "drum", -3.7, 0, 0.5, 14, 0, 0, 0.85, as = "drum1" },
	{ "drum", 0, 0, -0.6, 0, 0, 0, 1.15, as = "drum2" },
	{ "drum", 3.6, 0, 0.7, -14, 0, 0, 0.65, as = "drum3" },
})
row("thumb", "The big high five", 3, 5, { { "thumb" }, { "thumb_tip", 0, 3.3, -0.4, as = "tip" } })
row("kiln", "Cookie kiln", 3, 5, { { "kiln" }, { "cookie", 0, 0.1, 5, 0, 0, 0, 0.9 } })
row("volcano", "Little volcano", 4, 6, { { "volcano" } })
row("totem", "Tower of faces", 3, 4, {
	{ "totem1" },
	{ "totem2", 0, 2.9, 0 },
	{ "totem3", 0, 5.8, 0 },
})
row("mud", "Mud bath", 2, 6, { { "mud" }, { "mud_top", 0, 1.1, 0, as = "top" } })
row("snail", "Snail-house slide", 6, 9, { { "snail" } })
row("rocker", "Rocking triceratops", 3, 5, { { "rocker" } })
row("copy", "Copy clay", 3, 5, { { "lump" }, { "lump_clay", 0, 1.35, 0, as = "clay" } })
row("harp", "Harp cactus", 3, 5, {
	{ "harp" },
	{ "string", -1, 4.3, 0, 0, 0, 0, 1.35, as = "string1" },
	{ "string", 0, 4.4, 0, 0, 0, 0, 1.4, as = "string2" },
	{ "string", 1, 4.4, 0, 0, 0, 0, 1.3, as = "string3" },
	{ "string", 2, 4.4, 0, 0, 0, 0, 1.1, as = "string4" },
})
row("worms", "Worm garden", 2, 5, {
	{ "worms" },
	{ "worm", -2.6, 1.5, 0.7, as = "worm1" },
	{ "worm", 0, 1.1, -0.6, as = "worm2" },
	{ "worm", 2.6, 0.7, 0.7, as = "worm3" },
})

-- ─── Plush Hills ─────────────────────────────────────────────────────────────────────
world = "plush"
row("bed", "Everybody bed", 5, 9, { { "bed" } })
row("tomato", "Pincushion jumper", 2, 5, {
	{ "tomato" },
	{ "pin", -2.6, 2.6, -1.4, 0, -20, 24, 1, as = "pin1", colour = 0xFFD23F },
	{ "pin", 2.7, 2.6, -1.2, 0, -14, -26, 0.9, as = "pin2", colour = 0x6FC3FF },
	{ "pin", 0.4, 3, -2.2, 0, -30, -4, 1.1, as = "pin3", colour = 0xFF9EC4 },
})
row("yarn", "Giant ball of wool", 2, 5, { { "yarn", 0, 2.9, 0 } })
row("roo", "Pocket kangaroo", 3, 5, { { "roo" } })
row("tunnel", "Caterpillar tunnel", 4, 7, {
	{ "tunnel_head", 0, 0, 5, as = "head" },
	{ "tunnel", 0, 0, 2.6, as = "ring1", colour = 0xFFE08A },
	{ "tunnel", 0, 0, 0.4, as = "ring2", colour = 0xFFB0CF },
	{ "tunnel", 0, 0, -1.8, as = "ring3", colour = 0x9ED6FF },
	{ "tunnel", 0, 0, -4, as = "ring4", colour = 0xC9A6EE },
})
row("music", "Music-box bear", 3, 4, {
	{ "music" },
	{ "music_bear", 0, 1.9, 0, as = "bear" },
	{ "key", 0, 1.1, -3.1 },
})
row("fort", "Pillow fort", 4, 7, { { "fort" } })
row("hammock", "Knitted hammock", 3, 8, { { "hammock" }, { "hammock_net", 0, 4.6, 0, as = "net" } })
row("theatre", "Sock theatre", 3, 5, {
	{ "theatre" },
	{ "sock", -1.5, 3, -0.3, 25, as = "sock1", colour = 0xFFB0CF },
	{ "sock", 1.5, 3, -0.3, -25, as = "sock2", colour = 0x9ED6FF },
})
row("zip", "Zipper monster", 3, 5, { { "zip" }, { "zip_lid", 0, 2.5, -3.4, 0, -14, as = "lid" } })
row("chair", "Teddy armchair", 3, 5, {
	{ "chair" },
	{ "chair_arm", -2.6, 4.2, -0.4, -10, as = "arm1" },
	{ "chair_arm", 2.6, 4.2, -0.4, 10, as = "arm2" },
})
row("clock", "Cuckoo clock", 3, 4, {
	{ "clock" },
	{ "hand", 0, 4, 1.8, 0, 0, -60, 0.8, as = "hours" },
	{ "hand", 0, 4, 1.9, 0, 0, 60, 1.1, as = "minutes" },
	{ "cuckoo", 0, 6.9, 1.2 },
})

-- ─── Foil Fair ───────────────────────────────────────────────────────────────────────
world = "foil"
row("dance", "Dance floor", 5, 8, {
	{ "dance" },
	{ "mirrorball", 0, 11, 0, as = "ball" },
	{ "tile", -3.45, 0.62, -3.45, as = "tile1", colour = 0xFF6FB0 },
	{ "tile", 0.0, 0.62, -3.45, as = "tile2", colour = 0x5FD0FF },
	{ "tile", 3.45, 0.62, -3.45, as = "tile3", colour = 0xFFD95A },
	{ "tile", -3.45, 0.62, 0.0, as = "tile4", colour = 0xFFD95A },
	{ "tile", 0.0, 0.62, 0.0, as = "tile5", colour = 0x7BE8A6 },
	{ "tile", 3.45, 0.62, 0.0, as = "tile6", colour = 0xB99BFF },
	{ "tile", -3.45, 0.62, 3.45, as = "tile7", colour = 0xB99BFF },
	{ "tile", 0.0, 0.62, 3.45, as = "tile8", colour = 0xFF6FB0 },
	{ "tile", 3.45, 0.62, 3.45, as = "tile9", colour = 0x5FD0FF },
})
row("dog", "Balloon dog", 2, 4, { { "dog" } })
row("popper", "Party popper", 2, 4, { { "popper" } })
row("striker", "High striker", 4, 4, {
	{ "striker" },
	{ "puck", 0, 2, -0.9 },
	{ "bell", 0, 13.4, -0.9, 0, 0, 0, 0.8 },
})
row("lift", "Lift balloon", 5, 5, { { "lift" } })
row("robot", "Compliment robot", 3, 4, { { "robot" } })
row("popcorn", "Popcorn machine", 3, 4, { { "popcorn" } })
row("mirror", "Funhouse mirror", 3, 4, { { "mirror" } })
row("ferris", "Tiny ferris wheel", 6, 7, {
	{ "ferris" },
	{ "ferris_wheel", 0, 8, 0, as = "wheel" },
	{ "gondola", 5.40, 8.00, 0, as = "car1", colour = 0xFF6FB0 },
	{ "gondola", 2.70, 12.68, 0, as = "car2", colour = 0x5FD0FF },
	{ "gondola", -2.70, 12.68, 0, as = "car3", colour = 0xFFD95A },
	{ "gondola", -5.40, 8.00, 0, as = "car4", colour = 0x7BE8A6 },
	{ "gondola", -2.70, 3.32, 0, as = "car5", colour = 0xB99BFF },
	{ "gondola", 2.70, 3.32, 0, as = "car6", colour = 0xFF9F5A },
})
row("rockets", "Crate of rockets", 3, 4, {
	{ "rockets" },
	{ "rocket", -2, 1.7, -0.3, 0, 0, 4, as = "rocket1", colour = 0xFF6FB0 },
	{ "rocket", 0, 1.7, -0.3, as = "rocket2", colour = 0x5FD0FF },
	{ "rocket", 2, 1.7, -0.3, 0, 0, -4, as = "rocket3", colour = 0xFFD95A },
})
row("river", "Rubber-duck river", 4, 6, {
	{ "river" },
	{ "duck", 3.4, 0.7, 0, 180, as = "duck1" },
	{ "duck", -1.7, 0.7, 2.9, 60, 0, 0, 0.8, as = "duck2" },
	{ "duck", -1.7, 0.7, -2.9, -60, 0, 0, 0.65, as = "duck3" },
})
row("drummer", "Drum robot", 3, 4, {
	{ "drummer" },
	{ "drummer_head", 0, 5.4, -1.6, as = "head" },
	{ "drummer_arm", -1.5, 4.8, -1.3, 0, 0, 0, 0.8, as = "arm1" },
	{ "drummer_arm", 1.5, 4.8, -1.3, 0, 0, 0, 0.8, as = "arm2" },
})

-- ─── Painted Forest ──────────────────────────────────────────────────────────────────
world = "painted"
row("easel", "Living easel", 3, 5, { { "easel" }, { "canvas", 0, 2.9, 0.75, 0, -7 } })
row("puddles", "Paint puddles", 1, 6, { { "puddles" } })
row("falls", "Colour waterfall", 5, 7, { { "falls" } })
row("swing", "Brush swing", 3, 6, { { "swing" }, { "swing_seat", 0, 9.3, 0, as = "seat" } })
row("palette", "Hopping palette", 3, 7, {
	{ "palette" },
	{ "dab", -3.6, 0.6, -1.8, as = "dab1", colour = 0xE8556F },
	{ "dab", -1.4, 0.6, -3.3, as = "dab2", colour = 0xF28C3A },
	{ "dab", 1.3, 0.6, -3.4, as = "dab3", colour = 0xF2C14E },
	{ "dab", 3.6, 0.6, -2, as = "dab4", colour = 0x5FBF6E },
	{ "dab", 4.4, 0.6, 0.4, as = "dab5", colour = 0x3E8FE0 },
	{ "dab", 3.2, 0.6, 2.6, as = "dab6", colour = 0x8A5FD0 },
})
row("can", "Rainbow can", 3, 6, { { "can" }, { "rainbow", 4.3, 4.4, 0, 0, 0, 0, 0.55 } })
row("wall", "Splat wall", 2, 6, {
	{ "wall" },
	{ "splat", -2.9, 5.6, 0.5, as = "splat1", colour = 0x3E8FE0 },
	{ "splat", 2.8, 2.6, 0.5, 0, 0, 70, 0.8, as = "splat2", colour = 0x5FBF6E },
	{ "splat", 2.6, 6, 0.5, 0, 0, 160, 0.7, as = "splat3", colour = 0xF2C14E },
})
row("swirl", "Starry swirl", 4, 5, { { "swirl" }, { "swirl_arm", 0, 0.9, 0, as = "arm" } })
row("frame", "Masterpiece frame", 2, 5, { { "frame" } })
row("tube", "Paint-tube rocket", 4, 4, { { "tube_foot", as = "foot" }, { "tube", 0, 0.3, 0 } })
row("chameleon", "Colour chameleon", 3, 5, {
	{ "chameleon", 0, 0.4, 0, as = "skin", colour = 0x6FCF7A },
	{ "chameleon_face", 0, 0.4, 0, as = "face" },
})
row("sunflowers", "Singing sunflowers", 3, 4, {
	{ "sunpot" },
	{ "sunflower", -2.1, 5.6, 0.2, 12, as = "head1" },
	{ "sunflower", 0.2, 8, 0.2, 0, 0, 0, 1.15, as = "head2" },
	{ "sunflower", 2.4, 4.8, 0.2, -12, 0, 0, 0.85, as = "head3" },
})

-- ─── Film City ───────────────────────────────────────────────────────────────────────
world = "film"
row("camera", "Curious camera", 3, 4, { { "camera" }, { "camera_head", 0, 4.8, 0, as = "head" } })
row("pianola", "Toothy piano", 4, 5, { { "pianola" }, { "pianola_teeth", 0, 2.5, 1.2, as = "teeth" } })
row("bananas", "Banana trouble", 2, 5, { { "bananas" }, { "peel", 3.4, 0, 3 } })
row("plunger", "Big red bang", 3, 5, {
	{ "plunger" },
	{ "plunger_top", 0, 3, 0, as = "top" },
	{ "flag", 3.8, 0.2, 0 },
})
row("cloud", "Rain cloud on a string", 2, 4, { { "cloud_peg", as = "peg" }, { "cloud", 0, 6.4, 0 } })
row(
	"clapper",
	"Freeze clapper",
	3,
	5,
	{ { "clapper" }, { "clapper_arm", -3.5, 6.75, 0, 0, 0, 24, as = "arm" } }
)
row(
	"gramophone",
	"Singing gramophone",
	3,
	4,
	{ { "gramophone" }, { "horn", 0, 5, -1.3, 0, -20 }, { "record", 0, 2.85, 0.4 } }
)
row("spot", "Star finder", 3, 4, { { "spot" }, { "spot_lamp", 0, 7.6, 0, 0, 24, as = "lamp" } })
row("director", "Director's chair", 3, 4, { { "director" }, { "megaphone", 2.6, 5, 1, -14, -14 } })
row("lamp", "Dancing lamp post", 3, 3, { { "lamp" }, { "lamp_body", 0, 0.6, 0, as = "body" } })
row("train", "Round-and-round train", 5, 8, {
	{ "station" },
	{ "engine", 5.9, 0.4, 0, 0 },
	{ "wagon", 5.2, 0.4, -3, 28, as = "wagon1" },
	{ "wagon", 3.2, 0.4, -5, 56, as = "wagon2" },
})
row("door", "Revolving door", 4, 5, { { "door" }, { "door_wings", as = "wings" } })

-- ─── Fluff Peaks ─────────────────────────────────────────────────────────────────────
world = "fluff"
row("globe", "Snow globe of home", 5, 4, { { "globe" } })
row("pit", "Basket of cloud", 2, 6, { { "pit" }, { "pit_cloud", 0, 1.4, 0, as = "cloud" } })
row("dryer", "Walrus blow-dryer", 3, 5, { { "dryer" } })
row("yeti", "Snowball yeti", 4, 5, {
	{ "yeti" },
	{ "yeti_arm", -2.3, 4.3, 0.3, -24, as = "arm1" },
	{ "yeti_arm", 2.3, 4.3, 0.3, 24, -40, as = "arm2" },
})
row("cocoa", "Cocoa hot spring", 3, 6, {
	{ "cocoa" },
	{ "mallow", 1.9, 2.6, 0.9, 20, as = "mallow1" },
	{ "mallow", -1.7, 2.6, 1.3, -20, 0, 0, 1.2, as = "mallow2" },
	{ "mallow", -0.3, 2.6, -2, 0, 0, 0, 0.9, as = "mallow3" },
})
row("igloo", "Roomy igloo", 3, 6, { { "igloo" } })
row("sheep", "Sheep counter", 3, 6, { { "gate" }, { "sheep", -4.6, 0, 1.4, 90 } })
row("dandelion", "Giant dandelion", 2, 4, {
	{ "dandelion" },
	{ "seed", 0.00, 8.86, 0.26, 0, 17, as = "seed1" },
	{ "seed", 0.31, 8.78, -0.33, 138, 30, as = "seed2" },
	{ "seed", -0.57, 8.70, 0.05, -85, 39, as = "seed3" },
	{ "seed", 0.53, 8.62, 0.39, 53, 46, as = "seed4" },
	{ "seed", -0.13, 8.55, -0.70, -170, 53, as = "seed5" },
	{ "seed", 0.80, 8.39, -0.21, 105, 64, as = "seed6" },
	{ "seed", -0.77, 8.31, -0.39, -117, 70, as = "seed7" },
	{ "seed", 0.35, 8.15, -0.82, 158, 80, as = "seed8" },
	{ "seed", -0.83, 8.07, 0.38, -65, 85, as = "seed9" },
	{ "seed", 0.88, 7.99, 0.27, 73, 90, as = "seed10" },
	{ "seed", -0.46, 7.92, -0.78, -150, 95, as = "seed11" },
	{ "seed", 0.72, 7.76, -0.50, 125, 106, as = "seed12" },
	{ "seed", -0.85, 7.68, -0.11, -97, 111, as = "seed13" },
	{ "seed", 0.03, 7.52, -0.76, 178, 122, as = "seed14" },
})
row("aurora", "Aurora harp", 4, 6, {
	{ "aurora" },
	{ "ray", -3.625, 9.1, 0, as = "ray1", colour = 0x7DF0B0 },
	{ "ray", -2.175, 9.26, 0, as = "ray2", colour = 0x6FE3E0 },
	{ "ray", -0.725, 9.42, 0, as = "ray3", colour = 0x7FC0FF },
	{ "ray", 0.725, 9.42, 0, as = "ray4", colour = 0xA79BFF },
	{ "ray", 2.175, 9.26, 0, as = "ray5", colour = 0xE08BFF },
	{ "ray", 3.625, 9.1, 0, as = "ray6", colour = 0xFF9BC4 },
})
row("bowling", "Penguin bowling", 5, 7, {
	{ "lane" },
	{ "penguin", 0, 0.5, -0.6, as = "pin1" },
	{ "penguin", -0.95, 0.5, -2.1, as = "pin2" },
	{ "penguin", 0.95, 0.5, -2.1, as = "pin3" },
	{ "penguin", -1.9, 0.5, -3.6, as = "pin4" },
	{ "penguin", 0, 0.5, -3.6, as = "pin5" },
	{ "penguin", 1.9, 0.5, -3.6, as = "pin6" },
})
row("snowman", "Muddled snowman", 2, 4, {
	{ "snowman1", as = "one" },
	{ "snowman2", 0, 4.7, 0, as = "two" },
	{ "snowman3", 0, 7.1, 0, as = "three" },
})
row("mammoth", "Mammoth shower", 4, 5, { { "mammoth" }, { "trunk", 0, 5, 2.9 } })

-- ─── The Moon ────────────────────────────────────────────────────────────────────────
world = "moon"
row("float", "Float pad", 3, 5, { { "float" } })
row("rocket", "Rocket ride", 4, 4, { { "spring" }, { "rocket", 0, 2.4, 0 } })
row("scope", "Nosy telescope", 3, 4, { { "scope" }, { "scope_tube", 0, 4.6, 0, 0, -28, as = "tube" } })
row("craters", "Hello craters", 3, 6, {
	{ "craters" },
	{ "alien1", -2.6, -0.2, 1.3 },
	{ "alien2", 2.5, -0.9, 1.5 },
	{ "alien3", 0, 0.2, -2.4 },
})
row("echo", "Echo crystals", 4, 6, {
	{ "echo" },
	{ "crystal", -2.9, 0.7, -0.4, 14, 0, 0, 0.85, as = "crystal1", colour = 0xFF7A8A },
	{ "crystal", -1.1, 0.8, -1.7, 5, 0, 0, 1.1, as = "crystal2", colour = 0xFFD66B },
	{ "crystal", 1.1, 0.8, -1.7, -7, 0, 0, 1, as = "crystal3", colour = 0x7DF0D0 },
	{ "crystal", 2.9, 0.7, -0.4, -16, 0, 0, 0.75, as = "crystal4", colour = 0x9B7BFF },
})
row("ufo", "Friendly saucer", 6, 6, { { "ufo_pad", as = "pad" }, { "ufo", 0, 10, 0 }, { "beam", 0, 8.4, 0 } })
row("rover", "Little rover", 3, 4, { { "rover" } })
row("cheese", "Moon cheese", 2, 4, { { "cheese" }, { "mouse", -1.4, 2.9, -0.4, 20 } })
row("catcher", "Shooting-star net", 4, 4, { { "catcher" }, { "star", 0, 10.5, 0, 0, 0, 12 } })
row("orbit", "Orbit swing", 5, 6, { { "orbit" }, { "orbit_arms", 0, 7, 0, as = "arms" } })
row("dish", "Echo dish", 3, 5, { { "dish" }, { "dish_head", 0, 4.4, 0, 0, -22, as = "head" } })
row("helmets", "Helmet rack", 2, 5, {
	{ "helmets" },
	{ "helmet", -2.2, 3.4, 0, 10, as = "helmet1" },
	{ "helmet", 0, 3.9, 0, as = "helmet2", colour = 0xFFE3A0 },
	{ "helmet", 2.2, 3.4, 0, -10, as = "helmet3", colour = 0xBFF2E4 },
})

-- ─── The shop corner ─────────────────────────────────────────────────────────────────
-- Three who live on every ranch. Not in the list: nobody can buy, move or lose them (systems/decor/Config CORNER).
local shelf = List
List = {}
world = "corner"
row("wagon", "Hermann's caravan", 0, 6, {
	{ "wagon" },
	{ "keeper", -5.2, 0, 5.2, -24 },
	{ "eye", -5.9, 3.5, 5, -24, 0, 10, as = "eye1" },
	{ "eye", -4.6, 3.5, 5.55, -24, 0, -10, as = "eye2" },
	{ "claw", -3.7, 1.7, 5.9, -24 },
	{ "lantern", -4.8, 8.4, 2.6 },
	{ "awning", -3.8, 6.3, 2.6, -33 },
	{ "wheel", 3.3, 1.95, 2.35, as = "wheel1" },
	{ "wheel", 3.3, 1.95, -2.8, as = "wheel2" },
})
row("chest", "The chest", 0, 3.5, { { "chest" }, { "chest_lid", 0, 3.05, -1.75, 0, -28, as = "lid" } })
row("mirror", "The mirror", 0, 3, { { "mirror" } })
local Corner: { [string]: Row } = {}
for _, one in List do
	Corner[one.id] = one
end
List = shelf

-- ─── The seasons ─────────────────────────────────────────────────────────────────────
-- Found on the road of a season (content/Seasons.luau), never sold: not in the list, but placed like all others.
List = {}
for _, module in { replicated.Content.DecorLantern, replicated.Content.DecorSpring } do
	world = string.lower(string.sub(module.Name, 6))
	require(module)(row)
end
local Season = List
List = shelf

local ById: { [string]: Row } = {}
for _, entry in List do
	ById[entry.id] = entry
end
for _, entry in Season do
	ById[entry.id] = entry
end

return { List = List, ById = ById, Corner = Corner, Season = Season }
