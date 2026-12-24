--!strict
--[[
	Laws: what is different in a ring while a weather stands over it (design/wild/NUMBERS.md 21.2), and the same turned rules for the
	cups (CALENDAR.md 3). One table for both. A row is data; Rules and the server's Bout read it. What the law is at the bow it is to
	the end, whatever the sky does meanwhile. A fight of the story has none.

		Laws.ByCoat.golden -> row          for a weather            Laws.ByCup[9] -> row          for the turned rule of a cup

	hidden  the bodies are seen at the clash and not before
	load    beats until a power is ready
	light   lights for whoever is behind, as long as she is: fewer left, or more stars round the head
	lights  lights for everybody. Under the sky of a comet they are there already (clouds gives them), a cup adds them itself
	both    a tie counts for both, and nobody is asked for a tap
	keeps   whoever is hit is that body in the next beat, too
	brain   who plays well under it, for whoever names one for the rivals of a cup; nil: "even", the solver's own mix, which is right for all that are built
	glass   the last body stands beside her for a beat, made of glass, and hits what it beats
]]

export type Law = {
	coat: string,
	cup: number?,
	hidden: boolean?,
	load: number?,
	light: number?,
	lights: number?,
	both: boolean?,
	keeps: boolean?,
	glass: boolean?,
	brain: string?,
}

local List: { Law } = {
	{ coat = "golden", cup = 10, light = 1 },
	{ coat = "shadow", cup = 7, hidden = true },
	{ coat = "thunder", load = 1 },
	{ coat = "comet", lights = 2 },
	{ coat = "candy", cup = 9, both = true },
	{ coat = "frost", keeps = true },
	{ coat = "prism", glass = true },
}

local ByCoat: { [string]: Law }, ByCup: { [number]: Law } = {}, {}
for _, law in List do
	ByCoat[law.coat] = law
	if law.cup then
		ByCup[law.cup] = law
	end
end

return { List = List, ByCoat = ByCoat, ByCup = ByCup }
