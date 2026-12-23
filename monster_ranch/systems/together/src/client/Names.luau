--[[
	Names: how high the friends have been, written in the sky of every climb. Flying past one is worth a cheer.
		local names = Names.new(world)     names:Step(dt)     names:Clear()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Config = require(ReplicatedStorage.Systems.Together.Config)

local Near = require(script.Parent.Near)
local Tag = require(script.Parent.Tag)

local SOON = 3 -- seconds ahead
local GOLD = Color3.fromRGB(255, 210, 63)

local Names = {}
Names.__index = Names

function Names.new(world: any)
	return setmetatable({ world = world, rows = {}, flight = nil :: any }, Names)
end

function Names:Clear()
	for _, row in self.rows do
		if row.tag then
			row.tag:Destroy()
		end
	end
	table.clear(self.rows)
	self.flight = nil
end

-- The second of the climb at which somebody reaches `metres`, or nil.
local function when(now: any, metres: number): number?
	local function high(t: number): number
		return Laws.metres(now.way:UpZ(t * now.pace))
	end
	local from, to = 0, now.leg.Finish or now.plan.climb
	if high(from) >= metres or high(to) < metres then
		return nil
	end
	for _ = 1, 16 do
		local middle = (from + to) / 2
		if high(middle) < metres then
			from = middle
		else
			to = middle
		end
	end
	return to
end

function Names:_find(now: any)
	self:Clear()
	self.flight = now
	local all = {}
	for key, friend in self.world.ctx.Store:Get("session.Together.friends") or {} do
		local t = when(now, friend.best)
		if t then
			table.insert(all, { t = t, name = friend.name, metres = friend.best, key = key })
		end
	end
	table.sort(all, function(a, b)
		return if a.t ~= b.t then a.t > b.t else a.key < b.key
	end)
	for index = 1, math.min(#all, Config.FRIENDS) do
		self.rows[index] = all[index]
	end
end

function Names:Step()
	local now = Near.now(self.world.ctx)
	if not now or now.phase ~= "climb" or not now.frame then
		if self.flight then
			self:Clear()
		end
		return
	end
	if self.flight ~= now then
		self:_find(now)
	end
	local t = now.leg.Now
	for index, row in self.rows do
		if not row.tag and t > row.t - SOON then
			row.tag = Tag.new(self.world, row.name, { up = 0, size = 1.5, icon = "flag" })
			local side = if index % 2 == 0 then -15 else 15
			row.tag:Place((now.way:Ahead(row.t * now.pace, 0) * CFrame.new(side, 7, 0)).Position)
		end
		if t >= row.t then
			local Stage = self.world.ctx.Stage
			Stage.Fx:Pop(
				self.world.ctx.UI.Say("Past %s!", row.name),
				(now.frame * CFrame.new(0, 6, -10)).Position,
				{ colour = GOLD, size = 1.4 }
			)
			Stage.Sound:Play("cheer", { volume = 0.5 })
			self.world.ctx.Cue:Publish("FriendPassed", { name = row.name, metres = row.metres })
			row.tag:Destroy()
			table.remove(self.rows, index)
			break
		end
	end
end

return Names
