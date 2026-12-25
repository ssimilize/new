--[[
	Washed away, as one sees it: the stone in the middle of the brook, and round the bend come a mouse in a nutshell, a sheep in a tub, a snail in
	something still larger. Whoever is caught flies onto the bank in an arc and waits there for the others; whoever is not topples
	over, or drifts by and waves.
]]
local Plan = require(game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Boats)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
-- recipe, how large, how high it stands in its boat; and how large the boat is
local CREW = {
	{ "toon/task_guest", 0.62, 0.1, 1.1 },
	{ "toon/sheep", 0.85, 0.2, 2.5 },
	{ "toon/task_snail", 0.72, 0.3, 4 },
}
local FLIES = 0.8

local Boats = {}
Boats.__index = Boats

function Boats.new(shelf: any, place: any, state: any)
	local self = setmetatable(
		{ shelf = shelf, place = place, time = 0, afloat = {}, ashore = {}, tries = 0 },
		Boats
	) :: any
	-- the way of the brook, by studs past the stone
	local x, z = place.x, place.z
	self.way = {}
	local long, last = 0, nil
	for _, row in place.way do
		local at = V(row[1], 0, row[2])
		long += if last then (at - last).Magnitude else 0
		table.insert(self.way, { at = at, long = long })
		last = at
	end
	local zero, near = 0, math.huge
	for _, row in self.way do
		local far = (row.at - V(x, 0, z)).Magnitude
		if far < near then
			zero, near = row.long, far
		end
	end
	for _, row in self.way do
		row.long -= zero
	end
	self.stone = shelf.Kit:Put("toon/task_stone", CF(x + 3, -3.9, z) * TURN(0, 0.6, 0), { scale = 0.8 })
	self.stumps = {}
	for _, row in place.stumps do
		local at = V(x + row[1], 0, z + row[2])
		table.insert(
			self.stumps,
			shelf.Kit:Put(
				"toon/task_stump",
				CF(at.X, shelf.Ground(at.X, at.Z), at.Z) * TURN(0, row[3], 0),
				{ scale = 0.7 }
			)
		)
	end
	self:Show(state)
	return self
end

function Boats:_drop(one: any)
	self.shelf.Kit:Drop(one.boat)
	self.shelf.Kit:Drop(one.who)
end

function Boats:_clear()
	for _, list in { self.afloat, self.ashore } do
		for _, one in list do
			self:_drop(one)
		end
	end
	self.afloat, self.ashore = {}, {}
end

-- The place on the brook, s studs past the stone, and where it flows.
function Boats:_at(s: number): CFrame
	local way = self.way
	for n = 1, #way - 1 do
		local a, b = way[n], way[n + 1]
		if s <= b.long or n == #way - 1 then
			local at = a.at:Lerp(b.at, (s - a.long) / (b.long - a.long))
			return CFrame.lookAt(at, at + (b.at - a.at))
		end
	end
	return CF()
end

-- Where the n-th one waits: in a row on the bank.
function Boats:_bank(n: number): CFrame
	local bank = self.place.bank
	local x = self.place.x + bank[1] + ((n - 1) % 2) * 7
	local z = self.place.z + bank[2] + (n - 1) * 6.5
	return CF(x, self.shelf.Ground(x, z), z) * TURN(0, -math.pi / 2, 0)
end

function Boats:_crew(size: number, at: CFrame): any
	local crew, Kit = CREW[size + 1], self.shelf.Kit
	return {
		size = size,
		crew = crew,
		born = self.time,
		boat = Kit:Put("toon/task_boat", at, { scale = crew[4] }),
		who = Kit:Put(crew[1], at, { scale = crew[2] }),
	} :: any
end

function Boats:Show(state: any)
	local now, stage = state.now, self.shelf.Stage
	if self.seed ~= now.seed or self.now and self.now.since and not now.since then
		self:_clear()
		self.seed, self.plan, self.ends = now.seed, Plan.make(now.seed), {}
	end
	for i, what in now.ends do
		if self.ends[i] then
			continue
		end
		self.ends[i] = what
		local one = self.afloat[i]
		if not one then
			if what == "caught" then
				-- fetched before I came: it sits on the bank already
				local row = now.run[i]
				one = self:_crew(self.plan.boats[row[1]], CF(0, -50, 0))
				table.insert(self.ashore, one)
				one.to = self:_bank(#self.ashore)
				one.from, one.since, one.landed = one.to, self.time - FLIES, true
			end
			continue
		end
		local at = one.at.Position
		if what == "caught" then
			self.afloat[i] = nil
			one.from, one.since = one.at, self.time
			table.insert(self.ashore, one)
			one.to = self:_bank(#self.ashore)
			stage.Sound:Play("whoosh", { at = at, pitch = 1.2 })
			stage.Sound:Play("pick", { at = at, pitch = 0.8 + now.saved * 0.1 })
			stage.Fx:Burst("splash", at, { size = 0.6 + one.size })
			stage.Buzz("light")
		else
			one.ends, one.since = what, self.time
			if what ~= "by" then
				stage.Sound:Play(if what == "wave" then "splash" else "bump", { at = at })
				stage.Fx:Burst("splash", at, { size = 1 + one.size })
			end
		end
	end
	self.now, self.done = now, state.till ~= false
end

function Boats:_hand()
	local want: number? = nil
	local row = self.now.run[self.now.next]
	if row and self.now.saved < 3 and not self.done then
		local me, own = self.shelf.Mount:Place().Position, self.shelf.Size()
		local s = Plan.along(row, self.shelf.Now())
		local size = self.plan.boats[row[1]]
		if
			s > -24
			and s < 0
			and size ~= own
			and ((me - V(self.place.x, 0, self.place.z)) * V(1, 0, 1)).Magnitude < Plan.REACH
		then
			want = size
		end
	end
	if want ~= self.wants then
		self.wants = want
		if self.points then
			self.points()
			self.points = nil
		end
		local Hud = want and self.shelf.ctx:Get("Hud")
		if Hud then
			self.points = Hud:Finger("tap", want, 0)
		end
	end
end

function Boats:Step(dt: number)
	self.time += dt
	local time, now, shelf = self.time, self.shelf.Now(), self.shelf
	local first, last = self.way[1].long, self.way[#self.way].long
	for i, row in self.now.run do
		local s = Plan.along(row, now)
		local one = self.afloat[i]
		if
			s > first
			and s < last
			and not one
			and (not self.ends[i] or self.ends[i] == "by")
			and not self.done
		then
			one = self:_crew(self.plan.boats[row[1]], CF(0, -50, 0))
			self.afloat[i] = one
		end
		if one then
			if s >= last or self.done then
				self:_drop(one)
				self.afloat[i] = nil
				continue
			end
			local bob = math.sin(time * 2.6 + i) * 0.14 * (1 + one.size)
			-- it rises out of the reeds, and dives into them again
			local sink = math.max(0, 1 - (s - first) / 8, 1 - (last - s) / 8) * (4 + one.size * 7)
			one.at = self:_at(s)
				* CF(5.5 + one.size * 0.5, bob - sink, 0)
				* TURN(0, math.sin(time * 1.1 + i) * 0.3, bob * 0.35)
			local spin = CF()
			if one.ends == "wave" then
				spin = TURN(0, 0, math.min(1, (time - one.since) * 2.4) * math.pi)
			elseif one.ends == "knock" then
				spin = TURN(0, (time - one.since) * 6 * math.max(0, 1 - (time - one.since)), 0)
			end
			one.boat:PivotTo(one.at * spin)
			if one.ends == "wave" then
				-- it paddles beside its boat
				one.who:PivotTo(
					one.at
						* CF(2 + one.size * 2, -1 - one.size * 0.8, 0)
						* TURN(-0.3, math.pi, math.sin(time * 9) * 0.2)
				)
			else
				local hop = if one.ends then 0 else math.max(0, math.sin(time * 5 + i)) * 0.4
				one.who:PivotTo(one.at * CF(0, one.crew[3] * one.crew[4] + hop, 0) * TURN(0, math.pi, 0))
			end
		end
	end
	for n, one in self.ashore do
		local t = math.min(1, (time - one.since) / FLIES)
		local at = one.from:Lerp(one.to, t) * CF(0, math.sin(t * math.pi) * 16, 0)
		if t < 1 then
			one.boat:PivotTo(at * TURN(t * math.pi * 2, 0, 0))
			one.who:PivotTo(at * CF(0, one.crew[3] * one.crew[4], 0) * TURN(t * math.pi * 2, 0, 0))
		else
			if not one.landed then
				one.landed = true
				shelf.Stage.Sound:Play("land", { at = one.to.Position, pitch = 1.5 - one.size * 0.35 })
				shelf.Stage.Fx:Burst("dust", one.to.Position, { size = 0.6 + one.size * 0.5 })
			end
			local hop = math.abs(math.sin(time * (if self.done then 7 else 3.4) + n))
				* (if self.done then 2.2 else 0.7)
			one.boat:PivotTo(one.to * CF(0, 0.9 * one.crew[4], 0) * CF(0, 0, 0))
			one.who:PivotTo(one.to * CF(0, 0.6 * one.crew[4] + hop, 0))
		end
	end
	self:_hand()
end

function Boats:Oops(what: string)
	if what == "knock" and not self.shelf.Mount:Busy() then
		local bank = V(self.place.bank[1], 0, self.place.bank[2]).Unit
		self.shelf.Mount:Fling(44, bank.X * -14, bank.Z * -14)
		self.shelf.Stage.Buzz("medium")
	end
end

function Boats:Feast(stars: number)
	local at = self:_bank(4).Position + V(0, 8, 0)
	self.shelf.Stage.Moment("bullseye", at)
	if stars > 0 then
		self.shelf.Stage.Fx:Confetti()
	end
	self.shelf.Stage.Sound:Play("cheer", { at = at })
	self.shelf.Stage.Buzz("medium")
end

function Boats:Destroy()
	self:_clear()
	if self.points then
		self.points()
	end
	self.shelf.Kit:Drop(self.stone)
	for _, stump in self.stumps do
		self.shelf.Kit:Drop(stump)
	end
end

return Boats
