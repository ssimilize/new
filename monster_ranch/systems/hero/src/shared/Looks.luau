--[[
	Looks: whole heroes as data. Pieces by their path in Wear/. The first ones everybody can start from; the studio, the shop
	window and the specs use them as well.
]]
return {
	-- The storm fighter of the stars: the hero of the pictures.
	storm = {
		colours = {
			skin = 0xFFD9BE,
			hair = 0x5B46B8,
			tip = 0xFF7FB0,
			main = 0xFFF1DC,
			second = 0x3D3F96,
			accent = 0xFF5F6B,
			metal = 0xFFC93C,
			glow = 0x59F3FF,
		},
		face = { eye = 0xF2673A, eye2 = 0xFFD257, brow = 0x3A2F6B, glow = 0x59F3FF },
		pieces = {
			"hair/spark",
			"top/nova",
			"bottom/drift",
			"shoes/strider",
			"gloves/spark",
			"neck/comettail",
			"wings/starfeather",
		},
		body = { shoes = true },
	},
	fall = {
		colours = {
			skin = 0xF3C6A0,
			hair = 0xFF86B2,
			tip = 0x8E6BFF,
			main = 0xF6F3FF,
			second = 0x2C6E8F,
			accent = 0x35D0B5,
			metal = 0xFFC93C,
			glow = 0xFF8AE0,
		},
		face = { eye = 0x2FA88F, eye2 = 0xB9FF8A, brow = 0xC45C86, lash = 0x3A1638, glow = 0xFF8AE0 },
		pieces = {
			"hair/starfall",
			"top/nova",
			"bottom/drift",
			"shoes/strider",
			"gloves/spark",
			"neck/comettail",
		},
		body = { shoes = true },
	},
}
