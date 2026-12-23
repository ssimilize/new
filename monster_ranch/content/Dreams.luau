--!strict
--[[
	Dreams: the costumes of the tower (design/DREAMS.md). Every day the sky dreams one of them: one of the first floors and
	the player's highest open floor wear its art, sky, song, interface and folk until midnight UTC. Only the look changes:
	metres, stars, eggs, and what a hazard does belong to the floor underneath, so a flight is the same with and without.

		Dreams.of(day) -> row?, place     what is dreamt on a day (ctx:Day(), unix time // 86400), and on which first floor
		Dreams.List                       those that are finished, in the order of their days
		Dreams.All                        every row, also what is still being built: known by id, never dreamt
		Dreams.On                         false: the tower wears nothing but its own nine worlds
	Which row stands at a place for a player: Laws.look(place, day, highest). On the client: ctx.World.Stack:Look(place).

	A row is one of content/Worlds without floor, star and hazard, and with:
	  craft   the world whose craft (dust, debris, sounds of breaking, interface pieces) it borrows
	  song    the world whose song plays, until core/client/Stage/Songs/<id>.luau is there
	  set     the hero set whose pieces hang in its parcels (design/HERO.md, section 9)
	  light   numbers for core/client/Stage/Looks
	  skin.tones   the interface: { top, bottom, side, rim, text } of each kind of sticker
	  ready   it has passed its eight pictures and may be dreamt
	The rest of a dream is its pack, systems/world_<id>, and its painter, core/client/Stage/Sky/Painters/<id>.luau. Without
	the pack the floor simply wears its own art. An id is letters only.
]]

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

export type Dream = {
	id: string,
	name: string,
	craft: string,
	song: string,
	set: string,
	ready: boolean,
	sky: { top: Color3, horizon: Color3, haze: Color3, sun: Color3, night: number },
	colours: { base: Color3, second: Color3, third: Color3, accent: Color3, ink: Color3 },
	skin: { paper: Color3, main: Color3, text: Color3, tones: { [string]: { number } } },
	light: { [string]: any },
}

local Dreams = {
	On = true,
	-- Not the first floor: that is the meadow all ranches stand on, and a dream has no ground for them.
	FLOORS = { 2, 3 },
}

local All: { Dream } = {
	{
		id = "shrine",
		name = "Blossom Shrine",
		craft = "toon",
		song = "painted",
		set = "storm",
		ready = false,
		sky = {
			top = rgb(0x1B3F8F),
			horizon = rgb(0xFF9DB8),
			haze = rgb(0xB58AD6),
			sun = rgb(0xFFE3C2),
			night = 0.35,
		},
		colours = {
			base = rgb(0xE8392B), -- lacquer of the gates
			second = rgb(0xFF9EC4), -- blossom
			third = rgb(0xFFF1DC), -- paper
			accent = rgb(0xFFC23D), -- lantern light and gold
			ink = rgb(0x2A1638),
		},
		skin = {
			paper = rgb(0xFFF6E8),
			main = rgb(0xE8392B),
			text = rgb(0x3A1730),
			tones = {
				paper = { 0xFFF9EE, 0xFFE6DC, 0xB6243A, 0x3A1730, 0x3A1730 },
				card = { 0xFFFFFF, 0xFFEFE8, 0xF0C2BE, 0x3A1730, 0x3A1730 },
				main = { 0xFF5B45, 0xE12F2A, 0x97152A, 0x3A1730, 0xFFFFFF },
				soft = { 0xFFB4D2, 0xFF86B4, 0xC24C82, 0x3A1730, 0x3A1730 },
				well = { 0xF2CFC8, 0xFBE2D8, 0x3A1730, 0x3A1730, 0x3A1730 },
				dark = { 0xFFF9EE, 0xFFDFD8, 0x3A1730, 0x3A1730, 0x3A1730 },
			},
		},
		-- Almost no air between, or the blue of the evening drowns in it; warm shade, or red lacquer turns to wood.
		light = {
			clock = 15.6,
			latitude = 28,
			bright = 2.3,
			exposure = 0.02,
			contrast = 0.12,
			colour = 0.16,
			shade = rgb(0xEFC0C0),
			shift = rgb(0xFFD0A8),
			dense = 0.07,
			offset = 0,
			clear = 320,
			bloom = 0.8,
			bloomSize = 30,
			bloomFrom = 1.15,
			stars = 0.35,
			sunGlow = 0.6,
		},
	},
}

local List: { Dream } = {}
for _, row in All do
	if row.ready then
		table.insert(List, row)
	end
end
Dreams.All, Dreams.List = All, List

-- In turn, so that no dream comes twice in a row and all come equally often; the floor changes from round to round too.
function Dreams.of(day: number?): (Dream?, number)
	local count = #Dreams.List
	if not Dreams.On or not day or count == 0 then
		return nil, 0
	end
	local round, turn = day // count, day % count
	return Dreams.List[turn + 1], Dreams.FLOORS[(turn + round) % #Dreams.FLOORS + 1]
end

return Dreams
