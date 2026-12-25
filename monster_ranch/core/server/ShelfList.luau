--[[
	ShelfList: what a player is not sent at joining, but when something of it is first wanted (packages/Shelf). Read when a place is
	built (scripts/shelves, which leaves out what anything at the start still requires); the server takes the result away (Shelves).

	List   at      a folder: "Systems.HeroFx.Build", "~Core..." for the scripts of a player; * = any letters of one name.
	               Every module in it goes on a shelf by itself; whole = true: also every folder in it, as one;
	               folders = true: the modules of every folder in it, but not of those in `stay`
	       stay    names (or "all") that are sent all the same, whatever another row says: what a newcomer sees in the first minutes
	       server  the server uses these too: it reads them before it takes them away
	       index   a table of all of them, "slot/name": what is not in it stays
	Doors  files that get what is on a shelf through Shelf and so may ask for a name that is only known in the game
]]

local STUDIO = "Systems.HeroStudio.Index"

-- The monsters of the three lands of the first release; staticat also lends her bones (Critters.Here).
local FIRST = {
	"staticat",
	"budling",
	"inklet",
	"cometkit",
	"bubblin",
	"jellow",
	"tempestray",
	"gulperling",
	"mochibun",
	"pengling",
	"drizzlet",
	"tinselkit",
	-- What walks in the wild and lies in the first nests on the first evening.
	"mossbun",
	"boolet",
	"cindlet",
}

return {
	List = {
		-- The painters of skies: those of the three lands of the first release and of the night are there from the start.
		{ at = "~Core.Stage.Sky.Painters", stay = { "toon", "plush", "jelly", "night" } },
		-- The other monsters: how their bodies are put together, how they move, and where one sits on them.
		{ at = "Content.pets", folders = true, stay = FIRST },
		{ at = "~Core.Critters.Kit.lines", folders = true, stay = FIRST },
		{ at = "~Core.Hero.Fur", stay = FIRST },
		{ at = "~Core.Critters.Kit" }, -- what only one of those lines requires (Toad)
		-- The wardrobe: 650 pieces, of which one wears eight; a newcomer's own four stay. What pieces are sewn with comes with the first that needs it.
		{ at = "Systems.Hero*.Wear.hair", index = STUDIO, stay = { "straightcut" } },
		{ at = "Systems.Hero*.Wear.top", index = STUDIO, stay = { "matchshirt" } },
		{ at = "Systems.Hero*.Wear.bottom", index = STUDIO, stay = { "rolledup" } },
		{ at = "Systems.Hero*.Wear.shoes", index = STUDIO, stay = { "rubberfeet" } },
		{ at = "Systems.Hero*.Wear.*", index = STUDIO },
		{ at = "Systems.Hero*.Build" },
		{ at = "Systems.Hero*.Live" },
		{ at = "Systems.HeroWear.Patterns" },
		-- Things of lands that open later, and the furniture: the server bakes them and sends what it baked; a phone reads a recipe only for
		-- the plain shape that stands there until then, and for a thing made of another stuff.
		{ at = "Systems.World*.Kit", server = true },
		{ at = "Systems.World*", server = true, stay = { "Contract", "Text", "Config" } }, -- those three are looked for by name
		{ at = "Systems.Worlds", stay = "all" }, -- the lands together, not one of them; its kit looks for theirs by name
		{ at = "Systems.Worlds.Kit", stay = "all" },
		{ at = "Systems.WorldToon.Kit", stay = "all" },
		{ at = "Systems.WorldPlush.Kit", stay = "all" },
		{ at = "Systems.WorldJelly.Kit", stay = "all" },
		{ at = "Systems.Decor.Works", server = true, stay = { "toon", "plush", "jelly" } },
		{ at = "Systems.Toys.Works", server = true, stay = { "toon", "plush", "jelly" } },
	} :: { any },
	Doors = {
		["core/client/Stage/Sky/init.luau"] = true,
		["core/client/Hero/Make.luau"] = true,
		["core/client/Hero/Fur/init.luau"] = true, -- these three ask Critters.Here first
		["core/client/Critters/Shapes.luau"] = true,
		["core/client/Critters/Kit/Lines.luau"] = true,
		["packages/Craft/Recipes.luau"] = true,
		["systems/decor/src/shared/Kit/index.luau"] = true,
		["systems/toys/src/shared/Kit/index.luau"] = true,
	} :: { [string]: boolean },
}
