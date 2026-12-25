--!strict
--[[
	Course: where he swims, as a pure function of the time. The server writes a row whenever something pulls him (weight, sail, whale), always a
	second ahead; from that row on both sides count the same steps, so nothing else is sent and all of them stand on the same back.

	  row = { t, x, z, r, v, w, way = 1 | -1, side = -1..1, sail = times as fast, px, pz, dull }
	                                      x, z from the middle of the lagoon; r = yaw, 0 looks to -z; v, w = how fast he swims and turns;
	                                      px, pz = what pushes him off; dull = how long he has made no headway (0..1), above 1: he swims
	                                      his own way for a while

	  Course.step(state, t)                 one step of STEP seconds, in place
	  Course.start(share, way, t) -> row    on his lane, 0 = at the north wing of Aunt Pancake, 1 = at the other
	  Course.lane(share) -> x, z            Course.share(x, z) -> share

	  local track = Course.new(calm)        calm(t) -> 0..1: how much he rests (the dry hour), known on both sides
	  track:Set({ row, ... }, now?)         the rows that count, the oldest first. now: if one of them came too late, he slips over to the
	                                        new way within EASES seconds instead of jumping
	  track:State(t) -> state               at the last step before t: what a new row begins with; .t is the time of that step
	  track:At(t) -> x, z, r                between the steps, evenly
	  track:Speed(t) -> studs a second, radians a second
]]

local Config = require(script.Parent.Config)

local sin, cos, atan2, sqrt, rad, pi, clamp, floor =
	math.sin, math.cos, math.atan2, math.sqrt, math.rad, math.pi, math.clamp, math.floor

export type Row = {
	t: number,
	x: number,
	z: number,
	r: number,
	v: number,
	w: number,
	way: number,
	side: number,
	sail: number,
	px: number,
	pz: number,
	dull: number,
}

local STEP = Config.STEP
local LANE = Config.LANE
local FROM, SPAN = rad(LANE.from), rad(LANE.span)
local LONG = SPAN * LANE.r

local Course = { LONG = LONG }

local function wrap(a: number): number
	return (a + pi) % (2 * pi) - pi
end

function Course.lane(share: number): (number, number)
	local a = FROM - share * SPAN
	return cos(a) * LANE.r, sin(a) * LANE.r
end

function Course.share(x: number, z: number): number
	local a = (FROM - atan2(z, x)) % (2 * pi)
	-- on the short side, beside Aunt Pancake, the nearer end counts
	return if a > SPAN + (2 * pi - SPAN) / 2 then (a - 2 * pi) / SPAN else a / SPAN
end

function Course.start(share: number, way: number, t: number): Row
	local x, z = Course.lane(share)
	local tx, tz = Course.lane(share + way * 0.02)
	return {
		t = t,
		x = x,
		z = z,
		r = atan2(-(tx - x), -(tz - z)),
		v = Config.FAST,
		w = 0,
		way = way,
		side = 0,
		sail = 1,
		px = 0,
		pz = 0,
		dull = 0,
	}
end

-- He as three rounds one behind the other: how far ahead of his middle, how wide.
local ROUNDS = { { 47, 21 }, { 4, 32 }, { -42, 22 } }
Course.ROUNDS = ROUNDS

-- How far a round is from the nearest thing, and the way out.
local function gap(x: number, z: number, r: number): (number, number, number)
	local d = sqrt(x * x + z * z)
	d = if d < 1e-3 then 1e-3 else d
	local best, nx, nz = d - r - Config.BELL, x / d, z / d
	local shore = Config.SHORE - d - r
	if shore < best then
		best, nx, nz = shore, -x / d, -z / d
	end
	for _, rock in Config.ROCKS do
		local dx, dz = x - rock[1], z - rock[2]
		local far = dx * dx + dz * dz
		local reach = r + rock[3] + best
		if reach > 0 and far < reach * reach then
			local one = sqrt(far)
			one = if one < 1e-3 then 1e-3 else one
			best, nx, nz = one - r - rock[3], dx / one, dz / one
		end
	end
	return best, nx, nz
end

function Course.room(state: any): number
	local fx, fz, best = -sin(state.r), -cos(state.r), math.huge
	for _, round in ROUNDS do
		best = math.min(best, (gap(state.x + fx * round[1], state.z + fz * round[1], round[2])))
	end
	return best
end

-- He floats, so he turns on the spot: an oar on each side. He slows down for what is ahead, and water that is squeezed pushes him off.
function Course.step(s: Row, rests: number)
	local share = Course.share(s.x, s.z)
	local fx, fz = -sin(s.r), -cos(s.r)
	local pull = clamp(math.abs(s.side) * 1.7, 0, 1)
	-- Somebody heavy has steered him into a corner: he feels it with his feet, swims out by himself, and then she has the helm again.
	if s.dull > 1 then
		if s.v > Config.FAST * 0.6 then -- only what he really swims counts, or she has him back in the corner before he is out
			s.dull -= STEP / Config.OWN
		end
		if s.dull <= 1 then
			s.dull = 0
		end
		pull = 0
	elseif pull > 0 and rests < 0.3 and s.v < Config.FAST * 0.45 then
		s.dull += STEP / Config.DULL
		if s.dull > 1 then
			s.dull = 2
		end
	else
		s.dull = math.max(0, s.dull - STEP / Config.DULL)
	end
	if s.way > 0 and share > 0.99 then
		s.way = -1
	elseif s.way < 0 and share < 0.01 then
		s.way = 1
	elseif pull > 0.5 and share > 0.1 and share < 0.9 then
		-- Whoever turned him round has turned him round: he goes on that way. Along his lane is over the north.
		local along = (s.z * fx - s.x * fz) / sqrt(s.x * s.x + s.z * s.z)
		if along * s.way < -0.3 then
			s.way = -s.way
		end
	end
	local tx, tz = Course.lane(clamp(share + s.way * Config.AHEAD / LONG, 0, 1))
	local want = wrap(atan2(-(tx - s.x), -(tz - s.z)) - s.r)
	if math.abs(want) > 2.4 then -- right behind him: he goes on the way round he has begun, else the way with his face to Medusa
		want = math.abs(want) * (if s.w > 0.01 then 1 elseif s.w < -0.01 then -1 else s.way)
	end
	local w = clamp(want * 0.35, -Config.TURN, Config.TURN)
	-- Who is heavy says where he goes; an empty belly swims home to its lane.
	w += (-s.side * Config.LEANS - w) * pull
	w *= 1 - rests

	local v = Config.FAST * s.sail * (1 - rests)
	if pull < 1 then
		v *= 1 - (1 - pull) * (1 - clamp(1.25 * cos(want), 0.1, 1))
	end
	local px, pz = 0, 0
	local lx, lz = -cos(s.r), sin(s.r) -- where what is ahead of his middle goes when he turns left
	for n, round in ROUNDS do
		local x, z = s.x + fx * round[1], s.z + fz * round[1]
		local far, nx, nz = gap(x, z, round[2])
		if far < Config.SOFT then
			local push = (Config.SOFT - far) * 0.35
			px += nx * push
			pz += nz * push
		end
		local sweeps = -(nx * lx + nz * lz) * round[1] -- studs nearer for each radian
		if sweeps * w > 0 then
			local most = math.max(0, far - 2) * 0.2 / math.abs(sweeps)
			w = clamp(w, -most, most)
		end
		local into = -(nx * fx + nz * fz)
		if n < #ROUNDS and into > 0.1 then
			v = math.min(v, math.max(0, far - 2) * 0.22 / into)
		end
	end
	local push = sqrt(px * px + pz * pz)
	if push > Config.PUSH then
		px, pz = px / push * Config.PUSH, pz / push * Config.PUSH
	end
	local ease = Config.EASE * STEP * (if math.abs(w) < math.abs(s.w) then 2 else 1) -- he stops sooner than he begins
	s.w += clamp(w - s.w, -ease, ease)
	s.v += clamp(v - s.v, -Config.RUSH * STEP * 2, Config.RUSH * STEP)
	-- the push has to begin and end softly as well
	s.px += clamp(px - s.px, -Config.RUSH * STEP, Config.RUSH * STEP)
	s.pz += clamp(pz - s.pz, -Config.RUSH * STEP, Config.RUSH * STEP)

	local r = s.r + s.w * STEP / 2
	s.x += (-sin(r) * s.v + s.px) * STEP
	s.z += (-cos(r) * s.v + s.pz) * STEP
	s.r = wrap(s.r + s.w * STEP)
	s.t += STEP
end

-- ─── Counting on from rows ───────────────────────────────────────────────────────────

local Track = {}
Track.__index = Track

function Course.new(calm: ((number) -> number)?): any
	return setmetatable({ calm = calm, legs = {} }, Track)
end

local EASES = 3

function Track.Set(self: any, rows: { Row }, now: number?)
	local x, z, r = nil, nil, nil
	if now then
		x, z, r = self:At(now)
	end
	local legs = {}
	for n, row in rows do
		for _, leg in self.legs do -- counted already
			if
				leg.row.t == row.t
				and leg.row.x == row.x
				and leg.row.side == row.side
				and leg.row.sail == row.sail
			then
				legs[n] = leg
			end
		end
		legs[n] = legs[n] or { row = table.clone(row), steps = { [0] = table.clone(row) }, last = 0 }
	end
	self.legs = legs
	if x and now then
		self.slip = nil
		local u, v, w = self:At(now)
		local dx, dz, dr = x - u, z - v, wrap(r - w)
		if dx * dx + dz * dz + dr * dr > 1e-8 then
			self.slip = { t = now, x = dx, z = dz, r = dr }
		end
	end
end

local MOST = 4 * 60 * 10 -- steps: nobody counts further than ten minutes from one row

function Track._leg(self: any, t: number): any
	local best = self.legs[1]
	for _, leg in self.legs do
		if leg.row.t <= t then
			best = leg
		end
	end
	return best
end

function Track._to(self: any, leg: any, n: number): any
	while leg.last < n do
		local s = table.clone(leg.steps[leg.last])
		Course.step(s, if self.calm then self.calm(s.t) else 0)
		leg.last += 1
		s.t = leg.row.t + leg.last * STEP
		leg.steps[leg.last] = s
	end
	return leg.steps[n]
end

function Track.State(self: any, t: number): Row?
	local leg = self:_leg(t)
	if not leg then
		return nil
	end
	return self:_to(leg, clamp(floor((t - leg.row.t) / STEP + 1e-6), 0, MOST))
end

function Track.At(self: any, t: number): (number?, number?, number?)
	local leg = self:_leg(t)
	if not leg then
		return nil
	end
	local at = clamp((t - leg.row.t) / STEP, 0, MOST)
	local n = floor(at)
	local a, b, k = self:_to(leg, n), self:_to(leg, n + 1), at - n
	local x, z, r = a.x + (b.x - a.x) * k, a.z + (b.z - a.z) * k, a.r + wrap(b.r - a.r) * k
	local slip = self.slip
	if slip then
		local u = clamp((t - slip.t) / EASES, 0, 1)
		local share = 1 - u * u * (3 - 2 * u)
		x, z, r = x + slip.x * share, z + slip.z * share, r + slip.r * share
	end
	return x, z, r
end

function Track.Speed(self: any, t: number): (number, number)
	local s = self:State(t)
	if not s then
		return 0, 0
	end
	return s.v, s.w
end

return Course
