--[[
	Kitchen: his cook throws everything over his shoulder. The ring on the floor says where it will come down and for whom: a narrow one for a cup
	and a kitten, a wide one for a pot and a horse. What is caught flies on the rack over the door.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rule = require(ReplicatedStorage.Systems.Train.Wagons.Kitchen)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local FOLK = { toon = "nib", plush = "tuck", jelly = "drip" }
local DISH = { [0] = "train/cup", [1] = "train/pan" }
local TINT = { [0] = Color3.fromRGB(120, 225, 255), [1] = Color3.fromRGB(255, 170, 90) }
local COOK = V(-7.2, 5.9, 41)
local SHOWN = 3 -- so many seconds before it lands one sees the ring

local Kitchen = { Names = { "train/cup", "train/pan", "train/stove", "train/rack", "train/hoop" } }
Kitchen.__index = Kitchen

function Kitchen.new(inside: any, n: number, state: any): any
	local self = setmetatable(
		{ inside = inside, n = n, time = 0, dishes = {}, kept = {}, hat = nil, got = state.got },
		Kitchen
	) :: any
	local at, Kit = inside:At(n), inside.ctx.World.Kit
	self.still = {
		Kit:Put("train/stove", at * CF(-7.2, 0, 41.4) * TURN(0, math.pi, 0), { parent = inside.folder }),
		Kit:Put("train/rack", at * CF(0, 11.8, 44.2) * TURN(0, math.pi, 0), { parent = inside.folder }),
	}
	for size = 0, 1 do
		self.dishes[size] = {
			it = inside:Thing(DISH[size]),
			ring = inside:Thing("train/hoop", { shadow = false, colour = TINT[size] }),
		}
	end
	for i = 1, state.got do
		self:_keep(i, i % 2, nil)
	end
	self.cook = inside.ctx:Get("Folk"):Body(inside.folder, FOLK[inside.land])
	return self
end

function Kitchen:_keep(i: number, size: number, from: CFrame?)
	self.kept[i] = { it = self.inside:Thing(DISH[size]), size = size, from = from, t = if from then 0 else 1 }
end

function Kitchen:Step(dt: number, state: any, now: number, here: boolean)
	self.time += dt
	local inside, time, at = self.inside, self.time, self.inside:At(self.n)
	local x, z, mine = inside:Me(self.n)
	local round = state.round + 1
	local wants = nil
	local throws = false
	for size = 0, 1 do
		local dish = self.dishes[size]
		local on = state.start and not state.open
		local left = if on then Rule.lands(state, round) - now else 99
		on = on and left < SHOWN and left > -0.3
		dish.it:Show(on)
		dish.ring:Show(on)
		if not on then
			continue
		end
		local dx, dz = Rule.drop(state, round, size)
		local spot = at * V(dx, 0, dz)
		local t = math.clamp(1 - left / SHOWN, 0, 1)
		-- From his hands up to the ceiling, there it hangs for a moment and turns, then it falls.
		local fall = math.clamp(1 - left / Rule.FALL, 0, 1)
		local hand = at * (COOK + V(0, 4, 0))
		local up = math.clamp(t * 2.4, 0, 1)
		local high = spot + V(0, 12.4 - 3 * size, 0)
		local p = hand:Lerp(high, up) + V(0, math.sin(up * math.pi) * 1.4, 0)
		p = p:Lerp(spot + V(0, if size == 0 then 1.4 else 5, 0), fall * fall)
		throws = throws or up < 0.6
		dish.it:At(
			CF(p) * TURN(math.sin(time * 5) * 0.4, time * 4, math.sin(time * 6.3) * 0.4),
			if size == 0 then 1.25 else 0.85,
			V(1, 1 + 0.3 * fall * (1 - fall), 1)
		)
		local near = (dx - x) ^ 2 + (dz - z) ^ 2 < Rule.REACH[size] ^ 2
		local good = near and mine == size
		local beat = 1 + 0.07 * math.sin(time * 9) * (if good then 0.3 else 1)
		dish.ring:At(
			CF(spot + V(0, 0.35, 0)) * TURN(0, time, 0),
			Rule.REACH[size] / 3.5 * beat * (0.6 + 0.4 * math.min(1, t * 4))
		)
		if near and mine ~= size and here then
			wants = size
		end
		if self.hummed ~= round * 2 + size and fall > 0 then
			self.hummed = round * 2 + size
			inside:Say("whoosh", spot, if size == 0 then 1.6 else 1, 0.6)
		end
	end
	for i, one in self.kept do
		one.t = math.min(1, one.t + dt * 1.6)
		local to = at * CF((3.5 - i) * 3, 12.3, 44.2) * TURN(0, math.pi + 0.3 * math.sin(i * 5), 0)
		local cf = to
		if one.from and one.t < 1 then
			cf = one.from:Lerp(to, one.t) + V(0, 4 * 3 * one.t * (1 - one.t), 0)
		end
		one.it:At(
			cf * CF(0, if one.t < 1 then 0 else 0.1 * math.abs(math.sin(time * 5 + i)), 0),
			if one.size == 0 then 1 else 0.42
		)
	end
	-- A pot that has come down on somebody who was too small for it.
	if self.hat then
		self.hat.left -= dt
		local me = inside.ctx:Get("Mount"):Place()
		if self.hat.left <= 0 or not me then
			self.hat.it:Destroy()
			self.hat = nil
			inside:Say("pop", me and me.Position, 1.4)
		else
			self.hat.it:At(
				me
					* CF(0, 3.6 + 0.1 * math.sin(time * 17), 0)
					* TURN(math.pi, time * 3, 0.1 * math.sin(time * 13)),
				0.62
			)
		end
	end
	self.cook:Place(at * CF(COOK) * TURN(0, if throws then 0 else math.pi, 0))
	self.cook:Mood(if state.open then "cheer" elseif throws then "juggle" else "elggug")
	self.cook:Step(dt)
	if here then
		inside:Wants(if state.open then nil else wants)
	end
end

function Kitchen:Fact(fact: any, mine: boolean)
	local inside = self.inside
	if fact.what ~= "catch" and fact.what ~= "crash" then
		return
	end
	local dish = self.dishes[fact.size]
	local cf = dish.it.it:GetPivot()
	if fact.what == "catch" then
		self:_keep(fact.n, fact.size, cf)
		inside:Say("ding", cf.Position, 0.9 + fact.n * 0.12)
		inside:Say(if fact.size == 0 then "clink" else "clank", cf.Position, 1.1)
		inside.ctx.Stage.Fx:Burst("stars", cf.Position, { size = 1.8 })
		if mine then
			inside.ctx.Stage.Buzz("light")
		end
	else
		inside:Say(if fact.size == 0 then "clink" else "clank", cf.Position, 0.8)
		inside.ctx.Stage.Fx:Burst("dust", cf.Position, { size = 1.6 })
		if mine then
			if fact.size == 1 then
				inside:Say("bell", cf.Position, 0.7)
				if not self.hat then
					self.hat = { it = inside:Thing("train/pan"), left = 1.6 }
				end
			else
				inside.ctx.Stage.Fx:Burst("dizzy", cf.Position, { size = 1.4 })
			end
		end
	end
end

function Kitchen:Destroy()
	for _, it in self.still do
		self.inside.ctx.World.Kit:Drop(it)
	end
	for _, dish in self.dishes do
		dish.it:Destroy()
		dish.ring:Destroy()
	end
	for _, one in self.kept do
		one.it:Destroy()
	end
	if self.hat then
		self.hat.it:Destroy()
	end
	self.cook:Destroy()
	self.inside:Wants(nil)
end

return Kitchen
