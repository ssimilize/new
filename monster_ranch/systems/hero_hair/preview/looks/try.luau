-- Any piece on a plain head: HH_PIECE=glasses/heartshades,hat/x HH_HAIR=hair/wolfcut HH_SKIN=0xA25C33 lune run systems/hero/tools/view try head <out>
local process = require("@lune/process")
return function(_, _, looks)
	local env = process.env
	local look = table.clone(looks.storm)
	look.colours = table.clone(look.colours)
	look.pieces = {}
	for _, id in string.split((env.HH_HAIR or "hair/straightcut") .. "," .. (env.HH_PIECE or ""), ",") do
		if id ~= "" then
			table.insert(look.pieces, id)
		end
	end
	look.colours.skin = tonumber(env.HH_SKIN) or 0xFFE0C8
	look.colours.hair, look.colours.tip =
		tonumber(env.HH_COLOUR) or 0x4A2A20, tonumber(env.HH_TIP) or 0x8A5638
	for _, word in string.split(env.HH_COLOURS or "", ",") do
		local key, value = string.match(word, "^(%w+)=(%w+)$")
		if key then
			look.colours[key] = tonumber(value) or look.colours[key]
		end
	end
	look.face = { eye = 0x2F7FF0, eye2 = 0x8FE0FF, brow = 0x3A2018, glow = 0x59F3FF, mouth = "smile" }
	return look
end
