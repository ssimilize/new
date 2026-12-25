--!native
--!optimize 2
--[[
	Ride: a hero on a monster. Mount says where the monster is and how large; here is how somebody sits on it who has weight:
	the seat throws her a little and she comes down again, her back answers a start and a stop, she looks into the bend, her
	hands stay where they hold on (Fur, Packages/Wear/Reach), and when her monster pops she flies.

		local ride = Ride.new(mover, { plain = bool?, seed = number? })
		ride:Step(dt, now) -> place, shift?, name      where her feet or her seat are, a turn around her middle, her pose
		    now = {
		        critter,                    whatever has .place and .body (Critters)
		        fur, frame, stud,           Fur.of, Fur.frame: the seat as it is this moment
		        k = number,                 how large she is
		        size = 0..3, speed, full (the most this size runs), turn, vy, air
		        climbs, glides, flat, swim = 0..1  up a wall, on foil, squeezed into a gap, in the water; may be missing
		    }
		ride:More(angles)               adds what her back and head answer; before Figure.solve
		ride:Solve(out, about)          hands and feet; after it. out as she is at size 1 around `about`
		ride.Flying, ride.Landed        thrown up or falling; seconds since she came down
		ride.wind                       the air she feels, studs a second
		ride.Free = { [-1], [1] }       these hands are busy with something else (Deed)
		ride.Awake = true               she is busy: she does not fall asleep, however long it stands still
		ride:Asleep() -> boolean
		ride:Pop(name)                  the next pop is this one (pictures, tests)

		ride.Stage = true               an entrance plays: she stands on its back, and what it does to her place and pose is its own
		ride:Leap(now, from)            she comes from there, on her own feet, and leaps on (Poses.Feet.ON)

		Ride.carry(hero, ride, dt, awake?, from?) -> place?, name      one step of a hero on a monster: hero.Bond is her Ride from then
		                                    on; from = CFrame in the frame in which she gets on.
		                                    ride = { critter, size, speed, full, turn?, vy?, air?, .. }. For Walker and Hero:Rides

	Everything in studs of the rider and seconds, so a kitten's rider is as heavy for her size as a hill's.
]]

local Fur = require(script.Parent.Fur)
local Wear = require(game:GetService("ReplicatedStorage").Packages.Wear)
local Figure, Poses, Reach = Wear.Figure, Wear.Poses, Wear.Reach
local Rides = Poses.Rides

type Any = any

local Ride = {}
Ride.__index = Ride

local V3, INDEX = Vector3.new, Figure.INDEX
local abs, clamp, exp, max, min, sqrt = math.abs, math.clamp, math.exp, math.max, math.min, math.sqrt
local ZERO, UP = Vector3.zero, Vector3.yAxis

local G = 58 -- what pulls her down, rider's studs a second a second
local HIGH = { 2.2, 3.4, 4.6, 5.6 } -- how high a pop to this size throws her
local LONGEST = 1.05 -- seconds
local PRESS = 0.085 -- and so long she is pressed into the seat before
local SLIDES = 1.35 -- of its full speed: so fast nobody runs
local THROWN = { 43, 66, 85, 148 } -- studs a second upwards (as Saddle sees it, a little late): more than each can jump by itself
local NAP = 40 -- seconds it stands still: she falls asleep on it
local OWN = 1.2 -- seconds of rest until she sits there in her own way (look.idle)
local JUMP = 30 -- studs of hers in one frame: another place, no movement
local SOLE = 0.35
local MIDDLE = 2.3 -- her middle over her feet: what she turns around in the air

function Ride.new(mover: Any, options: Any?): Any
	local o = options or {}
	return setmetatable({
		mover = mover,
		plain = o.plain == true,
		seed = (o.seed or 7) % 2147483646 + 1,
		y = 0,
		vy = 0,
		sway = Vector2.zero,
		swaying = Vector2.zero,
		look = 0,
		yaw = 0,
		laid = 0,
		out = ZERO,
		sink = 0,
		acts = 0,
		fast = 0,
		calm = 0,
		aloft = 0,
		brakes = 0,
		Landed = math.huge,
		wind = ZERO,
		hands = { [1] = { share = 0 }, [-1] = { share = 0 } },
		feet = { [1] = { share = 0 }, [-1] = { share = 0 } },
		last = {},
	}, Ride)
end

function Ride:Asleep(): boolean
	return self.name ~= nil and self.name == Rides.ON[(self.size or 0) + 1].nap
end

function Ride:Pop(name: string)
	self.next = name
end

function Ride.carry(hero: Any, ride: Any, dt: number, awake: boolean?, from: CFrame?): (CFrame?, string?)
	local critter = ride.critter
	local fur = Fur.of(critter.line, ride.size + 1)
	if not fur or not critter.body then
		return nil, nil
	end
	local mover = hero._mover
	local now = hero.Bond
	if not now then
		now = Ride.new(mover, { seed = math.floor(os.clock() * 1000) })
		hero.Bond = now
	end
	now.plain = mover.plain
	ride.fur, ride.k = fur, hero._k
	ride.frame, ride.stud = Fur.frame(critter, fur)
	ride.full, ride.turn, ride.vy = ride.full or 60, ride.turn or 0, ride.vy or 0
	now.Awake = awake == true
	now.Idle = hero._look and hero._look.idle
	if from then
		now:Leap(ride, from)
	end
	local place, shift, name = now:Step(dt, ride)
	if not now.Stage then -- an entrance moves her itself
		hero.Shift = shift
	end
	hero:Wind(now.wind)
	return place, name
end

-- Which of the six: any but the last two.
function Ride:_pick(list: { Any }): Any
	local asked = self.next
	if asked then
		self.next = nil
		for _, one in list do
			if one.row == asked then
				return one
			end
		end
	end
	local last = self.last
	for _ = 1, 12 do
		self.seed = (self.seed * 16807 + 11) % 2147483647
		local one = list[self.seed % #list + 1]
		if one ~= last[1] and one ~= last[2] then
			last[2], last[1] = last[1], one
			return one
		end
	end
	return list[1]
end

function Ride:_throw(now: Any, up: boolean)
	local at = self.place
	if not at then
		return
	end
	local way = self:_pick(if up then Rides.UP else Rides.DOWN)
	local high = if up then HIGH[now.size + 1] * (way.high or 1) else 0.5
	local long
	if up then
		long = 2 * sqrt(2 * high / G)
	else
		-- As long as such a fall takes, and a moment of nothing before it.
		local fall = max(0, (at.Position.Y - now.frame.Position.Y) / now.k)
		long = 0.24 + sqrt(2 * max(fall, self.fall or 3) / G) + (way.hang or 0.06)
	end
	self.Flying = {
		way = way,
		up = up,
		time = 0,
		long = min(long, LONGEST),
		high = high,
		from = now.critter.place:PointToObjectSpace(at.Position),
		turned = at.Rotation,
	}
	self.Landed = math.huge
	self.vy, self.y = 0, 0
	for _, side in { -1, 1 } do
		self.hands[side].at, self.feet[side].at = nil, nil
	end
end

-- Up on it from her own feet: a leap that ends in the saddle, however it moves meanwhile.
local LEAPS: { [Any]: { Any } } = {} -- [rows of Feet.ON] = those of Rides.UP

local function leaps(rows: Any): { Any }
	local list = LEAPS[rows]
	if not list then
		list = {}
		for _, way in Rides.UP do
			if rows[way.row] then
				table.insert(list, way)
			end
		end
		LEAPS[rows] = list
	end
	return list
end

function Ride:Leap(now: Any, from: CFrame)
	local how = Poses.Feet.ON[now.size + 1]
	local way = how.way or self:_pick(leaps(how.rows))
	self.Flying = {
		way = way,
		up = true,
		leap = true,
		time = 0,
		long = how.long,
		high = how.high * (way.high or 1),
		from = now.critter.place:PointToObjectSpace(from.Position),
		turned = from.Rotation,
	}
	self.size, self.soon = now.size, nil
	self.Landed = math.huge
	self.vy, self.y = 0, 0
end

-- How high she is at a place of the map, seen from above.
local function top(fur: Any, x: number, z: number): number?
	for j = 0, 44 do
		local y = 1.9 - j * 0.1
		local d = Fur.skin(fur, V3(x, y, z))
		if d < 0.02 then
			return y - d
		end
	end
	return nil
end

Ride.top = top

-- The last place before the head goes down in front: there she sits when it is quiet. In studs of the map.
local function edge(fur: Any): Vector3
	if fur.edge then
		return fur.edge
	end
	local best = ZERO
	local start = nil
	for i = 0, 14 do
		local z = -i * 0.2
		local y = top(fur, 0, z)
		start = start or y
		if not y or y < (start or 0) - 0.55 then
			break
		end
		best = V3(0, y, z + 0.15)
	end
	fur.edge = best
	return best
end

-- Where she lies on a kitten: beside an ear, which she holds with both arms. Her place, and how far she turns to it.
local function nest(fur: Any): (Vector3, number)
	if not fur.nest then
		fur.nest, fur.nestTurn = ZERO, 0
		local ear = fur.ears and (fur.ears.R or fur.ears.L)
		if ear and abs(ear.base.X) > 0.7 and abs(ear.base.X) < 3.2 then
			local side = if ear.base.X > 0 then 1 else -1
			local mid = ear.base:Lerp(ear.tip, 0.25)
			local x, z = max(abs(mid.X) - 1.15, 0.1) * side, mid.Z + 0.75
			local y = top(fur, x, z)
			if y then
				fur.nest = V3(x, y, z)
				fur.nestTurn = math.atan2(-(mid.X - x), -(mid.Z - 0.15 - z))
			end
		end
	end
	return fur.nest, fur.nestTurn
end

function Ride:_name(now: Any, share: number, dt: number): string
	local on = Rides.ON[now.size + 1]
	if self.Stage then
		return "stage"
	elseif self.Landed < 0.26 then
		return on.grab
	end
	if now.flat and on.duck then
		return on.duck
	elseif now.climbs and on.climb then
		return on.climb
	elseif now.glides and on.glide then
		return on.glide
	elseif (now.swim or 0) > 0.5 and on.swim then
		return on.swim
	end
	if self.aloft > 0.1 then
		return if now.vy > -6 then on.up else on.down
	end
	-- How soon it slows down, over a few steps of it: from full speed to nothing in less than a second is a brake.
	local slower = if dt > 0 and self.was then (share - self.was) / dt else 0
	self.slower = (self.slower or 0) + (slower - (self.slower or 0)) * (1 - exp(-dt * 14))
	if self.slower < -1.3 and share > 0.3 then
		self.brakes = 0.3
	end
	self.brakes -= dt
	if self.brakes > 0 then
		return on.brake
	end
	if self.Landed < 1.15 then
		return on.laugh
	end
	if share > SLIDES and on.slide then
		return on.slide
	elseif share > 0.68 then
		-- Now and then she stands up, when the way is straight.
		if on.show and self.fast > 2.6 and abs(now.turn) < 0.5 then
			local round = (self.fast - 2.6) % 8.5
			if round < 3.4 then
				return on.show
			end
		end
		return on.fast
	elseif share > 0.05 then
		return on.go
	end
	if self.Awake then
		self.calm = min(self.calm, 6)
	elseif self.calm > NAP then
		return on.nap
	end
	if self.Idle and self.calm > OWN then
		return Rides.own(on.still, self.Idle)
	end
	return if on.rest and self.calm > 5 then on.rest else on.still
end

function Ride:Step(dt: number, now: Any): (CFrame, CFrame?, string)
	local frame, k = now.frame, max(now.k, 0.01)
	local critter = now.critter
	self.now = now
	if self.size and self.size ~= now.size then
		-- A growing one presses her down first, as a floor does that comes up; then she flies.
		self.soon = { up = now.size > self.size, left = if now.size > self.size then PRESS else 0 }
		self.seat, self.speed = nil, nil
	end
	self.size = now.size
	local soon = self.soon
	if soon then
		soon.left -= dt
		if soon.left <= 0 then
			self.soon = nil
			self.fall = nil
			self:_throw(now, soon.up)
			self.seat = nil
		end
	end

	-- A trampoline, a seesaw, a whale: it throws her higher than her monster, once in a flight.
	if not now.air then
		self.thrown = nil
	elseif not self.thrown and now.vy > THROWN[now.size + 1] then
		self.thrown = true
		if not self.Flying and not soon then
			self.fall = nil
			self:_throw(now, true)
		end
	end

	-- What the seat does, in her own measure. One sees it where it was put a frame ago: that way took the frame before this one.
	local at = frame.Position
	local push = ZERO
	local gone = self.gone or dt
	self.gone = dt
	if self.seat and gone > 0 then
		local v = (at - self.seat) / (gone * k)
		if (at - self.seat).Magnitude / k > JUMP then
			self.speed = nil
		else
			local old = self.speed or v
			push = (v - old) / gone
			local much = push.Magnitude
			if much > 160 then
				push *= 160 / much
			end
			self.speed = v
		end
	end
	self.seat = at
	self.push = if dt > 0 then (self.push or ZERO):Lerp(push, 1 - exp(-dt * 34)) else self.push or ZERO
	push = self.push

	local look = critter.place.LookVector
	local flat = V3(look.X, 0, look.Z)
	look = if flat.Magnitude > 0.1 then flat.Unit else frame.LookVector
	local right = look:Cross(UP)
	local ahead, aside = push:Dot(look), push:Dot(right)
	local share = now.speed / max(now.full, 1)
	self.fast = if share > 0.68 and not now.air then self.fast + dt else 0
	self.calm = if share < 0.03 and not now.air then self.calm + dt else 0
	self.aloft = if now.air then self.aloft + dt else 0
	self.Landed += dt

	local name = self:_name(now, share, dt)
	self.was = share
	local fly = self.Flying
	if fly then
		name = fly.way.row
	end
	local row = Poses.ROWS[name]
	self.row, self.name = row, name
	local stands = row.ground == true

	-- Her weight on the seat.
	local steps = max(1, math.ceil(dt * 120))
	local h = dt / steps
	local y, vy = self.y, self.vy
	if fly then
		y, vy = 0, 0
	else
		for _ = 1, steps do
			local a = -(G + clamp(push.Y, -130, 130)) + G
			if stands then
				a += -170 * y - 15 * vy
			elseif y < 0 then
				a += -760 * y - 27 * vy
			else
				-- her knees hold her: a little air under her, not more
				a += -(if row.legs == "hug" then 460 elseif row.hold then 260 else 60) * y - 15 * vy
			end
			vy += a * h
			y += vy * h
		end
		y = clamp(y, if stands then -0.75 else -0.2, if stands then 0.1 else 0.7)
	end
	if self.soon then
		y, vy = -0.3, 0
	end
	self.y, self.vy = y, vy

	-- Her back.
	local goal = if fly
		then Vector2.zero
		else Vector2.new(clamp(ahead * 0.24, -24, 24), clamp(-aside * 0.1, -9, 9))
	local s, sv = self.sway, self.swaying
	for _ = 1, steps do
		sv = (sv + (goal - s) * (121 * h)) / (1 + 2 * 0.36 * 11 * h + 121 * h * h)
		s += sv * h
	end
	self.sway, self.swaying = s, sv
	self.look += (clamp(math.deg(now.turn) * 0.34, -34, 34) * (if fly then 0 else 1) - self.look) * (1 - exp(
		-dt * 6
	))

	-- Where on her she is: in the seat, or on the edge when it is quiet.
	local want, yaw = ZERO, 0
	if now.fur then
		if name == "towersit" or name == "towernap" then
			want = edge(now.fur)
		elseif now.size == 0 then
			want, yaw = nest(now.fur)
		end
	end
	self.out += (want - self.out) * (1 - exp(-dt * (if fly then 40 else 5)))
	self.yaw += (yaw - self.yaw) * (1 - exp(-dt * 6))
	local out = self.out * now.stud
	local up = frame.UpVector:Lerp(UP, if stands then 0.8 else 0.45)
	local seat = CFrame.lookAlong(frame * out, look, up) * CFrame.Angles(0, self.yaw, 0)
	self.sink += ((if stands and not fly then self.low or 0 else 0) - self.sink) * (1 - exp(-dt * 14))
	local place = seat * CFrame.new(0, (y + self.sink) * k, 0)

	local shift = nil
	if fly then
		fly.time += dt
		local u = min(1, fly.time / fly.long)
		local from = critter.place * fly.from
		local point
		if fly.up then
			-- Thrown: she keeps what she had, and the back comes up under her.
			local e = u * u * (3 - 2 * u)
			local base = from:Lerp(place.Position, e)
			local floor = place.Position.Y
			if base.Y < floor and not fly.leap then
				base = V3(base.X, floor + (base.Y - floor) * exp(-fly.time * 26), base.Z)
			end
			point = base + UP * (4 * fly.high * k * u * (1 - u))
		else
			local hang = (fly.way.hang or 0.06) / fly.long
			local e = if u < hang then 0 else ((u - hang) / (1 - hang)) ^ 2
			point = from:Lerp(place.Position, e) + UP * (4 * fly.high * k * u * (1 - u))
		end
		local e = min(1, u * 1.7)
		place = (if fly.leap then fly.turned:Lerp(place.Rotation, e * e * (3 - 2 * e)) else place).Rotation
			+ point
		if fly.way.spin then
			shift = CFrame.new(0, MIDDLE * k, 0) * fly.way.spin(u) * CFrame.new(0, -MIDDLE * k, 0)
		end
		local slope = if fly.up then 4 * fly.high * (1 - 2 * u) / fly.long else -G * fly.time * 0.7
		self.wind = V3(0, -clamp(slope, -46, 46), 0) - look * (now.speed / k * 0.6)
		if u >= 1 then
			self.Flying = nil
			self.Landed = 0
			self.vy = if stands then -4 else -5
			self.y = 0
			self.mover:Press(if now.size >= 2 then 0.9 else 0.5)
			self.seat, self.speed = nil, nil
		end
	else
		self.wind = -look * min(now.speed / k, 60) * 0.5 - UP * clamp(now.vy / k * 0.4, -40, 40)
	end
	self.place = place
	return place, shift, name
end

local function add(angles: Any, joint: string, x: number, y: number, z: number)
	angles[joint] = (angles[joint] or ZERO) + V3(x, y, z)
end

function Ride:More(angles: Any)
	if self.Flying then
		return
	end
	local s = self.sway
	local lie = self.laid
	add(angles, "waist", s.X - lie, self.look * 0.35, s.Y)
	-- who lies looks up nevertheless
	add(
		angles,
		"neck",
		-s.X * 0.55 + lie * (if self.row.lay then 0.85 else 0.5),
		self.look * 0.65,
		-s.Y * 0.7
	)
end

-- ─── Hands and feet ──────────────────────────────────────────────────────────────────

local KNEE, CALF = 0.27, 0.23 -- how thick she is there
local LEG = 1.22 -- from the hip to the ankle at most (1.45 is stretched)
local FAR = 0.62 -- the hand lets go and takes a new hold

local function flatUnit(v: Vector3, up: Vector3, other: Vector3): Vector3
	v -= up * v:Dot(up)
	if v.Magnitude < 1e-3 then
		v = other - up * other:Dot(up)
	end
	return v.Unit
end

function Ride:Solve(out: { CFrame }, about: Vector3, dt: number)
	local now = self.now
	local fur = now and now.fur
	if self.plain or not fur then
		return
	end
	local k = max(now.k, 0.01)
	local frame = now.frame.Rotation + (about + (now.frame.Position - about) / k)
	local m = now.stud / k -- a stud of the map in studs of hers
	local row, fly = self.row, self.Flying
	local stands = row.ground == true
	local soft = 1 - exp(-dt * 15)
	local function map(p: Vector3): Vector3
		return frame:PointToObjectSpace(p) / m
	end
	local function own(q: Vector3): Vector3
		return frame * (q * m)
	end

	-- Room for chest and head; who lies goes down until her chest is in the fur.
	if not fly then
		local waist, neck = out[INDEX.waist], out[INDEX.neck]
		local chest = Fur.skin(fur, map(waist * V3(0, 0.62, -0.1))) - 0.42
		local head = Fur.skin(fur, map(neck * V3(0, 1.03, 0))) - 0.92
		local free = min(chest, head)
		local goal = self.laid
		if stands then
			goal = 0
		elseif free < 0 then
			goal += free * 60
		elseif row.lay then
			goal += min(free, 0.5) * 60
		else
			goal = min(goal, 0) + min(free * 60, -min(goal, 0))
		end
		goal = clamp(goal, -40, if row.lay then 62 else 0)
		self.laid += (goal - self.laid) * (1 - exp(-dt * 11))
	else
		self.laid *= exp(-dt * 12)
	end

	-- Feet.
	local low, planted = 0, 0
	for side = -1, 1, 2 do
		local foot = self.feet[side]
		local ankle = Reach.ankle(out, side)
		local id = if side > 0 then INDEX.rightankle else INDEX.leftankle
		if row.legs == "plant" and not fly then
			local turn = out[id].Rotation
			local below = map(ankle - UP * (SOLE - 0.25))
			-- straight down; where there is nothing under this foot, on what is next to it
			local floor = top(fur, below.X, below.Z)
			local spot = if floor
					and floor > -1.1
					and floor < 0.8
				then V3(below.X, floor, below.Z)
				else Fur.near(fur, V3(below.X, min(below.Y, 0.6), below.Z))
			if foot.at and (foot.at - spot).Magnitude > FAR and not foot.steps then
				foot.steps, foot.from = 0, foot.at
			end
			if not foot.at then
				foot.at, foot.share = spot, 0
			end
			local lift = 0
			if foot.steps then
				foot.steps += dt / 0.16
				local u = min(1, foot.steps)
				foot.at = foot.from:Lerp(spot, u)
				lift = 0.35 * math.sin(u * math.pi)
				if u >= 1 then
					foot.steps = nil
				end
			end
			foot.share += (1 - foot.share) * soft
			local _, n = Fur.skin(fur, foot.at)
			local normal = frame:VectorToWorldSpace(n):Lerp(UP, 0.35).Unit
			local ahead = flatUnit(turn.LookVector, normal, frame.LookVector)
			local flat = CFrame.lookAlong(ZERO, ahead, normal)
			local place = own(foot.at) + normal * (SOLE - 0.04 + lift)
			Reach.leg(out, side, { at = place, turn = flat, share = foot.share })
			low += foot.at.Y
			planted += 1
		else
			foot.at, foot.steps = nil, nil
			foot.share *= 1 - soft
			if not fly or fly.time > fly.long * 0.7 then
				local hug = row.legs == "hug" and not fly
				local a = map(ankle)
				local d, n = Fur.skin(fur, a)
				local move = CALF - d
				local hip = out[if side > 0 then INDEX.righthip else INDEX.lefthip].Position
				if move > 0 or hug then
					a += n * clamp(move, if hug then -0.42 else 0, 0.8)
				end
				-- A stretched leg has no knee that could go around her: the foot slides along the fur until there is a bend again.
				local from, long = map(hip), LEG / m
				for _ = 1, 5 do
					local way = a - from
					if way.Magnitude <= long then
						break
					end
					a = from + way.Unit * long
					d, n = Fur.skin(fur, a)
					a += n * max(0, CALF - d)
				end
				local knee = map(Reach.knee(out, side))
				local kd, kn = Fur.skin(fur, knee)
				if kd < KNEE or move > 0 or hug then
					knee += kn * clamp(KNEE - kd, if hug then -0.2 else 0, 0.8)
					local goal = own(a)
					local middle = hip:Lerp(goal, 0.5)
					Reach.leg(out, side, { at = goal, pole = own(knee) - middle })
					-- once more: the leg has its length, the knee may still be in her
					local again = map(Reach.knee(out, side))
					local ad, an = Fur.skin(fur, again)
					if ad < KNEE - 0.04 then
						again += an * (KNEE - ad) * 2
						Reach.leg(out, side, { at = goal, pole = own(again) - middle })
					end
				end
			end
		end
	end
	-- Both soles want to be reached: she stands as high as the skin under them.
	self.low = if planted > 0 then clamp(low / planted * m, -0.7, 0.3) else 0

	-- Hands. One that does something else (Deed) lets go.
	local hold, free = row.hold, self.Free
	for side = -1, 1, 2 do
		local hand = self.hands[side]
		local busy = free ~= nil and free[side]
		local how = if fly or busy
			then nil
			elseif hold then hold[if side > 0 then "right" else "left"]
			else nil
		local spot = how and Reach.SPOTS[how]
		if spot or hand.spot then
			hand.spots = (hand.spots or 0) + ((if spot then 1 else 0) - (hand.spots or 0)) * soft
			if spot then
				hand.spot = how
			end
			Reach.touch(out, side, hand.spot, hand.spots)
			if not spot and hand.spots < 0.03 then
				hand.spot = nil
			end
			if spot then
				how = nil
			end
		end
		local palm = Reach.palm(out, side)
		local q = map(palm)
		if how then
			local spot, n = Fur.near(fur, q)
			if hand.at and (hand.at - spot).Magnitude > FAR and not hand.steps then
				hand.steps, hand.from = 0, hand.at
			end
			if not hand.at or hand.name ~= self.name and not hand.steps then
				hand.steps, hand.from = if hand.at then 0 else nil, hand.at
				hand.at = hand.at or spot
			end
			hand.name = self.name
			local lift = 0
			if hand.steps then
				hand.steps += dt / 0.14
				local u = min(1, hand.steps)
				hand.at = hand.from:Lerp(spot, u)
				lift = 0.2 * math.sin(u * math.pi)
				if u >= 1 then
					hand.steps = nil
				end
			end
			_, n = Fur.skin(fur, hand.at)
			hand.share += (1 - hand.share) * soft
			hand.out = n
			Reach.arm(out, side, {
				at = own(hand.at),
				out = frame:VectorToWorldSpace(n),
				share = hand.share,
				lift = 0.02 + lift,
			})
		else
			hand.at, hand.steps = nil, nil
			hand.share *= 1 - soft
			local d, n = Fur.skin(fur, q)
			if d < 0.1 and d > -0.5 and not fly and not busy and not spot and not stands then
				Reach.arm(out, side, { at = own(q + n * (0.1 - d)), out = frame:VectorToWorldSpace(n) })
			end
		end
	end
end

return Ride
