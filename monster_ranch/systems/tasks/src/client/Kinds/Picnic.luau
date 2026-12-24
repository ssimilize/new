--[[
	The picnic, as one sees it: a checked cloth, five good things, and ants with masks that come out of the grass in rows. A thump and they
	fly in high arcs; what they carried hops back onto the cloth. A thump too near, and one of the good things lies on its face.
]]
local Plan = require(game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Picnic)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local FOOD = {
	{ "toon/task_cherry", 0.62, 2 },
	{ "toon/task_marsh", 0.62, 1.8 },
	{ "toon/task_nut", 0.6, 1.9 },
	{ "toon/task_cherry", 0.5, 1.6 },
	{ "toon/task_marsh", 0.8, 2.3 },
}
local FLIES = 1.1 -- seconds an ant is in the air

local Picnic = {}
Picnic.__index = Picnic

function Picnic.new(shelf: any, place: any, state: any)
	local high = shelf.Ground(place.x, place.z)
	for n = 0, 7 do
		local a = n * math.pi / 4
		high = math.max(high, shelf.Ground(place.x + math.sin(a) * 9, place.z + math.cos(a) * 9))
	end
	local self = setmetatable({
		shelf = shelf,
		place = place,
		time = 0,
		base = CF(place.x, high, place.z) * TURN(0, place.turn or 0, 0),
		food = {},
		ants = {},
		hop = -9,
	}, Picnic) :: any
	self.cloth = shelf.Kit:Put("toon/task_cloth", self.base)
	for n, row in FOOD do
		local a = n * 2 * math.pi / #FOOD
		local r = if n == #FOOD then 0 else 5.6
		local at = self.base * CF(math.sin(a) * r, 0.5 + row[3], math.cos(a) * r) * TURN(0, n, 0)
		self.food[n] =
			{ at = at, now = at, up = row[3], model = shelf.Kit:Put(row[1], at, { scale = row[2] }) }
	end
	self:Show(state)
	return self
end

function Picnic:_clear()
	for _, ant in self.ants do
		self.shelf.Kit:Drop(ant.model)
	end
	self.ants = {}
end

function Picnic:_at(x: number, z: number): Vector3
	x, z = x + self.place.x, z + self.place.z
	return V(x, self.shelf.Ground(x, z), z)
end

function Picnic:Show(state: any)
	local now, stage = state.now, self.shelf.Stage
	if self.seed ~= now.seed then
		self:_clear()
		self.seed, self.plan = now.seed, Plan.make(now.seed)
		self.off, self.cakes = {}, {}
	end
	local flown = 0
	for n, when in now.off do
		if not self.off[n] then
			self.off[n] = when
			local ant = self.ants[n]
			local row, took = self.plan.ants[n], now.took[n]
			local x, z, home = Plan.ant(row, when, took and took.at)
			if ant and not home then
				ant.flung, ant.from = self.time, self:_at(x, z)
				ant.way = V(math.sin(row.a + n), 0, math.cos(row.a + n)) * 24
				flown += 1
			end
		end
	end
	if flown > 0 then
		stage.Sound:Play("bump", { at = self.base.Position, pitch = 1 + flown * 0.05 })
		stage.Sound:Play("giggle", { at = self.base.Position, pitch = 1.5, volume = 0.5 })
		stage.Buzz("light")
	end
	for n, cake in now.cakes do
		if self.cakes[n] ~= cake then
			local at = self.food[n].at.Position
			if cake == "there" and self.cakes[n] == "away" then
				stage.Sound:Play("land", { at = at, pitch = 1.5 })
				self.food[n].back = self.time
			elseif cake == "gone" then
				stage.Sound:Play("whoosh", { at = at, pitch = 0.6 })
			end
			self.cakes[n] = cake
		end
	end
	self.now, self.done = now, state.till ~= false
end

function Picnic:_walk(age: number)
	local shelf = self.shelf
	for n, row in self.plan.ants do
		local ant, took = self.ants[n], self.now.took[n]
		if self.off[n] and not (ant and ant.flung) or age < row.at then
			if ant then
				shelf.Kit:Drop(ant.model)
				self.ants[n] = nil
			end
			continue
		end
		if not ant then
			ant = { model = shelf.Kit:Put("toon/task_bandit", self.base, { scale = 1.25 }) }
			self.ants[n] = ant
		end
		if ant.flung then
			local t = (self.time - ant.flung) / FLIES
			if t >= 1 then
				shelf.Stage.Fx:Burst("dust", ant.from + ant.way, { size = 0.5 })
				shelf.Kit:Drop(ant.model)
				self.ants[n] = nil
			else
				ant.model:PivotTo(
					CF(ant.from + ant.way * t + V(0, math.sin(t * math.pi) * 15, 0)) * TURN(t * 11, n, t * 5)
				)
			end
			continue
		end
		local x, z = Plan.ant(row, age, took and took.at)
		local at = self:_at(x, z)
		local bob = math.abs(math.sin(self.time * 13 + n)) * 0.3
		ant.at = CF(at + V(0, bob + (if x * x + z * z < 121 then 0.6 else 0), 0))
			* TURN(0, row.a + (if took then 0 else math.pi), math.sin(self.time * 13 + n) * 0.08)
		ant.model:PivotTo(ant.at)
		if took and took.cake and self.cakes[took.cake] == "away" then
			self.food[took.cake].carried = ant.at * CF(0, 2.2 + self.food[took.cake].up, 0)
		end
	end
end

function Picnic:Step(dt: number)
	self.time += dt
	local time, now = self.time, self.now
	local age = if now.since then self.shelf.Now() - now.since else -1
	for _, food in self.food do
		food.carried = nil
	end
	self:_walk(age)
	for n, food in self.food do
		local cake, to = self.cakes[n], food.at
		if cake == "away" and food.carried then
			to = food.carried
		elseif cake == "flat" then
			to = food.at * CF(0, -food.up * 0.45, 0) * TURN(math.pi * 0.62, 0, 0.3)
		elseif cake == "gone" then
			to = food.at * CF(0, -30, 0)
		elseif self.done then
			to = food.at * CF(0, math.abs(math.sin(time * 7 + n)) * 1.6, 0)
		end
		local t = (time - self.hop) / 0.4
		if t < 1 and cake ~= "gone" then
			to *= CF(0, math.sin(t * math.pi) * 2.2, 0)
		end
		food.now = if cake == "gone" then to else food.now:Lerp(to, math.min(1, dt * 16))
		food.model:PivotTo(food.now)
	end
end

function Picnic:Oops(what: string)
	local stage = self.shelf.Stage
	if what == "shake" then
		self.hop = self.time
		stage.Sound:Play("splat", { at = self.base.Position })
		stage.Fx:Burst("crumbs", self.base.Position + V(0, 2, 0), { size = 1.6 })
		stage.Buzz("medium")
	elseif what == "eaten" then
		stage.Sound:Play("giggle", { at = self.base.Position, pitch = 1.6 })
		stage.Fx:Burst("crumbs", self.base.Position + V(0, 1, 0), { size = 1 })
	end
end

function Picnic:Feast(stars: number)
	local at = self.base.Position + V(0, 7, 0)
	self.shelf.Stage.Moment("bullseye", at)
	if stars > 0 then
		self.shelf.Stage.Fx:Confetti()
	end
	self.shelf.Stage.Sound:Play("cheer", { at = at })
	self.shelf.Stage.Buzz("medium")
end

function Picnic:Destroy()
	self:_clear()
	self.shelf.Kit:Drop(self.cloth)
	for _, food in self.food do
		self.shelf.Kit:Drop(food.model)
	end
end

return Picnic
