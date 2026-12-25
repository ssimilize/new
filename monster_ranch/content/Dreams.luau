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
		ready = true,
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
			shade = rgb(0xFFDCD4),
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
	{
		id = "kaiju",
		name = "Kaiju Bay",
		craft = "toon",
		song = "foil",
		set = "storm",
		ready = true,
		sky = {
			top = rgb(0x0A3560),
			horizon = rgb(0xFF8A3C),
			haze = rgb(0xE9A070),
			sun = rgb(0xFFE3A0),
			night = 0.3,
		},
		colours = {
			base = rgb(0x18A7A6), -- the sea
			second = rgb(0xFF6A2E), -- the sky on fire, and every siren
			third = rgb(0xFFF1D0), -- walls
			accent = rgb(0xFFC93A), -- windows, lamps, searchlights
			ink = rgb(0x0C2238),
		},
		skin = {
			paper = rgb(0xFFF4D8),
			main = rgb(0xFF6A2E),
			text = rgb(0x12304A),
			tones = {
				paper = { 0xFFF8E4, 0xFFE9BC, 0x0F6C8C, 0x0C2238, 0x12304A },
				card = { 0xFFFFFF, 0xFFF3D6, 0xD9B98A, 0x0C2238, 0x12304A },
				main = { 0xFF8E4A, 0xF85A24, 0xA8301C, 0x0C2238, 0xFFFFFF },
				soft = { 0x5FDCD2, 0x22B2B4, 0x0F6C8C, 0x0C2238, 0x0C2238 },
				well = { 0xE8D3A6, 0xF6E6C2, 0x0C2238, 0x0C2238, 0x12304A },
				dark = { 0xFFF8E4, 0xFFE9BC, 0x0C2238, 0x0C2238, 0x12304A },
			},
		},
		-- The sun stands low and golden; what lies in shade is lit by the sea.
		light = {
			clock = 16.2,
			latitude = 24,
			bright = 2.4,
			exposure = 0,
			contrast = 0.12,
			colour = 0.16,
			shade = rgb(0xD8ECEC),
			shift = rgb(0xFFD79A),
			dense = 0.06,
			offset = 0,
			clear = 340,
			bloom = 0.7,
			bloomSize = 28,
			bloomFrom = 1.2,
			stars = 0.3,
			sunGlow = 0.6,
		},
	},
	{
		id = "neon",
		name = "Neon Stage",
		craft = "foil",
		song = "foil",
		set = "choir",
		ready = true,
		sky = {
			top = rgb(0x07061F),
			horizon = rgb(0xB01E9C),
			haze = rgb(0x2A1470),
			sun = rgb(0xE8D8FF),
			night = 1,
		},
		colours = {
			base = rgb(0xFF2E9A), -- the pink of the show
			second = rgb(0x25E7FF), -- its answer
			third = rgb(0x8A5BFF), -- light in smoke
			accent = rgb(0xFFD84A), -- spotlights and gold
			ink = rgb(0x0B0826),
		},
		skin = {
			paper = rgb(0x1B1450),
			main = rgb(0xFF2E9A),
			text = rgb(0xFFFFFF),
			tones = {
				paper = { 0x2C2180, 0x1A1250, 0x25E7FF, 0x0B0826, 0xFFFFFF },
				card = { 0x3B2DA0, 0x2A1F78, 0x7A5BFF, 0x0B0826, 0xFFFFFF },
				main = { 0xFF6DBE, 0xFF2E9A, 0xA0106A, 0x0B0826, 0xFFFFFF },
				soft = { 0x6BF2FF, 0x25CFF0, 0x1078B0, 0x0B0826, 0x0B0826 },
				well = { 0x0D0932, 0x150E48, 0x0B0826, 0x0B0826, 0xFFFFFF },
				dark = { 0x2C2180, 0x1A1250, 0x0B0826, 0x0B0826, 0xFFFFFF },
			},
		},
		-- Night, and yet every body can be read: the light comes from the stage, cool from above and pink in the shade.
		light = {
			clock = 14.8,
			latitude = 30,
			bright = 1.5,
			exposure = 0,
			contrast = 0.14,
			colour = 0.18,
			mirror = 0.8,
			shade = rgb(0xDCD0FF),
			shift = rgb(0xC9C4FF),
			dense = 0.05,
			offset = 0,
			clear = 420,
			bloom = 0.45,
			bloomSize = 34,
			bloomFrom = 1.05,
			stars = 0.25,
			sunGlow = 0,
			sunSize = 0,
		},
	},
	{
		id = "comic",
		name = "Comic City",
		craft = "toon",
		song = "toon",
		set = "comet",
		ready = true,
		sky = {
			top = rgb(0x1577E0),
			horizon = rgb(0xFFE14A),
			haze = rgb(0xFFF3C4),
			sun = rgb(0xFFF6D8),
			night = 0,
		},
		colours = {
			base = rgb(0xFF3B3F), -- cape
			second = rgb(0x1BB4FF), -- sky in dots
			third = rgb(0xFFF8E6), -- the paper
			accent = rgb(0xFFD21F), -- every bang
			ink = rgb(0x15122E),
		},
		skin = {
			paper = rgb(0xFFFDF4),
			main = rgb(0xFF3B3F),
			text = rgb(0x15122E),
			tones = {
				paper = { 0xFFFFFF, 0xFFF6DA, 0x15122E, 0x15122E, 0x15122E },
				card = { 0xFFFFFF, 0xFFFFFF, 0x1BB4FF, 0x15122E, 0x15122E },
				main = { 0xFF6A5C, 0xFF3B3F, 0xA8142E, 0x15122E, 0xFFFFFF },
				soft = { 0xFFE665, 0xFFD21F, 0xD98A00, 0x15122E, 0x15122E },
				well = { 0xCDEBFB, 0xE4F6FF, 0x15122E, 0x15122E, 0x15122E },
				dark = { 0xFFFFFF, 0xFFF6DA, 0x15122E, 0x15122E, 0x15122E },
			},
		},
		-- Print: no air, no glow, colours as they come out of the tin.
		light = {
			clock = 13.4,
			latitude = 24,
			bright = 2.2,
			exposure = 0,
			contrast = 0.12,
			colour = 0.2,
			shade = rgb(0xE6EDFF),
			shift = rgb(0xFFF0CC),
			dense = 0.03,
			offset = 0,
			clear = 520,
			bloom = 0.25,
			bloomSize = 20,
			bloomFrom = 1.6,
			stars = 0,
			sunGlow = 0,
			sunSize = 0,
		},
	},
	{
		id = "temple",
		name = "Temple of the Winds",
		craft = "clay",
		song = "painted",
		set = "laurel",
		ready = true,
		sky = {
			top = rgb(0x1B63D6),
			horizon = rgb(0xFFDFA6),
			haze = rgb(0x8CC8F6),
			sun = rgb(0xFFF0C8),
			night = 0,
		},
		colours = {
			base = rgb(0xFFF7E8), -- marble
			second = rgb(0x3F8CF0), -- the sky, and sashes
			third = rgb(0x5FB04A), -- laurel
			accent = rgb(0xFFC22E), -- gold
			ink = rgb(0x2E2A5E),
		},
		skin = {
			paper = rgb(0xFFF9EC),
			main = rgb(0x2F7BE6),
			text = rgb(0x2E2A5E),
			tones = {
				paper = { 0xFFFFFF, 0xFFF3DC, 0xD9A72C, 0x2E2A5E, 0x2E2A5E },
				card = { 0xFFFFFF, 0xF4F1FF, 0xC3BFE6, 0x2E2A5E, 0x2E2A5E },
				main = { 0x5AA4FF, 0x2F7BE6, 0x1A4DA6, 0x2E2A5E, 0xFFFFFF },
				soft = { 0xFFE07A, 0xFFC22E, 0xC98A12, 0x2E2A5E, 0x2E2A5E },
				well = { 0xDCDDF6, 0xECEBFC, 0x2E2A5E, 0x2E2A5E, 0x2E2A5E },
				dark = { 0xFFFFFF, 0xFFEFD0, 0x2E2A5E, 0x2E2A5E, 0x2E2A5E },
			},
		},
		-- A clear morning. The shade is lavender, or white marble is lost on white clouds.
		light = {
			clock = 9.4,
			latitude = 32,
			bright = 1.8,
			exposure = 0,
			contrast = 0.1,
			colour = 0.14,
			shade = rgb(0xE2DFFF),
			shift = rgb(0xFFE6B8),
			dense = 0.08,
			offset = 0,
			clear = 420,
			bloom = 0.5,
			bloomSize = 30,
			bloomFrom = 1.2,
			stars = 0,
			sunGlow = 0.5,
		},
	},
	{
		id = "halls",
		name = "Lost Halls",
		craft = "plush",
		song = "moon",
		set = "lost",
		ready = true,
		sky = {
			top = rgb(0xFFD95A),
			horizon = rgb(0xFFF1B8),
			haze = rgb(0xFFE79A),
			sun = rgb(0xFFFBE6),
			night = 0,
		},
		colours = {
			base = rgb(0xFFDC5E), -- wallpaper
			second = rgb(0x2FC4BE), -- the pools
			third = rgb(0xFFF6DA), -- frames, tiles
			accent = rgb(0xF0437A), -- socks and swim rings
			ink = rgb(0x5A3420),
		},
		skin = {
			paper = rgb(0xFFFAE6),
			main = rgb(0xF0437A),
			text = rgb(0x5A3420),
			tones = {
				paper = { 0xFFFFFF, 0xFFF4CC, 0xE0A92E, 0x5A3420, 0x5A3420 },
				card = { 0xFFFFFF, 0xFFF8E2, 0xE8CD8A, 0x5A3420, 0x5A3420 },
				main = { 0xFF7AA2, 0xF0437A, 0xA81F50, 0x5A3420, 0xFFFFFF },
				soft = { 0x7FE6DE, 0x2FC4BE, 0x178580, 0x5A3420, 0x5A3420 },
				well = { 0xF6E2A6, 0xFFF1C8, 0x5A3420, 0x5A3420, 0x5A3420 },
				dark = { 0xFFFFFF, 0xFFEFC2, 0x5A3420, 0x5A3420, 0x5A3420 },
			},
		},
		-- Lamps in the ceiling: light from above, warm, everywhere the same. The shade stays warm, or yellow gets dirty.
		light = {
			clock = 12.6,
			latitude = 28,
			bright = 1.7,
			exposure = 0,
			contrast = 0.08,
			colour = 0.12,
			shade = rgb(0xFFE6C4),
			shift = rgb(0xFFEBB0),
			dense = 0.1,
			offset = 0,
			clear = 420,
			bloom = 0.4,
			bloomSize = 26,
			bloomFrom = 1.3,
			stars = 0,
			sunGlow = 0,
			sunSize = 0,
		},
	},
	{
		id = "castle",
		name = "Dragon Castles",
		craft = "clay",
		song = "painted",
		set = "dragonlord",
		ready = false,
		sky = {
			top = rgb(0x17124F),
			horizon = rgb(0xFF9A7E),
			haze = rgb(0x5A44B0),
			sun = rgb(0xFFF0C8), -- the moon
			night = 0.85,
		},
		colours = {
			base = rgb(0xA79AF0), -- stone in moonlight
			second = rgb(0xEE3D57), -- the dragon
			third = rgb(0x2FA8D8), -- roofs and banners
			accent = rgb(0xFFC23A), -- windows, crowns, fire
			ink = rgb(0x1E1448),
		},
		skin = {
			paper = rgb(0xFFF4DC),
			main = rgb(0xE8364F),
			text = rgb(0x2A1B5A),
			tones = {
				paper = { 0xFFFAEC, 0xFFEBC6, 0xC98A2A, 0x2A1B5A, 0x2A1B5A },
				card = { 0xFFFFFF, 0xF3EEFF, 0xB9ACE8, 0x2A1B5A, 0x2A1B5A },
				main = { 0xFF6A6E, 0xE8364F, 0x98194A, 0x2A1B5A, 0xFFFFFF },
				soft = { 0xFFD968, 0xFFC23A, 0xC4801A, 0x2A1B5A, 0x2A1B5A },
				well = { 0xDAD2F6, 0xECE7FD, 0x2A1B5A, 0x2A1B5A, 0x2A1B5A },
				dark = { 0xFFFAEC, 0xFFEBC6, 0x2A1B5A, 0x2A1B5A, 0x2A1B5A },
			},
		},
		-- A bright night: cool light of the moon from above, and violet instead of black in the shade.
		light = {
			clock = 14.4,
			latitude = 30,
			bright = 1.6,
			exposure = 0,
			contrast = 0.12,
			colour = 0.18,
			shade = rgb(0xD6CEFF),
			shift = rgb(0xE6DCFF),
			dense = 0.04,
			offset = 0,
			clear = 520,
			bloom = 0.45,
			bloomSize = 32,
			bloomFrom = 1.1,
			stars = 0.2,
			sunGlow = 0,
			sunSize = 0,
		},
	},
	{
		id = "toys",
		name = "Toy Room",
		craft = "clay",
		song = "painted",
		set = "windup",
		ready = false,
		sky = {
			top = rgb(0x12405C),
			horizon = rgb(0xFFC67A),
			haze = rgb(0x2C8794),
			sun = rgb(0xFFE7A8), -- the lamp
			night = 0.6,
		},
		colours = {
			base = rgb(0xEDB56C), -- wood
			second = rgb(0xE9463C), -- the red of every toy
			third = rgb(0x2AA79B),
			accent = rgb(0xFFCE3A),
			ink = rgb(0x1B2A4C),
		},
		skin = {
			paper = rgb(0xFFF3DA),
			main = rgb(0xE9463C),
			text = rgb(0x1F2D50),
			tones = {
				paper = { 0xFFFAEC, 0xFFEBC4, 0xC78A3A, 0x1F2D50, 0x1F2D50 },
				card = { 0xFFFFFF, 0xEAF7F2, 0x9CCFC4, 0x1F2D50, 0x1F2D50 },
				main = { 0xFF7A62, 0xE9463C, 0x9C1F3A, 0x1F2D50, 0xFFFFFF },
				soft = { 0xFFDD66, 0xFFCE3A, 0xC4861A, 0x1F2D50, 0x1F2D50 },
				well = { 0xCDE9E2, 0xE4F5F0, 0x1F2D50, 0x1F2D50, 0x1F2D50 },
				dark = { 0xFFFAEC, 0xFFEBC4, 0x1F2D50, 0x1F2D50, 0x1F2D50 },
			},
		},
		-- Evening in a child's room: a warm lamp from above, blue green instead of grey in the shade.
		light = {
			clock = 14.4,
			latitude = 30,
			bright = 1.7,
			exposure = 0,
			contrast = 0.12,
			colour = 0.16,
			shade = rgb(0xD9E6EA),
			shift = rgb(0xFFEFD2),
			dense = 0.03,
			offset = 0,
			clear = 560,
			bloom = 0.35,
			bloomSize = 28,
			bloomFrom = 1.2,
			stars = 0,
			sunGlow = 0,
			sunSize = 0,
		},
	},
	{
		id = "sugar",
		name = "Sugar Kingdom",
		craft = "clay",
		song = "jelly",
		set = "gemqueen",
		ready = false,
		sky = {
			top = rgb(0x2FA98F), -- mint, with chips of chocolate
			horizon = rgb(0xFFE2C6),
			haze = rgb(0xA8E6CF),
			sun = rgb(0xFFF1C4),
			night = 0,
		},
		colours = {
			base = rgb(0xFFD36B), -- custard
			second = rgb(0x8A4524), -- chocolate and caramel
			third = rgb(0xFF8FB0), -- strawberry icing
			accent = rgb(0xE8303F), -- the cherry
			ink = rgb(0x4A2230),
		},
		skin = {
			paper = rgb(0xFFF6E6),
			main = rgb(0xF0587E),
			text = rgb(0x4A2230),
			tones = {
				paper = { 0xFFFFFF, 0xFFEFD6, 0xD79A5A, 0x4A2230, 0x4A2230 },
				card = { 0xFFFFFF, 0xEAF9F2, 0x9ED8C2, 0x4A2230, 0x4A2230 },
				main = { 0xFF86A4, 0xF0587E, 0xA82A58, 0x4A2230, 0xFFFFFF },
				soft = { 0xFFE28A, 0xFFD05A, 0xC98426, 0x4A2230, 0x4A2230 },
				well = { 0xF6DCC4, 0xFDEBDA, 0x4A2230, 0x4A2230, 0x4A2230 },
				dark = { 0xFFF6E6, 0xFFE8CC, 0x4A2230, 0x4A2230, 0x4A2230 },
			},
		},
		-- Morning in a pastry shop: soft light from above, mint in the shade.
		light = {
			clock = 10.2,
			latitude = 30,
			bright = 1.75,
			exposure = 0,
			contrast = 0.1,
			colour = 0.16,
			shade = rgb(0xDDF3EA),
			shift = rgb(0xFFEBD2),
			dense = 0.05,
			offset = 0,
			clear = 480,
			bloom = 0.4,
			bloomSize = 28,
			bloomFrom = 1.2,
			stars = 0,
			sunGlow = 0.3,
		},
	},
	{
		id = "mecha",
		name = "Robot Hangar",
		craft = "clay",
		song = "foil",
		set = "cometunit",
		ready = false,
		sky = {
			top = rgb(0x1E4FB4), -- the edge of space
			horizon = rgb(0xFFD9A4), -- the sun comes up behind the planet
			haze = rgb(0xFFB08A),
			sun = rgb(0xFFE7B8),
			night = 0.15,
		},
		colours = {
			base = rgb(0xF4F2EC), -- armour
			second = rgb(0x12879A), -- petrol
			third = rgb(0xFF6238), -- the comb
			accent = rgb(0xFFC02E), -- beak and warning stripes
			ink = rgb(0x1C2145),
		},
		skin = {
			paper = rgb(0xF4F2EC),
			main = rgb(0x12879A),
			text = rgb(0x1C2145),
			tones = {
				paper = { 0xFFFFFF, 0xEEF1F6, 0x8E9CC0, 0x1C2145, 0x1C2145 },
				card = { 0xFFFFFF, 0xDFE8F2, 0x7C8CB4, 0x1C2145, 0x1C2145 },
				main = { 0x22A8B8, 0x12879A, 0x0A4E66, 0x1C2145, 0xFFFFFF },
				soft = { 0xFFD560, 0xFFC02E, 0xC27A16, 0x1C2145, 0x1C2145 },
				well = { 0xD5DDEA, 0xE6ECF4, 0x1C2145, 0x1C2145, 0x1C2145 },
				dark = { 0xF4F2EC, 0xDFE8F2, 0x1C2145, 0x1C2145, 0x1C2145 },
			},
		},
		-- Sunrise in orbit: cool from above, orange from below.
		light = {
			clock = 13.4,
			latitude = 26,
			bright = 1.7,
			exposure = 0.02,
			contrast = 0.14,
			colour = 0.16,
			shade = rgb(0xD8E0FF),
			shift = rgb(0xFFE2C4),
			dense = 0.05,
			offset = 0,
			clear = 520,
			bloom = 0.5,
			bloomSize = 26,
			bloomFrom = 1.15,
			stars = 0.2,
			sunGlow = 0,
			sunSize = 0,
		},
	},
	{
		id = "pirate",
		name = "Pirate Sky",
		craft = "clay",
		song = "painted",
		set = "crosswind",
		ready = false,
		sky = {
			top = rgb(0xB8385E), -- a red evening, a sailor's delight
			horizon = rgb(0xFFD88C),
			haze = rgb(0xFF9A84),
			sun = rgb(0xFFE9A8),
			night = 0,
		},
		colours = {
			base = rgb(0x25B9B4), -- the kraken
			second = rgb(0x8A4A28), -- ships
			third = rgb(0xFFF2DA), -- canvas
			accent = rgb(0xFFC234), -- gold
			ink = rgb(0x35203F),
		},
		skin = {
			paper = rgb(0xFFF2DA),
			main = rgb(0x1E9A98),
			text = rgb(0x35203F),
			tones = {
				paper = { 0xFFFFFF, 0xFFF0D2, 0xC98A52, 0x35203F, 0x35203F },
				card = { 0xFFFAEE, 0xFFE4BC, 0xC07A48, 0x35203F, 0x35203F },
				main = { 0x35C4BE, 0x1E9A98, 0x125C6E, 0x35203F, 0xFFFFFF },
				soft = { 0xFFDA6A, 0xFFC234, 0xC47A1E, 0x35203F, 0x35203F },
				well = { 0xF2D4AC, 0xFBE4C4, 0x35203F, 0x35203F, 0x35203F },
				dark = { 0xFFF2DA, 0xFFE2B8, 0x35203F, 0x35203F, 0x35203F },
			},
		},
		-- The sun goes down behind the clouds: gold from the front left, violet in the shade.
		light = {
			clock = 13.6,
			latitude = 24,
			bright = 1.7,
			exposure = 0.02,
			contrast = 0.12,
			colour = 0.16,
			shade = rgb(0xF0CCE4),
			shift = rgb(0xFFDDAE),
			dense = 0.05,
			offset = 0,
			clear = 500,
			bloom = 0.45,
			bloomSize = 26,
			bloomFrom = 1.15,
			stars = 0,
			sunGlow = 0,
			sunSize = 0,
		},
	},
	{
		id = "pixel",
		name = "Pixel Land",
		craft = "clay",
		song = "foil",
		set = "streamcat",
		ready = false,
		sky = {
			top = rgb(0x2AA6F2), -- the blue of old games
			horizon = rgb(0xC8F6FF),
			haze = rgb(0x8FE0FA),
			sun = rgb(0xFFF6B0),
			night = 0,
		},
		colours = {
			base = rgb(0x4CC94A), -- grass
			second = rgb(0x7A3FC8), -- the boss
			third = rgb(0xFFFFFF),
			accent = rgb(0xFFCC1A), -- coins
			ink = rgb(0x1A1433),
		},
		skin = {
			paper = rgb(0xF4FBFF),
			main = rgb(0x7A3FC8),
			text = rgb(0x1A1433),
			tones = {
				paper = { 0xFFFFFF, 0xE8F6FF, 0x7AA6D8, 0x1A1433, 0x1A1433 },
				card = { 0xFFFFFF, 0xDCF6DA, 0x5AAE58, 0x1A1433, 0x1A1433 },
				main = { 0x9A5CEB, 0x7A3FC8, 0x45208A, 0x1A1433, 0xFFFFFF },
				soft = { 0xFFE05A, 0xFFCC1A, 0xC88400, 0x1A1433, 0x1A1433 },
				well = { 0xC4E4F6, 0xDDF2FC, 0x1A1433, 0x1A1433, 0x1A1433 },
				dark = { 0xF4FBFF, 0xD8EEFA, 0x1A1433, 0x1A1433, 0x1A1433 },
			},
		},
		-- Light without a time of day: a game knows only on and off.
		light = {
			clock = 11.6,
			latitude = 28,
			bright = 1.7,
			exposure = 0,
			contrast = 0.12,
			colour = 0.2,
			shade = rgb(0xDCEBFF),
			shift = rgb(0xFFF4E0),
			dense = 0.04,
			offset = 0,
			clear = 560,
			bloom = 0.3,
			bloomSize = 24,
			bloomFrom = 1.25,
			stars = 0,
			sunGlow = 0,
			sunSize = 0,
		},
	},
	{
		id = "meadow",
		name = "Block Meadow",
		craft = "clay",
		song = "toon",
		set = "stitches",
		ready = false,
		sky = {
			top = rgb(0x8A78E6), -- lilac, the first hour of the day
			horizon = rgb(0xFFF0B0),
			haze = rgb(0xF6D2E0),
			sun = rgb(0xFFE89A),
			night = 0,
		},
		colours = {
			base = rgb(0x86CF4E), -- grass
			second = rgb(0xB97A4A), -- earth
			third = rgb(0xFFF6E6), -- wool
			accent = rgb(0xFFC23A), -- wheat
			ink = rgb(0x3A2A56),
		},
		skin = {
			paper = rgb(0xFFF9EA),
			main = rgb(0x6DB83E),
			text = rgb(0x3A2A56),
			tones = {
				paper = { 0xFFFFFF, 0xFFF6E0, 0xD2B48C, 0x3A2A56, 0x3A2A56 },
				card = { 0xFFFFFF, 0xEFE6FF, 0xA894DC, 0x3A2A56, 0x3A2A56 },
				main = { 0x8AD456, 0x6DB83E, 0x3F7E24, 0x3A2A56, 0xFFFFFF },
				soft = { 0xFFDC7A, 0xFFC23A, 0xC8841A, 0x3A2A56, 0x3A2A56 },
				well = { 0xE6DCF6, 0xF4EEFC, 0x3A2A56, 0x3A2A56, 0x3A2A56 },
				dark = { 0xFFF9EA, 0xF2E8D2, 0x3A2A56, 0x3A2A56, 0x3A2A56 },
			},
		},
		-- A low yellow sun, lilac in the shade: every cube shows three sides.
		light = {
			clock = 8.6,
			latitude = 24,
			bright = 1.8,
			exposure = 0,
			contrast = 0.08,
			colour = 0.14,
			shade = rgb(0xCDBCF4),
			shift = rgb(0xFFF0D2),
			dense = 0.08,
			offset = 0,
			clear = 520,
			bloom = 0.35,
			bloomSize = 26,
			bloomFrom = 1.2,
			stars = 0,
			sunGlow = 0,
			sunSize = 0,
		},
	},
	{
		id = "academy",
		name = "Night-Owl School",
		craft = "clay",
		song = "painted",
		set = "moonwitch",
		ready = false,
		sky = {
			top = rgb(0x0A4A48), -- a green night
			horizon = rgb(0xD6F4A6),
			haze = rgb(0x5FC79A),
			sun = rgb(0xFFF2B4),
			night = 0.6,
		},
		colours = {
			base = rgb(0x2E9C78), -- moss
			second = rgb(0x7A4FC0), -- velvet
			third = rgb(0xFFF4D6),
			accent = rgb(0xFFC94A), -- stars, candles
			ink = rgb(0x12283A),
		},
		skin = {
			paper = rgb(0xFFF8E4),
			main = rgb(0x7A4FC0),
			text = rgb(0x12283A),
			tones = {
				paper = { 0xFFFFFF, 0xFFF4DA, 0xC8B088, 0x12283A, 0x12283A },
				card = { 0xFFFFFF, 0xDDF4E4, 0x5FAE8C, 0x12283A, 0x12283A },
				main = { 0x9A6CE0, 0x7A4FC0, 0x47287E, 0x12283A, 0xFFFFFF },
				soft = { 0xFFE08A, 0xFFC94A, 0xC88A1E, 0x12283A, 0x12283A },
				well = { 0xCDE8DA, 0xE6F6EC, 0x12283A, 0x12283A, 0x12283A },
				dark = { 0xFFF8E4, 0xF0E6CA, 0x12283A, 0x12283A, 0x12283A },
			},
		},
		-- Night, but a friendly one: a thousand candles from the front, green from behind.
		light = {
			clock = 9.4,
			latitude = 30,
			bright = 1.45,
			exposure = 0,
			contrast = 0.1,
			colour = 0.16,
			shade = rgb(0x9FD8C4),
			shift = rgb(0xFFEFC8),
			dense = 0.06,
			offset = 0,
			clear = 520,
			bloom = 0.45,
			bloomSize = 28,
			bloomFrom = 1.1,
			stars = 2600,
			sunGlow = 0,
			sunSize = 0,
		},
	},
	{
		id = "deep",
		name = "Midnight Sea",
		craft = "clay",
		song = "moon",
		set = "lanternmoth",
		ready = false,
		sky = {
			top = rgb(0x04152E), -- where no sun has ever been
			horizon = rgb(0x0E7C9A), -- and still it glows
			haze = rgb(0x0B4A6E),
			sun = rgb(0xBFFFF0),
			night = 0.8,
		},
		colours = {
			base = rgb(0x1C5E86), -- water
			second = rgb(0xE8607A), -- the anglerfish
			third = rgb(0x6CFFE2), -- what glows
			accent = rgb(0xFFD66E), -- the bedside lamp
			ink = rgb(0x0B1E38),
		},
		skin = {
			paper = rgb(0xF0FFFB),
			main = rgb(0x147C96),
			text = rgb(0x0B1E38),
			tones = {
				paper = { 0xFFFFFF, 0xE8FBF8, 0x6FB2BE, 0x0B1E38, 0x0B1E38 },
				card = { 0xFFFFFF, 0xCFF3F0, 0x4A9AAE, 0x0B1E38, 0x0B1E38 },
				main = { 0x2AA6BC, 0x147C96, 0x0A4A66, 0x0B1E38, 0xFFFFFF },
				soft = { 0xFFE69A, 0xFFD66E, 0xC4902E, 0x0B1E38, 0x0B1E38 },
				well = { 0xB8E4E6, 0xDCF5F4, 0x0B1E38, 0x0B1E38, 0x0B1E38 },
				dark = { 0xF0FFFB, 0xD4F0EE, 0x0B1E38, 0x0B1E38, 0x0B1E38 },
			},
		},
		-- Dark water, but everybody carries a light: warm from the front, sea green from below.
		light = {
			clock = 9.6,
			latitude = 28,
			bright = 1.35,
			exposure = 0,
			contrast = 0.12,
			colour = 0.18,
			shade = rgb(0x8FC4E0),
			shift = rgb(0xFFF0D0),
			dense = 0.07,
			offset = 0,
			clear = 500,
			bloom = 0.55,
			bloomSize = 30,
			bloomFrom = 1.05,
			stars = 0,
			sunGlow = 0,
			sunSize = 0,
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
