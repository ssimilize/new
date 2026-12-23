--!strict
--[[
	Sky: where everything stands, in studs. One tower in the middle of the map climbs through all worlds, the
	ranches stand in a circle around its foot, and every flight winds around it, tower on the left, and dives
	home by the shorter side. Pure geometry: the worlds know from it what may stand where, the flight where flyer,
	items and camera are, the ranch where its plot lies.

	  Sky.plot(slot) -> CFrame     middle of a ranch, looking at the tower
	  Sky.z(studs) -> z            the place a height belongs to (Laws.studs the other way round)
	  Sky.way{ from, to, top }     one flight: leaves at `from`, turns over at the z `top`, lands at `to`
	    way.Climb, way.Dive        seconds up and down
	    way:Up(t) -> CFrame        where the flyer's window is t seconds after the launch: LookVector = ahead,
	                               RightVector = away from the tower
	    way:Ahead(t, studs)        the same, that many studs further along the way (past its end: straight on)
	    way:UpZ(t) -> z            the place at that moment
	    way:Rocket(top)            the caught rings carry on to this z; once, before the dive
	    way:Push(share) -> CFrame  that last push, share 0 to 1
	    way:Down(t) -> CFrame      t seconds after the turn; LookVector = ahead (down)
	    way:Below(t, studs)        like Ahead, for the dive
	    way:DownZ(t) -> z
	    way:Crossing(place) -> t?  second of the climb in which the floor of that place breaks
	    way:Falling(place) -> t?   second of the dive in which the flyer falls through it again (another spot)
]]

local Laws = require(script.Parent.Laws)

local Sky = {}

Sky.PLOTS = 8 -- ranches, and players, on a server
Sky.PLOT = 120 -- studs across
Sky.RING = 240 -- distance of the ranches and of every flight from the tower
Sky.COLUMN = 60 -- the tower with everything that sticks out of it stays inside
Sky.NEAR = { 90, 175 } -- islands between the tower and the way
Sky.WAY = { 190, 290 } -- kept free: only the flight puts things here
Sky.FAR = { 310, 430 } -- islands behind the way
Sky.WINDOW = Vector2.new(28, 16) -- the flyer moves inside this, around the way
Sky.APPROACH = 110 -- items come closer by this many studs a second, however fast the world goes by

local TURN = 0.2 -- radians a second around the tower: enough to feel the curve, too little to feel sick
local LEAN = 1.2 -- seconds until a launch has leaned from straight up into the curve
local STEP = 0.1 -- seconds between samples of a way
local SETTLE = 300 -- the last studs of a dive, in which it bends to the landing pad
-- A dive gathers speed, falls, and slows down when the scarf opens before the pad.
local AWAY = 100 -- studs between plank and pad from which on they are no longer on one ranch

function Sky.angle(slot: number): number
	return (slot - 1) / Sky.PLOTS * 2 * math.pi
end

function Sky.plot(slot: number): CFrame
	local angle = Sky.angle(slot)
	local position = Vector3.new(math.cos(angle), 0, math.sin(angle)) * Sky.RING
	return CFrame.lookAt(position, Vector3.zero)
end

function Sky.z(studs: number): number
	return if studs < Laws.FIRST_STUDS
		then math.max(studs, 0) / Laws.FIRST_STUDS
		else 1 + (studs - Laws.FIRST_STUDS) / Laws.WORLD_STUDS
end

-- A frame that looks along `look` with its right side as close to `right` as possible.
local function frame(position: Vector3, look: Vector3, right: Vector3): CFrame
	local side = (right - look * look:Dot(right)).Unit
	return CFrame.fromMatrix(position, side, side:Cross(look), -look)
end

-- Share of a way after the share `x` of its time, when the speed grows until `a`, holds until `b` and then
-- sinks to `last` of itself.
local function glide(x: number, a: number, b: number, last: number): number
	local whole = a / 2 + (b - a) + (1 - b) * (1 + last) / 2
	local sum
	if x < a then
		sum = x * x / (2 * a)
	elseif x < b then
		sum = x - a / 2
	else
		local late = (x - b) / (1 - b)
		sum = b - a / 2 + (1 - b) * (late - (1 - last) * late * late / 2)
	end
	return sum / whole
end

-- Points every STEP seconds, with the length of the way up to each.
type Track = { points: { Vector3 }, length: { number }, seconds: number }

local function track(seconds: number, at: (number) -> Vector3): Track
	local count = math.max(2, math.ceil(seconds / STEP))
	local points, length = table.create(count + 1), table.create(count + 1)
	local sum = 0
	for index = 0, count do
		local point = at(seconds * index / count)
		if index > 0 then
			sum += (point - points[index]).Magnitude
		end
		table.insert(points, point)
		table.insert(length, sum)
	end
	return { points = points, length = length, seconds = seconds }
end

-- Smooth position between samples (Catmull-Rom), and the direction there.
local function sample(line: Track, at: number): (Vector3, Vector3)
	local count = #line.points - 1
	local place = math.clamp(at, 0, count)
	local index = math.min(math.floor(place), count - 1)
	local f = place - index
	local p1, p2 = line.points[index + 1], line.points[index + 2]
	local p0, p3 = line.points[index] or p1 * 2 - p2, line.points[index + 3] or p2 * 2 - p1
	local a, b, c = (p2 - p0) / 2, p0 - p1 * 2.5 + p2 * 2 - p3 / 2, (p3 - p0) / 2 + (p1 - p2) * 1.5
	local velocity = a + b * (2 * f) + c * (3 * f * f)
	if velocity.Magnitude < 1e-3 then
		velocity = p2 - p1
	end
	return p1 + a * f + b * (f * f) + c * (f * f * f), velocity.Unit
end

-- The sample number (with a fraction) at which the way is `goal` studs long.
local function atLength(line: Track, goal: number): number
	local low, high = 1, #line.length
	while high - low > 1 do
		local middle = (low + high) // 2
		if line.length[middle] <= goal then
			low = middle
		else
			high = middle
		end
	end
	local span = line.length[high] - line.length[low]
	return low - 1 + (if span > 0 then math.clamp((goal - line.length[low]) / span, 0, 1) else 0)
end

local function lengthAt(line: Track, at: number): number
	local count = #line.points - 1
	local place = math.clamp(at, 0, count)
	local index = math.min(math.floor(place), count - 1)
	return line.length[index + 1] + (line.length[index + 2] - line.length[index + 1]) * (place - index)
end

local Way = {}
Way.__index = Way

local function outward(position: Vector3): Vector3
	return Vector3.new(position.X, 0, position.Z).Unit
end

local function along(line: Track, t: number, studs: number, side: number): CFrame
	local count = #line.points - 1
	local goal = lengthAt(line, t / line.seconds * count) + studs
	local total = line.length[#line.length]
	local position, look = sample(line, if goal >= total then count else atLength(line, goal))
	if goal > total then
		position += look * (goal - total)
	end
	return frame(position, look, outward(position) * side)
end

function Way.Up(self: any, t: number): CFrame
	local line = self._up
	local position, look = sample(line, t / line.seconds * (#line.points - 1))
	return frame(position, look, outward(position))
end

function Way.Ahead(self: any, t: number, studs: number): CFrame
	return along(self._up, t, studs, 1)
end

function Way.UpZ(self: any, t: number): number
	return Laws.climbAt(t / self.Climb, self.Top)
end

function Way.Crossing(self: any, place: number): number?
	local goal = place - 1
	if goal <= 0 or goal > self.Top then
		return nil
	end
	local low, high = 0, self.Climb
	for _ = 1, 24 do
		local middle = (low + high) / 2
		if self:UpZ(middle) < goal then
			low = middle
		else
			high = middle
		end
	end
	return high
end

function Way.Rocket(self: any, top: number)
	assert(not self._down, "the rings push once")
	self.Peak = math.max(top, self.Top)
	local line = self._up
	local points = line.points
	local last = points[#points]
	local peak = last + Vector3.new(0, Laws.studs(self.Peak) - Laws.studs(self.Top), 0)
	self._last, self._peak = last, peak
	self.Dive = Laws.diveSeconds(self.Peak)

	-- Home the shorter way around the tower, calm again before the pad.
	local from, to = points[1], self._to
	if Vector3.new(to.X - from.X, 0, to.Z - from.Z).Magnitude > AWAY then
		from = to -- thrown from the plaza: home is where the pad is
	end
	local angle, home = math.atan2(peak.Z, peak.X), math.atan2(from.Z, from.X)
	local turn = (home - angle + math.pi) % (2 * math.pi) - math.pi
	self._side = if turn > 0 then -1 else 1
	local far, near = Vector3.new(peak.X, 0, peak.Z).Magnitude, Vector3.new(from.X, 0, from.Z).Magnitude
	local pad = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	local settle = math.min(SETTLE, (peak.Y - to.Y) * 0.6)
	self._down = track(self.Dive, function(t)
		local x = t / self.Dive
		local height = peak.Y + (to.Y - peak.Y) * glide(x, 0.2, 0.8, 0.3)
		local close = 1 - math.clamp((height - to.Y) / settle, 0, 1)
		close = close * close * (3 - 2 * close)
		local at = angle + turn * glide(x, 0.15, 0.7, 0)
		local radius = far + (near - far) * close
		return Vector3.new(math.cos(at) * radius, height, math.sin(at) * radius) + pad * close
	end)
end

function Way.Push(self: any, share: number): CFrame
	local s = 1 - (1 - math.clamp(share, 0, 1)) ^ 3
	local position = self._last:Lerp(self._peak, s)
	local level = self:Up(self.Climb)
	return level - level.Position + position
end

function Way.Down(self: any, t: number): CFrame
	local line = self._down
	local position, look = sample(line, t / line.seconds * (#line.points - 1))
	return frame(position, look, outward(position) * self._side)
end

function Way.Below(self: any, t: number, studs: number): CFrame
	return along(self._down, t, studs, self._side)
end

function Way.DownZ(self: any, t: number): number
	return Sky.z(self:Down(t).Position.Y)
end

function Way.Falling(self: any, place: number): number?
	local goal = Laws.floorStuds(place)
	if goal <= self._to.Y or goal >= self._peak.Y then
		return nil
	end
	local low, high = 0, self.Dive
	for _ = 1, 24 do
		local middle = (low + high) / 2
		if self:Down(middle).Position.Y > goal then
			low = middle
		else
			high = middle
		end
	end
	return high
end

export type Way = typeof(setmetatable(
	{} :: {
		Top: number,
		Peak: number,
		Climb: number,
		Dive: number,
		_up: Track,
		_down: Track?,
		_to: Vector3,
		_last: Vector3,
		_peak: Vector3,
		_side: number,
		Seed: number?, -- of the flight: which moments a world plays
	},
	Way
))

function Sky.way(options: { from: Vector3, to: Vector3, top: number, seed: number? }): Way
	local from, top = options.from, options.top
	local seconds = Laws.climbSeconds(top)
	local start = math.atan2(from.Z, from.X)
	local distance = Vector3.new(from.X, 0, from.Z).Magnitude
	local self: any = setmetatable(
		{ Top = top, Seed = options.seed, Peak = top, Climb = seconds, Dive = 0, _to = options.to },
		Way
	)
	self._up = track(seconds, function(t)
		local angle = start - TURN * (t - LEAN * (1 - math.exp(-t / LEAN)))
		local radius = Sky.RING + (distance - Sky.RING) * math.exp(-t / 2)
		local height = Laws.studs(Laws.climbAt(t / seconds, top)) + from.Y * math.exp(-t)
		return Vector3.new(math.cos(angle) * radius, height, math.sin(angle) * radius)
	end)
	return self
end

return Sky
