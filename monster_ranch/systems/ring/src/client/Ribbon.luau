--[[
	Ribbon: lights that fly from one to the other, one after the other on one curve; and the tail of light behind a kitten
	that runs up a hill.

		ribbon:Fly(from, to, count, fn(left, arrived))      ribbon:Tail(fighter)  (0.95 s)      ribbon:Step(dt)
]]

local Track = require(script.Parent.Track)
local GOLD = Color3.fromRGB(255, 200, 60)
local HIDDEN = CFrame.new(0, -9000, 0)
local FLIGHT, GAP = 0.75, 0.11

local Ribbon = {}
Ribbon.__index = Ribbon

function Ribbon.new(ctx, stand, folder)
	return setmetatable(
		{ ctx = ctx, stand = stand, folder = folder, orbs = {}, flying = {}, tail = nil },
		Ribbon
	)
end

function Ribbon:_orb(): Part
	local orb = table.remove(self.orbs)
	if not orb then
		orb = Instance.new("Part")
		orb.Name, orb.Shape, orb.Material = "Flying", Enum.PartType.Ball, Enum.Material.Neon
		orb.Color = GOLD
		orb.Anchored, orb.CanCollide, orb.CanQuery, orb.CanTouch, orb.CastShadow =
			true, false, false, false, false
		orb.Parent = self.folder
	end
	return orb
end

function Ribbon:Fly(from, to, count: number, tell: (number, number) -> ())
	local arrived = 0
	for i = 1, count do
		table.insert(self.flying, {
			t = -GAP * (i - 1),
			from = from,
			to = to,
			index = i,
			start = function()
				tell(count - i, arrived)
			end,
			done = function()
				arrived += 1
				tell(0, arrived)
				self.ctx.Stage.Sound:Play("light", { count = i })
			end,
		})
	end
end

function Ribbon:Tail(fighter)
	if self.tail then
		self.tail.trail:Stop()
		table.insert(self.orbs, self.tail.orb)
	end
	local orb = self:_orb()
	self.tail = {
		orb = orb,
		fighter = fighter,
		t = 0,
		trail = self.ctx.Stage.Fx:Trail(orb, { colour = GOLD, width = 1, life = 0.35, glow = 0.7 }),
	}
end

function Ribbon:Step(dt: number)
	local stand = self.stand
	for i = #self.flying, 1, -1 do
		local one = self.flying[i]
		one.t += dt
		if one.t >= 0 and not one.orb then
			one.orb = self:_orb()
			one.a = one.from.at + Vector3.new(0, one.from.tall * 0.6, 0)
			one.start()
		end
		if one.orb then
			local u = Track.at(one.t, { 0, 0, "both", FLIGHT, 1 })
			local b = one.to.at + Vector3.new(0, one.to.tall * 0.5, 0)
			local high = one.a:Lerp(b, 0.5)
				+ Vector3.new(0, 0.3 * (one.a - b).Magnitude + 0.5 * one.to.tall, 0)
			local at = one.a:Lerp(high, u):Lerp(high:Lerp(b, u), u)
			local size = at.Magnitude * 0.03 -- the lens stands over 0, 0
			one.orb.Size = Vector3.one * size
			one.orb.CFrame = stand:Frame(CFrame.new(at))
			if not one.trail then
				one.trail = self.ctx.Stage.Fx:Trail(
					one.orb,
					{ colour = GOLD, width = size * 0.8, life = 0.45, glow = 0.8 }
				)
			end
			if one.t >= FLIGHT then
				one.trail:Stop()
				one.orb.CFrame = HIDDEN
				table.insert(self.orbs, one.orb)
				table.remove(self.flying, i)
				one.done()
			end
		end
	end
	local tail = self.tail
	if tail then
		tail.t += dt
		tail.orb.Size = Vector3.one * 0.05
		tail.orb.CFrame =
			stand:Frame(CFrame.new(tail.fighter.at + Vector3.new(0, tail.fighter.tall * 0.5, 0)))
		if tail.t > 1.1 then
			tail.trail:Stop()
			tail.orb.CFrame = HIDDEN
			table.insert(self.orbs, tail.orb)
			self.tail = nil
		end
	end
end

function Ribbon:Destroy()
	for _, one in self.flying do
		if one.trail then
			one.trail:Stop()
			one.orb:Destroy()
		end
	end
	if self.tail then
		self.tail.trail:Stop()
		self.tail.orb:Destroy()
	end
	for _, orb in self.orbs do
		orb:Destroy()
	end
	self.flying, self.orbs, self.tail = {}, {}, nil
end

return Ribbon
