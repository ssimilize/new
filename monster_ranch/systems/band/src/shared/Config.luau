--!strict
--[[
	Band: every number, and who plays what.

	Eight places on the stage are the eight parts of a song, so any eight pets are a whole band. A pet has a part she likes
	best, plays any other just as gladly, and always sounds like herself:
	  LINES[line] = { part, play = an instrument with notes, hit = a drum }        (Stage/Instruments.luau)
]]

local Config = {}

Config.PARTS = { "drum", "bass", "tune", "second", "chop", "arp", "shake", "choir" }

-- What of a song belongs to which place; a song's parts are those of Stage/Music.luau.
Config.OF = {
	kick = "drum",
	snare = "drum",
	fill = "drum",
	roll = "drum",
	crash = "drum",
	bass = "bass",
	tune = "tune",
	third = "tune",
	octave = "tune",
	under = "second",
	chop = "chop",
	arp = "arp",
	hat = "shake",
	extra = "shake",
	pad = "choir",
}

Config.LINES = {
	staticat = { part = "tune", play = "kazoo", hit = "snap" },
	budling = { part = "chop", play = "ukulele", hit = "clap" },
	inklet = { part = "second", play = "clarinet", hit = "drip" },
	cometkit = { part = "tune", play = "brass", hit = "snare" },

	bubblin = { part = "arp", play = "drops", hit = "drip" },
	jellow = { part = "choir", play = "hum", hit = "tick" },
	tempestray = { part = "second", play = "strings", hit = "brush" },
	gulperling = { part = "bass", play = "wobble", hit = "soft" },

	pebblet = { part = "drum", play = "xylo", hit = "tom" },
	mudpuff = { part = "bass", play = "round", hit = "clop" },
	castlet = { part = "drum", play = "marimba", hit = "block" },
	scarabit = { part = "chop", play = "accordion", hit = "tick" },

	mochibun = { part = "choir", play = "choir", hit = "clap" },
	pengling = { part = "shake", play = "sheep", hit = "clop" },
	drizzlet = { part = "second", play = "whistle", hit = "drip" },
	tinselkit = { part = "shake", play = "bell", hit = "shaker" },

	nullkit = { part = "shake", play = "saw", hit = "tick" },
	lodebug = { part = "shake", play = "organ", hit = "hat" },
	brassling = { part = "second", play = "brass", hit = "snare" },
	lanternling = { part = "chop", play = "accordion", hit = "snap" },

	mossbun = { part = "chop", play = "banjo", hit = "block" },
	silklet = { part = "arp", play = "harp", hit = "brush" },
	prismite = { part = "arp", play = "glass", hit = "tick" },
	aurowl = { part = "tune", play = "flute", hit = "clop" },

	batterfly = { part = "tune", play = "piano", hit = "brush" },
	boolet = { part = "second", play = "saw", hit = "snap" },
	wyrmlet = { part = "bass", play = "disco", hit = "tom" },
	eclipsette = { part = "tune", play = "ocarina", hit = "snap" },

	cindlet = { part = "shake", play = "toypiano", hit = "shaker" },
	yetikit = { part = "drum", play = "tuba", hit = "tom" },
	frostfly = { part = "arp", play = "glock", hit = "tick" },
	floelet = { part = "bass", play = "deep", hit = "soft" },

	gravitoad = { part = "bass", play = "tuba", hit = "soft" },
	twinklet = { part = "arp", play = "musicbox", hit = "shaker" },
	orbiton = { part = "drum", play = "pluck", hit = "tom" },
	dawnling = { part = "choir", play = "bell", hit = "clap" },
} :: { [string]: { part: string, play: string, hit: string } }

-- What the interface calls them.
Config.NAMES = {
	kazoo = "Kazoo",
	ukulele = "Ukulele",
	clarinet = "Clarinet",
	brass = "Trumpet",
	drops = "Water drops",
	hum = "Humming",
	strings = "Violins",
	wobble = "Wobble bass",
	xylo = "Xylophone",
	round = "Big bass",
	marimba = "Marimba",
	accordion = "Accordion",
	choir = "Singing",
	sheep = "Bleating",
	whistle = "Whistle",
	bell = "Bells",
	saw = "Singing saw",
	organ = "Organ",
	banjo = "Banjo",
	harp = "Harp",
	glass = "Glasses",
	flute = "Flute",
	piano = "Piano",
	disco = "Disco bass",
	ocarina = "Ocarina",
	toypiano = "Toy piano",
	tuba = "Tuba",
	glock = "Chimes",
	deep = "Deep bass",
	musicbox = "Music box",
	pluck = "Double bass",
	tom = "Drums",
	hat = "Cymbals",
	shaker = "Rattle",
	clop = "Hooves",
	tick = "Clicks",
	soft = "Soft drum",
	block = "Wood block",
	snare = "Snare drum",
	snap = "Finger snaps",
	clap = "Clapping",
	drip = "Drips",
	brush = "Brushes",
}

Config.WILD = 10 -- the most a thumb can ask for; 0 is a lullaby
Config.CALM = 5 -- when nobody conducts
Config.BEATS = 32 -- a recording: eight bars
Config.TAPE_AFTER = 14 -- seconds with the stick before a recording can be whole: eight bars are 16
Config.IDLE = 25 -- seconds without a move and the stick is free for others
Config.PERFECT = 0.13 -- beats beside the beat
Config.GOOD = 0.24
Config.HEAR = 105 -- studs from the stage; a ranch is heard on its own ground
Config.HOME = 75

return Config
