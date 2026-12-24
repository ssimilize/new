--!strict
--!native
--!optimize 2
--[[
	Long: a row of points that hangs on her and comes after her: the scarf that grows (Build/OneMore). Pure numbers, the same in Lune.

		local long = Long.new(count, hand)        count + 1 points, `hand` studs from one to the next
		long:Step(dt, {
			anchor = Vector3, out = Vector3       where it leaves her, and which way its first hand points
			floor = number                        the ground under her now; behind her it is where she has been
			air = Vector3                         how the air moves, studs a second (without her own speed)
			bodies = { { a, b, r } }?             what it goes around, never through: capsules. The first one is herself
			neck = { place = CFrame, r }?         somebody stands near who may have the end round the neck; +Y along the neck
		})
		long.x .y .z                              the points, 1 .. count + 1
		long.wound                                0..1: how far its end lies round that neck
		long:Frames() -> { CFrame }           one for each hand: its middle, -Z towards her, X across the cloth. On the ground it lies
		                                          flat, in the air it stands on its edge and turns a little along the way
		long:Lay(anchor, out)                     there at once, hanging straight down

	Whoever calls it 60 times a second or 12 gets the same scarf: it goes in steps of its own.
]]

local Long = {}
Long.__index = Long

local V = Vector3.new
local sin, cos, sqrt, max, min, clamp, exp, pi, floor =
	math.sin, math.cos, math.sqrt, math.max, math.min, math.clamp, math.exp, math.pi, math.floor

local STEP, MOST = 1 / 60, 5 -- a step; so many at once, then it waits
local PULL, DRAG = 15, 3.1 -- down; how much the air takes it along (it falls with PULL / DRAG)
local ROUNDS = 5
local FROM, TURNS = 20, 1.35 -- hands from which it reaches round somebody else's neck; how often
local CLEAR = 0.05

export type Body = { a: Vector3, b: Vector3, r: number }

function Long.new(count: number, hand: number): any
	local n = count + 1
	local self = {
		count = count,
		hand = hand,
		x = table.create(n, 0),
		y = table.create(n, 0),
		z = table.create(n, 0),
		ox = table.create(n, 0),
		oy = table.create(n, 0),
		oz = table.create(n, 0),
		way = {} :: { { number } }, -- where she has been: x, z, height, studs so far; the newest last
		time = 0,
		rest = 0,
		wound = 0,
		around = 0, -- so many hands of it
		laid = false,
	}
	return setmetatable(self, Long)
end

function Long.Lay(self: any, anchor: Vector3, out: Vector3)
	local flat = V(out.X, 0, out.Z)
	flat = if flat.Magnitude > 0.01 then flat.Unit else V(0, 0, 1)
	for i = 1, self.count + 1 do
		local s = (i - 1) * self.hand
		local p = anchor + flat * (min(s, 0.5) + max(s - 3.2, 0)) - V(0, min(max(s - 0.4, 0), 2.8), 0)
		self.x[i], self.y[i], self.z[i] = p.X, p.Y, p.Z
		self.ox[i], self.oy[i], self.oz[i] = p.X, p.Y, p.Z
	end
	self.way = {}
	self.laid = true
end

-- The height of the ground so many studs behind her, along the way she came.
function Long._behind(self: any, studs: number, here: number): number
	local way = self.way
	local last = way[#way]
	if not last then
		return here
	end
	for i = #way, 1, -1 do
		if last[4] - way[i][4] >= studs then
			return way[i][3]
		end
	end
	return way[1][3]
end

local function goes(self: any, at: Vector3, height: number)
	local way = self.way
	local last = way[#way]
	if not last then
		way[1] = { at.X, at.Z, height, 0 }
		return
	end
	local much = sqrt((at.X - last[1]) ^ 2 + (at.Z - last[2]) ^ 2)
	if much > 0.6 then
		way[#way + 1] = { at.X, at.Z, height, last[4] + much }
		if #way > 48 then
			table.remove(way, 1)
		end
	elseif #way == 1 then
		last[3] = height
	end
end

function Long.Step(self: any, dt: number, o: any)
	local first = o.anchor
	if
		not self.laid
		or (V(self.x[1], self.y[1], self.z[1]) - first).Magnitude > max(9, self.count * self.hand * 0.6)
	then
		-- New, or she was somewhere else all of a sudden.
		self:Lay(first, o.out)
	end
	goes(self, first, o.floor)
	self.floor = o.floor
	self.rest = min(self.rest + dt, STEP * MOST)
	local from = V(self.x[1], self.y[1], self.z[1])
	local many = floor(self.rest / STEP + 1e-6)
	self.rest -= many * STEP
	for i = 1, many do
		self:_step(from:Lerp(first, i / many), o)
	end
	if many == 0 then
		self.x[1], self.y[1], self.z[1] = first.X, first.Y, first.Z
	end
end

-- Out of everything it goes around.
function Long._around(self: any, bodies: { Body }, out: Vector3, last: number)
	local x, y, z = self.x, self.y, self.z
	for k, body in bodies do
		local ax, ay, az = body.a.X, body.a.Y, body.a.Z
		local bx, by, bz = body.b.X - ax, body.b.Y - ay, body.b.Z - az
		local long, r, high = bx * bx + by * by + bz * bz, body.r + CLEAR, body.b.Y + 0.2
		for i = 3, last do
			local t = if long > 0
				then clamp(((x[i] - ax) * bx + (y[i] - ay) * by + (z[i] - az) * bz) / long, 0, 1)
				else 0
			local px, py, pz = x[i] - ax - bx * t, y[i] - ay - by * t, z[i] - az - bz * t
			if k == 1 then
				py = 0 -- around her, never over her head or under her feet
			end
			local d = sqrt(px * px + py * py + pz * pz)
			if d < r and (k > 1 or y[i] < high) then
				if d < 1e-4 then
					px, py, pz = out.X, 0, out.Z
					d = max(sqrt(px * px + pz * pz), 0.1)
				end
				local off = (r - d) / d
				x[i] += px * off
				y[i] += py * off
				z[i] += pz * off
			end
		end
	end
end

function Long._step(self: any, anchor: Vector3, o: any)
	local x, y, z, ox, oy, oz = self.x, self.y, self.z, self.ox, self.oy, self.oz
	local n, hand = self.count + 1, self.hand
	self.time += STEP
	local time, air = self.time, o.air
	local keep = exp(-DRAG * STEP)
	local speed = (anchor - V(x[1], y[1], z[1])).Magnitude / STEP
	local flap = min(speed + air.Magnitude, 26) * 1.5
	local side = V(-(anchor.Z - z[2]), 0, anchor.X - x[2])
	side = if side.Magnitude > 0.01 then side.Unit else V(1, 0, 0)

	-- Whose neck: held only while it is long enough to hang between the two of them.
	local neck, goal = o.neck, 0
	if neck and self.count * hand >= FROM * 0.3 - 0.01 then
		local once = 2 * pi * (neck.r + 0.09) / hand
		-- What is left when it has gone over to that neck, a little loose.
		local spare = self.count - (neck.place.Position - anchor).Magnitude * 1.18 / hand
		if self.wound == 0 then
			self.around = floor(min(once * TURNS, spare) + 0.5)
		end
		goal = if self.around >= once * 0.85 and spare > self.around - 1.5 then 1 else 0
	end
	local many: number = self.around
	self.wound += clamp(goal - self.wound, -STEP / 0.35, STEP / 0.9)
	local wound = self.wound

	for i = 3, n do
		local vx, vy, vz = (x[i] - ox[i]) / STEP, (y[i] - oy[i]) / STEP, (z[i] - oz[i]) / STEP
		ox[i], oy[i], oz[i] = x[i], y[i], z[i]
		-- A wave runs along it, wider towards its end.
		local wave = flap * sin(time * 9 - i * hand * 2.1) * min((i - 2) / 9, 1)
		vx = air.X + (vx - air.X) * keep + side.X * wave * STEP * 3
		vz = air.Z + (vz - air.Z) * keep + side.Z * wave * STEP * 3
		vy = air.Y
			+ (vy - air.Y) * keep
			- PULL * STEP
			+ flap * 0.35 * cos(time * 7.3 - i * hand * 1.7) * STEP * 3
		x[i] += vx * STEP
		y[i] += vy * STEP
		z[i] += vz * STEP
	end
	x[1], y[1], z[1] = anchor.X, anchor.Y, anchor.Z
	local second = anchor + o.out * hand
	x[2], y[2], z[2] = second.X, second.Y, second.Z

	if wound > 0 and neck and many > 0 then
		local place: CFrame, r = neck.place, neck.r + 0.09
		local to = place:PointToObjectSpace(anchor)
		local start = math.atan2(to.Z, to.X)
		for k = 0, many - 1 do
			local i = n - many + 1 + k
			if i > 2 then
				local a = start + k * hand / r
				local p = place * V(cos(a) * r, 0.13 - 0.3 * k / many, sin(a) * r)
				-- The end comes first and in a small bow over the shoulder; the rest goes after it.
				local own = clamp(wound * 1.8 - 0.8 * (1 - k / many), 0, 1)
				local much = own * own * (if own >= 1 then 1 else 0.3)
				x[i] += (p.X - x[i]) * much
				y[i] += (p.Y + 0.9 * sin(own * pi) - y[i]) * much
				z[i] += (p.Z - z[i]) * much
			end
		end
	end

	local bodies: { Body } = o.bodies or {}
	local tied = if wound >= 1 then n - many else n
	for round = 1, ROUNDS do
		-- Cloth so thick does not fold back on itself.
		for i = 3, min(n - 1, tied - 1) do
			local dx, dy, dz = x[i + 1] - x[i - 1], y[i + 1] - y[i - 1], z[i + 1] - z[i - 1]
			local d = sqrt(dx * dx + dy * dy + dz * dz)
			local least = hand * 1.5
			if d < least and d > 1e-6 then
				local off = (d - least) / d * 0.5
				x[i + 1] -= dx * off
				y[i + 1] -= dy * off
				z[i + 1] -= dz * off
			end
		end
		self:_around(bodies, o.out, min(n, tied))
		-- The last time from her to its end: then every hand is as long as it is, however fast she turns. What that moves is
		-- no speed of its own, or a long one would whip.
		local last = round == ROUNDS and tied == n
		for i = 2, min(tied, n - 1) do
			local j = i + 1
			local dx, dy, dz = x[j] - x[i], y[j] - y[i], z[j] - z[i]
			local d = sqrt(dx * dx + dy * dy + dz * dz)
			if d > 1e-6 and (d > hand or not last) then
				local off = (d - hand) / d
				-- (Between her and somebody else's neck both ends stand still.)
				local a = if i == 2 or last then 0 elseif j > tied then 1 else 0.5
				local b = 1 - a
				x[i] += dx * off * a
				y[i] += dy * off * a
				z[i] += dz * off * a
				x[j] -= dx * off * b
				y[j] -= dy * off * b
				z[j] -= dz * off * b
				if last then
					ox[j] -= dx * off * 0.8
					oy[j] -= dy * off * 0.8
					oz[j] -= dz * off * 0.8
				end
			end
		end
	end
	self:_around(bodies, o.out, min(n, tied, 14))
	for i = 3, n do
		local ground = self:_behind(max((i - 6) * hand, 0), o.floor) + CLEAR + 0.012 * (i % 4)
		if y[i] < ground then
			y[i] = ground
			-- It drags.
			ox[i] = x[i] - (x[i] - ox[i]) * 0.55
			oz[i] = z[i] - (z[i] - oz[i]) * 0.55
			oy[i] = ground
		end
	end
	for i = 1, 2 do
		ox[i], oy[i], oz[i] = x[i], y[i], z[i]
	end
end

function Long.Frames(self: any): { CFrame }
	local x, y, z, n = self.x, self.y, self.z, self.count + 1
	local across: { Vector3 } = table.create(n)
	local last: Vector3? = nil
	for i = 1, n do
		local a, b = max(i - 1, 1), min(i + 1, n)
		local way = V(x[b] - x[a], y[b] - y[a], z[b] - z[a])
		way = if way.Magnitude > 1e-5 then way.Unit else V(0, 0, 1)
		local flat = V(-way.Z, 0, way.X)
		if flat.Magnitude < 0.15 then
			flat = last or V(1, 0, 0)
		end
		flat = (flat - way * flat:Dot(way)).Unit
		if last and flat:Dot(last) < 0 and flat:Dot(last) < -0.3 then
			-- (It has gone straight down and up again: the same side stays the same side.)
			flat = -flat
		end
		local ground = self:_behind(max((i - 6) * self.hand, 0), self.floor or -1e3)
		local high = clamp((y[i] - ground - 0.2) / 0.9, 0, 1)
		local turn = high * (1.15 + 0.35 * sin(self.time * 4 - i * self.hand * 1.3))
		local up = way:Cross(flat)
		across[i] = (flat * cos(turn) + up * sin(turn)).Unit
		last = flat
	end
	local frames = table.create(n - 1)
	for i = 1, n - 1 do
		local a, b = V(x[i], y[i], z[i]), V(x[i + 1], y[i + 1], z[i + 1])
		local back = b - a
		back = if back.Magnitude > 1e-5 then back.Unit else V(0, 0, 1)
		local side = across[i] + across[i + 1]
		side -= back * side:Dot(back)
		side = if side.Magnitude > 1e-3 then side.Unit else across[i]
		frames[i] = CFrame.fromMatrix((a + b) / 2, side, back:Cross(side), back)
	end
	return frames
end

return Long
