--!strict
--[[
	Stuffs: what the nine cloths of the screen look like: one row for each stuff (content/Stuffs). Only colours and the
	names of what the Painter does; never a place or a size, so every page is the same page in every land.

	  page   the large cloth one reads on        bit    a small patch           tag    a woven label over the world
	  main   the button to press                 soft   every other button      no     the button that says no
	         each { base, text, thread }
	  weave  the texture (Weave)                 grain  how strong it is
	  puff   how thickly it is stuffed           shine  how strongly it mirrors the light
	  edge   how it is cut                       seam   what it is sewn with (Painter: EDGES, SEAMS)
	  shade  colour of what lies in shadow       glow   it shines by itself instead of throwing a shadow
]]

export type Tone = { base: Color3, text: Color3, thread: Color3 }
export type Stuff = {
	id: string,
	page: Tone,
	bit: Tone,
	tag: Tone,
	main: Tone,
	soft: Tone,
	no: Tone,
	weave: string,
	grain: number,
	puff: number,
	shine: number,
	edge: string,
	seam: string,
	shade: Color3,
	glow: Color3?,
	alpha: number?,
}

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local function tone(base: number, text: number, thread: number): Tone
	return { base = rgb(base), text = rgb(text), thread = rgb(thread) }
end

local List: { Stuff } = {
	{ -- two colours on cream, like an old comic: ink and tomato
		id = "ink",
		page = tone(0xFFF1D2, 0x2A1E3F, 0x2A1E3F),
		bit = tone(0xFF6B4A, 0x2A1E3F, 0x2A1E3F),
		tag = tone(0x2A1E3F, 0xFFF1D2, 0xFF6B4A),
		main = tone(0xFF5A3C, 0xFFF6E0, 0x2A1E3F),
		soft = tone(0xFFE3A6, 0x2A1E3F, 0x2A1E3F),
		no = tone(0x8C83A0, 0xFFF6E0, 0x2A1E3F),
		weave = "press",
		grain = 1,
		puff = 0,
		shine = 0,
		edge = "ink",
		seam = "ink",
		shade = rgb(0x2A1E3F),
	},
	{
		id = "jelly",
		page = tone(0xFFD3F1, 0x5A1B6E, 0x4FD8E6),
		bit = tone(0xFF7CC6, 0x5A1B6E, 0xFFF0B8),
		tag = tone(0x9A3FD0, 0xFFF2FD, 0x6FF0E8),
		main = tone(0xFF4F9E, 0xFFF6FB, 0xFFE27A),
		soft = tone(0x56DDE0, 0x1C4A66, 0xFF7CC6),
		no = tone(0xB58AD8, 0xFFF6FB, 0xFFF0B8),
		weave = "bubbles",
		grain = 1,
		puff = 1.5,
		shine = 1,
		edge = "gum",
		seam = "candy",
		shade = rgb(0x6A1F8A),
		alpha = 0.9,
	},
	{
		id = "clay",
		page = tone(0xF2D3AC, 0x4A2414, 0xB9835A),
		bit = tone(0xDB7A41, 0x3C1A0D, 0x9C4A22),
		tag = tone(0x7C3D25, 0xFFE9CF, 0x4E2212),
		main = tone(0xD9532F, 0xFFF1DF, 0x8F2E16),
		soft = tone(0x35958E, 0xF3FFF6, 0x1D625E),
		no = tone(0x9A7C6A, 0xFFF1DF, 0x64493A),
		weave = "clay",
		grain = 1,
		puff = 1.5,
		shine = 0.12,
		edge = "round",
		seam = "groove",
		shade = rgb(0x4A2010),
	},
	{
		id = "plush",
		page = tone(0xFFE6EC, 0x5C2C50, 0xE85F8E),
		bit = tone(0xF693B4, 0x5C2C50, 0xFFF4F6),
		tag = tone(0x8E4B84, 0xFFF0F5, 0xFFC4D6),
		main = tone(0xEF5F8F, 0xFFF6F8, 0xFFE08A),
		soft = tone(0x8FD0A2, 0x23513B, 0xFFF4F6),
		no = tone(0xB39BB0, 0xFFF6F8, 0x7A5C78),
		weave = "felt",
		grain = 1,
		puff = 1.9,
		shine = 0,
		edge = "hem",
		seam = "yarn",
		shade = rgb(0x5C2348),
	},
	{ -- the paper side is read, the foil is folded over it from behind
		id = "foil",
		page = tone(0xF4ECFF, 0x38206E, 0xE9B83C),
		bit = tone(0xE9B83C, 0x40200A, 0xF7F2FF),
		tag = tone(0x5B2CBC, 0xFFF3C9, 0xE9B83C),
		main = tone(0xEFB62E, 0x452006, 0xF7F2FF),
		soft = tone(0xDE3F97, 0xFFF3FA, 0xF7D774),
		no = tone(0x8E88B4, 0xFFFFFF, 0xF7F2FF),
		weave = "foil",
		grain = 1,
		puff = 0.7,
		shine = 0.8,
		edge = "crimp",
		seam = "wire",
		shade = rgb(0x2A1258),
	},
	{
		id = "paint",
		page = tone(0xFBF3E2, 0x33264F, 0xF0A92B),
		bit = tone(0x2FA391, 0x0E2F38, 0xF6CF4E),
		tag = tone(0x3D2D63, 0xFFF4DE, 0xF0A92B),
		main = tone(0xE8502A, 0xFFF7E6, 0xF6CF4E),
		soft = tone(0x3486C4, 0xFFF9EC, 0xF6CF4E),
		no = tone(0x9A8FA0, 0xFFF7E6, 0x5B4B66),
		weave = "bristle",
		grain = 1,
		puff = 0.5,
		shine = 0.45,
		edge = "brush",
		seam = "dab",
		shade = rgb(0x2C1E48),
	},
	{ -- a lit screen in black celluloid
		id = "film",
		page = tone(0xF3EAD6, 0x231E1B, 0x231E1B),
		bit = tone(0x4A433D, 0xFFF3D9, 0x231E1B),
		tag = tone(0x201C1A, 0xFFE9B8, 0x201C1A),
		main = tone(0xF2B441, 0x2A1B08, 0x231E1B),
		soft = tone(0xB9B0A2, 0x231E1B, 0x231E1B),
		no = tone(0x7B726A, 0xFFF3D9, 0x231E1B),
		weave = "grain",
		grain = 1,
		puff = 0.35,
		shine = 0.3,
		edge = "reel",
		seam = "holes",
		shade = rgb(0x120E0C),
	},
	{
		id = "fluff",
		page = tone(0xFAF6FF, 0x4F4380, 0xFF9DBB),
		bit = tone(0xC8B6FF, 0x43367A, 0xFFF9FF),
		tag = tone(0x8A78D6, 0xFFFFFF, 0xFFC7D8),
		main = tone(0x9C82F6, 0xFFFFFF, 0xFFC7D8),
		soft = tone(0x9BE4D0, 0x24594E, 0xFFF9FF),
		no = tone(0xB9B2CF, 0xFFFFFF, 0x7F769C),
		weave = "wool",
		grain = 1,
		puff = 1.8,
		shine = 0,
		edge = "tuft",
		seam = "ribbon",
		shade = rgb(0x5A4A9C),
	},
	{
		id = "moon",
		page = tone(0x222A63, 0xFFF1C4, 0xDAD8FF),
		bit = tone(0x4654AE, 0xFFF6DA, 0xDAD8FF),
		tag = tone(0x12163C, 0xFFF1C4, 0x9FB0FF),
		main = tone(0xF6DF8C, 0x2A2558, 0x8C79C9),
		soft = tone(0x7484EA, 0xFFFFFF, 0xF6DF8C),
		no = tone(0x565B86, 0xFFF6DA, 0xDAD8FF),
		weave = "velvet",
		grain = 1,
		puff = 0.9,
		shine = 0.1,
		edge = "halo",
		seam = "star",
		shade = rgb(0x05071C),
		glow = rgb(0x8FA2FF),
	},
}

local ById: { [string]: Stuff } = {}
for _, row in List do
	ById[row.id] = row
end

return { List = List, ById = ById }
