--[[
	Dew, server: which kinds of things this player has done today. The first go of each counts twice.

	Save      day, kinds = { [kind] = true }

	API
	  Dew:Take(player, kind) -> 1 | 2        how often it counts; 2 only the first time that day. Call it only where something is paid
	  Dew:Fresh(player, kind) -> boolean     would it be 2? Takes nothing

	Cheat     only servers call it; the day is the server's own
]]
local Calendar = require(game:GetService("ReplicatedStorage").Content.Calendar)

local MOST = 40 -- kinds a day: a word made up anew each time must not fill a save

local Dew = {
	Name = "Dew",
	Dependencies = {},
	Profile = {
		Version = 1,
		Default = function()
			return { day = 0, kinds = {} }
		end,
	},
}

local ctx

function Dew:Fresh(player: any, kind: string): boolean
	local save = ctx:Section(player)
	return save ~= nil and (save.day ~= Calendar.day(ctx:Now()) or save.kinds[kind] == nil)
end

function Dew:Take(player: any, kind: string): number
	if not Dew:Fresh(player, kind) then
		return 1
	end
	local save, today = ctx:Section(player), Calendar.day(ctx:Now())
	if save.day ~= today then
		save.day, save.kinds = today, {}
		ctx:Dirty(player, "day")
		ctx:Dirty(player, "kinds")
	end
	local count = 0
	for _ in save.kinds do
		count += 1
	end
	if count >= MOST then
		return 1
	end
	save.kinds[kind] = true
	ctx:Dirty(player, "kinds", kind)
	return 2
end

function Dew.Init(context)
	ctx = context
end

return Dew
