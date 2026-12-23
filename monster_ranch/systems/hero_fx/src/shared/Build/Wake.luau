--!native
--[[
	Wake: the way behind a flyer, for trails. She flies up to 330 studs in a second and the camera of the flight is 14 studs
	behind her: what stays where it was left is gone before one has seen it. So the way rides along, and drifts back at a pace
	the eye can follow; what she did to the left and to the right stays in it. Seen from behind it is short and small and lies
	below her, never in front of what comes; seen from the side (the top of the flight, others in the sky) long and large.

		local wake = Wake.new(kit, { every = 1.6, long = 20, flow = 20, from = 1.7, low = 0.2 })
		                          every: studs between two marks. long: how far back it goes. from: where it begins behind her
		wake:Step(dt)             first thing in step
		wake.shown 0..1           it comes in the air and goes with kit.strength, or on the ground
		wake.scale                1, or 0.6 seen from behind: everything drawn is multiplied with it
		wake.long wake.flow       as they are now, in studs
		wake.time                 seconds; stands still never
		wake.marks                { { id, d, s, place, x, y, z } }, the newest first. s = studs behind her, d = where on the
		                          whole way (a pattern that hangs on d stays where it was laid). The axes of a card there:
		                          x = to its left, y = the way she goes, z = away from us; unit vectors
		wake:At(s) -> CFrame      the way s studs behind her: X, Y, Z as above
		wake:Upright(s, side?, up?) -> CFrame       the same place, a figure that stands there and looks at us
		wake:Band(things, { wide = number | fn(s, d, share), side = fn(s, d)?, near = 0?, from = 0?, to = long? })
		                          a band without a gap: each thing is a card one stud long, from v = 0 (nearer to her) to -1. side: to the
		                          right of the card. share: how much of the newest one is laid, 0..1
		wake:End(thing, s, wide, near?)     what closes a band at s: a card with its band above it (v = 0 is the cut), one wide.
		                          At the front of the band it lies the other way round: give s = 0
		wake:Seat(s) -> size                how large somebody is who keeps his place s (in her sizes) behind her; 0 = no room
		wake:Queue(things, { first, gap, close }, fn(thing, i, own, size, s))      a row of figures that keep their places behind her:
		                          the first at `first`, then every `gap` (`close` when seen from behind). own = upright, who is
		                          nearer to us lies before the others. No room: hidden
		wake:Each(things, fn(thing, mark, share))   a thing for every mark; the same one as long as the mark lives. share = how
		                          much it is there: it pops up when it is laid and shrinks at the end. Not called: hidden
]]

local Ease = require(script.Parent.Ease)
local Toon = require(script.Parent.Toon)

type Any = any
local V = Vector3.new
local exp, clamp, min, max = math.exp, math.clamp, math.min, math.max

local Wake = {}
Wake.__index = Wake

function Wake.new(kit: Any, row: Any): Any
	return setmetatable({
		kit = kit,
		row = row,
		every = row.every or 1.6,
		marks = {},
		shown = 0,
		scale = 1,
		near = 0,
		long = 0,
		flow = 0,
		time = 0,
		speed = 0,
		way = V(0, 0, -1),
		_length = 0,
		_d = 0,
		_id = 0,
	}, Wake)
end

function Wake:Step(dt: number)
	local kit, row = self.kit, self.row
	local hero = kit.hero
	self.time += dt
	local here = hero:Middle().Position
	local last = self._last or here
	self._last = here
	local moved = here - last
	if moved.Magnitude > 60 then -- she was put somewhere else
		for _, mark in self.marks do
			mark.place += moved
		end
		moved = Vector3.zero
	end
	local fast = moved / max(dt, 1e-3)
	local speed = fast.Magnitude
	self.speed += (speed - self.speed) * (1 - exp(-dt * 8))
	if speed > 2 then
		local way = self.way:Lerp(fast.Unit, 1 - exp(-dt * 5))
		if way.Magnitude > 0.1 then
			self.way = way.Unit
		end
	end
	local way = self.way

	local floor = hero.Floor
	local air = floor == nil or here.Y - floor > 4.5
	local much = if air then clamp(kit.strength * 1.6, 0, 1) else 0
	self.shown += (much - self.shown) * (1 - exp(-dt * 7))
	if self.shown < 0.02 then
		self.shown = 0
	end

	-- Who looks, and from where.
	local eye = workspace and workspace.CurrentCamera
	local near, behind = 0, 20
	if eye then
		local to = here - eye.CFrame.Position
		behind = to:Dot(way)
		local side = (to - way * behind).Magnitude
		near = if behind > 0 then clamp((1.25 - side / max(behind, 0.1)) * 3, 0, 1) else 0
	end
	self.near += (near - self.near) * (if self._length == 0 then 1 else 1 - exp(-dt * 4))
	near = self.near
	self.scale = 1 - 0.4 * near
	local long = (row.long or 20) * (1 - near) + min(row.long or 20, max(behind, 6) * 0.42) * near
	local flow = (row.flow or 20) * (1 - 0.42 * near)
	-- Standing in the air it still runs a little, or it would be a picture.
	flow = min(flow, max(self.speed, 4))
	self.flow = flow

	-- What was laid drifts back, as fast as `flow`, whatever she does.
	local ride = way * (fast:Dot(way) - flow) * dt
	local from = here - way * ((row.from or 1.7) + 0.5 * near) - V(0, row.low or 0.2, 0)
	self.from = from
	local marks = self.marks
	local d = flow * dt
	self._d += d
	self._length = min(self._length + d, long)
	self.long = self._length * self.shown
	local newest = marks[1]
	for _, mark in marks do
		mark.place += ride
	end
	local every = self.every * self.scale
	if self.shown > 0 and (not newest or (newest.place - from).Magnitude >= every) then
		self._id += 1
		table.insert(marks, 1, { id = self._id, d = self._d, place = from, s = 0, age = 0 })
	end
	if self.shown == 0 then
		table.clear(marks)
		self._length = 0
		local away = if eye then eye.CFrame.LookVector else V(0, 0, -1)
		away = away - way * away:Dot(way)
		away = if away.Magnitude > 0.01 then away.Unit else way:Cross(V(1, 0, 0)).Unit
		self.first =
			{ place = from, s = 0, d = self._d, id = self._id + 1, x = way:Cross(away), y = way, z = away }
		return
	end

	-- How far back each one is, and how it lies in the picture.
	local before, s = from, 0
	for i, mark in marks do
		mark.age += dt
		s += (mark.place - before).Magnitude
		mark.s = s
		before = mark.place
		if s > long + every * 1.5 then
			for k = #marks, i + 1, -1 do
				table.remove(marks, k)
			end
			break
		end
	end
	local look = if eye then eye.CFrame.Position else here + V(0, 0, 20)
	local function lie(mark: Any, a: Vector3, b: Vector3)
		local y = a - b
		y = if y.Magnitude > 0.01 then y.Unit else way
		local back = mark.place - look
		local z = back - y * back:Dot(y)
		z = if z.Magnitude > 0.01 then z.Unit else y:Cross(V(1, 0, 0)).Unit
		-- (a turn of the axes that never jumps)
		mark.x, mark.y, mark.z = y:Cross(z), y, z
	end
	self.first = self.first or {}
	local first = self.first
	first.place, first.s, first.d, first.id = from, 0, self._d, self._id + 1
	lie(first, from, if marks[1] and marks[1].s > 0.2 then marks[1].place else from - way)
	for i, mark in marks do
		local a = if i > 1 then marks[i - 1].place else from
		local b = if marks[i + 1] then marks[i + 1].place else mark.place - (a - mark.place)
		lie(mark, a, b)
	end
end

local function frame(place: Vector3, x: Vector3, y: Vector3, z: Vector3): CFrame
	return CFrame.fromMatrix(place, x, y, z)
end

function Wake:_between(s: number): (Vector3, Any, Any, number)
	local before = self.first
	for _, mark in self.marks do
		if mark.s >= s then
			local wide = mark.s - before.s
			local share = if wide > 1e-3 then clamp((s - before.s) / wide, 0, 1) else 0
			return before.place:Lerp(mark.place, share), before, mark, share
		end
		before = mark
	end
	return before.place - (before.y or self.way) * (s - before.s), before, before, 0
end

function Wake:At(s: number): CFrame
	local place, a, b, share = self:_between(s)
	local y = (a.y:Lerp(b.y, share)).Unit
	local z = a.z:Lerp(b.z, share)
	z = (z - y * z:Dot(y)).Unit
	return frame(place, y:Cross(z), y, z)
end

function Wake:Upright(s: number, side: number?, up: number?): CFrame
	local own = self:At(s)
	return Toon.upright(self.kit, own.Position - own.XVector * (side or 0) + V(0, up or 0, 0))
end

function Wake:Band(things: { Any }, o: Any)
	local used = {}
	local from, to = o.from or 0, min(o.to or self.long, self.long)
	local n = #things
	local before = self.first
	if self.shown > 0 and to > from + 0.05 then
		local side, wide, lift = o.side, o.wide, o.near or 0
		local every = self.every * self.scale
		local function edge(mark: Any): Vector3
			local place = mark.place - mark.z * lift
			return if side then place - mark.x * side(mark.s, mark.d) else place
		end
		local function at(s: number, a: Any, b: Any): Any
			local share = clamp((s - a.s) / max(b.s - a.s, 1e-3), 0, 1)
			local one = { s = s, d = a.d + (b.d - a.d) * share, place = a.place:Lerp(b.place, share) }
			one.x, one.y, one.z = a.x:Lerp(b.x, share), a.y, a.z:Lerp(b.z, share)
			return one
		end
		for _, mark in self.marks do
			local a, b = before, mark
			before = mark
			if b.s > from and a.s < to and b.s - a.s > 0.02 then
				if a.s < from then
					a = at(from, a, b)
				end
				local last = b.s >= to
				if last then
					b = at(to, a, b)
				end
				local index = mark.id % n + 1
				local thing = things[index]
				if not used[index] then
					used[index] = true
					local p, q = edge(a), edge(b)
					local y = p - q
					local length = y.Magnitude
					if length > 0.01 then
						y = y.Unit
						local z = a.z + b.z
						z = (z - y * z:Dot(y)).Unit
						local much = if type(wide) == "function"
							then wide((a.s + b.s) / 2, (a.d + b.d) / 2, min(1, (b.s - a.s) / every))
							else wide
						-- A little longer than it is: no gap in a bend.
						thing:Put(
							frame(p + y * 0.04 * self.scale, y:Cross(z), y, z),
							V(max(much * self.scale, 0.01), length + 0.08 * self.scale, 0.3)
						)
					end
				end
				if last then
					break
				end
			end
		end
	end
	for i, thing in things do
		if not used[i] then
			thing:Hide()
		end
	end
end

function Wake:End(thing: Any, s: number, wide: number, near: number?)
	local size = wide * self.scale * min(1, self.long / (2 * self.scale))
	if self.shown == 0 or size < 0.03 then
		thing:Hide()
		return
	end
	local own = self:At(if s <= 0 then 0 else s) * CFrame.new(0, 0, -(near or 0.02))
	thing:Put(if s <= 0 then own * CFrame.Angles(0, 0, math.pi) else own, V(size, size, 0.3))
end

function Wake:Seat(s: number): number
	if self.shown == 0 then
		return 0
	end
	local size = min(1, math.max(0, self.long / self.scale - s - 0.4) / 1.2) * self.scale
	return if size < 0.03 then 0 else size
end

function Wake:Queue(things: { Any }, o: Any, fn: (Any, number, CFrame, number, number) -> ())
	local behind = self.near > 0.5
	local gap = if behind then o.close or o.gap * 0.85 else o.gap
	for i, thing in things do
		local s = o.first + gap * (i - 1)
		local size = self:Seat(s)
		if size == 0 then
			thing:Hide()
		else
			fn(
				thing,
				i,
				self:Upright(s * self.scale)
					* CFrame.new(0, 0, if behind then -0.12 - 0.09 * i else -0.12 - 0.04 * i),
				size,
				s
			)
		end
	end
end

function Wake:Each(things: { Any }, fn: (Any, Any, number) -> ())
	local used, n = {}, #things
	if self.shown > 0 then
		for _, mark in self.marks do
			local index = mark.id % n + 1
			if not used[index] and mark.s < self.long then
				used[index] = true
				local share = Ease.pop(mark.age, 0.8)
					* (1 - Ease.into(Ease.at(mark.s, self.long * 0.72, self.long)))
				fn(things[index], mark, share * self.shown)
			end
		end
	end
	for i, thing in things do
		if not used[i] then
			thing:Hide()
		end
	end
end

-- A number between 0 and 1 for every mark, always the same.
function Wake.hash(i: number, n: number): number
	local x = math.sin(i * 91.7 + n * 47.3) * 9341.37
	return x - math.floor(x)
end

return Wake
