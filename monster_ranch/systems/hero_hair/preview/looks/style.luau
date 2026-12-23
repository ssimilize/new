-- A hairstyle everybody can wear, on our hero in the clothes of the first look and in colours of its own:
--   HH_STYLE=cloudcrown lune run systems/hero/tools/view style turn <out>
-- HH_FRONT / HH_BACK: the front or the back of another style.  HH_BARE=1: without the clothes (faster).
local process = require("@lune/process")

local DEEP, BROWN, WARM, FAIR = 0xA25C33, 0xB8763F, 0xD9A072, 0xFFE0C8
local AMBER = { eye = 0xE0791C, eye2 = 0xFFD257 }
local COLOURS: { [string]: any } = {
	cloudcrown = { skin = DEEP, hair = 0x4E261C, tip = 0x874433, eye = AMBER, brow = 0x2A120E },
	twopuffs = { skin = DEEP, hair = 0x2A2432, tip = 0x5C5470, eye = AMBER, brow = 0x1C1620 },
	springtop = { skin = BROWN, hair = 0xA83238, tip = 0xC8474A, eye = AMBER, brow = 0x5A1A1E },
	goldlocs = { skin = DEEP, hair = 0x4A2A20, tip = 0xD9963C, eye = AMBER, brow = 0x2A120E },
	beadbraids = { skin = BROWN, hair = 0x2A2432, tip = 0x2A2432, eye = AMBER, brow = 0x1C1620 },
	ringlets = {
		skin = FAIR,
		hair = 0xC4532A,
		tip = 0xE07A3C,
		eye = { eye = 0x3E9A5A, eye2 = 0xB8E87A },
		brow = 0x7A2E14,
	},
}
local PLAIN = { skin = WARM, hair = 0x5B46B8, tip = 0x8E6BFF, eye = AMBER, brow = 0x2A1C3A }

return function(_, _, looks)
	local env = process.env
	local id = env.HH_STYLE or "cloudcrown"
	local own = COLOURS[id] or PLAIN
	local look = table.clone(looks.storm)
	look.colours = table.clone(look.colours)
	look.colours.skin, look.colours.hair, look.colours.tip = own.skin, own.hair, own.tip
	for key, value in own.more or {} do
		look.colours[key] = value
	end
	look.face = { eye = own.eye.eye, eye2 = own.eye.eye2, brow = own.brow, lash = own.lash, glow = 0x59F3FF }
	local front, back = env.HH_FRONT or id, env.HH_BACK or id
	look.pieces = if env.HH_BARE then {} else { "top/nova", "bottom/drift", "shoes/strider", "gloves/spark" }
	if front == back then
		table.insert(look.pieces, "hair/" .. id)
	else
		table.insert(look.pieces, "hair/" .. front .. ":front")
		table.insert(look.pieces, "hair/" .. back .. ":back")
	end
	look.body = if env.HH_BARE then { suit = 0x3D3F96 } else { shoes = true }
	return look
end
