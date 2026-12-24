--[[
	Parcels: where pieces came from in the old game: parcels in the flight (shared/Rules), hearts of the ranch. Goes with it.
]]

local shared = game:GetService("ReplicatedStorage").Systems.HeroStudio
local Config = require(shared.Config)
local Rules = require(shared.Rules)
local Calendar = require(game:GetService("ReplicatedStorage").Content.Calendar)

return function(ctx: any, Server: any): any
	local Parcels = {}

	-- Asked for when they are needed: nobody waits for a system that is optional, it may start later than this one.
	function Parcels.buy(player: any, path: string): any
		local Decor = ctx:GetSystem("Decor")
		if not Decor then
			ctx:Fail("Nobody knows this piece.")
		end
		if not Server:Has(player, path) then
			local price = Rules.price(path)
			if not price then
				ctx:Fail("This one cannot be bought. It waits in the sky.")
			end
			if not Decor:SpendHearts(player, price, "hero") then
				ctx:Fail("Wishes and pats bring more hearts.")
			end
			Server:Give(player, path, "hearts")
		end
		return { hearts = Decor:Hearts(player) }
	end

	-- Opens the oldest parcel -> { path }
	function Parcels.unpack(player: any): any
		local own = ctx:Section(player)
		local path = own.bag[1]
		if not path then
			ctx:Fail("There is no parcel. Look up in the sky!")
		end
		table.remove(own.bag, 1)
		ctx:Dirty(player, "bag")
		Server:Give(player, path, "parcel")
		return { path = path }
	end

	function Parcels.come() end
	function Parcels.leave() end
	function Parcels.earn(): boolean
		return false
	end

	-- A flight came home. Its parcel was known on both sides before it began; here it is counted.
	ctx.Bus:Subscribe("Flight.Landed", function(player: any, result: any)
		local own, Worlds = ctx:Section(player), ctx:GetSystem("Worlds")
		if not own or not Worlds or not Config.THROWS[result.by] then
			return
		end
		local path = Rules.fly(own, Calendar.day(ctx:Now()), Worlds:Highest(player))
		for _, key in { "throws", "got", "day", "left" } do
			ctx:Dirty(player, key)
		end
		if path then
			ctx:Dirty(player, "bag")
		end
	end)
	return Parcels
end
