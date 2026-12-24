--!strict
--[[
	Motions: how she shows herself, and how she moves. Rows of packages/Wear: Poses and Stances (pose), Styles (idle, go, fly),
	Acts (dance).
		{ id, slot, name, icon, tier, way?, set? }
	pose     held in the studio, on the stage of the plaza, on photos, and shown on the ranch
	idle go fly      how she stands, walks and runs, flies; without one she does it as everybody does
	dance    goes round in the beat of the music until she walks on; whoever dances the same one dances it with her
	Every set brings the way of moving that goes with it, when it is whole. The book pays one for every few pieces.
]]
local SLOT = { pose = "pose", idle = "hand", go = "shoe", fly = "feather", dance = "note" }
-- On the ranch she shows them from a strip of small round buttons: every dance and pose has a picture of its own.
local ICON: { [string]: string } = {
	paws = "paw",
	seesaw = "scale",
	eggroll = "egg",
	starshuffle = "star",
	jelly = "bubble",
	penguins = "snow",
	sockslide = "shoe",
	washer = "ring",
	idol = "music",
	stomp = "flame",
	robot = "gear",
	moonhop = "moon",
	cheer = "trophy",
	wave = "hand",
	salute = "flag",
	hush = "mute",
	heart = "heart",
	flex = "hammer",
	power = "bolt",
	float = "cloud",
	gather = "drop",
	kick = "jump",
	nap = "clock",
	archer = "aurora",
	heroland = "comet",
	headstand = "turn",
	sneak = "tail",
	belly = "glasses",
	onward = "tower",
	swoon = "gem",
	leap = "candy",
	peek = "eye",
	throne = "crown",
}

local function row(slot: string, id: string, name: string, tier: number, way: any?, set: string?): any
	return {
		id = id,
		slot = slot,
		name = name,
		icon = ICON[id] or SLOT[slot],
		tier = tier,
		way = way,
		set = set,
	}
end
local function book(n: number): any
	return { kind = "book", n = n }
end
-- What the whole set brings.
local function of(set: string, slot: string, id: string, name: string): any
	return row(slot, id, name, 4, { kind = "set" }, set)
end

return {
	List = {
		row("idle", "stand", "Easy", 1),
		row("idle", "standspring", "On my toes", 1),
		row("idle", "standshy", "A little shy", 2),
		row("idle", "standguard", "On guard", 2),
		row("idle", "standcool", "Far too cool", 3),
		row("idle", "standproud", "Hands on hips", 3, book(40)),
		of("shadowking", "idle", "standcat", "Like a cat"),
		of("surge", "idle", "standlotus", "Still flame"),
		of("cometunit", "idle", "standrobot", "Stand by"),
		of("stitches", "idle", "standwobble", "Loose stitches"),

		row("go", "run", "Off we go", 1),
		row("go", "skip", "Skipping", 1),
		row("go", "bunny", "Bunny hops", 2),
		row("go", "plane", "Little plane", 2),
		row("go", "march", "Parade", 3),
		row("go", "wheel", "Cartwheels", 4, book(50)),
		row("go", "dream", "Walking on clouds", 4),
		of("paperwind", "go", "ninja", "Faster than paper"),
		of("tinyterror", "go", "kaiju", "Here comes trouble"),
		of("lanternmoth", "go", "glide", "On quiet feet"),
		of("hatched", "go", "penguin", "First waddle"),

		row("fly", "fly", "Into the wind", 1),
		row("fly", "flyplane", "Wings of arms", 2),
		row("fly", "flyswim", "Air swimmer", 3),
		of("stormstar", "fly", "flydart", "Comet dash"),
		of("sixwings", "fly", "flylounge", "Cloud nine"),
		of("moonwitch", "fly", "flybike", "Night ride"),
		of("comet", "fly", "flyfists", "Fists first"),

		row("dance", "paws", "Little paws", 1),
		row("dance", "seesaw", "Seesaw swing", 2, book(5)),
		row("dance", "eggroll", "Egg roll", 2),
		row("dance", "starshuffle", "Star shuffle", 3, book(15)),
		row("dance", "jelly", "All jelly", 3),
		row("dance", "penguins", "Penguin parade", 3),
		row("dance", "sockslide", "Sock slide", 4),
		row("dance", "washer", "Spin cycle", 4, book(60)),
		of("encore", "dance", "idol", "One more song"),
		of("dragonlord", "dance", "stomp", "Dragon stomp"),
		of("windup", "dance", "robot", "Wound up"),
		of("firstcheese", "dance", "moonhop", "One small hop"),

		row("pose", "star", "Star jump", 1),
		row("pose", "cheer", "Hooray!", 1),
		row("pose", "wave", "Hello there", 1),
		row("pose", "salute", "Aye aye!", 1),
		row("pose", "hush", "Our secret", 2),
		row("pose", "heart", "All my heart", 2),
		row("pose", "flex", "Look at these arms", 2),
		row("pose", "power", "Full power", 2, book(10)),
		row("pose", "float", "Light as air", 3, book(20)),
		row("pose", "gather", "Deep breath", 3, book(30)),
		row("pose", "kick", "High kick", 3),
		row("pose", "nap", "Five more minutes", 3),
		row("pose", "archer", "Bow of light", 4),
		row("pose", "heroland", "Landed!", 4, book(70)),
		row("pose", "headstand", "Upside down", 4, book(80)),
		of("foxlantern", "pose", "sneak", "Fox steps"),
		of("streamcat", "pose", "belly", "One more episode"),
		of("crosswind", "pose", "onward", "Land ahoy!"),
		of("gemqueen", "pose", "swoon", "Too much sparkle"),
		of("toasted", "pose", "leap", "Pop!"),
		of("yellowrooms", "pose", "peek", "Who was that?"),
		of("laurel", "pose", "throne", "Monument"),
	} :: { any },
}
