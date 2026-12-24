--[[
	Wished: the piece she wants has a mark where it is made, until it is hers. Only for what waits at a place that stays (Ways.place).

		local stop = Wished(ctx)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rows = require(ReplicatedStorage.Systems.HeroStudio.Rows)

local Ways = require(script.Parent.Ways)

return function(ctx: any): () -> ()
	local mark: (() -> ())?, shown = nil, nil :: string?
	local function clear()
		if mark then
			mark()
			mark = nil
		end
	end
	local watching = ctx.Store:Watch("profile.HeroStudio", function()
		local save, Hud = ctx.Store:Get("profile.HeroStudio"), ctx:Get("Hud")
		local path = save and save.wish or nil
		if not Hud or path == shown then
			return
		end
		shown = path
		clear()
		local row = path and Rows.ById[path]
		local place = row and Ways.place(row)
		if place then
			mark = Hud:Mark("wish", { icon = "hanger", x = place.x, z = place.z, order = 1 })
		end
	end)
	return function()
		watching.Disconnect()
		clear()
	end
end
