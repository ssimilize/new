--!strict
--[[
	Palettes: the colours of the sets, read off their sheets (art/hero/sets), so that hair, wings, clothes and effects made by
	different sessions are one skin. The channels a piece asks for, and the eyes.

		Palettes[set] = { skin, hair, tip, main, second, accent, metal, glow, eye, eye2, brow, lash? }

	What the channels mean in a set stands behind each row. A shade is never given: the kit makes it (Cut.shade).
]]

export type Palette = { [string]: number }

local Palettes: { [string]: Palette } = {
	-- hair cream to apricot, main plum tunic, second wax, accent apricot flames, metal gold
	surge = {
		skin = 0xFAD5B3,
		hair = 0xFDF0D0,
		tip = 0xF9A548,
		main = 0x85233C,
		second = 0xFCF0D0,
		accent = 0xF9A548,
		metal = 0xFFC93C,
		glow = 0xFFB64D,
		eye = 0xEE8A0C,
		eye2 = 0xFFC83C,
		brow = 0x2A1512,
		lash = 0x1C0D10,
	},
	-- hair black to violet, main the night of cat and coat, second violet edge and lining, metal silver
	shadowking = {
		skin = 0xFDE3CF,
		hair = 0x2A1C40,
		tip = 0x8A1FC8,
		main = 0x241B3A,
		second = 0x7A17B8,
		accent = 0xBF5AF0,
		metal = 0xCBC8D4,
		glow = 0xB04CFF,
		eye = 0x8E2FD8,
		eye2 = 0xE4A8FF,
		brow = 0x1B1230,
		lash = 0x150C28,
	},
	-- hair mint white, tip mint (borders, sash, blades), main white cloth, second pine, accent coral, metal the bell
	paperwind = {
		skin = 0xFADCC8,
		hair = 0xE6FCF1,
		tip = 0x86E3B4,
		main = 0xF4F9F6,
		second = 0x26503B,
		accent = 0xFB857F,
		metal = 0xF6CF3A,
		glow = 0x8CF5C6,
		eye = 0x5CAA1C,
		eye2 = 0xC4EE5A,
		brow = 0x5E9C82,
		lash = 0x17241C,
	},
	-- hair coral to violet, main white jacket, second violet skirt and bow, accent pink, metal black plastic, glow cyan
	encore = {
		skin = 0xFCDFC8,
		hair = 0xF67E68,
		tip = 0x8A4ACD,
		main = 0xF2F4F9,
		second = 0x5B3FA8,
		accent = 0xF25FC0,
		metal = 0x2A2350,
		glow = 0x22E6F8,
		eye = 0xCC3590,
		eye2 = 0xFF9CCB,
		brow = 0xA8443F,
		lash = 0x2A0F2E,
	},
	-- hair white to vermilion (tails, sleeves), main white cloth, second dark red trousers, metal gold rope and bell
	foxlantern = {
		skin = 0xFCD8BF,
		hair = 0xF8F2F4,
		tip = 0xE63A2F,
		main = 0xF8EFEA,
		second = 0x7A2228,
		accent = 0xE63A2F,
		metal = 0xF1A917,
		glow = 0xFFB040,
		eye = 0xD8740C,
		eye2 = 0xFFC043,
		brow = 0x5A3438,
		lash = 0x1C0A10,
	},
	-- hair dark red, main black scales, second crimson cloth and wing skin, accent cream horns and claws, metal gold
	dragonlord = {
		skin = 0xFADCB6,
		hair = 0xA91538,
		tip = 0xC21C44,
		main = 0x35302F,
		second = 0xC81D45,
		accent = 0xFAE6C0,
		metal = 0xEFAA1D,
		glow = 0xFF5A3C,
		eye = 0xDA9A08,
		eye2 = 0xFFE05A,
		brow = 0x5A0E22,
		lash = 0x200808,
	},
	-- hair pale gold, main white robe, second sky blue of ribbon and feathers, metal gold
	sixwings = {
		skin = 0xFCE4D0,
		hair = 0xFCDC9A,
		tip = 0xF6C676,
		main = 0xFBFCFC,
		second = 0x6CC1F2,
		accent = 0x46A5E1,
		metal = 0xF7C928,
		glow = 0xFFE79A,
		eye = 0x2A80CE,
		eye2 = 0x92DCFF,
		brow = 0xA87434,
		lash = 0x1B2436,
	},
	-- hair and accent orange, main cream plates, second plum, metal the dark glass, glow cyan
	cometunit = {
		skin = 0xFDDFC6,
		hair = 0xF9731A,
		tip = 0xFB8A2E,
		main = 0xFCE8C5,
		second = 0x6E2655,
		accent = 0xF9731A,
		metal = 0x2C1F4E,
		glow = 0x19F2F2,
		eye = 0x149CBC,
		eye2 = 0x7DF2FA,
		brow = 0xA4420E,
		lash = 0x150C1E,
	},
	-- hair peach to cream, main lilac, second dark violet, accent pink, metal white rubber
	streamcat = {
		skin = 0xFBDECA,
		hair = 0xFA9A92,
		tip = 0xFFF0D2,
		main = 0xC9A0F0,
		second = 0x43235B,
		accent = 0xF969BA,
		metal = 0xF9EEF8,
		glow = 0xFF66BE,
		eye = 0x35AEB4,
		eye2 = 0xB6F6EC,
		brow = 0xB0585C,
		lash = 0x2A1234,
	},
	-- hair brown, main mint fleece, second cream felt, accent orange plates, metal cardboard, glow the windows
	tinyterror = {
		skin = 0xFBDFC4,
		hair = 0x8A4F3D,
		tip = 0x9A5A42,
		main = 0x66DC98,
		second = 0xFBF3D9,
		accent = 0xFC922B,
		metal = 0xB37E53,
		glow = 0xFCE425,
		eye = 0x8E4E1E,
		eye2 = 0xDC9444,
		brow = 0x4A2A22,
		lash = 0x1C1210,
	},
	-- hair midnight, tip the silver strands, main the coat, second cream paint and shirt, accent wood, glow paper light
	lanternmoth = {
		skin = 0xFAE2C8,
		hair = 0x333A8A,
		tip = 0xEDEBF2,
		main = 0x2D2859,
		second = 0xFAEBD0,
		accent = 0x673F31,
		metal = 0xC9B48C,
		glow = 0xFCE98B,
		eye = 0xD0A018,
		eye2 = 0xFFF0A0,
		brow = 0x1E2150,
		lash = 0x0F0E28,
	},
	-- hair lavender, main dark violet, second cream collar, accent the violet band, metal silver, glow the moons
	moonwitch = {
		skin = 0xFBE9D6,
		hair = 0xCCA9F5,
		tip = 0xB58CEA,
		main = 0x492E7E,
		second = 0xFBF1E2,
		accent = 0x7A55BE,
		metal = 0xD8D6E4,
		glow = 0xFCE98B,
		eye = 0xD02A96,
		eye2 = 0xFF9AD8,
		brow = 0x5B3F8E,
		lash = 0x1E0C34,
	},
}

return Palettes
