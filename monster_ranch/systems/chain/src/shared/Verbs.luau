--!strict
--[[
	Verbs: what a thing does, what it hears and what it says to the next one (design/wild/home/BUILDING.md 4, 5 and 7).
	Six signals run from thing to thing: push, body (something flies or rolls), sound, light, wind, water.

		Verbs.of("toon_cannon") -> { verb = "throw", verbs = { "throw", "wear" }, act = "throw", hears = { push = "throw" }, says }
		Verbs.of("toon/cottage")   things of the lands: the rows of LANDS, else a rule by what they are (home Kinds)
		Verbs.answer(id, signal) -> verb | nil     the first of its verbs that hears this
		Verbs.VERBS[verb] = { hears = { signal }, says = signal, delay? }       Verbs.FAMILIES = the twelve acts of a Suction Night

	`act` is the family the night plays (design/wild/home/NIGHT.md 6.3): there is no third list. Everything at least 1.3 times as
	high as wide falls as well, whatever stands here: Chain measures that.
	A new piece of content/Decor needs one line in PIECES: "family: verbs", the most important verb first.
]]

local replicated = game:GetService("ReplicatedStorage")
local Kinds = require(replicated.Systems.Home.Kinds)

export type Row = { verb: string, verbs: { string }, act: string, hears: { [string]: string }, says: string }

local Verbs = {}

Verbs.FAMILIES = {
	"bounce",
	"slide",
	"wet",
	"roll",
	"ring",
	"throw",
	"light",
	"room",
	"music",
	"spin",
	"leaf",
	"hug",
	"plain",
}

-- How far and to whom a verb says it stands in Chain.
Verbs.VERBS = {
	bounce = { hears = { "body" }, says = "body" },
	slide = { hears = { "body" }, says = "push" },
	spin = { hears = { "push", "wind", "water" }, says = "push" },
	ride = { hears = { "push", "sound" }, says = "push" },
	throw = { hears = { "push" }, says = "body" },
	water = { hears = { "water", "body" }, says = "water" },
	pour = { hears = { "push", "light" }, says = "water" },
	wind = { hears = { "push" }, says = "wind" },
	roll = { hears = { "push", "wind", "water" }, says = "push" },
	ring = { hears = { "push", "body" }, says = "sound" },
	light = { hears = { "push", "light" }, says = "light" },
	rest = { hears = { "sound" }, says = "sound", delay = 2 }, -- one bar of quiet first
	room = { hears = { "sound" }, says = "push" }, -- all windows light up and the door flies open
	tunnel = { hears = { "body" }, says = "body", delay = 0.5 }, -- out of the other end a beat later
	bridge = { hears = { "push" }, says = "body" },
	hide = { hears = { "sound", "push" }, says = "body" }, -- what lies on it flies
	feed = { hears = { "push" }, says = "body" },
	paint = { hears = { "body", "water" }, says = "water" },
	wear = { hears = { "push" }, says = "body" },
	show = { hears = { "light" }, says = "sound" },
	call = { hears = { "sound", "push" }, says = "sound" },
	fall = { hears = { "push", "wind", "body" }, says = "push" },
} :: { [string]: { hears: { string }, says: string, delay: number? } }

local PIECES: { [string]: string } = {
	home_brick = "roll: fall",
	corner_wagon = "room: room call",
	corner_chest = "throw: hide throw",
	corner_mirror = "light: show hide",
	-- toon
	toon_bouncer = "bounce: bounce",
	toon_slide = "slide: slide show",
	toon_piano = "music: ring",
	toon_fountain = "wet: pour hide",
	toon_swing = "throw: spin rest",
	toon_box = "ring: hide room",
	toon_bowl = "hug: feed water",
	toon_cannon = "throw: throw wear",
	toon_sign = "spin: fall spin",
	toon_tree = "leaf: feed wind room",
	toon_hole = "spin: tunnel",
	toon_snail = "roll: ride",
	toon_gong = "ring: ring call",
	-- jelly
	jelly_pudding = "bounce: bounce feed room",
	jelly_whale = "wet: wind room",
	jelly_carousel = "spin: spin ring",
	jelly_choir = "music: ring call",
	jelly_soda = "throw: bounce pour room",
	jelly_xylo = "music: ring fall",
	jelly_slime = "slide: slide",
	jelly_aqua = "room: water show room",
	jelly_gumball = "roll: feed throw room",
	jelly_arch = "bounce: bounce bridge",
	jelly_octo = "hug: rest",
	jelly_clam = "throw: hide light room",
	-- clay
	clay_wheel = "spin: spin",
	clay_drums = "music: ring bounce",
	clay_thumb = "throw: throw show",
	clay_kiln = "hug: feed light room",
	clay_volcano = "throw: light throw room",
	clay_totem = "ring: show fall room",
	clay_mud = "wet: water paint",
	clay_snail = "slide: slide room",
	clay_rocker = "throw: spin throw",
	clay_copy = "hug: show hide",
	clay_harp = "music: ring wind",
	clay_worms = "leaf: hide show",
	-- plush
	plush_bed = "room: rest bounce",
	plush_tomato = "bounce: bounce fall",
	plush_yarn = "roll: roll",
	plush_roo = "hug: hide ride room",
	plush_tunnel = "room: tunnel room",
	plush_music = "music: ring spin",
	plush_fort = "room: room rest throw",
	plush_hammock = "room: rest throw",
	plush_theatre = "light: show room",
	plush_zip = "room: hide wear room",
	plush_chair = "hug: rest",
	plush_clock = "ring: call fall room",
	-- foil
	foil_dance = "music: light call",
	foil_dog = "bounce: ride wind",
	foil_popper = "throw: throw call",
	foil_striker = "ring: ring fall",
	foil_lift = "throw: ride",
	foil_robot = "hug: show call",
	foil_popcorn = "hug: feed throw room",
	foil_mirror = "light: show hide",
	foil_ferris = "spin: spin light room",
	foil_rockets = "light: throw light",
	foil_river = "wet: water ride",
	foil_drummer = "music: ring call",
	-- painted
	painted_easel = "light: show paint",
	painted_puddles = "slide: paint water",
	painted_falls = "wet: pour paint room",
	painted_swing = "throw: spin paint",
	painted_palette = "bounce: ring bounce paint",
	painted_can = "roll: light bridge room",
	painted_wall = "wet: show throw",
	painted_swirl = "spin: spin wind light",
	painted_frame = "light: show hide",
	painted_tube = "throw: throw paint fall",
	painted_chameleon = "light: show hide",
	painted_sunflowers = "leaf: ring light fall",
	-- film
	film_camera = "light: show light",
	film_pianola = "music: ring room",
	film_bananas = "slide: slide throw",
	film_plunger = "ring: call throw",
	film_cloud = "wet: pour show",
	film_clapper = "room: call",
	film_gramophone = "music: ring call room",
	film_spot = "light: light show",
	film_director = "hug: rest call show",
	film_lamp = "light: light fall show",
	film_train = "roll: ride bridge",
	film_door = "spin: hide wear room",
	-- fluff
	fluff_globe = "room: show wind room",
	fluff_pit = "bounce: rest bounce room",
	fluff_dryer = "leaf: wind",
	fluff_yeti = "throw: throw show",
	fluff_cocoa = "wet: water rest room",
	fluff_igloo = "room: room hide",
	fluff_sheep = "hug: call bridge",
	fluff_dandelion = "leaf: wind throw fall",
	fluff_aurora = "music: ring light",
	fluff_bowling = "roll: roll fall",
	fluff_snowman = "roll: show fall room",
	fluff_mammoth = "wet: pour slide",
	-- moon
	moon_float = "bounce: bounce wind",
	moon_rocket = "throw: throw ride room",
	moon_scope = "light: show light",
	moon_craters = "ring: hide call",
	moon_echo = "ring: ring call",
	moon_ufo = "throw: ride hide room",
	moon_rover = "roll: ride light",
	moon_cheese = "room: feed tunnel room",
	moon_catcher = "room: throw light",
	moon_orbit = "spin: spin",
	moon_dish = "ring: call light",
	moon_helmets = "ring: wear hide room",
	-- lantern
	lantern_tree = "light: light ring",
	lantern_stove = "hug: light feed show",
	lantern_boats = "wet: water ride",
	lantern_hammock = "room: rest light",
	lantern_parade = "music: ride call tunnel",
	lantern_lighthouse = "light: light call room",
	-- spring
	spring_pond = "bounce: water bounce ring",
	spring_snail = "roll: feed ride",
	spring_cloud = "wet: pour light wind",
	spring_bee = "leaf: throw wear room",
	spring_cherry = "leaf: show wind",
	spring_mole = "hug: hide tunnel room",
}

-- Things of the lands that do something of their own.
local LANDS: { { string } } = {
	{ "room light", "toon/cottage film/hut film/house_baker film/house_night film/house_clock" },
	{ "spin wind room", "toon/mill foil/wheel" },
	{ "water pour room", "film/teapot jelly/tub film/hydrant" },
	{ "bridge throw fall", "jelly/spoon plush/needle film/clapper_arm" },
	{ "room ring show", "clay/pot_grin clay/pot_grump clay/pot_nap" },
	{ "wear room rest", "plush/sock jelly/sock" },
	{ "bounce rest", "plush/pincushion fluff/cushion toon/puffy" },
	{ "roll spin", "plush/spool clay/dillo_ball foil/ball" },
	{ "roll fall", "toon/bale moon/rock moon/crumb" },
	{ "fall light", "toon/sunflower toon/lolly film/flower" },
	{ "fall bridge", "toon/stalk clay/cactus painted/tree" },
	{ "call room", "film/phone film/postbox" },
	{ "ring room", "film/piano jelly/piano" },
	{ "ring fall", "film/key film/key_black" },
	{ "light fall", "film/lamp plush/lamp moon/lamp" },
	{ "ride wind", "toon/balloon foil/blimp" },
	{ "ride room", "film/wagon foil/car toon/engine" },
	{ "room water", "jelly/whale plush/whale" },
	{ "wear room fall", "moon/rocket plush/isle_hat painted/hat" },
	{ "slide room", "clay/snail clay/isle_pot" },
	{ "wind bridge", "fluff/feather painted/leaf toon/pants" },
}

-- The others, by what they are: family and verbs.
local KINDS: { [string]: string } = {
	house = "room: room light",
	bounce = "bounce: bounce rest",
	ring = "ring: ring light",
	leaf = "leaf: wind fall",
	beast = "hug: call ride",
	wet = "wet: water pour",
	spin = "spin: spin roll",
	plain = "plain: fall bridge",
}

local special: { [string]: string } = {}
for _, line in LANDS do
	for id in string.gmatch(line[2], "%S+") do
		special[id] = line[1]
	end
end

local known: { [string]: Row } = {}

local function row(text: string): Row
	local act, words = string.match(text, "^(%l+): (.+)$")
	local verbs, hears = {}, {}
	for verb in string.gmatch(words :: string, "%l+") do
		table.insert(verbs, verb)
		for _, signal in Verbs.VERBS[verb].hears do
			hears[signal] = hears[signal] or verb
		end
	end
	return {
		verb = verbs[1],
		verbs = verbs,
		act = act :: string,
		hears = hears,
		says = Verbs.VERBS[verbs[1]].says,
	}
end

function Verbs.of(id: string): Row
	local it = known[id]
	if not it then
		local text = PIECES[id]
		if not text then
			local rule = KINDS[Kinds.of(id)]
			text = if special[id] then string.match(rule, "^%l+: ") :: string .. special[id] else rule
		end
		it = row(text)
		known[id] = it
	end
	return it
end

function Verbs.answer(id: string, signal: string): string?
	return Verbs.of(id).hears[signal]
end

-- For the spec: every row there is.
function Verbs.all(): { [string]: string }
	return PIECES
end

return Verbs
