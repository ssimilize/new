--!strict
--[[
	Skies: what a cloud can be soaked in (design/wild/CLOUDS.md). A new weather is a row here and needs no code.

	  coat    what it rains (content/Coats)
	  how     water  she stands in water with it              light  she stands still and holds it up, within `hours`
	          hill   on the back of a sleeping Hill           smoke  in the smoke of a camp        bloom  in a field of blossoms
	          hit    a white one is batted into a white one   taps   kept in the air, within `hours`: three taps
	          mix    a full one is batted into another full one
	  hours   { { from, to } } of the 24 of the land, to > from; none: always
	  dye     bottom, middle, top: so the colour stands in it when it is full
	  says    the last page of the book, once she has made it
	  law     what is different for everybody in the land as long as it lasts (design/wild/NUMBERS.md 21.2), for the same page. nil: nobody has built
	          it yet, it only paints. Whoever builds one writes it here, and calls Clouds:Use(player, coat) each time it was good for something

	Of several that fit at the same time the first in this list counts.
]]

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

export type Sky = {
	coat: string,
	how: string,
	hours: { { number } }?,
	dye: { Color3 },
	says: string,
	law: string?,
}

local List: { Sky } = {
	{
		coat = "frost",
		how = "hill",
		dye = { rgb(0x8FD8FF), rgb(0xBFEBFF), rgb(0xF2FCFF) },
		says = "Up on a sleeping Hill it is cold",
		law = "Water carries everybody but a hill",
	},
	{
		coat = "ember",
		how = "smoke",
		dye = { rgb(0xFF5A2E), rgb(0xE8743C), rgb(0x8A5148) },
		says = "Held into the smoke of a camp",
		law = "Jump at a lamp: warm air carries kittens",
	},
	{
		coat = "candy",
		how = "bloom",
		dye = { rgb(0xFF7FC0), rgb(0xFF9FD0), rgb(0xA8FFDC) },
		says = "Rolled through a field of blossoms",
		law = "Every treat is a favorite treat",
	},
	{
		coat = "rainbow",
		how = "water",
		hours = { { 5, 19.8 } },
		dye = { rgb(0xFF6B8A), rgb(0xFFD84D), rgb(0x5CC8FF) },
		says = "Soaked in the lake by day",
		law = "Every water is a bath of another stuff",
	},
	{
		coat = "golden",
		how = "light",
		hours = { { 6, 8 }, { 17, 19 } },
		dye = { rgb(0xFFB020), rgb(0xFFC93C), rgb(0xFFE88A) },
		says = "Held up against the low sun",
		law = "Crumbs as big as apples, three for one",
	},
	{
		coat = "shadow",
		how = "light",
		hours = { { 11, 13 } },
		dye = { rgb(0x2B2340), rgb(0x4A3B72), rgb(0x8F63D8) },
		says = "Held up against the sun at noon",
		law = "Whoever wakes at night is out",
	},
	{
		coat = "aurora",
		how = "light",
		hours = { { 22, 24 }, { 0, 2 } },
		dye = { rgb(0x36D6A0), rgb(0x4FE8B5), rgb(0xB18CFF) },
		says = "Held up against the moon",
		law = "Everybody jumps twice as high",
	},
	{
		coat = "thunder",
		how = "hit",
		dye = { rgb(0x3E3A78), rgb(0x5B55A6), rgb(0x8A7BE8) },
		says = "Bump two white clouds",
		law = "Every trick is one size larger",
	},
	{
		coat = "comet",
		how = "taps",
		hours = { { 20, 24 }, { 0, 5 } },
		dye = { rgb(0xFFB347), rgb(0x3D5BFF), rgb(0x2636B0) },
		says = "Tap it up 3 times at night",
		law = "The sky lends everybody two lights",
	},
	{
		coat = "prism",
		how = "mix",
		dye = { rgb(0xC49BFF), rgb(0x9FF5FF), rgb(0xFFF3A8) },
		says = "Bump two weathers together",
		law = "The body you leave stays, made of glass",
	},
}

local ByCoat: { [string]: Sky } = {}
for _, sky in List do
	ByCoat[sky.coat] = sky
end

return {
	List = List,
	ByCoat = ByCoat,
	-- One field of blossoms in each land, from its middle: x, z, how far it reaches. land paints and plants it (Ground.Field, Rows).
	BLOOMS = {
		toon = { x = 432, z = 285, r = 70 },
		plush = { x = 20, z = 180, r = 70 },
		jelly = { x = -280, z = -320, r = 70 },
	} :: { [string]: { x: number, z: number, r: number } },
	-- What the Hills of a land wring out after their gong, one after the other (the third first evening: gold).
	HILLS = {
		toon = { "golden", "thunder", "rainbow" },
		plush = { "frost", "shadow", "aurora" },
		jelly = { "candy", "comet", "ember" },
	} :: { [string]: { string } },
}
