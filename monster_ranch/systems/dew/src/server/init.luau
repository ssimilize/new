--[[
	Dew, server: which kinds of things this player has done today. The first go of each shakes the dew off, and that warms the egg on the
	back (nests listens). It pays no stars.

	Save      day, kinds = { [kind] = true }

	API
	  Dew:Take(player, kind) -> boolean      the thing is done; true only the first time that day
	  Dew:Fresh(player, kind) -> boolean     would it be true? Takes nothing
	Topic     Dew.Shaken(player, { kind })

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

function Dew:Take(player: any, kind: string): boolean
	if not Dew:Fresh(player, kind) then
		return false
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
		return false
	end
	save.kinds[kind] = true
	ctx:Dirty(player, "kinds", kind)
	ctx.Bus:Publish("Shaken", player, { kind = kind })
	return true
end

function Dew.Init(context)
	ctx = context
end

return Dew
