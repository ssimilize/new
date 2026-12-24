--[[
	Memory: one true day of a sleeper, standing in its dream (shared/Past): as small as it was, doing it once more, beside a thing of that land.

	  Memory.new(ctx, floor, row, past) -> memory
	  memory:Step(dt, me)            it comes when the floor there has come up; near me it looks up
	  memory:Known()                 the server says somebody has stopped there
	  memory:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Memories = require(ReplicatedStorage.Content.Memories)
local Past = require(ReplicatedStorage.Systems.Dreams.Past)

local Memory = {}
Memory.__index = Memory

local AGAIN = 3.4 -- seconds until it does it once more
local NEAR = 40

function Memory.new(ctx: any, floor: any, row: any, past: any): any
	return setmetatable({
		_ctx = ctx,
		_floor = floor,
		_past = past,
		_who = row.sleepers[past.sleeper],
		_wait = 0,
		_met = false,
	}, Memory)
end

function Memory:Step(dt: number, me: any)
	local thing = self._floor:Of("past")[1]
	if not thing or thing.up < 1 then
		return
	end
	local at = (thing.home * CFrame.new(-7, 0, -4)).Position
	if not self._pet then
		local who = self._who
		self._pet = self._ctx.Critters.New({
			line = who.line,
			form = 1,
			stuff = who.stuff,
			coat = who.coat or nil,
			size = 4,
			own = false,
			still = true,
			quiet = true,
		})
		self._pet:Place(CFrame.new(at) * (thing.home - thing.home.Position) * CFrame.Angles(0, math.pi, 0))
	end
	local far = (me.at - at).Magnitude
	if far < NEAR and not self._met then
		self._met = true
		self._pet:LookAt(me.at + Vector3.new(0, me.tall, 0))
	end
	self._wait -= dt
	if self._wait <= 0 and far < NEAR * 3 then
		self._wait = AGAIN
		self._pet:Do(Past.act(self._past.kind))
	end
end

function Memory:Known()
	if not self._pet then
		return
	end
	local at = self._pet.place.Position
	local row = Memories.ById[self._past.kind]
	self._ctx.Stage.Fx:Burst("hearts", at, { size = 2 })
	self._ctx.Stage.Sound:Voice(self._who.line, "happy", { body = 0, at = at })
	if row then
		self._ctx.UI.Toast({ Text = row.name, Icon = "heart" })
	end
end

function Memory:Destroy()
	if self._pet then
		self._pet:Destroy()
		self._pet = nil
	end
end

return Memory
