--[[
	SkyRules: the eight ways the Deep Sky bends the climb. Zone n has rule (n - 1) % 8 + 1, so a zone never
	changes its rule, and with nine art styles 72 zones pass before a pair repeats.
	`tint` lies over everything that is built there (Stack); air and light of a rule: core/client/Stage/Looks.
]]

export type Rule = { id: string, name: string, text: string, tint: Color3 }

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local List: { Rule } = {
	{
		id = "night",
		name = "Night Sky",
		text = "Dark. Only the lamp on your scarf shows the way.",
		tint = rgb(0x8FA6FF),
	},
	{
		id = "mirror",
		name = "Upside Down",
		text = "The world stands on its head, and left is right.",
		tint = rgb(0xEBDCFF),
	},
	{
		id = "thick",
		name = "Heavy Air",
		text = "You answer late, but the stars hang twice as close.",
		tint = rgb(0xFFD27A),
	},
	{
		id = "storm",
		name = "Storm Season",
		text = "Pillars of lightning. Every way home has a storm cell.",
		tint = rgb(0xB9B2E0),
	},
	{
		id = "endless",
		name = "No Ceiling",
		text = "Rings push without a limit, until you miss the third.",
		tint = rgb(0xFFC4E6),
	},
	{
		id = "twins",
		name = "Twin Planks",
		text = "Two of you, one thumb. The other one is a mirror.",
		tint = rgb(0xFFE4DC),
	},
	{
		id = "planet",
		name = "Tiny Planet",
		text = "Fly out on the left and come back on the right.",
		tint = rgb(0xE8FFE6),
	},
	{
		id = "tide",
		name = "Tide",
		text = "Every six seconds the sky swings to one side.",
		tint = rgb(0xA6EFE4),
	},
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
