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
		act = "Hold it right and give its Big back",
	},
	{
		id = "cub",
		system = "hills",
		sign = "A Hill has shrunk to a kitten",
		act = "Help while the server wakes a Hill",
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
		act = "Hatch their egg: the land decides its stuff",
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
		system = "home",
		sign = "A chord of your band lacks a note",
		act = "Let it join in",
	},
	{
		id = "shadow",
		system = "wild",
		sign = "A shadow at sunset without an owner",
		act = "Give it somebody to belong to",
	},
	{
		id = "braggart",
		system = "ring",
		sign = "A kitten with a sash stamps on a molehill",
		act = "Lose three beats to it, nicely",
	},
	{
		id = "carriedOff",
		system = "tasks",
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
		act = "Take its Big out and it stands there",
	},
	{
		id = "extraLamp",
		system = "home",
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
		system = "folk",
		sign = "Somebody wears your clothes",
		act = "Find out who is one too many",
	},
	{
		id = "onYourBack",
		system = "wild",
		sign = "Others laugh behind your back",
		act = "Ask a friend what sits there",
	},
	{
		id = "puddle",
		system = "wild",
		sign = "A puddle of Big in the evening",
		act = "Leave it overnight: somebody drank it",
	},
	{
		id = "dreamer",
		system = "dreams",
		sign = "Somebody lies at your feet in the morning",
		act = "Meet it in a dream and wake up kindly",
	},
	{
		id = "exchange",
		system = "friends",
		sign = "Two monsters swap homes for a day",
		act = "Lend one; the guest may ask to stay",
	},
	{
		id = "twinEgg",
		system = "nests",
		sign = "An egg too heavy for one",
		act = "Carry it together",
	},
	{
		id = "lostBaby",
		system = "wild",
		sign = "A baby runs after your hill",
		act = "Be its mother until you find her",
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
		system = "story",
		sign = "A footprint full of rain",
		act = "Come back tomorrow",
	},
	{
		id = "photo",
		system = "story",
		sign = "A stranger in your photo",
		act = "Go back to where you took it",
	},
	{
		id = "yawn",
		system = "wild",
		sign = "One that never sleeps",
		act = "Pass a yawn along until it reaches it",
	},
	{
		id = "starChild",
		system = "friends",
		sign = "An old giant of yours looks at the stars",
		act = "Let it go, and wait",
	},
}

local ById: { [string]: Way } = {}
for _, row in List do
	ById[row.id] = row
end

return { List = List, ById = ById, FIRST = "mama" } -- FIRST: Big Mama, who was there from the start
