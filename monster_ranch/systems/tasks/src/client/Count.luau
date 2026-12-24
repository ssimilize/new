--[[
	Count: so many of so many, at the top of the picture, without a number: a row of pictures that light up one after the other.
		local count = Count.new(ctx, "eye" or any icon, 3)   count:Set(1)   count:Destroy()
]]
local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local Count = {}
Count.__index = Count

function Count.new(ctx: any, icon: string, all: number)
	local self = setmetatable({}, Count) :: any
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.DisplayOrder, gui.ResetOnSpawn = "TaskCount", 20, false
	gui.Parent = ctx.Player:WaitForChild("PlayerGui")
	self.gui, self.n = gui, Live.Value(0)
	local UI = ctx.UI
	self.stop = UI.Mount(gui, function()
		local list = {}
		for index = 1, all do
			list[index] = UI.Icon(icon, {
				Size = 34,
				Shadow = function()
					return self.n() < index
				end,
			})
		end
		return UI.Row({
			Gap = 8,
			Position = UDim2.new(0.5, 0, 0, 10),
			AnchorPoint = Vector2.new(0.5, 0),
			Children = list,
		})
	end)
	return self
end

function Count:Set(n: number)
	self.n(n)
end

function Count:Destroy()
	self.stop()
	self.gui:Destroy()
end

return Count
