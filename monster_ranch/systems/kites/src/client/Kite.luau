--[[
	Kite: one of them on the screen: who holds it, the rope, the monster in the wind, its tail. Mine, somebody else's, a child's: all the same.
	Flies by shared/Flight with the size the row says (mine: the size of this moment, so the thumb is answered in the same frame).

	  Kite.new(world, key, row) -> kite          world = { ctx, air, folder, gusts, wind, colours, place = row of HILLS, hill = Hill }
	  kite:Row(row)          what the server says now
	  kite:Step(dt, now, size?, at?)             kite.at, kite.studs, kite.hero, kite.flight are of this frame
	  kite:Hang(kind, from?)                     something new on the tail, coming from there
	  kite:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Kites.Config)
local Flight = require(ReplicatedStorage.Systems.Kites.Flight)
local Spot = require(ReplicatedStorage.Systems.Kites.Spot)
local Wind = require(ReplicatedStorage.Systems.Kites.Wind)
local Clip = require(script.Parent.Clip)
local Rope = require(script.Parent.Rope)

local Kite = {}
Kite.__index = Kite

local V3, UP = Vector3.new, Vector3.yAxis
local sin, exp, clamp, max, rad = math.sin, math.exp, math.clamp, math.max, math.rad
local APART = 3.1 -- studs from one thing of a tail to the next
local OTHERS = 5 -- of somebody else's tail one sees so many
local PITCH = { 62, 40, 16, 0 } -- degrees its nose is up, by size
local LOOKS = { toon = { "bean", "nib" }, plush = { "tuck", "hold" } }

local function hero(user: number, world: any): any
	local Hero = world.ctx:Get("Hero")
	return Hero and Hero:Of(user)
end

function Kite.new(world: any, key: string, row: any): any
	local mine = row.user == world.ctx.Player.UserId
	local n = row.place
	local self = setmetatable({
		world = world,
		key = key,
		row = row,
		mine = mine,
		n = n,
		flight = Flight.new(row.since - world.wind.from, Flight.phase(n)),
		size = row.size,
		studs = Config.SIZES[row.size + 1].studs,
		swell = 0,
		drag = 0,
		drags = 0,
		x = row.x,
		time = n * 0.7,
		tail = {},
		points = {},
		rope = Rope.new(world.folder, world.colours[n], 0.21),
		tilt = CFrame.identity,
		gone = false,
		lean = 0,
		side = if n % 2 == 0 then 1 else -1,
	}, Kite) :: any
	if not row.user then
		local child = tonumber(string.sub(key, 2)) or 1
		self.critter =
			world.ctx.Critters.New({ line = row.line, form = 1, own = false, still = true, quiet = true })
		self.child = world.ctx:Get("Folk"):Body(world.folder, LOOKS[world.place.land][(child - 1) % 2 + 1])
		self.child:Mood("show")
	end
	self.knots = if mine then {} else { Rope.new(world.folder, world.colours[n], 0.13, true) }
	self:Row(row)
	return self
end

function Kite:Row(row: any)
	self.row = row
	if row.gone and row.gone ~= self.gone then
		local side, ahead = Spot.hay(self.n, row.hay)
		Flight.snap(self.flight, row.gone - self.world.wind.from, { side, ahead })
		self.torn = true
	end
	self.gone = row.gone
	if not self.mine then
		-- What the server has seen: the last few of them.
		local tail = row.tail
		local new = math.min(OTHERS, row.n - (self.shown or 0), #tail)
		for i = #tail - new + 1, #tail do
			self:Hang(Spot.KINDS[tail[i]])
		end
		self.shown = row.n
	end
	self.flight.tail = row.n
	self.flight.sheep = row.sheep
end

-- ─── The tail ────────────────────────────────────────────────────────────────────────

function Kite:_thing(kind: string): any
	return self.world.ctx:Get("Folk"):Thing("kites/" .. kind, self.world.folder, { shadow = false })
end

function Kite:Hang(kind: string, from: Vector3?): any
	if #self.tail >= (if self.mine then Config.SHOWN else OTHERS) then
		self:_off(1)
	end
	local one = { kind = kind, thing = self:_thing(kind), from = from, t = 0, knot = nil }
	table.insert(self.tail, one)
	if self.mine then
		one.knot = Rope.new(self.world.folder, self.world.colours[self.n], 0.14, true)
	end
	return one
end

function Kite:_off(index: number)
	local one = table.remove(self.tail, index)
	if one then
		one.thing:Destroy()
		if one.knot then
			one.knot:Destroy()
		end
	end
end

function Kite:Drop(one: any)
	local index = table.find(self.tail, one)
	if index then
		self:_off(index)
	end
end

-- From her rump it hangs down, swings to the side she comes from, and whips after her.
function Kite:_streams(dt: number, start: Vector3, force: number)
	local air, points = self.world.air, self.points
	local flight, time = self.flight, self.time
	local lively = 1 / (1 + 0.05 * #self.tail)
	local want = clamp(-flight.vx / 9, -1, 1)
	if math.abs(want) > 0.25 then
		self.side += (math.sign(want) - self.side) * (1 - exp(-dt * 0.9))
	end
	local before = start
	for i, one in self.tail do
		local bend = clamp(i / 7, 0, 1)
		local way = -UP * (1 - 0.62 * bend)
			+ air.right * (self.side * (0.25 + 0.75 * bend) + 0.34 * lively * sin(time * 3.2 - i * 0.62) * force)
			+ air.way * (0.22 + 0.2 * force)
		local goal = before + way.Unit * APART
		local now = points[i] or goal
		now = now:Lerp(goal, 1 - exp(-dt * (13 - 0.4 * i)))
		local span = now - before
		if span.Magnitude > 1e-3 then
			now = before + span.Unit * APART
		end
		local ground = air.Land:Floor(now.X, now.Z) + 3
		if now.Y < ground then
			now = V3(now.X, ground, now.Z)
		end
		points[i] = now
		one.t += dt
		local at, scale = now, if one.kind == "sheep" then 1.25 else 1.02
		if one.from then
			-- It is caught: a little bow from where it flew, and it is on.
			local u = clamp(one.t / 0.24, 0, 1)
			at = one.from:Lerp(now, u * u * (3 - 2 * u)) + UP * (4 * u * (1 - u) * 1.5)
			scale *= 1.65 + (1 - 1.65) * u
			if u >= 1 then
				one.from = nil
				one.pop = 0
			end
		elseif one.pop then
			one.pop += dt
			scale *= 1 + 0.55 * exp(-one.pop * 7) * math.cos(one.pop * 22)
			if one.pop > 0.8 then
				one.pop = nil
			end
		end
		local swing = 0.32 * sin(time * 4.1 + i * 1.3) * (0.5 + 0.5 * force) + 0.3 * way.Unit:Dot(air.right)
		one.at = at
		one.thing:At(
			CFrame.lookAt(at, at + air.way)
				* CFrame.Angles(0.3 * sin(time * 3.3 + i), 0.4 * sin(time * 2.7 + i * 2), swing),
			scale
		)
		if one.knot then
			one.knot:Set(before, now, 0)
		end
		before = now
	end
	for i = #self.tail + 1, #points do
		points[i] = nil
	end
	local whole = self.knots[1]
	if whole then
		whole:Show(#self.tail > 0)
		if #self.tail > 0 then
			whole:Set(start, before, 1.2)
		end
	end
end

-- ─── All of it ───────────────────────────────────────────────────────────────────────

function Kite:Step(dt: number, now: number, size: number?, at: number?)
	local world, row, flight = self.world, self.row, self.flight
	local air, t = world.air, now - world.wind.from
	size = size or row.size
	if size ~= self.size then
		self.swell = if (size :: number) > self.size then 1 else -1
		self.size = size
	end
	self.time += dt
	self.x += ((at or row.x) - self.x) * (1 - exp(-dt * 9))
	local up = Wind.feast(t, world.wind.till - world.wind.from)
	self.strain = Flight.step(flight, math.min(dt, 0.1), t, self.size, self.x, world.gusts, 0, up)
	self.up = up
	local force = Wind.force(world.gusts, t)
	local lost, flies = t - flight.since, Flight.flies(flight)
	local S = Config.SNAPS

	-- A balloon into which somebody blows: a little too much, then right.
	local goal = Config.SIZES[self.size + 1].studs
	self.speed = (self.speed or 0)
		+ ((goal - self.studs) * 260 - (self.speed or 0) * 19) * math.min(dt, 1 / 30)
	self.studs = max(1.5, self.studs + self.speed * math.min(dt, 1 / 30))
	local studs = self.studs

	local critter = self.critter
	if row.user then
		critter = world.ctx:Get("Mount"):Body(if self.mine then nil else row.user)
	end

	-- Where it is, and how it lies in the wind.
	local mid, ground = air:At(self.n, flight.x, flight.y, flight.out)
	local pitch, roll, name
	if flies then
		pitch = PITCH[self.size + 1] + clamp(flight.vy * 0.9, -26, 24) + 5 * sin(self.time * 2.1)
		roll = clamp(-flight.vx * 2.4, -34, 34) + (if self.size == 1 then 9 * sin(self.time * 0.85) else 0)
		name = if self.size == 0 then "kite" else "sail"
		if self.size == 3 then
			pitch, roll, name = 0, 2 * sin(self.time), nil
		end
	elseif lost < S.sails then
		pitch, roll, name = 30 + lost * 420, lost * 200, "kite"
	elseif lost < S.sails + S.hay then
		-- Head first in the heap; what one sees kicks.
		mid = V3(mid.X, ground + 9.7 + studs * 0.2 + 0.25 * sin(self.time * 11), mid.Z)
		pitch, roll, name = -112, 10 * sin(self.time * 9), "stuck"
	else
		pitch, roll, name = 10 * sin(lost * 9), 0, nil
	end
	local floor = ground + studs * 0.47
	if mid.Y < floor and (flies or lost > S.sails + S.hay) then
		mid = V3(mid.X, floor, mid.Z)
	end
	local soft = 1 - exp(-dt * (if flies then 11 else 26))
	self.tilt = self.tilt:Lerp(CFrame.Angles(rad(pitch), 0, 0) * CFrame.Angles(0, 0, rad(roll)), soft)

	-- Who holds it. A house pulls her over the grass, a gust everybody a little.
	local drags = if flies then Config.SIZES[self.size + 1].drags * (0.75 + 0.35 * (force - 1)) else 0
	self.drags += ((drags - self.drag) * 14 - self.drags * 6) * math.min(dt, 1 / 30)
	self.drag += self.drags * math.min(dt, 1 / 30)
	local feet = air:Feet(self.n, self.x, max(0, self.drag))
	local heading = V3(mid.X - feet.X, 0, mid.Z - feet.Z)
	if heading.Magnitude > 1 then
		feet = CFrame.lookAt(feet.Position, feet.Position + heading)
	end
	local pose = "kites_hold"
	if not flies then
		pose = if lost < 0.5 then "kites_lost" else "kites_laugh"
	elseif self.size == 3 then
		pose = "kites_fly"
	elseif self.strain > 0.05 or force > 1.5 then
		pose = "kites_brace"
	elseif self.size == 0 and flight.vy > 3 or up > 0.1 then
		pose = "kites_up"
	elseif self.size == 2 then
		pose = "kites_drag"
	end
	-- A mountain does not fly. She does.
	self.lift = (self.lift or 0)
		+ ((if self.size == 3 and flies then 1 else 0) - (self.lift or 0)) * (1 - exp(-dt * 3.4))
	if self.lift > 0.01 then
		local l = self.lift
		feet = feet
			* CFrame.new(4 * l * sin(self.time * 1.1), l * (21 + 2.4 * sin(self.time * 2.2)), -l * 17)
			* CFrame.Angles(0, 0, 0.35 * l * sin(self.time * 1.1 + 1))
	elseif self.size == 0 and flies and flight.vy > 6 then
		feet *= CFrame.new(0, clamp(flight.vy * 0.03, 0, 0.9), 0) -- it nearly takes her with it
	end
	self.hero, self.pose, self.at, self.force = feet, pose, mid, force

	local turned = CFrame.lookAt(mid, mid - V3(feet.LookVector.X, 0, feet.LookVector.Z)) * self.tilt
	local body = turned * CFrame.new(0, -studs * 0.47, 0)
	self.body = body
	local hand = (feet * CFrame.new(0.7, 5.6, -1.6)).Position
	if self.mine then
		self.carry = self.carry or {}
		self.carry.hero, self.carry.pose, self.carry.body, self.carry.studs = feet, pose, body, studs
		local Mount = world.ctx:Get("Mount")
		if Mount:Busy() == "kites" then -- somebody else may have taken her in this moment
			Mount:Carry(self.carry)
		end
	elseif critter then
		critter:Resize(studs, 0)
		critter:Place(body)
	end
	if row.user then
		local walker = hero(row.user, world)
		if walker and not self.mine then
			walker:Carry({ place = feet, pose = pose, size = 1 })
			self.walker = walker
		end
		local figure = walker and walker.Hero
		if figure and figure:Ready() then
			hand = figure:At("rightwrist").Position
			figure:Wind(air.way * (9 + 16 * (force - 1)))
			self.figure = figure
		end
	elseif self.child then
		self.child:Place(feet)
		self.child:Look(mid)
		self.child:Step(dt)
		hand = self.child:Hand(2).Position
	end
	local knot, rump = mid, mid - UP * studs * 0.3
	if critter then
		Clip.wear(critter, name)
		critter:LookAt(if self.size == 3 then feet.Position else nil)
		if flies and self.size < 3 then
			knot = (turned * CFrame.new(0, -studs * 0.06, -studs * 0.24)).Position
		else
			knot = critter:Anchor("mouth").WorldPosition
		end
		rump = (turned * CFrame.new(0, -studs * 0.3, studs * 0.12)).Position
		if self.swell ~= 0 then
			critter:Squash(-0.25 * self.swell)
			self.swell = 0
		end
	end
	self.rope:Show(flies)
	if flies then
		local slack = if self.size == 3 then 5 elseif self.strain > 0.05 then 0 else 1.6 / force
		local jitter = if self.strain > 0.05 then air.right * (0.35 * sin(self.time * 90)) else Vector3.zero
		self.rope:Set(hand, knot + jitter, slack, self.strain)
	end
	self.hand = hand
	self:_streams(dt, rump, force)
end

function Kite:Destroy()
	for n = #self.tail, 1, -1 do
		self:_off(n)
	end
	for _, one in self.knots do
		one:Destroy()
	end
	self.rope:Destroy()
	if self.child then
		self.child:Destroy()
		self.critter:Destroy()
	else
		local critter = self.world.ctx:Get("Mount"):Body(if self.mine then nil else self.row.user)
		if critter then
			Clip.wear(critter, nil)
			critter:LookAt(nil)
		end
		if self.walker then
			self.walker:Carry(nil)
		end
	end
	if self.figure and self.figure.Wind then
		self.figure:Wind(nil)
	end
end

return Kite
