--[[
	Chord: how one calls the Hill that is a friend. Before its nose lie three stones, small, large and very large. Each has one note, and it
	sounds under the body that fits it: kitten, horse, house. A stone shines for 40 seconds; when all three do, it hears its name. Alone one
	changes the body twice, two friends share it. As long as the land does not trust one enough only some of the stones sound.

		Chord.new(ctx, row) -> chord          row of a friend
		chord:Step(now, notes, heard, hums)   notes = 0 to 3: so many of its stones sound for me, the rest are holes in the chord; heard = it waits;
		                                      hums = it has been woken by a gong and I could call it, but never have: one after the other the
		                                      stones play its chord and light up, small, large, very large. Only a called one gives its light.
		chord:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Hills = ReplicatedStorage.Systems.Hills
local Config = require(Hills.Config)
local Event = require(Hills.Event)
local Worlds = require(ReplicatedStorage.Content.Worlds)

local Chord = {}
Chord.__index = Chord

local SHINE = 40
local NEAR = 420 -- so near they are there
local WIDE = { 6, 15, 34 }
local PITCH = { 1.5, 1.25, 1 }
local TALL = { 5, 17, 60 } -- where one size ends and the next begins

function Chord.new(ctx: any, row: any): any
	local self = setmetatable({ ctx = ctx, row = row, stones = {}, asked = -99, there = false }, Chord)
	local Land = ctx:Get("Land")
	for i, p in Config.STONES do
		local x, z = Event.world(row, p[1], p[2])
		self.stones[i] = { at = CFrame.new(x, Land:Floor(x, z), z), wide = WIDE[i], till = -99, press = 0 }
	end
	return self
end

function Chord:_show(on: boolean)
	if on == self.there then
		return
	end
	local Kit = self.ctx.World.Kit
	if on and not Kit:Expect({ "hollow/stone" }) then
		return
	end
	self.there = on
	for _, stone in self.stones do
		if on then
			stone.thing = Kit:Put("hollow/stone", stone.at, { scale = stone.wide / 10 })
			local ring = Instance.new("Part")
			ring.Name = "HillStone"
			ring.Shape = Enum.PartType.Cylinder
			ring.Size = Vector3.new(0.5, stone.wide * 0.8, stone.wide * 0.8)
			ring.Material = Enum.Material.Neon
			ring.Color = Worlds.ById[self.row.land].colours.accent
			ring.Anchored, ring.CastShadow = true, false
			ring.CanCollide, ring.CanQuery, ring.CanTouch = false, false, false
			ring.Transparency = 1
			ring.Parent = workspace
			stone.ring = ring
		else
			Kit:Drop(stone.thing)
			stone.ring:Destroy()
			stone.thing, stone.ring = nil, nil
		end
	end
end

-- Whoever of us stands on it with the body it was made for.
function Chord:_on(i: number): boolean
	local stone, Mount = self.stones[i], self.ctx:Get("Mount")
	if not Mount then
		return false
	end
	for _, player in Players:GetPlayers() do
		local body = Mount:Seen(player.UserId)
		if body then
			local size = 1
			while size <= 3 and body.tall > TALL[size] do
				size += 1
			end
			local off = (body.at - stone.at.Position) * Vector3.new(1, 0, 1)
			if size == i and off.Magnitude < stone.wide * 0.55 + 1 then
				return true
			end
		end
	end
	return false
end

function Chord:Step(now: number, notes: number, heard: boolean, hums: boolean?)
	local eye = workspace.CurrentCamera.CFrame.Position
	self:_show((eye - self.stones[2].at.Position).Magnitude < NEAR)
	if not self.there then
		return
	end
	local Stage, all = self.ctx.Stage, true
	if heard and not self.heard then -- half asleep it answers: it comes, only not at once
		Stage.Sound:Voice(self.row.line, "yawn", { kg = 4000, volume = 0.8 })
	end
	self.heard = heard
	for i, stone in self.stones do
		local on, ready = self:_on(i), i <= notes
		if on and not stone.on then
			local at = stone.at.Position
			if ready then
				Stage.Sound:Play("bell", { at = at, pitch = PITCH[i] })
				Stage.Sound:Voice(self.row.line, "happy", { kg = 10 ^ i, at = at })
				Stage.Fx:Burst("sparkle", at + Vector3.new(0, 1, 0), { size = i * 1.2 })
			else
				Stage.Sound:Play("thud", { at = at, body = i - 1 })
			end
		end
		stone.on = on
		if on and ready then
			stone.till = now + SHINE
		elseif not ready then
			stone.till = -99
		end
		local left = stone.till - now
		all = all and left > 0
		stone.press += ((if on then 0.6 else 0) - stone.press) * 0.25
		local down = CFrame.new(0, -stone.press, 0)
		stone.thing:PivotTo(stone.at * down)
		stone.ring.CFrame = stone.at
			* down
			* CFrame.new(0, 0.62 * stone.wide / 10 + 0.1, 0)
			* CFrame.Angles(0, 0, math.pi / 2)
		local turn = if hums and not heard then now * 1.4 % 6 - i + 1 else 9 -- 0 to 1: it is its turn
		if turn < 1 and turn >= 0 and now - (stone.hummed or -9) > 2 then
			stone.hummed = now
			local at = stone.at.Position + Vector3.new(0, 2, 0)
			Stage.Sound:Play("bell", { at = at, pitch = PITCH[i], volume = 0.5 })
			Stage.Fx:Burst("sparkle", at, { size = i * 1.5 })
		end
		-- Ready to be played they breathe a little light; one that has sounded shines, and blinks before it goes out.
		stone.ring.Transparency = if heard
			then 0.2 + 0.15 * math.sin(now * 1.6 - i * 0.8)
			elseif left > 6 then 0.1
			elseif left > 0 then 0.4 + 0.35 * math.sin(now * 9)
			elseif turn < 1 and turn >= 0 then 1 - 0.85 * math.sin(turn * math.pi)
			elseif ready then 0.84 + 0.08 * math.sin(now * 2 - i)
			else 1
	end
	if all and not heard and now - self.asked > 6 then
		self.asked = now
		task.spawn(function()
			self.ctx.Net:Request("Call", { land = self.row.land })
		end)
	end
end

function Chord:Destroy()
	self:_show(false)
end

return Chord
