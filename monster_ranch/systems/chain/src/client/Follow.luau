--[[
	Follow: the eye that runs along with one's own row, half a second behind the falling edge and as high as the pieces are, so that
	one is among them. A large one at the end pushes it back by itself: it keeps its distance by what is falling just now.

		Follow.wants(links) -> boolean                 long enough to be worth it
		local eye = Follow.new(stops, side, floor)     stops = { { at = seconds, spot = Vector3 (its foot), tall } } in the order they fall
		                                               side = 1 | -1: on which side of the row it runs; floor(x, z) -> studs
		eye:Step(t, dt) -> CFrame, fov                 t = seconds since the first touch
]]

local Follow = {}
Follow.__index = Follow

local LEAST, LONG = 4, 24 -- pieces, studs
local BEHIND, AHEAD = 0.5, 0.25 -- seconds: where the eye is and where it looks
local BACK, ASIDE, UP = 1.5, 1.15, 0.95 -- in heights of what falls
local NEAREST = 7
local SOFT = 5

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

function Follow.new(stops: { any }, side: number, floor: (number, number) -> number): any?
	local long = 0
	for index = 2, #stops do
		long += (stops[index].spot - stops[index - 1].spot).Magnitude
	end
	if #stops < LEAST or long < LONG then
		return nil
	end
	return setmetatable({ stops = stops, side = side, floor = floor, from = nil, to = nil }, Follow)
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
	local size = max(NEAREST / BACK, tall)
	local from = was - ahead * size * BACK + aside * size * ASIDE + Vector3.new(0, size * UP, 0)
	local to = now + Vector3.new(0, tall * 0.45, 0)
	if self.from then
		local k = 1 - exp(-SOFT * dt)
		from, to = self.from:Lerp(from, k), self.to:Lerp(to, k)
	end
	from = Vector3.new(from.X, max(from.Y, self.floor(from.X, from.Z) + min(2, size * 0.4)), from.Z)
	self.from, self.to = from, to
	return CFrame.lookAt(from, to), 62
end

return Follow
