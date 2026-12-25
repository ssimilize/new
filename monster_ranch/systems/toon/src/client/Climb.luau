--[[
	Climb: up the beanstalk, and what is on top. A leaf bends under whoever is large, and the leaf it would throw her to glints on every second
	beat; when she pours herself small it lets go, and she flies up round the stalk (shared/Stalk). The knots she passes wake up.
	On top: the flower, shut or open for the whole land, and the small cloud that goes by one's weight.

	  Climb.new(ctx) -> climb      climb:Popped(size, was)      climb:Step(dt, at, beat, near)      climb:Rings(user)  somebody is on top
	  climb.trip                   nil or { flight, n, t }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Shared = ReplicatedStorage.Systems.Toon
local Tells = require(script.Parent.Tells)
local Config = require(Shared.Config)
local Stalk = require(Shared.Stalk)

local S = Config.STALK
local AXIS = Vector3.new(S.x, 0, S.z)
local FLOWER = CFrame.new(S.x, S.top - 0.6, S.z) * CFrame.Angles(0, S.front, 0)
local TALL = 1.5 -- of the flower
local AWAKE = 6 -- seconds
local STILL = 0.12 -- so long she has to stand on a leaf before it knows her

local Climb = {}
Climb.__index = Climb

local function pitch(note: number): number
	return 2 ^ (note / 12) * 0.5
end

function Climb.new(ctx: any): any
	return setmetatable({
		ctx = ctx,
		Mount = ctx:Get("Mount"),
		Land = ctx:Get("Land"),
		tells = Tells.new(ctx),
		trip = nil :: any,
		stands = nil :: any, -- { n, t }
		bends = {}, -- [n] = { a, v }
		knots = nil :: any,
		beat = 0,
		visited = false,
		time = 0,
	}, Climb)
end

function Climb:Popped(size: number, was: number)
	local on = self.stands
	if self.trip or not on or on.t < STILL or size >= was or self.Mount:Busy() then
		return
	end
	self:Fly(on.n, was - size)
end

function Climb:Fly(from: number, lost: number)
	local Stage = self.ctx.Stage
	local at = self.Mount:Place().Position
	local n, golden = Stalk.goal(from, lost, Stage.LandBeat())
	self.Mount:Take("stalk", function() -- somebody else has her now
		if self.trip then
			self.trip = nil
			self.film:Release(0.5)
			self.film = nil
		end
	end)
	self.trip = { flight = Stalk.flight(at.X, at.Y, at.Z, n), n = n, t = 0, golden = golden, last = at }
	self.carry = { hero = nil, body = CFrame.new(at), pose = "ride", studs = 2 }
	self.stands = nil
	local bend = self.bends[from]
	if bend then
		bend.v = -3.2 -- it snaps up
	end
	Stage.Sound:Play("whoosh", { at = at, pitch = 1.1 })
	Stage.Sound:Play("bounce", { at = at, pitch = 1.3 })
	Stage.Fx:Burst("wave", at, { size = 5 })
	if golden then
		Stage.Sound:Play("perfect", { at = at })
		Stage.Fx:Burst("stars", at, { size = 5 })
		Stage.Buzz("heavy")
	else
		Stage.Buzz("light")
	end
	local Camera = Stage.Camera
	local eye = math.atan2(at.X - S.x, at.Z - S.z)
	self.film = self.film
		or Camera:Take({
			name = "ToonStalk",
			priority = 6,
			blend = 0.35,
			step = function(dt)
				-- From outside, a little behind her on the way round: the stalk behind her, the land under both.
				local body = self.carry.body.Position
				local a = math.atan2(body.X - S.x, body.Z - S.z)
				eye += ((a + 0.35 - eye + math.pi) % (2 * math.pi) - math.pi) * math.min(
					(dt or 1 / 60) * 5,
					1
				)
				local out = Vector3.new(math.sin(eye), 0, math.cos(eye))
				local r = (body - AXIS).Magnitude
				return Camera.look(
					Vector3.new(S.x, body.Y + 9, S.z) + out * (math.min(r, 90) + 34),
					body + Vector3.new(0, 5, 0)
				),
					76,
					body
			end,
		})
end

function Climb:_wake(knot: any)
	knot.till = self.time + AWAKE
	local Stage = self.ctx.Stage
	Stage.Sound:Play(
		if knot.nap then "surprised" else "giggle",
		{ at = knot.at.Position, body = 3, pitch = 0.6 }
	)
	if knot.nap and not knot.thing then
		self.Land:Lay(knot.row, CFrame.new(0, -3000, 0))
		knot.thing = self.ctx.World.Kit:Put("toon/knot", knot.at, { scale = knot.row.scale })
	end
end

function Climb:_knots()
	if not self.knots then
		self.knots = {}
		for _, row in self.Land:All("toon") do
			if string.find(row.recipe, "toon/knot", 1, true) and math.abs(row.x - S.x) < 5 then
				local at = CFrame.new(row.x, row.y, row.z) * CFrame.Angles(0, math.rad(row.turn or 0), 0)
				local root = self.Land:RootOf(row)
				table.insert(self.knots, {
					row = row,
					nap = row.recipe == "toon/knot_nap",
					at = if root then root:GetPivot() else at,
					till = 0,
				})
			end
		end
	end
	return self.knots
end

function Climb:_fly(dt: number)
	local trip = self.trip
	trip.t += dt
	local x, y, z = Stalk.at(trip.flight, trip.t)
	local at = Vector3.new(x, y, z)
	local way = at - trip.last
	local flat = Vector3.new(way.X, math.clamp(way.Y, -1, 1) * 0.5, way.Z)
	if flat.Magnitude > 0.01 then
		trip.way = flat
	end
	trip.last = at
	self.carry.studs = Big.SIZES[self.Mount:Size() + 1].studs
	self.carry.body = CFrame.lookAlong(at, trip.way or Vector3.zAxis)
	self.Mount:Carry(self.carry)
	local pet = self.Mount:Body()
	self.carry.hero = pet and pet:Local("back") or self.carry.body
	self.tells:Step(dt, self.carry.body)
	for _, knot in self:_knots() do
		if knot.till < self.time and math.abs(knot.at.Position.Y - y) < 12 then
			self:_wake(knot)
		end
	end
	if trip.t >= trip.flight.seconds then
		local Stage = self.ctx.Stage
		local tx, ty, tz = Stalk.spot(trip.n)
		local down = Vector3.new(tx, ty, tz)
		self.carry.body = CFrame.lookAlong(down, (trip.way or Vector3.zAxis) * Vector3.new(1, 0, 1))
		self.carry.speed = 8
		self.trip = nil
		self.film:Release(0.5)
		self.film = nil
		self.Mount:Give("stalk")
		self.Mount:Fling(14)
		local bend = self.bends[trip.n]
		if bend then
			bend.v = 1.6
		end
		Stage.Sound:Play("bell", { at = down, pitch = pitch(S.notes[trip.n] or 28) })
		Stage.Fx:Burst(if trip.golden then "stars" else "land", down, { size = 3 })
	end
end

function Climb:_leaves(dt: number, at: Vector3, beat: number)
	local leaves = Stalk.leaves()
	local size = self.Mount:Size()
	local n = if self.Mount:Busy() then nil else Stalk.on(at.X, at.Y, at.Z)
	if n and self.level and math.abs(at.Y - self.level) < 0.25 then
		if self.stands and self.stands.n == n then
			self.stands.t += dt
		else
			self.stands = { n = n, t = 0 }
			if size > 0 then
				self.ctx.Stage.Sound:Play("creak", { at = at, pitch = 1.3 - size * 0.2 })
			end
		end
	elseif not n then
		self.stands = nil
	end
	self.level = at.Y
	local on = self.stands and self.stands.n
	-- Where it would throw her to, if she let herself go: that one glints.
	if on and size > 0 and math.floor(beat / 2) ~= math.floor(self.beat / 2) then
		local goal = math.min(on + size, #leaves + 1)
		local x, y, z = Stalk.spot(goal)
		self.ctx.Stage.Fx:Burst("sparkle", Vector3.new(x, y + 2, z), { size = 5 })
		self.ctx.Stage.Sound:Play(
			"bell",
			{ at = Vector3.new(x, y, z), pitch = pitch(S.notes[goal] or 28), volume = 0.35 }
		)
	end
	for i, leaf in leaves do
		local bend = self.bends[i]
		if not bend then
			bend = { a = 0, v = 0, laid = false }
			self.bends[i] = bend
		end
		local want = if i == on then S.bend[size + 1] else 0
		if math.abs(bend.a - want) > 0.001 or math.abs(bend.v) > 0.002 then
			bend.v += ((want - bend.a) * 190 - bend.v * 9) * math.min(dt, 1 / 30)
			bend.a = math.clamp(bend.a + bend.v * math.min(dt, 1 / 30), -0.4, 0.4)
			local stem = CFrame.new(leaf.x, leaf.y, leaf.z) * CFrame.Angles(0, leaf.a, 0)
			self.Land:Lay(leaf.row, stem * CFrame.Angles(bend.a, 0, 0) * stem:Inverse())
			bend.laid = true
		elseif bend.laid and want == 0 then
			bend.a, bend.v, bend.laid = 0, 0, false
			self.Land:Lay(leaf.row, nil)
		end
	end
end

function Climb:_flower(eye: Vector3, beat: number)
	local Kit, Store = self.ctx.World.Kit, self.ctx.Store
	local seen = (eye - FLOWER.Position).Magnitude < S.seen
	local open = (Store:Get("global.Toon.bloom") or 0) > self.ctx:Now()
	local want = if not seen then nil elseif open then "toon/stalk_bloom" else "toon/stalk_bud"
	if self.shows ~= want then
		local was = self.shows
		if self.flower then
			Kit:Drop(self.flower)
			self.flower = nil
		end
		self.shows = want
		if want then
			self.flower = Kit:Put(want, FLOWER, { scale = TALL })
			if was then
				self.opened = self.time
			end
		end
	end
	if self.flower then
		-- It breathes; just opened it swings, and nods on every beat as long as it is awake.
		local since = self.time - (self.opened or -99)
		local swing = 0.35 * math.exp(-since * 1.6) * math.cos(since * 9)
		local nod = if open
			then 0.05 * math.abs(math.sin(beat * math.pi))
			else 0.03 * math.sin(beat / 4 * math.pi)
		self.flower:PivotTo(FLOWER * CFrame.Angles(swing + nod, 0, 0.03 * math.sin(beat / 8 * math.pi)))
	end
end

function Climb:_lift(eye: Vector3, beat: number)
	local L = S.lift
	local seen = (eye - Vector3.new(L.x, eye.Y, L.z)).Magnitude < S.seen
	if not seen then
		if self.cloud then
			self.ctx.World.Kit:Drop(self.cloud)
			self.cloud = nil
		end
		return
	end
	local state = self.ctx.Store:Get("global.Toon.lift")
	local at = CFrame.new(L.x, Stalk.lift(state, self.ctx:Now()), L.z)
		* CFrame.Angles(0, S.front, 0)
		* CFrame.Angles(0.015 * math.sin(beat / 4 * math.pi), 0, 0.02 * math.sin(beat / 6 * math.pi))
	self.cloud = self.cloud or self.ctx.World.Kit:Put("toon/cloud_lift", at, {})
	self.cloud:PivotTo(at)
end

function Climb:Rings(_: number)
	local Stage = self.ctx.Stage
	local at = FLOWER.Position + Vector3.new(0, 40, 0)
	for i, note in { 0, 4, 7, 12, 16 } do
		Stage.Sound:Play("bell", { at = at, pitch = pitch(note), delay = i * 0.09, volume = 0.8 })
	end
	Stage.Fx:Burst("petals", at, { size = 16 })
	Stage.Fx:Burst("ring", at, { size = 12 })
end

function Climb:_top(at: Vector3)
	local dx, dz = at.X - S.x, at.Z - S.z
	if at.Y < S.top - 40 then
		self.visited = false
	elseif
		not self.visited
		and not self.Mount:Busy()
		and math.abs(at.Y - S.top) < 3
		and dx * dx + dz * dz < S.wide * S.wide
	then
		self.visited = true
		task.spawn(function()
			local ok, said = self.ctx.Net:Request("Top")
			if ok and said.ok then
				self:Rings(self.ctx.Player.UserId)
				if said.stars > 0 then
					self.ctx.Stage.Sound:Play("fanfare", { at = at })
					self.ctx.Stage.Fx:Burst("confetti", at + Vector3.new(0, 6, 0), { size = 8 })
				end
			else
				self.visited = false
			end
		end)
	end
end

function Climb:Step(dt: number, at: Vector3, beat: number, near: boolean)
	self.time += dt
	if self.trip then
		self:_fly(dt)
	end
	if self.knots then
		for _, knot in self.knots do
			if knot.thing and knot.till < self.time then
				self.ctx.World.Kit:Drop(knot.thing)
				knot.thing = nil
				self.Land:Lay(knot.row, nil)
			end
		end
	end
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else at
	self:_flower(eye, beat)
	self:_lift(eye, beat)
	if near then
		local dx, dz = at.X - S.x, at.Z - S.z
		if dx * dx + dz * dz < 160 * 160 then
			self:_leaves(dt, at, beat)
			self:_top(at)
		end
	end
	self.beat = beat
end

return Climb
