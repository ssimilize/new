--!strict
--[[
	Firsts: whom the sunrise wakes, in this order (design/wild/NUMBERS.md 21.1). Half the world has been asleep since the Baron took the Big, and each
	sleeper wears a nightcap. At every sunrise one cap flies up and hangs over its place like a kite: somebody she has never met is awake. A new thing to do is
	a row here; systems/caps does the rest.

	  id      what it is called in the save. For the kinds of play of tasks it is the kind
	  name    English, the key of the texts; stands under its cap in the book
	  when    the topic that says it was done, `with` = fields of its payload that have to be so
	  land    where its cap prefers to hang; nil, or that land is folded: wherever there is one, the nearest first
	  sleeps  it cannot be played before it has woken (kinds of tasks only). Everything else is awake all the time, the cap only shows it
	  need    what she has to have: { pool = own lights, friends = n, step = of her home, hearts = most in one land }
	  opens   a row of content/Opening that has to be open for her
	  others  there have to be other players for it
	  built   false: nobody has built it yet, no cap flies
	  cap     { cloth, trim, pattern } of the cap that hangs on her washing line afterwards

	  Firsts.next(state) -> row | nil       state = { done = { [id] }, been = { [id] }, pool, friends, step, hearts, open = fn(id) -> boolean,
	                                        there = fn(row) -> boolean, others = boolean }. been = its cap has hung already. there = does its place exist just now
	  Firsts.lacks(row, state) -> nil | "built" | "done" | "need" | "opens" | "others" | "there"
	  Firsts.sun(unix) -> n                 how many sunrises there have been: whoever remembers the number knows whether a new one has come
	  Firsts.kinds() -> { [kind] = row }    the kinds of tasks that sleep
]]

local Lands = require(script.Parent.Lands)

export type Row = {
	id: string,
	name: string,
	when: string,
	with: { [string]: any }?,
	land: string?,
	sleeps: boolean?,
	need: { [string]: number }?,
	opens: string?,
	others: boolean?,
	built: boolean,
	cap: { any },
}

local Firsts = {}

Firsts.SUNRISE = 6 -- o'clock in the lands
Firsts.AFTER_HOUSE = 120 -- seconds after her house stands the very first cap flies (minute 13 of the first evening)
Firsts.STAMP = 2 -- whoever stands beside a sleeper as a house wakes it, instead of the one of the next sunrise

local List: { Row } = {
	-- Toon first: near her ranch, one hand is enough.
	{
		id = "race",
		name = "The dog you race around",
		when = "Tasks.Done",
		with = { kind = "race" },
		land = "toon",
		sleeps = true,
		built = true,
		cap = { 0xE8483F, 0xFFF3DC, "stripes" },
	},
	{
		id = "herd",
		name = "The geese who want to cross",
		when = "Tasks.Done",
		with = { kind = "herd" },
		land = "toon",
		sleeps = true,
		need = { pool = 3 },
		built = true,
		cap = { 0x3FA7E8, 0xFFFFFF, "waves" },
	},
	{
		id = "stalk",
		name = "Who lives on top of the beanstalk",
		when = "Toon.Climbed",
		land = "toon",
		built = true,
		cap = { 0x5DBB3F, 0xF9E45B, "leaves" },
	},
	-- Over the borders: each land with the one thing only it can do.
	{
		id = "seesaw",
		name = "The plank between two lands",
		when = "Leap.Landed",
		need = { pool = 3 },
		built = true,
		cap = { 0xF28C28, 0x6B3FA0, "arrows" },
	},
	{
		id = "cord",
		name = "The cord in the grass",
		when = "Plush.Pulled",
		land = "plush",
		built = true,
		cap = { 0xF2A7C3, 0xB5495B, "stitches" },
	},
	{
		id = "pearls",
		name = "Sixteen pearls under the bell",
		when = "Jelly.Bubble",
		land = "jelly",
		built = true,
		cap = { 0x7CE0D3, 0xFFFFFF, "bubbles" },
	},
	{
		id = "trail",
		name = "The prints that lead nowhere",
		when = "Tasks.Done",
		with = { kind = "trail" },
		land = "toon",
		sleeps = true,
		built = true,
		cap = { 0xC58B4A, 0x4B2E1A, "paws" },
	},
	{
		id = "camp",
		name = "A stranger's fire",
		when = "Folk.Camp",
		need = { friends = 2 },
		built = true,
		cap = { 0x8E2F2F, 0xFFB347, "flames" },
	},
	{
		id = "bath",
		name = "The bath that changes her",
		when = "Mount.Dipped",
		built = true,
		cap = { 0x4FC3F7, 0xF8BBD0, "drops" },
	},
	{
		id = "sumo",
		name = "The buttered pancake",
		when = "Tasks.Done",
		with = { kind = "sumo" },
		land = "jelly",
		sleeps = true,
		need = { pool = 3 },
		built = true,
		cap = { 0xF6C453, 0xA0522D, "rings" },
	},
	{
		id = "duet",
		name = "Two tricks at once",
		when = "Powers.Met",
		need = { friends = 2 },
		others = true,
		built = true,
		cap = { 0x7E57C2, 0xFFEB3B, "bolts" },
	},
	{
		id = "hide",
		name = "Somebody small wants to be found",
		when = "Plush.Sought",
		land = "plush",
		built = true,
		cap = { 0xD7B899, 0x8D5A97, "buttons" },
	},
	{
		id = "pair",
		name = "Two who like each other",
		when = "Nests.Laid",
		with = { way = "nest" },
		need = { pool = 4, friends = 3 },
		built = true,
		cap = { 0xFFD1DC, 0xE75480, "hearts" },
	},
	{
		id = "hiccups",
		name = "Somebody has the hiccups",
		when = "Jelly.Cured",
		land = "jelly",
		need = { pool = 3 },
		built = true,
		cap = { 0xFF8A65, 0x26A69A, "zigzag" },
	},
	{
		id = "picnic",
		name = "Bugs at the picnic",
		when = "Tasks.Done",
		with = { kind = "picnic" },
		land = "toon",
		sleeps = true,
		built = true,
		cap = { 0xF44336, 0xFFFFFF, "cherries" },
	},
	{
		id = "bedtime",
		name = "Who sleeps in the middle of the road",
		when = "Tasks.Done",
		with = { kind = "bedtime" },
		land = "toon",
		sleeps = true,
		need = { pool = 3 },
		built = true,
		cap = { 0x27408B, 0xFFF6B0, "moons" },
	},
	{
		id = "wish",
		name = "Somebody at the fence",
		when = "Village.Fitted",
		need = { step = 2 },
		built = true,
		cap = { 0x9CCC65, 0xFFFFFF, "checks" },
	},
	{
		id = "dash",
		name = "The sack that runs away",
		when = "Tasks.Done",
		with = { kind = "dash" },
		land = "jelly",
		sleeps = true,
		built = true,
		cap = { 0x5D4037, 0xFFCC80, "patches" },
	},
	{
		id = "flower",
		name = "The flower that shuts",
		when = "Tasks.Done",
		with = { kind = "flower" },
		land = "jelly",
		sleeps = true,
		built = true,
		cap = { 0xF06292, 0xFFF59D, "petals" },
	},
	{
		id = "lining",
		name = "Behind the lining",
		when = "Plush.Lining",
		land = "plush",
		built = true,
		cap = { 0xB71C5C, 0xF8E1EC, "quilt" },
	},
	{
		id = "wonder",
		name = "The wonder of the day",
		when = "Hills.WonderSeen",
		built = true,
		cap = { 0x1A237E, 0xFFFFFF, "stars" },
	},
	{
		id = "tug",
		name = "The sheep at the other end of the rope",
		when = "Plush.Tug",
		land = "plush",
		need = { pool = 3 },
		built = true,
		cap = { 0xCDDC39, 0x795548, "ropes" },
	},
	{
		id = "seek",
		name = "One of these is not a sweet",
		when = "Tasks.Done",
		with = { kind = "seek" },
		land = "jelly",
		sleeps = true,
		built = true,
		cap = { 0xFF4081, 0xFFFFFF, "swirl" },
	},
	{
		id = "rope",
		name = "The moles at the other end of the rope",
		when = "Tasks.Done",
		with = { kind = "rope" },
		land = "toon",
		sleeps = true,
		need = { pool = 3 },
		built = true,
		cap = { 0x6D4C41, 0xFFCDD2, "knots" },
	},
	{
		id = "row",
		name = "The row that runs through the whole yard",
		when = "Chain.Ran",
		with = { laugh = true },
		need = { step = 3 },
		built = true,
		cap = { 0xD84315, 0xFFE0B2, "bricks" },
	},
	{
		id = "rival",
		name = "Somebody who plays like you",
		when = "Folk.Beaten",
		with = { kind = "rival" },
		need = { friends = 3 },
		built = true,
		cap = { 0x212121, 0xF44336, "diamonds" },
	},
	{
		id = "float",
		name = "The balloon post",
		when = "Toon.Floated",
		land = "toon",
		built = true,
		cap = { 0xFFF59D, 0xEF5350, "balloons" },
	},
	{
		id = "lamps",
		name = "The lamps that do not stay lit",
		when = "Tasks.Done",
		with = { kind = "lamps" },
		land = "toon",
		sleeps = true,
		built = true,
		cap = { 0x37474F, 0xFFEE58, "lamps" },
	},
	{
		id = "pond",
		name = "The ground that remembers feet",
		when = "Tasks.Done",
		with = { kind = "pond" },
		land = "plush",
		sleeps = true,
		need = { pool = 3 },
		built = true,
		cap = { 0x80CBC4, 0x00695C, "prints" },
	},
	{
		id = "stowaway",
		name = "Who travels in her fur",
		when = "Stowaway.Found",
		built = true,
		cap = { 0xFFE082, 0x6D4C41, "eyes" },
	},
	{
		id = "boats",
		name = "The rock that flips paper boats",
		when = "Tasks.Done",
		with = { kind = "boats" },
		land = "toon",
		sleeps = true,
		built = true,
		cap = { 0x90A4AE, 0x1E88E5, "boats" },
	},
	{
		id = "bubble",
		name = "The snore you can ride",
		when = "Tasks.Done",
		with = { kind = "bubble" },
		land = "jelly",
		sleeps = true,
		built = true,
		cap = { 0xB3E5FC, 0x9575CD, "clouds" },
	},
	{
		id = "carried",
		name = "The bear who hugs whoever sits still",
		when = "Plush.Carried",
		with = { by = "bear" },
		land = "plush",
		built = true,
		cap = { 0xA1887F, 0xEFEBE9, "ears" },
	},
	{
		id = "dusk",
		name = "The giant who wants to play",
		when = "Dusk.Gone",
		opens = "dusk",
		need = { pool = 3 },
		built = true,
		cap = { 0xFFB74D, 0x8E24AA, "crowns" },
	},
	{
		id = "care",
		name = "Breakfast for a hill",
		when = "Care.Done",
		opens = "care",
		need = { pool = 3 },
		built = true,
		cap = { 0xF6C65B, 0x8A4B2A, "pans" },
	},
	{
		id = "warm",
		name = "The kitten who is cold",
		when = "Warm.Rode",
		opens = "warm",
		built = true,
		cap = { 0xFFC9A8, 0x7A86C8, "flakes" },
	},
	{
		id = "plays",
		name = "The ball that has a cold",
		when = "Plays.Done",
		built = true,
		cap = { 0xFFC62E, 0x3E7BFF, "noses" },
	},
	{
		id = "train",
		name = "The train that eats houses",
		when = "Train.Popped",
		opens = "train",
		built = true,
		cap = { 0x7A3FD0, 0xFFC52E, "rails" },
	},
	{
		id = "raft",
		name = "The hill that swims",
		when = "Raft.Aboard",
		opens = "raft",
		built = false,
		cap = { 0x35CFC2, 0xFFF1DC, "anchors" },
	},
	{
		id = "kites",
		name = "The kite that giggles",
		when = "Kites.Flown",
		opens = "kites",
		built = false,
		cap = { 0x5AB8F5, 0xFF7FA8, "kites" },
	},
	{
		id = "bell",
		name = "The bell nobody reaches",
		when = "Tasks.Done",
		with = { kind = "bell" },
		land = "plush",
		sleeps = true,
		need = { pool = 3 },
		built = true,
		cap = { 0xFFD54F, 0xC62828, "bells" },
	},
	{
		id = "wash",
		name = "The washing machine with room for one",
		when = "Plush.Washed",
		land = "plush",
		built = true,
		cap = { 0xE1F5FE, 0x29B6F6, "pegs" },
	},
	{
		id = "shot",
		name = "The hat cannon",
		when = "Toon.Shot",
		land = "toon",
		built = true,
		cap = { 0x43A047, 0xFFFFFF, "dots" },
	},
	{
		id = "toe",
		name = "The toe under the quilt",
		when = "Plush.Kicked",
		land = "plush",
		built = true,
		cap = { 0xF3C9A5, 0x5C6BC0, "toes" },
	},
	{
		id = "dents",
		name = "Four dents, four bodies",
		when = "Toon.Dents",
		land = "toon",
		need = { pool = 4, friends = 3 },
		built = true,
		cap = { 0x8D6E63, 0xDCEDC8, "steps" },
	},
	{
		id = "hollow",
		name = "What lies inside a Hill",
		when = "Hills.Over",
		built = true,
		cap = { 0x33691E, 0xF0F4C3, "hills" },
	},
	{
		id = "cloud",
		name = "The cloud that is thirsty",
		when = "Clouds.Made",
		need = { pool = 8 },
		built = true,
		cap = { 0xFFFFFF, 0x4DD0E1, "rain" },
	},
	{
		id = "law",
		name = "A weather that is good for something",
		when = "Clouds.Used",
		need = { pool = 8 },
		built = true,
		cap = { 0xFFC107, 0x3949AB, "suns" },
	}, -- With other people: only while somebody is there.
	{
		id = "visit",
		name = "Somebody else's hill",
		when = "Home.Visited",
		others = true,
		built = true,
		cap = { 0xAED581, 0xEF5350, "houses" },
	},
	{
		id = "party",
		name = "A cake as large as a house",
		when = "Work.Partied",
		others = true,
		built = true,
		cap = { 0xF48FB1, 0xFFF176, "candles" },
	},
	{
		id = "swap",
		name = "One of mine, one of yours",
		when = "Folk.Swapped",
		others = true,
		need = { friends = 4 },
		built = true,
		cap = { 0x26C6DA, 0xFFA726, "halves" },
	},
	-- What the calendar brings: the row waits until it is open for her.
	{
		id = "night",
		name = "The dinner bell",
		when = "Night.Won",
		opens = "night",
		need = { step = 3 },
		built = true,
		cap = { 0x311B92, 0xFFCA28, "spoons" },
	},
	{
		id = "dream",
		name = "What she dreams of",
		when = "Dreams.Woke",
		opens = "dreams",
		built = true,
		cap = { 0x9FA8DA, 0xF3E5F5, "sheep" },
	},
	{
		id = "cup",
		name = "A ring of lanterns",
		when = "Folk.Cup",
		opens = "small_cup",
		need = { friends = 3 },
		built = true,
		cap = { 0xC62828, 0xFFD700, "lanterns" },
	},
	{
		id = "great_cup",
		name = "The ring of eight",
		when = "Folk.Cup",
		with = { cup = 8 },
		opens = "great_cup",
		need = { friends = 3 },
		built = true,
		cap = { 0xFFD700, 0x6A1B9A, "goblets" },
	},
	{
		id = "zip",
		name = "The zip that needs two",
		when = "Tasks.Done",
		with = { kind = "zip" },
		land = "plush",
		need = { pool = 4, friends = 2 },
		built = true,
		cap = { 0x6A1B9A, 0xCFD8DC, "zips" },
	},
	{
		id = "mould",
		name = "The mold that must stay flat",
		when = "Tasks.Done",
		with = { kind = "mould" },
		land = "jelly",
		need = { pool = 4, friends = 2 },
		built = true,
		cap = { 0xEC407A, 0x80DEEA, "wobbles" },
	},
	{
		id = "organ",
		name = "Four who snore a tune",
		when = "Tasks.Done",
		with = { kind = "organ" },
		land = "toon",
		built = true,
		cap = { 0x7986CB, 0xFFE7A3, "snores" },
	},
	{
		id = "picture",
		name = "A camera that tells fibs",
		when = "Tasks.Done",
		with = { kind = "picture" },
		land = "toon",
		built = true,
		cap = { 0xE8524A, 0x2F3A6B, "lenses" },
	},
	-- Not built yet; whoever builds it turns it on (NUMBERS.md 21).
	{
		id = "fires",
		name = "From fire to fire",
		when = "Folk.Row",
		need = { friends = 3 },
		built = true,
		cap = { 0xBF360C, 0xFFF3E0, "sparks" },
	},
	{
		id = "shadow",
		name = "A shadow, and nobody in it",
		when = "Odd.Found",
		with = { way = "shadow" },
		need = { pool = 3 },
		built = true,
		cap = { 0x3B2A66, 0xFFE7A3, "shades" },
	},
	{
		id = "extraPlayer",
		name = "One player too many",
		when = "Odd.Found",
		with = { way = "extraPlayer" },
		need = { pool = 3 },
		others = true,
		built = true,
		cap = { 0xFFB454, 0x4A2F80, "tails" },
	},
	{
		id = "onYourBack",
		name = "Who sits on your back",
		when = "Odd.Found",
		with = { way = "onYourBack" },
		need = { pool = 3 },
		built = true,
		cap = { 0x5E4B9A, 0xFFF3DC, "peeks" },
	},
	{
		id = "yawn",
		name = "One that never sleeps",
		when = "Chords.Met",
		with = { way = "yawn" },
		need = { pool = 3 },
		built = true,
		cap = { 0xB9A2FF, 0x3A2466, "yawns" },
	},
	{
		id = "braggart",
		name = "The kitten with the sash",
		when = "Chords.Met",
		with = { way = "braggart" },
		need = { friends = 5 },
		built = true,
		cap = { 0xF0476B, 0xFFCF45, "sashes" },
	},
	{
		id = "earedCloud",
		name = "A cloud with two ears",
		when = "Chords.Met",
		with = { way = "earedCloud" },
		need = { pool = 8 },
		built = true,
		cap = { 0xE3F2FF, 0x5FC4F2, "puddles" },
	},
	{
		id = "twinEgg",
		name = "An egg with two hearts",
		when = "Chords.Met",
		with = { way = "twinEgg" },
		need = { friends = 6 },
		built = true,
		cap = { 0x8FE8C8, 0xFFC08A, "twins" },
	},
	{
		id = "missingNote",
		name = "The cushion that hums",
		when = "Chords.Met",
		with = { way = "missingNote" },
		need = { friends = 7, pool = 3 },
		built = true,
		cap = { 0xFF7FA6, 0x3B2C5E, "notes" },
	},
	{
		id = "exchange",
		name = "The one with the suitcase",
		when = "Chords.Met",
		with = { way = "exchange" },
		need = { friends = 9, pool = 3 },
		built = true,
		cap = { 0xE8744F, 0xFFCF55, "cases" },
	},
	{
		id = "extraLamp",
		name = "Five lamps, and you have four",
		when = "Odd.Found",
		with = { way = "extraLamp" },
		need = { pool = 3, step = 2 },
		built = true,
		cap = { 0xFFD54A, 0x8D5A2B, "hands" },
	},
	{
		id = "photo",
		name = "Who else is in your photo",
		when = "Odd.Found",
		with = { way = "photo" },
		need = { friends = 2 },
		built = true,
		cap = { 0x26A69A, 0xFFFFFF, "frames" },
	},
}

local ById: { [string]: Row } = {}
for _, row in List do
	ById[row.id] = row
end

Firsts.List, Firsts.ById = List, ById

function Firsts.sun(unix: number): number
	return (unix - Firsts.SUNRISE / 24 * Lands.DAY) // Lands.DAY
end

function Firsts.kinds(): { [string]: Row }
	local kinds = {}
	for _, row in List do
		if row.sleeps and row.built then
			kinds[row.id] = row
		end
	end
	return kinds
end

function Firsts.lacks(row: Row, state: any): string?
	if not row.built then
		return "built"
	elseif (state.done or {})[row.id] then
		return "done"
	end
	for name, n in row.need or {} do
		if (state[name] or 0) < n then
			return "need"
		end
	end
	if row.opens and state.open and not state.open(row.opens) then
		return "opens"
	elseif row.others and not state.others then
		return "others"
	elseif state.there and not state.there(row) then
		return "there"
	end
	return nil
end

-- Whom she has not met yet comes first; when every cap has hung once, those come again that she has walked past.
function Firsts.next(state: any): Row?
	local again: Row? = nil
	for _, row in List do
		if Firsts.lacks(row, state) == nil then
			if not (state.been or {})[row.id] then
				return row
			end
			again = again or row
		end
	end
	return again
end

return Firsts
