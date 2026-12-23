--[[
	SkyRules: the eight ways the Deep Sky bends the climb. Zone n has rule (n - 1) % 8 + 1, so a zone never
	changes its rule, and with nine art styles 72 zones pass before a pair repeats.
]]

export type Rule = { id: string, name: string, text: string }

local List: { Rule } = {
	{ id = "night", name = "Night Sky", text = "Dark. Only the lamp on your scarf shows the way." },
	{ id = "mirror", name = "Upside Down", text = "The world stands on its head, and left is right." },
	{ id = "thick", name = "Heavy Air", text = "You answer late, but the stars hang twice as close." },
	{ id = "storm", name = "Storm Season", text = "Pillars of lightning. Every way home has a storm cell." },
	{ id = "endless", name = "No Ceiling", text = "Rings push without a limit, until you miss the third." },
	{ id = "twins", name = "Twin Planks", text = "Two of you, one thumb. The other one is a mirror." },
	{ id = "planet", name = "Tiny Planet", text = "Fly out on the left and come back on the right." },
	{ id = "tide", name = "Tide", text = "Every six seconds the sky swings to one side." },
}

local ById: { [string]: Rule } = {}
for _, row in List do
	ById[row.id] = row
end

return {
	List = List,
	ById = ById,
	-- The rule of a Deep Sky zone (1, 2, 3, ...); nil for zone 0, the worlds.
	ofZone = function(zone: number): Rule?
		return if zone >= 1 then List[(zone - 1) % #List + 1] else nil
	end,
}
