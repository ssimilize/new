--[[
	Medals: nine families, each with some ladders. A ladder counts one thing (`stat`); each step of it is a medal.

	  stat    what is counted; saved, so it never changes. Steps may be added at the end, never taken away
	  text    how the medal is called; %s is the step, written in `format`: number, weight, height, stars, place
	  steps   from small to large

	The id of a medal is stat and step: "kg3". Bronze, silver, gold, star: Rules.metal.
]]

export type Ladder = { stat: string, icon: string, text: string, format: string, steps: { number } }
export type Family = { id: string, icon: string, text: string, ladders: { Ladder } }

local function ladder(stat: string, icon: string, text: string, steps: { number }, format: string?): Ladder
	return { stat = stat, icon = icon, text = text, steps = steps, format = format or "number" }
end

local List: { Family } = {
	{
		id = "height",
		icon = "flag",
		text = "Up high",
		ladders = {
			ladder("place", "flag", "Up to %s", { 2, 3, 4, 5, 6, 7, 8, 9, 10, 12 }, "place"),
		},
	},
	{
		id = "weight",
		icon = "scale",
		text = "Heavy",
		ladders = {
			ladder("kg", "scale", "A pet of %s", { 100, 500, 1000, 5000, 10000, 50000, 1e5, 1e6 }, "weight"),
			ladder("megas", "feed", "Mega pets: %s", { 1, 4, 12 }),
		},
	},
	{
		id = "family",
		icon = "paw",
		text = "Family",
		ladders = {
			ladder("lines", "paw", "Kinds of pets: %s", { 2, 5, 9, 18, 27, 36 }),
			ladder("twins", "twin", "Twins: %s", { 1, 10, 50 }),
			ladder("coats", "rainbow", "Coats: %s", { 1, 10 }),
		},
	},
	{
		id = "eggs",
		icon = "egg",
		text = "Eggs",
		ladders = {
			ladder("hatched", "egg", "Eggs hatched: %s", { 10, 50, 200, 1000 }),
			ladder("legends", "gem", "Legendary eggs: %s", { 1, 5, 20 }),
			ladder("giants", "home", "Giant eggs: %s", { 1 }),
			ladder("pages", "book", "Full pages: %s", { 1, 9 }),
		},
	},
	{
		id = "flight",
		icon = "ring",
		text = "In the air",
		ladders = {
			ladder("flights", "feather", "Flights: %s", { 10, 100, 500 }),
			ladder("run", "ring", "Rings in a row: %s", { 15, 30, 50 }),
			ladder("fevers", "flame", "Star fevers: %s", { 1, 50 }),
			ladder("eyes", "check", "Right in the middle: %s", { 1, 50 }),
		},
	},
	{
		id = "jump",
		icon = "jump",
		text = "The jump",
		ladders = {
			ladder("beats", "bolt", "Every landing perfect: %s", { 1, 10, 100 }),
			ladder("jumpers", "friends", "Pets on the ramp: %s", { 2, 4, 6 }),
			ladder("duets", "music", "Duets: %s", { 1, 25 }),
		},
	},
	{
		id = "ranch",
		icon = "heart",
		text = "At home",
		ladders = {
			ladder("wishes", "heart", "Wishes granted: %s", { 1, 20, 100 }),
			ladder("mama", "moon", "Big Mama jumped: %s", { 2, 20 }),
			ladder("toys", "gift", "Toys put up: %s", { 1, 20 }),
			ladder("loved", "candy", "Favourite foods found: %s", { 1, 12 }),
			ladder("photos", "camera", "Postcards: %s", { 1, 9 }),
		},
	},
	{
		id = "together",
		icon = "friends",
		text = "Together",
		ladders = {
			ladder("helps", "hand", "Friends helped: %s", { 1, 10, 50 }),
			ladder("great", "rocket", "Great Launches: %s", { 1, 5, 25 }),
			ladder("band", "music", "Songs with the band: %s", { 1, 10 }),
			ladder("stickers", "star", "Stickers left at friends: %s", { 1 }),
		},
	},
	{
		id = "sky",
		icon = "moon",
		text = "The stars",
		ladders = {
			ladder("births", "comet", "Pets among the stars: %s", { 1, 3, 9, 20 }),
			ladder("stars", "star", "Stars brought home: %s", { 1e4, 1e6, 1e9 }, "stars"),
			ladder("skies", "aurora", "Medals of the Deep Sky: %s", { 1, 4, 8 }),
		},
	},
}

local Medals = { List = List, ByStat = {} :: { [string]: Ladder }, Count = 0 }
for _, family in List do
	for _, row in family.ladders do
		Medals.ByStat[row.stat] = row
		Medals.Count += #row.steps
	end
end

-- What hangs on the wall as a picture, in this order: the first time of eight things.
Medals.FIRSTS = { "twins", "legends", "beats", "wishes", "great", "megas", "pages", "births" }

return Medals
