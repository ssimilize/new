--[[
	Pulse: what the game tells Roblox's analytics about where players stop. systems/pulse reads this and nothing else decides.
	It only listens: a topic that nobody publishes is silence, never an error (pulse.spec holds every row to a publisher).

	  On        false = not one call leaves the server. In Studio it is always off.
	  Purse     calls of AnalyticsService in any 60 seconds: base + perPlayer for each player here. Roblox allows 120 + 20 * CCU
	            for everything of the server, this takes half. reserve = the last so many calls are only for rank <= urgent.
	            most = what may wait; beyond that the least important goes first. every = seconds between two flushes.
	  Events    rank: 1 is dropped last. wait: seconds in which equal ones are gathered into one call with their sum as value.
	  Funnel    the first evening, in the order in which the code of story, ring and hold brings it. Once per player, ever.
	            when = { key = value } of the payload.
	  Rows      topic -> what she is doing (doing), and an event with up to three fields.
	            A field: "=word" itself, "@land" the payload's land or where she is, "#size" the payload's size by name,
	            anything else a key of the payload. Only words of letters pass; no user, owner, name, key or text is ever read.
	            money = "source": the payload's n stars, from why.

	Fields have few values: Roblox keeps 8 000 combinations of the three fields and calls the rest "Other".
]]

local function step(id: string, topic: string, when: { [string]: any }?)
	return { id = id, topic = topic, when = when }
end

local function story(id: string, name: string)
	return step(id, "Story.Step", { step = name })
end

local Rows = {}

local function row(
	topic: string,
	doing: string?,
	event: string?,
	fields: { string }?,
	when: { [string]: any }?
)
	table.insert(Rows, { topic = topic, doing = doing, event = event, fields = fields, when = when })
end

-- What is used, per land: Play { group, which, land }.
local function play(topic: string, doing: string, which: string, when: { [string]: any }?)
	row(topic, doing, "Play", { "=" .. doing, which, "@land" }, when)
end

play("Mount.Crossed", "ride", "=crossed")
play("Big.Sized", "ride", "#size")
play("Leap.Leapt", "ride", "=leap")
play("Walk.Lay", "ride", "=giantwalk")

row("Ring.Began", "fight")
play("Ring.Over", "fight", "won")
play("Hold.Held", "hold", "=held")
play("Hold.Given", "hold", "=given")

-- Every way of getting a monster: Friend { way, land }.
row("Friends.Joined", "friend", "Friend", { "way", "@land" })
play("Odd.Found", "friend", "way")
play("Chords.Met", "friend", "way")
play("Stowaway.Found", "friend", "=stowaway")
play("Nests.Laid", "egg", "=laid")
play("Nests.Hatched", "egg", "=hatched")

play("Tasks.Done", "task", "kind")

play("Hills.Over", "hill", "=hill")
play("Hills.WonderSeen", "hill", "=wonder")
play("Dusk.Gone", "hill", "=dusk")

play("Home.Placed", "build", "=placed")
play("Home.Stepped", "build", "=step")
play("Work.Shown", "build", "=workshown")
play("Work.Fetched", "build", "=fetched")
play("Land.Stitched", "build", "=stitch")

play("Dreams.Began", "dream", "=dream")
play("Dreams.Woke", "dream", "=woke")
play("Night.Rang", "dream", "=night")
play("Night.Won", "dream", "=nightwon")
row("Night.Waved", "dream")

play("Folk.Beaten", "people", "kind")
play("Folk.Swapped", "people", "=swap")
play("Folk.Freed", "people", "=freed")
play("Folk.Cup", "people", "=cup")
play("Folk.Camp", "people", "=camp")
play("Village.Fitted", "people", "=fitted")
play("Work.Partied", "people", "=party")
play("Home.Greeted", "people", "=guest")
play("Home.Visited", "people", "=visit")
play("Big.Together", "people", "=together")
play("Mount.Nosed", "people", "=noses")

play("Powers.Cast", "toys", "power")
play("Powers.Met", "toys", "=meet")
play("Chain.Ran", "toys", "=chain")
play("Clouds.Made", "toys", "=weather")
play("Clouds.Soaked", "toys", "=rain")
play("Clouds.Pushed", "toys", "=cloud")
play("Land.Touched", "toys", "=golden")
play("Land.Woken", "toys", "=woken")
for topic, which in
	{
		Dents = "dents",
		Shot = "shot",
		Floated = "floated",
		Leant = "leant",
		Under = "underdog",
		Watched = "film",
		Climbed = "beanstalk",
	}
do
	play("Toon." .. topic, "toys", "=" .. which)
end
for topic, which in
	{
		Pulled = "cord",
		Sought = "seek",
		Lining = "lining",
		Carried = "carried",
		Sledged = "sledge",
		Tug = "tug",
		Kicked = "kick",
		Washed = "wash",
	}
do
	play("Plush." .. topic, "toys", "=" .. which)
end
play("Jelly.Cured", "toys", "=hiccups")
play("Jelly.Bubble", "toys", "=bubble")
play("HeroStudio.Changed", "toys", "=dress")

play("Story.Heart", "story", "=heart")
play("Story.Print", "story", "=print")
play("Caps.Woke", "story", "id")
row("Story.Step", "story")

play("Bag.Got", "gather", "=crumb", { why = "crumb" })

-- Where stars come from. Where they go has no topic yet: what is missing from her purse is told as one sink, "spent".
table.insert(Rows, { topic = "Bag.Got", money = "source", when = { kind = "star" } })

return {
	On = true,
	Purse = { base = 60, perPlayer = 10, reserve = 20, urgent = 2, most = 400, every = 5 },
	Minutes = { 1, 3, 5, 10, 20, 40, 60 }, -- "<1", "1-3" … "60+"
	Days = { 2, 3, 4, 5, 7, 14, 30 }, -- real days on which somebody has played
	Away = { 1, 6, 24, 72, 168 }, -- hours since the last visit
	Quiet = 60, -- seconds: whoever has done nothing for so long leaves as "quiet"
	Currency = "stars",
	Events = {
		Funnel = { rank = 1, wait = 0 }, -- the onboarding funnel
		Leave = { rank = 1, wait = 0 }, -- { minutes, doing, land and size }, value = minutes
		Stopped = { rank = 2, wait = 0 }, -- first day only: { first step still missing, minutes }
		Step = { rank = 2, wait = 0 }, -- { step }: the funnel fills skipped steps by itself, this does not
		Back = { rank = 3, wait = 0 }, -- { days, hours away }
		First = { rank = 3, wait = 0 }, -- on a later day: { doing, days }
		Friend = { rank = 3, wait = 0 },
		Play = { rank = 4, wait = 60 },
		Money = { rank = 5, wait = 60 },
	},
	Funnel = {
		step("arrive", "Kernel.PlayerReady"),
		story("ride", "mama"),
		story("size", "horse"),
		step("fight", "Ring.Began"),
		step("hold", "Hold.Held"),
		story("friend", "friend"),
		story("touch", "touch"),
		story("gap", "gap"),
		story("hole", "hole"),
		story("pocket", "pocket"),
		story("built", "place"),
		story("work", "work"),
		story("team", "team"),
		story("hill", "hill"),
		story("giant", "giant"),
		story("night", "eye"),
	},
	Rows = Rows,
}
