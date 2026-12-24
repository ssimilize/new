--[[
	The pudding, as one sees it: a bowl as wide as a pond, three sweets in the middle of its skin, and at the rim somebody small who hops for them.
	Whoever is large there sees the crack run out from under her feet and hears it; small again, and it closes. A sweet that rolls over
	the rim jumps onto the plate beside the one who waits. Whoever breaks through comes out of it like a cork, and laughs.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Pudding)
local Thing = require(script.Parent.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local TOP = 1.2 -- the skin
local ASIDE = 8 -- studs from the rim to the one who waits
local JUMP = 0.9 -- seconds a sweet flies onto the pile
local PILE = { V(-5, 3.1, 2), V(5, 3.1, 2), V(0, 7.6, 2.5) }

local Pudding = {}
Pudding.__index = Pudding

function Pudding.new(shelf: any, place: any, state: any)
	-- it stands on the highest of the ground under it: nothing green looks through the skin
	local high = shelf.Ground(place.x, place.z)
	for n = 0, 11 do
		local a = n * math.pi / 6
		high =
			math.max(high, shelf.Ground(place.x + math.sin(a) * Plan.WIDE, place.z + math.cos(a) * Plan.WIDE))
	end
	local base = CF(place.x, high, place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		time = 0,
		base = CF(place.x, high, place.z),
		load = 0,
		dips = 0,
		sweets = {},
		holes = {},
		creaks = 0,
	}, Pudding) :: any
	self.bowl = shelf.Kit:Put("toon/task_pudding", base)
	self.ladle = shelf.Kit:Put("toon/task_ladle", base * TURN(0, 2.4, 0) * CF(0, TOP, 25))
	local out = base * V(0, 0, Plan.RIM + ASIDE)
	self.seat = CF(out.X, shelf.Ground(out.X, out.Z), out.Z) * TURN(0, place.turn or 0, 0)
	self:Show(state)
	return self
end

function Pudding:_clear()
	for _, list in { self.sweets, self.holes } do
		for _, one in list do
			self.shelf.Kit:Drop(one.model)
		end
	end
	self.sweets, self.holes = {}, {}
	if self.friend then
		self.friend:Destroy()
		self.friend = nil
	end
end

function Pudding:_on(x: number, z: number): Vector3
	return (self.base * CF(x, TOP, z)).Position
end

function Pudding:Show(state: any)
	local now, shelf = state.now, self.shelf
	local stage = shelf.Stage
	local fresh = self.seed ~= now.seed
	if fresh then
		self:_clear()
		self.seed, self.plan = now.seed, Plan.make(now.seed)
		self.friend =
			Thing.new(shelf, { line = self.plan.line, form = 1, size = 4, own = false, still = true }, 1)
		for n, row in now.sweets do
			self.sweets[n] = {
				model = shelf.Kit:Put(Plan.KINDS[row.kind].recipe, self.base),
				turn = TURN(0, n * 2, 0),
				dips = row.dips,
				x = row.x,
				z = row.z,
				landed = row.out ~= false,
			}
		end
	end
	self.now, self.done = now, state.till ~= false
	-- holes: new ones splash, old ones have a skin again
	local there = {}
	for _, hole in now.holes do
		there[hole.id] = true
		if not self.holes[hole.id] then
			local at = self:_on(hole.x, hole.z)
			self.holes[hole.id] =
				{ model = shelf.Kit:Put("toon/task_dip", CF(at) * TURN(0, hole.id * 1.7, 0)) }
			if not fresh then
				stage.Fx:Burst("splash", at, { size = 2.2 })
				stage.Sound:Play("splash", { at = at, pitch = 0.7 })
			end
		end
	end
	for id, one in self.holes do
		if not there[id] then
			shelf.Kit:Drop(one.model)
			self.holes[id] = nil
		end
	end
	if fresh then
		return
	end
	for n, row in now.sweets do
		local one = self.sweets[n]
		if row.dips > one.dips then
			one.dips = row.dips
			local at = self:_on(one.x, one.z)
			stage.Fx:Burst("splash", at, { size = 1.4 })
			stage.Sound:Play("splash", { at = at, pitch = 1.1 })
		elseif not row.out and row.since ~= one.since and row.vx * row.vx + row.vz * row.vz > 1 then
			local at = self:_on(row.x, row.z)
			stage.Fx:Burst("smack", at + V(0, 3, 0), { size = 1 })
			stage.Sound:Play("bounce", { at = at, pitch = if row.kind == "nut" then 0.8 else 1.2 })
			one.squash = self.time
		end
		one.since = row.since
	end
end

function Pudding:_roll(dt: number)
	local time, shelf = self.time, self.shelf
	for n, row in self.now.sweets do
		local one = self.sweets[n]
		local x, z, speed = Plan.at(row, shelf.Now())
		if row.out then
			one.out = one.out or time
			local t = if one.landed then 1 else math.min(1, (time - one.out) / JUMP)
			local to = (self.seat * PILE[n])
			if t < 1 then
				local from = self:_on(one.x, one.z) + V(0, Plan.BALL, 0)
				one.model:PivotTo(
					CF(from:Lerp(to, t) + V(0, math.sin(t * math.pi) * 12, 0)) * TURN(t * 8, t * 3, 0)
				)
			else
				if not one.landed then
					one.landed = true
					shelf.Stage.Sound:Play("land", { at = to, pitch = 0.9 + n * 0.15 })
					shelf.Stage.Fx:Burst("hearts", to + V(0, 3, 0), { size = 1 })
					self.glad = time
				end
				one.model:PivotTo(CF(to) * TURN(0, n * 1.3, 0.2))
			end
			continue
		end
		local under = row.since - shelf.Now() -- it has fallen in, and comes up again somewhere else
		if under > 0 then
			local rise = math.clamp(1 - under / 0.4, 0, 1)
			one.x, one.z = row.x, row.z
			one.model:PivotTo(CF(self:_on(row.x, row.z) + V(0, -8 + rise * (8 + Plan.BALL), 0)))
			continue
		end
		-- the news of a shove is a moment old: it catches up instead of jumping
		local ex, ez = x - one.x, z - one.z
		local far = math.sqrt(ex * ex + ez * ez)
		local go = math.min(far, math.max(speed * 1.6, 12) * dt)
		if far > 14 then
			go = far
		end
		if far > 0.001 then
			local dx, dz = ex / far * go, ez / far * go
			one.x, one.z = one.x + dx, one.z + dz
			if go > 0.001 then
				one.turn = CFrame.fromAxisAngle(V(dz, 0, -dx).Unit, go / Plan.BALL) * one.turn
			end
		end
		-- lying there it nods a little
		local nod = if speed < 1 then math.sin(time * 1.6 + n) * 0.05 else 0
		one.model:PivotTo(CF(self:_on(one.x, one.z) + V(0, Plan.BALL, 0)) * TURN(nod, 0, nod) * one.turn)
	end
end

-- What my own skin says: the same rule as on the server, only sooner.
function Pudding:_crack(dt: number)
	local shelf, me = self.shelf, self.shelf.Mount:Place().Position
	local x, z = me.X - self.place.x, me.Z - self.place.z
	local on = not self.done and x * x + z * z < Plan.WIDE * Plan.WIDE and me.Y - self.base.Position.Y < 7
	local size = if on then shelf.Size() else 0
	self.load = math.min(1, Plan.cracks(self.load, size, dt))
	self.near = x * x + z * z < (Plan.RIM + 4) ^ 2
	if self.load < 0.06 or not on then
		if self.crack then
			shelf.Kit:Drop(self.crack)
			self.crack, self.wide = nil, nil
		end
		self.creaks = 0
		return
	end
	-- in steps: every step is another scale of the same thing
	local wide = math.ceil(self.load * 5) / 5 * (0.7 + size * 0.45)
	if wide ~= self.wide then
		if self.crack then
			shelf.Kit:Drop(self.crack)
		end
		self.crack = shelf.Kit:Put("toon/task_crack", self.base, { scale = wide })
		if wide > (self.wide or 0) then
			local at = self:_on(x, z)
			shelf.Stage.Sound:Play(
				"creak",
				{ at = at, pitch = 1.5 - self.load * 0.5, volume = 0.4 + self.load * 0.6 }
			)
			shelf.Stage.Fx:Burst("crumbs", at, { size = 0.5 + self.load })
			shelf.Stage.Buzz("light")
			self.creaks += 1
		end
		self.wide = wide
	end
	local shake = if self.load > 0.6 then math.sin(self.time * 60) * 0.12 else 0
	self.crack:PivotTo(CF(self:_on(x + shake, z) + V(0, 0.04, 0)))
end

-- A finger for whoever has not found it out: small beside a sweet: grow. Large and it cracks: be small.
function Pudding:_hand()
	local size, want = self.shelf.Size(), nil :: number?
	local shoved = false
	for _, row in self.now.sweets do
		shoved = shoved or row.out ~= false
	end
	if self.near and not self.done and self.dips < 4 then
		if size > 0 and self.load > 0.45 then
			want = 0
		elseif size == 0 and not shoved and self.load == 0 then
			local me = self.shelf.Mount:Place().Position
			for _, one in self.sweets do
				if ((self:_on(one.x, one.z) - me) * V(1, 0, 1)).Magnitude < Plan.BALL + 3 then
					want = 1
				end
			end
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

function Pudding:_friend()
	local time = self.time
	local glad = self.done or self.glad and time - self.glad < 1.6
	local hop = math.abs(math.sin(time * (if glad then 8 else 3.2))) * (if glad then 3 else 1)
	-- it looks to where the nearest sweet rolls
	local best, least = self.base.Position, math.huge
	for n, one in self.sweets do
		local at = self:_on(one.x, one.z)
		local far = (at - self.seat.Position).Magnitude
		if not self.now.sweets[n].out and far < least then
			best, least = at, far
		end
	end
	local at = self.seat.Position
	local turn = math.atan2(at.X - best.X, at.Z - best.Z)
	self.friend:Place(
		CF(at + V(0, hop, 0)) * TURN(0, turn, math.sin(time * 6) * (if glad then 0.16 else 0.04)),
		4.5
	)
	local mood = if glad then "happy" else "hungry"
	if mood ~= self.mood then
		self.mood = mood
		self.friend.model:Mood(mood)
		if glad then
			self.shelf.Stage.Sound:Voice(self.plan.line, "happy", { at = at, body = 0 })
		end
	end
end

function Pudding:Step(dt: number)
	self.time += dt
	self:_roll(dt)
	self:_crack(dt)
	self:_hand()
	self:_friend()
	local tip = Ease.outCubic(math.min(1, self.load))
	self.ladle:PivotTo(
		self.base
			* TURN(0, (self.place.turn or 0) + 2.4, 0)
			* CF(0, TOP, 25)
			* TURN(math.sin(self.time * 1.1) * 0.015, 0, tip * 0.05 * math.sin(self.time * 30))
	)
end

function Pudding:Oops(what: string)
	if what ~= "dip" then
		return
	end
	self.dips += 1
	self.load = 0
	local shelf = self.shelf
	local stage, me = shelf.Stage, shelf.Mount:Place().Position
	local x, z = me.X - self.place.x, me.Z - self.place.z
	local far = math.max(1, math.sqrt(x * x + z * z))
	-- out again in a bow over the rim, wherever it was
	local out = (Plan.RIM + 8 - far) / 1.1
	shelf.Mount:Fling(52, x / far * out, z / far * out)
	stage.Fx:Burst("splash", me, { size = 3 })
	stage.Sound:Play("splash", { at = me, pitch = 0.8 })
	stage.Sound:Play("giggle", { at = me })
	stage.Buzz("medium")
end

function Pudding:Feast(stars: number)
	local at = self.seat.Position + V(0, 8, 0)
	self.shelf.Stage.Moment("bullseye", at)
	if stars > 0 then
		self.shelf.Stage.Fx:Confetti()
	end
	self.shelf.Stage.Sound:Play("cheer", { at = at })
	self.shelf.Stage.Buzz("medium")
end

function Pudding:Destroy()
	self:_clear()
	if self.points then
		self.points()
	end
	for _, one in { self.bowl, self.ladle, self.crack } do
		self.shelf.Kit:Drop(one)
	end
end

return Pudding
