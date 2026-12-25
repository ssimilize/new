--!strict
--[[
	Ways: the thirty ways to a new friend (DESIGN.md 5). None costs money, none is a gamble. The id is what
	Friends:Join(player, { way = id }) gets. The system named here owns the way: it makes the sign appear and decides when it is done.

	  sign   what a player sees first        act   what to do, for the book
]]

export type Way = { id: string, system: string, sign: string, act: string }

local List: { Way } = {
	{
		id = "giveBack",
		system = "hold",
		sign = "It sits in your hands after a fight",
		act = "Hold it right and give its lights back",
	},
	{
		id = "cub",
		system = "hills",
		sign = "A Hill has shrunk to a kitten",
		act = "Help wake up a Hill",
	},
	{
		id = "visitor",
		system = "home",
		sign = "Somebody stands at the gate and looks",
		act = "Build what it likes; the third time it stays",
	},
	{
		id = "nest",
		system = "nests",
		sign = "Two friends sleep side by side",
		act = "Hatch their egg. The land colors it in.",
	},
	{
		id = "lostEgg",
		system = "nests",
		sign = "An egg hops after you",
		act = "Sit on it in the right size",
	},
	{
		id = "stowaway",
		system = "stowaway",
		sign = "Your giant scratches itself",
		act = "Bath day: look through its fur",
	},
	{
		id = "hiccups",
		system = "jelly",
		sign = "It hiccups and cannot stop",
		act = "Grow big behind it",
	},
	{
		id = "missingNote",
		system = "chords",
		sign = "A chord of your band lacks a note",
		act = "Let it join in",
	},
	{
		id = "shadow",
		system = "odd",
		sign = "A shadow at sunset without an owner",
		act = "Give it somebody to belong to",
	},
	{
		id = "braggart",
		system = "chords",
		sign = "A kitten with a sash stamps on a molehill",
		act = "Let it win three times",
	},
	{
		id = "carriedOff",
		system = "plush",
		sign = "It picks you up as its pet",
		act = "Play along until it sleeps",
	},
	{
		id = "plank",
		system = "tasks",
		sign = "It sits on the other end of a plank",
		act = "Balance until it slides over",
	},
	{
		id = "breathingHouse",
		system = "tasks",
		sign = "A house that breathes",
		act = "Take its lights out and it stands there",
	},
	{
		id = "extraLamp",
		system = "odd",
		sign = "One lamp too many at home",
		act = "Find the one you did not build",
	},
	{
		id = "hatThief",
		system = "tasks",
		sign = "Your hat is gone",
		act = "Follow it into its den, as a kitten",
	},
	{
		id = "extraPlayer",
		system = "odd",
		sign = "Somebody wears your clothes",
		act = "Find the fake one",
	},
	{
		id = "onYourBack",
		system = "odd",
		sign = "Others laugh behind your back",
		act = "Ask a friend what sits there",
	},
	{
		id = "puddle",
		system = "wild",
		sign = "A puddle of light in the evening",
		act = "Leave it overnight: somebody drank it",
	},
	{
		id = "dreamer",
		system = "dreams",
		sign = "Somebody lies at your feet in the morning",
		act = "Meet it in a dream; wake it gently",
	},
	{
		id = "exchange",
		system = "chords",
		sign = "Two monsters swap homes for a day",
		act = "Lend one; the guest may ask to stay",
	},
	{
		id = "twinEgg",
		system = "chords",
		sign = "An egg too heavy for one",
		act = "Carry it together",
	},
	{
		id = "lostBaby",
		system = "wild",
		sign = "A baby runs after your hill",
		act = "Look after it until you find its mom",
	},
	{
		id = "herd",
		system = "tasks",
		sign = "A herd stands at the water",
		act = "Lead it across as a bridge",
	},
	{
		id = "freed",
		system = "folk",
		sign = "A Muchling carries a bag that moves",
		act = "Beat him and open it",
	},
	{
		id = "cork",
		system = "tasks",
		sign = "A giant is stuck in a burrow",
		act = "Pull it out; look who sat behind it",
	},
	{
		id = "race",
		system = "tasks",
		sign = "It scrapes its foot and looks at you",
		act = "Be faster",
	},
	{
		id = "footprint",
		system = "tasks",
		sign = "A footprint full of rain",
		act = "Come back tomorrow",
	},
	{
		id = "photo",
		system = "odd",
		sign = "A stranger in your photo",
		act = "Go back to where you took it",
	},
	{
		id = "yawn",
		system = "chords",
		sign = "One that never sleeps",
		act = "Pass a yawn along until it reaches it",
	},
	{
		id = "earedCloud",
		system = "chords",
		sign = "A cloud with two ears",
		act = "Wring it out and see who was asleep inside",
	},
}

local ById: { [string]: Way } = {}
for _, row in List do
	ById[row.id] = row
end

return { List = List, ById = ById, FIRST = "mama" } -- FIRST: Big Mama, who was there from the start
