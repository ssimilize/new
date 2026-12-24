--[[
	Any-size hide and seek, as one sees it: five who play sit around a stump with a blindfold on it. One counts, they burst apart. After
	that there is one bale too many beside the bales, and a tail sticks out of it. It giggles now and then, and when somebody
	comes near two eyes open in it and it trembles. Whoever is found trots back to the stump and cheers for the others.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Ease = require(ReplicatedStorage.Packages.Ease)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Seek)
local Count = require(script.Parent.Parent.Count)
local Thing = require(script.Parent.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local SHOW = 1.3 -- seconds one sees who it was before it runs back
local HELP = 35 -- seconds without a find: from then on the nearest one cannot keep quiet any more
local SHY = { 26, 38, 60 } -- studs at which it begins to tremble, by its size
local SIT = 1.4 -- studs a kitten sits at the stump: size 0

local Seek = {}
Seek.__index = Seek

function Seek.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		frame = frame,
		time = 0,
		rows = {},
		since = 0,
		laughs = -9,
		glad = -9,
	}, Seek) :: any
	self.stump = shelf.Kit:Put("toon/task_stump_count", frame)
	self:Show(state)
	return self
end

function Seek:_clear()
	for _, row in self.rows do
		self:_undress(row)
		row.thing:Destroy()
	end
	self.rows = {}
end

function Seek:_undress(row: any)
	for _, part in { "dress", "tail", "peek" } do
		if row[part] then
			self.shelf.Kit:Drop(row[part])
			row[part] = nil
		end
	end
end

function Seek:Show(state: any)
	local now, shelf = state.now, self.shelf
	if self.seed ~= now.seed then
		self:_clear()
		self.seed, self.now = now.seed, nil
		for n, plan in Plan.make(now.seed, self.place) do
			local a = (n - 3) * 0.72 + math.pi * 0.02
			local sits = self.frame * CF(math.sin(a) * 9, 0, math.cos(a) * 9)
			self.rows[n] = {
				plan = plan,
				at = V(plan.x, shelf.Ground(plan.x, plan.z), plan.z),
				sits = V(sits.X, shelf.Ground(sits.X, sits.Z), sits.Z),
				found = now.found["h" .. n] and -99 or nil,
				giggle = 3 + n * 1.7,
				blink = 2 + n * 1.1,
				thing = Thing.new(
					shelf,
					{ line = plan.line, form = 1, size = 2, own = false, still = true },
					1
				),
			}
		end
	end
	if now.at > 0 and (not self.now or self.now.at == 0) then
		self.since, self.told = self.time, 0
	end
	for n, row in self.rows do
		if now.found["h" .. n] and not row.found then
			row.found, self.since = self.time, self.time
			self:_unmask(row, now.found["h" .. n] == shelf.Me)
		end
	end
	self.now, self.done = table.clone(now), state.till ~= false
end

function Seek:_unmask(row: any, mine: boolean)
	local stage, size = self.shelf.Stage, row.plan.size
	local at = row.at + V(0, Big.SIZES[size + 1].studs * 0.5, 0)
	self:_undress(row)
	stage.Fx:Burst("poof", at, { size = 1 + size })
	stage.Fx:Burst("confetti", at, { size = 0.6 + size * 0.6 })
	stage.Sound:Voice(row.plan.line, "happy", { at = at, body = size, volume = 1 })
	stage.Sound:Play("pop", { at = at, pitch = if size == 0 then 1.6 else 1 })
	if mine then
		stage.Buzz("medium")
	end
end

-- How it looks while it hides: the thing itself, one too many, and what it has forgotten.
function Seek:_dress(row: any)
	local plan, Kit = row.plan, self.shelf.Kit
	row.stand = CF(row.at) * TURN(0, plan.r, 0)
	row.dress = Kit:Put(plan.recipe, row.stand, { scale = plan.scale })
	local studs = Big.SIZES[plan.size + 1].studs
	row.behind = CF(0, studs * 0.14, plan.wide * 0.3)
	row.tail = Kit:Put("toon/task_tail", row.stand * row.behind, { scale = 0.25 + studs * 0.055 })
end

function Seek:_hidden(row: any, dt: number, me: Vector3, lens: Vector3)
	local stage, plan, time = self.shelf.Stage, row.plan, self.time
	if not row.dress then
		self:_dress(row)
	end
	local far = ((row.at - me) * V(1, 0, 1)).Magnitude
	local shy = far < SHY[plan.size + 1] + plan.wide / 2
	row.giggle -= dt
	if row.giggle <= 0 then
		-- the longer nobody finds one, the less they can keep quiet
		row.giggle = (if self.nearest == row then 2.6 else 7) + (plan.x * 7) % 3
		row.shook = time
		stage.Sound:Play("giggle", { at = row.at, pitch = 1.7 - plan.size * 0.35 })
		if self.nearest == row then
			stage.Fx:Burst("stars", row.at + V(0, plan.tall + 1, 0), { size = 0.7 + plan.size * 0.5 })
		end
	end
	local since = time - (row.shook or -9)
	local shake = if since < 0.6
		then math.sin(since * 40) * 0.09 * (1 - since / 0.6)
		elseif shy then math.sin(time * 34) * 0.014
		else 0
	row.dress:PivotTo(row.stand * TURN(shake * 0.5, 0, shake))
	row.tail:PivotTo(
		row.stand
			* row.behind
			* TURN(0, math.sin(time * (if shy then 13 else 4)) * (if shy then 0.55 else 0.2), 0)
	)
	-- two eyes open, look at whoever comes, and are shut again
	row.blink -= dt
	if row.blink <= 0 then
		row.blink = if shy then 2.2 else 5
		row.opened = time
	end
	local open = time - (row.opened or -9) < 1
	if open and far < 150 then
		local studs = Big.SIZES[plan.size + 1].studs
		local scale = studs * 0.1
		local toward = (lens - row.at) * V(1, 0, 1)
		toward = if toward.Magnitude > 0.1 then toward.Unit else V(0, 0, 1)
		local middle = row.at + V(0, math.min(plan.tall * 0.55, studs * 0.6), 0) + toward * plan.wide * 0.36
		if not row.peek then
			row.peek = self.shelf.Kit:Put("toon/task_peek", CF(middle), { scale = scale })
		end
		row.peek:PivotTo(CF(middle) * TURN(0, math.atan2(toward.X, toward.Z), 0))
	elseif row.peek then
		self.shelf.Kit:Drop(row.peek)
		row.peek = nil
	end
end

function Seek:_sit(row: any, n: number, jolly: boolean)
	local look = math.atan2(self.frame.X - row.sits.X, self.frame.Z - row.sits.Z)
	local hop = math.max(0, math.sin(self.time * (if jolly then 8 else 3) + n * 1.3))
		* (if jolly then 1.4 else 0.35)
	row.thing:Place(
		CF(row.sits + V(0, hop, 0)) * TURN(0, look + math.sin(self.time * 1.1 + n) * 0.5, 0),
		2 * SIT
	)
end

function Seek:Step(dt: number)
	self.time += dt
	local time, shelf, now = self.time, self.shelf, self.now
	local me, lens = shelf.Mount:Place().Position, workspace.CurrentCamera.CFrame.Position
	local gone = if now.at > 0 then shelf.Now() - now.at else -1
	-- whoever counts hears it
	if gone >= 0 and gone < Plan.COUNT then
		local beat = math.floor(gone) + 1
		if beat ~= self.told then
			self.told = beat
			if (me - self.frame.Position).Magnitude < 90 then
				shelf.Stage.Sound:Note(beat, { volume = 0.9 })
				shelf.Stage.Buzz("light")
			end
		end
	end
	self.nearest = nil
	if gone > Plan.COUNT and time - self.since > HELP then
		local best = math.huge
		for _, row in self.rows do
			local far = (row.at - me).Magnitude
			if not row.found and far < best then
				self.nearest, best = row, far
			end
		end
	end
	for n, row in self.rows do
		if row.found then
			local since = time - row.found
			local studs = Big.SIZES[row.plan.size + 1].studs
			if since < SHOW then
				-- there it stands, as large as it had made itself, and laughs
				local t = math.min(1, since / 0.3)
				local look = math.atan2(row.at.X - me.X, row.at.Z - me.Z)
				row.thing:Place(
					CF(row.at + V(0, math.abs(math.sin(since * 9)) * studs * 0.16, 0)) * TURN(0, look, 0),
					studs * (0.6 + 0.4 * Ease.outBack(t))
				)
			elseif since < SHOW + 2.2 then
				-- small again and home in a few leaps
				local t = (since - SHOW) / 2.2
				local spot = row.at:Lerp(row.sits, t)
				local way = row.at - row.sits
				spot = V(spot.X, shelf.Ground(spot.X, spot.Z), spot.Z)
				row.thing:Place(
					CF(spot + V(0, math.abs(math.sin(t * math.pi * 7)) * 4, 0))
						* TURN(0, math.atan2(way.X, way.Z), 0),
					2 * SIT
				)
			else
				self:_sit(row, n, time - self.glad < 8)
			end
		elseif gone < 0 then
			self:_sit(row, n, false)
		elseif gone < 1.1 then
			-- they burst apart and shrink to nothing
			local out = row.at - row.sits
			local spot = row.sits + out.Unit * gone * 22
			spot = V(spot.X, shelf.Ground(spot.X, spot.Z), spot.Z)
			row.thing:Place(
				CF(spot + V(0, math.abs(math.sin(gone * 12)) * 2, 0)) * TURN(0, math.atan2(-out.X, -out.Z), 0),
				2 * SIT * math.max(0.15, 1 - gone / 1.2)
			)
		else
			if not row.away then
				row.away = true
				shelf.Stage.Fx:Burst("poof", row.thing.cframe.Position, { size = 0.6 })
			end
			row.thing:Place(CF(row.at.X, row.at.Y - 60, row.at.Z), 2 * SIT) -- out of the way until it is found
			if gone > Plan.COUNT - 0.6 then
				self:_hidden(row, dt, me, lens)
			end
		end
	end
	-- how many are home, over the stump
	if gone > Plan.COUNT and not self.done and (me - self.frame.Position).Magnitude < 260 then
		self.count = self.count or Count.new(shelf.ctx, "question", #self.rows)
		local home = 0
		for _, row in self.rows do
			home += if row.found then 1 else 0
		end
		self.count:Set(home)
	elseif self.count then
		self.count:Destroy()
		self.count = nil
	end
	local laugh = time - self.laughs
	self.stump:PivotTo(
		self.frame * TURN(0, 0, if laugh < 0.8 then math.sin(laugh * 20) * 0.1 * (0.8 - laugh) else 0)
	)
end

function Seek:Prompt(): string?
	return if self.now.at == 0 and not self.done then "question" else nil
end

function Seek:Oops(what: string)
	self.laughs = self.time
	local me = self.shelf.Mount:Place().Position
	local best, near = nil, math.huge
	for _, row in self.rows do
		local far = (row.at - me).Magnitude
		if not row.found and far < near then
			best, near = row, far
		end
	end
	if best then
		best.shook = self.time
		self.shelf.Stage.Sound:Play("giggle", { at = best.at, pitch = if what == "small" then 0.8 else 1.6 })
		self.shelf.Stage.Fx:Burst("dust", best.at, { size = 0.6 + best.plan.size * 0.5 })
	end
end

function Seek:Feast(_stars: number)
	self.glad = self.time
	local at = self.frame.Position + V(0, 9, 0)
	self.shelf.Stage.Moment("bullseye", self.shelf.Mount:Place().Position + V(0, 6, 0))
	self.shelf.Stage.Fx:Burst("confetti", at, { size = 3 })
	self.shelf.Stage.Buzz("heavy")
end

function Seek:Destroy()
	self:_clear()
	if self.count then
		self.count:Destroy()
	end
	self.shelf.Kit:Drop(self.stump)
end

return Seek
