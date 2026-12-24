-- A hairstyle everybody can wear, on our hero in the clothes of the first look and in colours of its own:
--   HH_STYLE=cloudcrown lune run systems/hero/tools/view style turn <out>
-- HH_FACE=eyes=cat,pupils=star,brows=bold,mouth=grin,marks=star,makeup=rose,eye=0x2F7FF0,eye2=0x8FE0FF,skin=0xA25C33: another face.
-- HH_TINT=<n>: hair, tip and brows of row n of the paint box (Systems.HeroStudio.Colours.HAIR).
-- HH_FRONT / HH_BACK: the front or the back of another style.  HH_BARE=1: without the clothes (faster).
local process = require("@lune/process")

local DEEP, BROWN, WARM, FAIR = 0xA25C33, 0xB8763F, 0xD9A072, 0xFFE0C8
local AMBER = { eye = 0xE0791C, eye2 = 0xFFD257 }
local COLOURS: { [string]: any } = {
	bluestreak = { skin = FAIR, hair = 0x0D3A6E, tip = 0xFBFBFC, eye = AMBER, brow = 0x061D3F },
	hallpigtails = { skin = FAIR, hair = 0xD5BB9A, tip = 0xB29376, eye = AMBER, brow = 0x7A6248 },
	chickfluff = { skin = FAIR, hair = 0xFDDE0E, tip = 0xE59F08, eye = AMBER, brow = 0x9A6A08 },
	patchlocks = { skin = FAIR, hair = 0xD3B2F2, tip = 0x9671BA, eye = AMBER, brow = 0x77459A },
	honeyloaf = { skin = FAIR, hair = 0xF5CF62, tip = 0xE0A83A, eye = AMBER, brow = 0x9A6A20 },
	cloudcrown = { skin = DEEP, hair = 0x4E261C, tip = 0x874433, eye = AMBER, brow = 0x2A120E },
	twopuffs = { skin = DEEP, hair = 0x2A2432, tip = 0x5C5470, eye = AMBER, brow = 0x1C1620 },
	springtop = { skin = BROWN, hair = 0xA83238, tip = 0xC8474A, eye = AMBER, brow = 0x5A1A1E },
	goldlocs = { skin = DEEP, hair = 0x4A2A20, tip = 0xE99C34, eye = AMBER, brow = 0x2A120E },
	beadbraids = { skin = BROWN, hair = 0x2A2432, tip = 0x2A2432, eye = AMBER, brow = 0x1C1620 },
	moontails = { skin = FAIR, hair = 0xC9C6F4, tip = 0x6EE0AE, eye = AMBER, brow = 0x6A64B0 },
	highpony = { skin = FAIR, hair = 0x0E5A6E, tip = 0x2A98A4, eye = AMBER, brow = 0x0A3444 },
	twobraids = {
		skin = FAIR,
		hair = 0x7A3A1E,
		tip = 0xB4683A,
		eye = AMBER,
		brow = 0x4A2010,
		more = { accent = 0xF23F5C },
	},
	twinbuns = { skin = FAIR, hair = 0xF573BE, tip = 0xFFA8DA, eye = AMBER, brow = 0xA83A84 },
	bobbraid = { skin = FAIR, hair = 0xF2B82C, tip = 0xFFE07A, eye = AMBER, brow = 0xA86414 },
	wolfcut = {
		skin = FAIR,
		hair = 0xDCDCF8,
		tip = 0xFFFFFF,
		eye = AMBER,
		brow = 0x6A66A8,
		more = { second = 0x363A60 },
	},
	straightcut = { skin = FAIR, hair = 0x14162E, tip = 0x2B57E0, eye = AMBER, brow = 0x14162E },
	duskfall = {
		skin = FAIR,
		hair = 0x2A2E98,
		tip = 0xE65AA8,
		eye = AMBER,
		brow = 0x2A2E78,
		more = { second = 0x5A78E8 },
	},
	sideshave = {
		skin = FAIR,
		hair = 0x1FC4C4,
		tip = 0x5CE6DE,
		eye = AMBER,
		brow = 0x0F6A7A,
		more = { second = 0x123048 },
	},
	fluffcat = {
		skin = FAIR,
		hair = 0xFBF4E8,
		tip = 0xFFFFFF,
		eye = AMBER,
		brow = 0x8A7F98,
		more = { second = 0xB4A8BC },
	},
	stormhair = { skin = FAIR, hair = 0x12D8FA, tip = 0x0E5CF2, eye = AMBER, brow = 0x3A4A7A },
	blazehair = { skin = FAIR, hair = 0xFF9A14, tip = 0xE22A18, eye = AMBER, brow = 0x7A3010 },
	cloudhair = { skin = FAIR, hair = 0xFFFBF6, tip = 0xC9A2EA, eye = AMBER, brow = 0x7A5AA8 },
	starfallhair = {
		skin = FAIR,
		hair = 0x2C2480,
		tip = 0x8A3CC8,
		eye = AMBER,
		brow = 0x2C2468,
		more = { metal = 0xFFCB38 },
	},
	wavehair = { skin = FAIR, hair = 0x1678DC, tip = 0x4CCBF6, eye = AMBER, brow = 0x14489A },
	saltcurls = {
		skin = FAIR,
		hair = 0xC43F33,
		tip = 0xE0623F,
		eye = { eye = 0x1F9E84, eye2 = 0x8AF0C8 },
		brow = 0x7A2418,
	},
	rosecoil = {
		skin = FAIR,
		hair = 0xFB9E96,
		tip = 0xCF5668,
		eye = { eye = 0x8A3FC8, eye2 = 0xD9A0FF },
		brow = 0x9A3F52,
	},
	cratermop = { skin = FAIR, hair = 0x4A2A38, tip = 0x6A4450, eye = AMBER, brow = 0x3A1E28 },
	marblecurls = {
		skin = FAIR,
		hair = 0xF5F8FC,
		tip = 0xA1BEEB,
		eye = { eye = 0x2A86D8, eye2 = 0x9AD8FF },
		brow = 0x8A98B8,
	},
	tinmop = {
		skin = FAIR,
		hair = 0x7C2B19,
		tip = 0xA5482C,
		eye = { eye = 0x2478C8, eye2 = 0x9AD8FF },
		brow = 0x571D0E,
	},
	ringlets = {
		skin = FAIR,
		hair = 0xC43C1A,
		tip = 0xF0662E,
		eye = { eye = 0x3E9A5A, eye2 = 0xB8E87A },
		brow = 0x7A2E14,
	},
}
local PLAIN = { skin = WARM, hair = 0x5B46B8, tip = 0x8E6BFF, eye = AMBER, brow = 0x2A1C3A }

return function(_, _, looks)
	local env = process.env
	local id = env.HH_STYLE or "cloudcrown"
	local own = table.clone(COLOURS[id] or PLAIN)
	local row = require("../../../../scripts/runtime/Loader").get("Systems.HeroStudio.Colours").HAIR[tonumber(
		env.HH_TINT
	) or 0]
	if row then
		local box = require("../../../../scripts/runtime/Loader").get("Systems.HeroStudio.Colours").BOX
		own.hair, own.tip, own.brow = box[row.hair].hex, box[row.tip].hex, box[row.brow].hex
	end
	local look = table.clone(looks.storm)
	look.colours = table.clone(look.colours)
	look.colours.skin, look.colours.hair, look.colours.tip = own.skin, own.hair, own.tip
	for key, value in own.more or {} do
		look.colours[key] = value
	end
	look.face = { eye = own.eye.eye, eye2 = own.eye.eye2, brow = own.brow, lash = own.lash, glow = 0x59F3FF }
	for _, word in string.split(env.HH_FACE or "", ",") do
		local key, value = string.match(word, "^(%w+)=(%w+)$")
		if key == "skin" then
			look.colours.skin = tonumber(value) or own.skin
		elseif key then
			look.face[key] = tonumber(value) or value
		end
	end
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
