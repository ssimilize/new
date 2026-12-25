--[[
	Stoker: head first. While he aims he scrapes the floor and steam comes out of his cap; over a kitten he simply runs, and against the wall he runs
	too. Then he sits there and sees stars, and somebody large may help him to fly.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rule = require(ReplicatedStorage.Systems.Train.Wagons.Stoker)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local STARS = Color3.fromRGB(255, 226, 90)

local Stoker = { Names = { "train/stoker", "train/fist", "train/coal" } }
Stoker.__index = Stoker

function Stoker.new(inside: any, n: number, _state: any): any
	local self = setmetatable({ inside = inside, n = n, time = 0, hit = 0, beat = 0 }, Stoker) :: any
	local at, Kit = inside:At(n), inside.ctx.World.Kit
	self.still = {}
	for i, spot in { { -8, 41 }, { 8, 40 }, { 8.4, 5 } } do
		self.still[i] = Kit:Put(
			"train/coal",
			at * CF(spot[1], 0, spot[2]) * TURN(0, i * 2, 0),
			{ parent = inside.folder }
		)
	end
	self.body = inside:Thing("train/stoker")
	self.fists = { inside:Thing("train/fist"), inside:Thing("train/fist") }
	self.feet = { inside:Thing("train/fist"), inside:Thing("train/fist") }
	self.x, self.z = 0, Rule.HOME
	return self
end

function Stoker:Step(dt: number, state: any, now: number, here: boolean)
	self.time += dt
	local time, inside, at = self.time, self.inside, self.inside:At(self.n)
	local x, z, u = Rule.at(state, now)
	local phase = state.phase
	local mx, mz, size = inside:Me(self.n)
	if phase ~= self.phase then
		self:_turns(phase, at * V(x, 3, z))
		self.phase = phase
	end
	local spot = at * V(x, 0, z)
	local up, lean, roll, turn, squash = 0, 0, 0, math.pi, 1
	local fists, feet = { V(4.6, 3, 1.4), V(-4.6, 3, 1.4) }, { V(2.2, 0.7, 0.4), V(-2.2, 0.7, 0.4) }
	if phase == "waits" or phase == "laughs" then
		up = math.abs(math.sin(time * 8)) * 0.8
		squash = 1 + 0.08 * math.sin(time * 16)
		fists = { V(4.4, 3.4 + up, 1), V(-4.4, 3.4 + up, 1) }
	elseif phase == "aims" then
		-- Follows her with his nose, scrapes, pulls back like a bow.
		turn = if here then math.clamp(math.atan2(x - mx, z - mz), -0.5, 0.5) + math.pi else math.pi
		lean = 0.3 * u
		spot += V(0, 0, 2.6 * u * u)
		squash = 1 - 0.12 * u + 0.02 * math.sin(time * 30) * u
		local scrape = (time * 2.6) % 1
		feet[1] = V(2.2, 0.7 + math.sin(scrape * math.pi) * 0.9, 1.6 - scrape * 2.6)
		if math.floor(time * 2.6) ~= self.beat then
			self.beat = math.floor(time * 2.6)
			inside:Say("rustle", spot, 0.7)
			inside.ctx.Stage.Fx:Burst("dust", spot, { size = 1.6 })
			inside.ctx.Stage.Fx:Burst("smoke", spot + V(0, 9, 0), { size = 1.2 })
		end
	elseif phase == "runs" then
		lean, squash = 0.75, 0.94
		up = math.abs(math.sin(time * 26)) * 0.7
		for side = 1, 2 do
			local a = time * 26 + side * math.pi
			feet[side] = V(feet[side].X, 0.8 + math.max(0, math.sin(a)) * 1.4, math.cos(a) * 2.2)
			fists[side] = V(if side == 1 then 4.4 else -4.4, 4, -2.4)
		end
		-- Over a small one he goes with a hop, and never knows it.
		if here and size == 0 and math.abs(mx - x) < 5 then
			up += 5.5 * math.max(0, 1 - math.abs(mz - z) / 7)
		end
	elseif phase == "dizzy" then
		up, lean, roll = -0.7, -0.24, 0.13 * math.sin(time * 2.3)
		squash = if u < 0.05 then 0.72 else 0.93 + 0.03 * math.sin(time * 4)
		feet = { V(2.6, 0.9, 3), V(-2.6, 0.9, 3) }
		fists = { V(4.8, 1, 0.4), V(-4.8, 1, 0.4) }
		if time - (self.starred or 0) > 0.7 then
			self.starred = time
			inside.ctx.Stage.Fx:Burst("dizzy", spot + V(0, 9.4, 0), { size = 1.8, colour = STARS })
		end
	elseif phase == "flies" then
		up = 26 * u * (1 - u)
		lean = u * 4 * math.pi
		squash = 1.1
	end
	-- What is asked for: small while he is wild, large while he sits.
	if here then
		local wants = nil
		if phase == "dizzy" then
			wants = if size ~= 1 then 1 else nil
		elseif phase == "aims" or phase == "waits" then
			wants = if size ~= 0 then 0 else nil
		end
		inside:Wants(if state.open then nil else wants)
		if phase == "dizzy" and size == 1 then
			inside:Hand("tap", self:_him(spot))
		else
			inside:Hand(nil)
		end
	end
	local base = CF(spot + V(0, 0.5 + up, 0)) * TURN(0, turn, 0)
	local whole = base * CF(0, 3.6, 0) * TURN(lean, 0, roll) * CF(0, -3.6, 0)
	self.body:Show(not (state.open and u >= 1))
	self.body:At(whole, 1, V(2 - squash, squash, 2 - squash))
	for side = 1, 2 do
		local shown = not (state.open and u >= 1)
		self.fists[side]:Show(shown)
		self.feet[side]:Show(shown)
		self.fists[side]:At(whole * CF(fists[side]), 1)
		self.feet[side]:At(
			CF(spot + V(0, math.max(0, up - 0.6), 0)) * TURN(0, turn, 0) * CF(feet[side]),
			0.72,
			V(1, 0.7, 1.3)
		)
	end
end

function Stoker:_him(spot: Vector3): any
	self.on = spot + V(0, 5, 0)
	if not self.finger then
		local Ghost = require(game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Tasks.Ghost)
		self.finger = Ghost.world(function()
			return self.on
		end)
	end
	return self.finger
end

function Stoker:_turns(phase: string, at: Vector3)
	local inside = self.inside
	local Stage = inside.ctx.Stage
	if phase == "runs" then
		inside:Say("honk", at, 0.7)
		Stage.Fx:Burst("dust", at - V(0, 3, 0), { size = 3 })
	elseif phase == "dizzy" then
		inside:Say("bang", at, 1.2, 0.9)
		inside:Say("bell", at, 0.6)
		Stage.Fx:Burst("impact", at + V(0, 2, -3), { size = 4 })
		Stage.Fx:Burst("stars", at + V(0, 4, 0), { size = 3 })
		Stage.Camera:Shake(0.45, at)
		Stage.Buzz("light")
	elseif phase == "laughs" then
		inside:Say("giggle", at, 0.6, 1.2)
	elseif phase == "aims" and self.phase then
		inside:Say("thud", at, 0.9)
		Stage.Camera:Shake(0.15, at)
	end
end

function Stoker:Fact(fact: any, mine: boolean)
	local inside = self.inside
	local at = inside:At(self.n) * V(self.x, 4, 12)
	if fact.what == "slip" then
		inside:Say("bounce", at, 0.9)
		if mine then
			inside.ctx.Stage.Fx:Burst("smack", at, { size = 2.6 })
			inside:Slip(self.n, fact.back)
		end
	elseif fact.what == "push" then
		inside:Say("launch", at, 0.8 + fact.n * 0.12)
		inside:Say("bullseye", at, 1)
		inside.ctx.Stage.Fx:Burst("smack", at, { size = 3 })
		if mine then
			inside.ctx.Stage.Buzz("light")
		end
	end
end

function Stoker:Destroy()
	for _, it in self.still do
		self.inside.ctx.World.Kit:Drop(it)
	end
	for _, one in { self.body, self.fists[1], self.fists[2], self.feet[1], self.feet[2] } do
		one:Destroy()
	end
	self.inside:Wants(nil)
	self.inside:Hand(nil)
end

return Stoker
