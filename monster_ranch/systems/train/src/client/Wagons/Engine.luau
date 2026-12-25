--[[
	Engine: the machine that swallows Big, and he who believes that he steers it. Its mouth breathes in the size it is hungry for; the trick of a monster
	of that size goes down the wrong way. Hic: everything in the room hops, first of all his hat.
]]
local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local MOUTH = { [0] = 0.5, [1] = 1.15 }

local Engine = { Names = { "train/machine", "train/lips", "train/tank", "train/lever", "train/stool" } }
Engine.__index = Engine

function Engine.new(inside: any, n: number, _state: any): any
	local self = setmetatable(
		{ inside = inside, n = n, time = 0, hic = 0, burp = 0, wide = 1, last = 0 },
		Engine
	) :: any
	local at = inside:At(n)
	self.at = at
	self.machine, self.lips = inside:Thing("train/machine"), inside:Thing("train/lips")
	self.tanks, self.levers = {}, {}
	for i, x in { -8.4, 8.4 } do
		self.tanks[i] = { it = inside:Thing("train/tank"), at = at * CF(x, 0, 30) }
	end
	self.stool = inside:Thing("train/stool")
	self.levers[1], self.levers[2] = inside:Thing("train/lever"), inside:Thing("train/lever")
	self.baron = inside.ctx:Get("Folk"):Body(inside.folder, "baron")
	self.baron:Grow("hat", 1.35)
	self.draw = inside.ctx.Stage.Fx:Loop(
		"sparkle",
		self:_mouth(),
		{ size = 2, colour = Color3.fromRGB(255, 210, 80) }
	)
	return self
end

function Engine:_mouth(): any
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.Transparency =
		"TrainMouth", true, false, false, false, 1
	part.Size, part.CFrame, part.Parent = V(3, 3, 1), self.at * CF(0, 6.4, 30), self.inside.folder
	self.part = part
	return part
end

function Engine:Step(dt: number, state: any, now: number, here: boolean)
	self.time += dt
	local time, at, inside = self.time, self.at, self.inside
	self.hic = math.max(0, self.hic - dt * 1.1)
	self.burp = math.max(0, self.burp - dt * 1.6)
	local want = state.mouths[state.n + 1]
	local popped = state.open
	local blow = if popped then math.min(1, (now - state.at) / 1.5) else 0
	local jump = self.hic * math.sin(self.hic * 14)
	local breath = math.sin(time * (2.2 + state.n * 0.9))
	local form = V(
		1 + 0.03 * breath - 0.2 * jump + blow * 0.35,
		1 - 0.03 * breath + 0.26 * jump + blow * 0.25,
		1 + blow * 0.3
	)
	local shiver = (state.n * 0.02 + blow * 0.12) * math.sin(time * 41)
	self.machine:At(at * CF(shiver, math.max(0, jump) * 1.6, 42) * TURN(0, math.pi, shiver * 0.3), 1, form)
	local wide = if popped
		then 1.5
		else MOUTH[want or 0] * (1 + 0.09 * math.sin(time * 5)) * (1 - 0.6 * self.burp)
	self.wide += (wide - self.wide) * math.min(1, dt * 9)
	self.lips:At(
		at * CF(shiver, 6.4 * form.Y + math.max(0, jump) * 1.6, 35.2 - blow * 2) * TURN(0, math.pi, 0),
		self.wide,
		V(1, 1, 1 + self.burp)
	)
	for i, tank in self.tanks do
		tank.it:At(
			tank.at * TURN(0, 0, 0.03 * math.sin(time * 6 + i * 3) * (1 + state.n) + jump * 0.12),
			1,
			V(1, 1 + 0.08 * jump, 1)
		)
	end
	-- He: on three cushions, both hands at levers that do nothing.
	local seat = at * CF(7.4, 0, 21)
	self.stool:At(seat, 1, V(1, 1 - 0.1 * jump, 1))
	for i, lever in self.levers do
		lever:At(at * CF(4.4, 0, 18 + i * 2.6) * TURN(0.5 * math.sin(time * 4 + i * 3), math.pi / 2, 0))
	end
	local baron = self.baron
	baron:Place(at * CF(7.4, 4.4 + math.max(0, jump) * 5, 21) * TURN(0, if self.hic > 0 then 2.4 else 0.6, 0))
	baron:Mood(
		if popped
			then "duck"
			elseif self.burp > 0 then "laugh"
			elseif self.hic > 0.2 then "brim"
			elseif state.n > 0 then "sulk"
			else "puff"
	)
	local me = inside.ctx:Get("Mount"):Place()
	baron:Look(me and me.Position + V(0, 3, 0) or nil)
	baron:Step(dt)
	self.draw:Set(if popped then 0 else 0.8)
	if popped and not self.over then
		self.over = true
		inside:Say("wobble", at.Position + V(0, 6, 30), 0.8)
	end
	if here then
		local _, z, size = inside:Me(self.n)
		inside:Wants(if not popped and want ~= size and z > 2 then want else nil)
		local Hud = inside.ctx:Get("Hud")
		if not popped and want == size and z > 8 and Hud then
			-- Nothing left to choose: the button with its power.
			inside:Hand("tap", function()
				local gui = Hud:Find("power")
				return if gui then gui.AbsolutePosition + gui.AbsoluteSize * Vector2.new(0.5, 0.5) else nil
			end)
		else
			inside:Hand(nil)
		end
	end
end

function Engine:Fact(fact: any)
	local inside = self.inside
	local at = (self.at * CF(0, 7, 34)).Position
	local Stage = inside.ctx.Stage
	if fact.what == "hic" then
		self.hic = 1
		inside:Say("burp", at, 1.5 - fact.n * 0.2, 1.3)
		inside:Say("bubble", at, 0.8)
		Stage.Fx:Burst("bubbles", at, { size = 4, colour = Color3.fromRGB(255, 205, 70) })
		Stage.Fx:Burst("stars", at, { size = 3 })
		Stage.Camera:Shake(0.25 + 0.12 * fact.n, at)
		Stage.Buzz("light")
		self.baron:Hop(3)
	elseif fact.what == "burp" then
		self.burp = 1
		inside:Say("burp", at, 0.7)
		Stage.Fx:Burst("poof", at, { size = 2 })
	end
end

function Engine:Destroy()
	self.draw:Stop()
	self.part:Destroy()
	for _, one in
		{
			self.machine,
			self.lips,
			self.stool,
			self.tanks[1].it,
			self.tanks[2].it,
			self.levers[1],
			self.levers[2],
		}
	do
		one:Destroy()
	end
	self.baron:Destroy()
	self.inside:Wants(nil)
	self.inside:Hand(nil)
end

return Engine
