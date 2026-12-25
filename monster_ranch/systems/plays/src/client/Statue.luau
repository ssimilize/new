--[[
	Statue: the best of the last match stands on the rim, in gold and proud, until the sun rises.
		local statue = Statue.new(ctx, cframe on the rim, stuff of the land)      statue:Step(row, now)      statue:Destroy()
]]
local Statue = {}
Statue.__index = Statue

local TALL = 9

function Statue.new(ctx: any, at: CFrame, stuff: string): any
	return setmetatable({ ctx = ctx, at = at, stuff = stuff }, Statue)
end

function Statue:Step(row: any, now: number)
	local last = row.last
	if not last or last.till <= now then
		self:_away()
		return
	elseif row.phase == "feast" then
		return -- not before they have come down from the picture
	end
	local name = table.concat({ last.line, tostring(last.stuff), last.till }, " ")
	if name == self.name then
		return
	end
	self:_away()
	self.name = name
	self.foot = self.ctx.World.Kit:Put("plays/plinth" .. self.stuff, self.at, {})
	self.critter = self.ctx.Critters.New({
		line = last.line,
		form = 2, -- of its height
		stuff = last.stuff or nil,
		coat = "golden",
		outfit = { hat = last.hat or nil },
		size = TALL,
		own = false,
		still = true,
		quiet = true,
	})
	-- a body looks along -z, the lawn lies along +z
	self.critter:Place(self.at * CFrame.new(0, 4.6, 0) * CFrame.Angles(0, math.pi, 0))
	self.critter:Mood("proud")
	self.critter:Do("proud")
	self.ctx.Stage.Fx:Burst("sparkle", (self.at * CFrame.new(0, 9, 0)).Position, { size = 6 })
end

function Statue:_away()
	if self.critter then
		self.critter:Destroy()
		self.ctx.World.Kit:Drop(self.foot)
		self.critter, self.foot, self.name = nil, nil, nil
	end
end

function Statue:Destroy()
	self:_away()
end

return Statue
