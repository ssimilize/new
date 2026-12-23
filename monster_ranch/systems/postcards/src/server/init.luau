--[[
	Postcards, server: the stamps. The paper of a world can be used once the world is open.

	Save      stamps["p" .. place] = the day of the first picture on it; taken = pictures in all
	Actions   Taken { place } -> { new }          Topics   Taken { place, places }
	API       Postcards:Stamps(player) -> { places }
]]

local Postcards = {
	Name = "Postcards",
	Dependencies = { "Worlds" },
	Profile = {
		Version = 1,
		Default = function()
			return { stamps = {}, taken = 0 }
		end,
	},
}

local ctx, Worlds

function Postcards:Stamps(player): { number }
	local save = ctx:Section(player)
	local out = {}
	for key in if save then save.stamps else {} do
		table.insert(out, tonumber(string.sub(key, 2)) :: number)
	end
	table.sort(out)
	return out
end

local function taken(player, args)
	if Worlds:Highest(player) < args.place then
		return ctx:Fail("Fly there first.")
	end
	local save = ctx:Section(player)
	local key = "p" .. args.place
	local new = save.stamps[key] == nil
	if new then
		save.stamps[key] = ctx:Day()
		ctx:Dirty(player, "stamps", key)
	end
	save.taken += 1
	ctx:Dirty(player, "taken")
	ctx.Bus:Publish("Taken", player, { place = args.place, places = #Postcards:Stamps(player) })
	return { new = new }
end

function Postcards.Init(context)
	ctx = context
	Worlds = ctx:GetSystem("Worlds")
	ctx.Net:Handle("Taken", taken)
end

return Postcards
