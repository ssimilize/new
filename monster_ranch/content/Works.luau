--!strict
--[[
	Works: the 48 things that are made at home (design/wild/home/WORK.md 2). A place makes one of four, and which one is decided by how
	large its worker is: a kitten one fine thing, a horse a set of three, a house one engine, a hill a place to live in or an event.

	  place   where it is made (Powers `work`)          size   0..3, of whoever makes it
	  tags    what for: W the ways and the world, M monsters, B building, R the ring, Y looks, O others
	  act     what it does on Suction Night: the twelve engines have the twelve families of acts, one each
	  uses    how often it can be used before it is gone; false = it stays
	  where   line (the washing line), yard, bag, plate (it stays where it was made), hill, sky, house, friend
	  when    1 the first evening, 2 the first week, 3 later: a work that is not `built` yet is never promised by a thought
]]

export type Work = {
	id: string,
	place: string,
	size: number,
	name: string,
	what: string,
	tags: { string },
	where: string,
	uses: number | false,
	act: string?,
	when: number,
}

local List: { Work } = {}
local ById: { [string]: Work } = {}
local At: { [string]: { [number]: Work } } = {}

local function place(id: string, rows: { any })
	At[id] = {}
	for index, row in rows do
		local work: Work = {
			id = row[1],
			place = id,
			size = index - 1,
			name = row[2],
			what = row[3],
			tags = string.split(row[4], " "),
			where = row[5],
			uses = row[6],
			when = row[7],
			act = row[8],
		}
		table.insert(List, work)
		ById[work.id] = work
		At[id][index - 1] = work
	end
end

place("garden", {
	{
		"flower",
		"Scent flower",
		"For ten minutes the shy ones of its colour come to you",
		"W M",
		"line",
		1,
		1,
	},
	{ "fruit", "Basket of fruit", "Always one that somebody you met lately loves", "M", "line", 3, 1 },
	{ "beanstalk", "Beanstalk", "Plant it and it shoots up to the roofs", "W", "bag", 1, 2, "leaf" },
	{ "pumpkin", "Pumpkin with a door", "A house to live in that glows at night", "B", "yard", false, 2 },
})
place("mill", {
	{ "pinwheel", "Pinwheel", "Turns by itself when something secret is near", "W", "line", 1, 1 },
	{ "leaves", "Gliding leaves", "Jump off anything and glide once", "W", "line", 3, 1 },
	{ "bellows", "Bellows", "Whoever jumps on it blows a cushion of air", "B", "yard", false, 2, "throw" },
	{ "balloon", "Balloon", "One flight from your roof to any land, with friends", "W O", "bag", 1, 2 },
})
place("oven", {
	{ "biscuit", "Lace biscuit", "Whoever eats it shows what it loves most", "M", "line", 1, 1 },
	{ "buns", "Tray of buns", "A herd walks after the smell", "W O", "line", 3, 1 },
	{
		"party",
		"Party cake",
		"Five minutes of dancing, and tomorrow's visitors come now",
		"O",
		"yard",
		1,
		1,
		"room",
	},
	{
		"cake",
		"Cake to live in",
		"A house with icing for a roof; a bite out of the wall grows back",
		"B",
		"yard",
		false,
		1,
	},
})
place("fetch", {
	{ "cap", "Egg cap", "The egg wears it, and its next wish counts twice", "M", "line", 1, 2 },
	{ "cart", "Cart", "Two friends ride along, or three things more come home", "W O", "line", 3, 2 },
	{ "hammock", "Great hammock", "Swings, throws and sleeps eight", "B", "yard", false, 2, "music" },
	{ "island", "Island on a rope", "More ground to build on, up in the air", "B", "yard", false, 2 },
})
place("press", {
	{ "medal", "Medal", "One picture of her album, on her chest for ever", "M O", "line", 1, 2 },
	{ "dominoes", "Dominoes", "Bricks for the row in the yard", "B", "line", 1, 2 },
	{ "spring", "Giant spring", "Straight up, higher than the roofs", "B W", "yard", false, 2, "bounce" },
	{ "bridge", "Bridge", "Lay it over any gap, and everybody walks on it for a day", "W O", "bag", 1, 2 },
})
place("dye", {
	{ "dye", "Pot of dye", "One colour for hair, scarf, saddle or coat", "Y M", "line", 1, 2 },
	{ "paint", "War paint", "She makes a face, and the other shows its next body early", "R", "line", 3, 2 },
	{
		"fountain",
		"Paint fountain",
		"Whoever runs through wears its colours and leaves a trail",
		"B O",
		"yard",
		false,
		2,
		"slide",
	},
	{ "hillcolour", "New colour for the hill", "Grass, trees and sky over your home", "B", "hill", 1, 2 },
})
place("tower", {
	{
		"shell",
		"Lullaby shell",
		"Hold it to a sleeper and choose what its dream wishes for",
		"W",
		"line",
		1,
		2,
	},
	{ "fanfares", "Fanfares", "This fight goes to your own song", "R", "line", 3, 2 },
	{
		"dinnerbell",
		"Great dinner bell",
		"Friends hear it everywhere, and the great wave comes",
		"O",
		"yard",
		1,
		2,
		"ring",
	},
	{ "horn", "Horn", "The next Hill wakes in front of your gate", "W O", "plate", 1, 2 },
})
place("collector", {
	{ "button", "Lost button", "Follow its thread to whoever has lost it", "W", "line", 1, 3 },
	{ "stardust", "Stardust", "Her power is ready on the first beat", "R", "line", 3, 3 },
	{ "net", "Hole in a net", "Everything loose around comes to you", "W", "bag", 1, 3, "spin" },
	{ "moon", "Moon of your own", "In your yard one jumps three times as high", "B O", "sky", false, 3 },
})
place("dynamo", {
	{ "glowworm", "Glow-worm", "One lamp more in a hole or a den", "W", "line", 1, 3 },
	{ "lamps", "String of lamps", "From roof to roof; visitors find the way along it", "B", "line", 1, 3 },
	{
		"thunder",
		"Thunder ball",
		"Roll it through the yard and every machine wakes",
		"B",
		"yard",
		1,
		3,
		"roll",
	},
	{ "wheel", "Big wheel", "Turns as long as somebody sits in it", "B O", "yard", false, 3 },
})
place("post", {
	{ "invitation", "Invitation", "Choose whose face shall come next as a visitor", "O", "line", 1, 3 },
	{ "parcels", "Parcels", "One treat and a picture for a friend; one comes back", "O", "line", 3, 3 },
	{
		"chest",
		"Flying chest",
		"Whistle, and it comes down and holds six things more",
		"W",
		"yard",
		false,
		3,
		"beast",
	},
	{ "camp", "Camp in the air", "One of your houses comes along on balloons", "W O", "house", 1, 3 },
})
place("copier", {
	{ "paper", "Paper you", "A second pair of eyes for others to look at", "W", "line", 1, 3 },
	{ "triple", "Three of a kind", "Lay one piece on it, and three more come out", "B", "line", 3, 3 },
	{ "mirror", "Mirror", "Your own team steps out of it", "R", "yard", false, 3, "light" },
	{ "globe", "Home in a glass ball", "Whoever touches it stands at your gate", "O", "friend", false, 3 },
})
place("rain", {
	{ "dew", "Dew drop", "What is not what it seems wobbles in it", "W", "line", 1, 3 },
	{ "cans", "Watering cans", "Fills a footprint pond, wakes a slow seed", "W", "line", 3, 3 },
	{
		"bathcloud",
		"Bath cloud",
		"Showers a giant; who hides in the fur comes out",
		"M",
		"yard",
		1,
		3,
		"wet",
	},
	{ "weather", "Weather on a string", "Rain where you like, and then a rainbow", "W O", "bag", 1, 3 },
})

return { List = List, ById = ById, At = At }
