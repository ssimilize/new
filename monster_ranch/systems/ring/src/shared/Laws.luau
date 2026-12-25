--!strict
--[[
	Laws: what is different in a ring while a weather stands over it (design/wild/NUMBERS.md 21.2), and the same turned rules for the
	cups (CALENDAR.md 3). One table for both. A row is data; Rules and the server's Bout read it. What the law is at the bow it is to
	the end, whatever the sky does meanwhile. A fight of the story has none.

		Laws.ByCoat.golden -> row          for a weather            Laws.ByCup[9] -> row          for the turned rule of a cup
		Laws.ById[row.id] -> row           what the state of a fight names: a weather by its coat, a rule only cups have by its own name

	hidden  the bodies are seen at the clash and not before
	load    beats until a power is ready
	light   lights for whoever is behind, as long as she is: fewer left, or more stars round the head
	lights  lights for everybody. Under the sky of a comet they are there already (clouds gives them), a cup adds them itself
	wins    [my body + 1][its body + 1] = 1, 0, -1: who beats whom, if not as always
	bodies  the only bodies there are, as bits (kitten 1, horse 2, house 4, hill 8)
	stuff   all are made of this
	again   what a stuff does the first time only, it does every time
	need    stars until one sits down
	uses    how often a power may be used; it loads anew every time
	alone   whoever comes in first is all of them: nobody hops in, and when it sits down it is over
	lent    each plays the team of the other one, for this fight
	purse   so many lights has each monster when it comes in. Every beat costs what its body costs, and they are gone
	duet    a power goes off only together with that of the next one of the team who has one left, also from the bench
	both    a tie counts for both, and nobody is asked for a tap
	keeps   whoever is hit is that body in the next beat, too
	brain   who plays well under it, for whoever names one for the rivals of a cup; nil: "even", the solver's own mix. Where the best
	        answers are others it has a table for that law (Answers.laws, from design/wild/solver/laws.py)
	glass   the last body stands beside her for a beat, made of glass, and hits what it beats
]]

export type Law = {
	id: string,
	coat: string?,
	cup: number?,
	hidden: boolean?,
	load: number?,
	light: number?,
	lights: number?,
	both: boolean?,
	keeps: boolean?,
	glass: boolean?,
	wins: { { number } }?,
	bodies: number?,
	stuff: string?,
	again: boolean?,
	need: number?,
	uses: number?,
	alone: boolean?,
	lent: boolean?,
	purse: number?,
	duet: boolean?,
	brain: string?,
}

-- Everything the other way round: the smaller one wins, only the kitten is sat on by house and hill.
local TURNED = {
	{ 0, 1, -1, -1 },
	{ -1, 0, 1, 1 },
	{ 1, -1, 0, 1 },
	{ 1, -1, -1, 0 },
}
-- No horse, so somebody else has to catch the kitten: the house does. It tickles the hill as always, the hill flattens the house.
local CAUGHT = {
	{ 0, 1, -1, 1 },
	{ -1, 0, -1, -1 },
	{ 1, 1, 0, -1 },
	{ -1, 1, 1, 0 },
}

local List: { any } = {
	{ coat = "golden", cup = 10, light = 1 },
	{ coat = "shadow", cup = 7, hidden = true },
	{ coat = "thunder", load = 1 },
	{ coat = "comet", lights = 2 },
	{ coat = "candy", cup = 9, both = true },
	{ coat = "frost", cup = 4, keeps = true },
	{ coat = "prism", glass = true },
	-- Only in cups. In the first two everybody has the lights for a hill: with three bodies the turned circle is the same game, and
	-- without horse and hill there is no game at all (solver/laws.py).
	{ id = "small", cup = 1, wins = TURNED, lights = 5 },
	{ id = "horseless", cup = 2, wins = CAUGHT, bodies = 13, lights = 5 },
	{ id = "alone", cup = 6, alone = true, need = 5, load = 2, uses = 9 },
	{ id = "jellies", cup = 5, stuff = "jelly", again = true },
	{ id = "lent", cup = 8, lent = true },
	{ id = "duets", cup = 3, duet = true, load = 2, uses = 2 },
	{ id = "burn", cup = 11, purse = 8, lights = 5 },
	{ id = "pairs", cup = 12, glass = true, need = 5 }, -- two against two: what she was last fights beside her
}

local ById: { [string]: Law }, ByCoat: { [string]: Law }, ByCup: { [number]: Law } = {}, {}, {}
for _, law in List do
	law.id = law.id or law.coat
	ById[law.id] = law
	if law.coat then
		ByCoat[law.coat] = law
	end
	if law.cup then
		ByCup[law.cup] = law
	end
end

return { List = List :: { Law }, ById = ById, ByCoat = ByCoat, ByCup = ByCup }
