--!strict
--[[
	The footprint pond: soft ground that keeps a print. Stamp into it as anything but a kitten; with time it fills with water, and
	somebody moves in whose size is that of the print. Whoever sits at the edge as a kitten and keeps still meets it.

		Pond.full(waited, played) -> 0..1       waited = seconds since the stamp, played = seconds of play since then: whichever is sooner
		Pond.wide(size) -> studs                how wide the print of a size is
		Pond.LINES[size]                        who may live in it
	Save of tasks: ponds = { [task] = { size, at = unix, play = seconds of play then, full = 0..10 } }
]]
local Pond = {}

Pond.WAIT, Pond.PLAY = 7200, 2400 -- two hours, or forty minutes of play
Pond.R = 19 -- studs of the soft ground
Pond.STILL = 5 -- seconds
Pond.SIT = 13 -- studs from the rim of the print at which one sits by it
Pond.DIVES = 10 -- seconds it stays under after a splash
Pond.MOVED = 0.6 -- studs in one step of the server that are not still

local WIDE = { 1.4, 6, 14, 29 }
Pond.LINES = {
	{ "bubblin", "mudpuff" },
	{ "jellow", "gravitoad" },
	{ "gulperling" },
} :: { { string } }

function Pond.full(waited: number, played: number): number
	return math.clamp(math.max(waited / Pond.WAIT, played / Pond.PLAY), 0, 1)
end

function Pond.wide(size: number): number
	return WIDE[size + 1]
end

return Pond
