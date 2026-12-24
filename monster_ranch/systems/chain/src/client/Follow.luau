--[[
	Follow: the eye that runs along with one's own row, half a second behind the falling edge and as high as the pieces are, so that
	one is among them. A large one at the end pushes it back by itself: it keeps its distance by what is falling just now.

		Follow.wants(links) -> boolean                 long enough to be worth it
		local eye = Follow.new(stops, side, floor, walls)     stops = { { at = seconds, spot = Vector3 (its foot), tall } } in the order they fall
		                                               side = 1 | -1: on which side of the row it runs; floor(x, z) -> studs
		                                               walls = { { at = CFrame (its foot), wide, deep, tall } }     half as wide and deep: what
		                                               stands beside the row; the eye stays on the row's side of it
		eye:Step(t, dt) -> CFrame, fov                 t = seconds since the first touch
		eye:About() -> Vector3, studs                  what the picture is about: the falling edge
]]

local Follow = {}
Follow.__index = Follow

local LEAST, LONG = 4, 24 -- pieces, studs
local BEHIND, AHEAD = 0.5, 0.25 -- seconds: where the eye is and where it looks
local BACK, ASIDE, UP = 1.5, 1.15, 0.95 -- in heights of what falls
local LOW = { 0.75, 0.62, 0.07 } -- the same beside a large one: near the ground, and one looks up at it along the row
local NEAREST = 7
local SOFT = 5
local ROOM = 1.5 -- studs the eye keeps from a wall

local exp, max, min = math.exp, math.max, math.min

function Follow.wants(links: { any }): boolean
	local count = 0
	for _, link in links do
		if link.verb == "fall" and not link.base then
			count += 1
		end
	end
	return count >= LEAST
end

local function place(foot: Vector3, ahead: Vector3, aside: Vector3, tall: number): (Vector3, number)
	local size = max(NEAREST / BACK, tall)
	local u = math.clamp((size - 8) / 40, 0, 1)
	return foot
		- ahead * size * (BACK + (LOW[1] - BACK) * u)
		+ aside * size * (ASIDE + (LOW[2] - ASIDE) * u)
		+ Vector3.new(0, size * (UP + (LOW[3] - UP) * u), 0),
		size
end

-- From `to` towards `from`: as far as one sees before a wall begins (1 = all the way).
local function free(walls: { any }, to: Vector3, from: Vector3): number
	local best = 1
	for _, wall in walls do
		local a, b = wall.at:PointToObjectSpace(to), wall.at:PointToObjectSpace(from)
		local d = b - a
		local first, last = 0, 1
		for _, side in
			{
				{ a.X, d.X, -wall.wide - ROOM, wall.wide + ROOM },
				{ a.Z, d.Z, -wall.deep - ROOM, wall.deep + ROOM },
				{ a.Y, d.Y, -1, wall.tall + ROOM },
			}
		do
			local p, way = side[1], side[2]
			if math.abs(way) < 1e-6 then
				if p < side[3] or p > side[4] then
					last = -1
				end
			else
				local u, v = (side[3] - p) / way, (side[4] - p) / way
				first, last = max(first, min(u, v)), min(last, max(u, v))
			end
		end
		if first <= last and first > 0 then -- first = 0: what one looks at stands in it, then it is no wall
			best = min(best, first)
		end
	end
	return best
end

function Follow.new(stops: { any }, side: number, floor: (number, number) -> number, walls: { any }?): any?
	local long = 0
	for index = 2, #stops do
		long += (stops[index].spot - stops[index - 1].spot).Magnitude
	end
	if #stops < LEAST or long < LONG then
		return nil
	end
	local self = setmetatable(
		{ stops = stops, side = side, floor = floor, walls = walls or {}, from = nil, to = nil },
		Follow
	)
	-- The other side, if it is clearly freer there.
	if #self.walls > 0 then
		local mine, other = self:_sees(side), self:_sees(-side)
		self.side = if other > mine + 0.15 then -side else side
	end
	return self
end

-- How freely the eye would run on this side, 0 to 1.
function Follow:_sees(side: number): number
	local sum, stops = 0, self.stops
	for index = 2, #stops do
		local way = (stops[index].spot - stops[index - 1].spot) * Vector3.new(1, 0, 1)
		local ahead = if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis
		local to = stops[index].spot + Vector3.new(0, stops[index].tall * 0.45, 0)
		local aside = Vector3.new(-ahead.Z, 0, ahead.X) * side
		sum += free(self.walls, to, (place(stops[index].spot, ahead, aside, stops[index].tall)))
	end
	return sum / (#stops - 1)
end

-- Where the row falls at this second, and how high it is there.
function Follow:_edge(t: number): (Vector3, number)
	local stops = self.stops
	if t <= stops[1].at then
		return stops[1].spot, stops[1].tall
	end
	for index = 2, #stops do
		local a, b = stops[index - 1], stops[index]
		if t < b.at then
			local u = (t - a.at) / max(0.01, b.at - a.at)
			return a.spot:Lerp(b.spot, u), a.tall + (b.tall - a.tall) * u
		end
	end
	local last = stops[#stops]
	return last.spot, last.tall
end

function Follow:About(): (Vector3?, number?)
	return self.to, self.tall
end

function Follow:Step(t: number, dt: number): (CFrame, number)
	local was = self:_edge(t - BEHIND)
	local now, tall = self:_edge(t + AHEAD)
	local _, soon = self:_edge(t + 0.35)
	tall = max(tall, soon) -- it makes room before the large one comes
	local way = (now - was) * Vector3.new(1, 0, 1)
	if way.Magnitude > 0.5 then
		self.way = way.Unit
	elseif not self.way then
		local first = (self.stops[2].spot - self.stops[1].spot) * Vector3.new(1, 0, 1)
		self.way = if first.Magnitude > 0.1 then first.Unit else Vector3.zAxis
	end
	local ahead = self.way
	local aside = Vector3.new(-ahead.Z, 0, ahead.X) * self.side
	local from, size = place(was, ahead, aside, tall)
	local to = now + Vector3.new(0, tall * 0.45, 0)
	if not self.from then -- it begins beside the first one, however fast the large ones come
		local one = self.stops[1]
		self.from, self.to =
			place(one.spot, ahead, aside, one.tall), one.spot + Vector3.new(0, one.tall * 0.45, 0)
	end
	local k = 1 - exp(-SOFT * dt)
	from, to = self.from:Lerp(from, k), self.to:Lerp(to, k)
	from = Vector3.new(from.X, max(from.Y, self.floor(from.X, from.Z) + min(2, size * 0.4)), from.Z)
	self.from, self.to = from, to
	from = to:Lerp(from, free(self.walls, to, from))
	self.seen, self.tall = from, tall
	return CFrame.lookAt(from, to), 62
end

return Follow
