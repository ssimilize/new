--!native
--[[
	Sight: where the eye is behind a body, and that nothing stands between the two. Pure: client/Eye asks it every frame, the spec
	in twenty places of Toon Meadows.

		Sight.rig(as, near, tall, head?, seats?) -> rig
			as = the size on its way (0 to 3), near = 0..1: a house and a hill are seen from right behind the hero on her head and not
			from behind her tail; head = where that is from her feet; seats = her row of shared/Seats
			rig = { up, ahead (what is looked at, over her feet and in front of them), far, pitch (degrees), fov, rush, lag }
		Sight.from(rig, focus, yaw, pitch, height, near?) -> Vector3      where the eye wants to be; pitch: radians away from the rig's
		Sight.nearer(rig, focus, yaw, pitch, height, low?) -> near      how much of its way it goes with a slope at her back
		Sight.rise(look, rig, focus, yaw, pitch, now) -> degrees   so much higher it has to be, to look over what is in its way
		Sight.clear(look, focus, from, alone?) -> share, { [thing] = true }, least, most
			share of the way from the focus on which the eye has a free line; the things on it that have to be seen through.
			More than 1: the focus is inside a body and the eye steps back until it is out of the fur.
			A body that is large is never between them; one of her own size only never around the eye. Between least and most
			(shares too) nobody's body is. alone: `share` and the things as if no body were there.
		Sight.wall(look, focus, dir, far, at, later) -> studs      so far the eye may go before a body, as they all stand in `later`
			seconds: whoever walks, grows or is about to be large (vx, vz, grows, goal) comes before the eye has to jump. at: where
			it wants to be, up to far: one of her own size only counts when the eye would be in it. Who is around the focus does not
		Sight.blocks(focus, dir, at, body) -> boolean              is this body around the eye there, or large and before it
		Sight.inside(look, at, pad?) -> boolean                    is this place in somebody's body; Sight.within(body, at, pad): in this one
		Sight.air(look, rig, focus, yaw, pitch) -> yaw             the way to look nearest to `yaw` in which the eye has air: she became
			a kitten between the feet of a hill
		Sight.hull(line, form) -> hull | nil                       where such a body is solid (shared/Hulls), once
		Sight.follow(chase, yaw, ahead, k, dt) -> yaw              the picture comes round behind her who runs towards `ahead`, slowly
			chase = {} at first; k = 0..1 how much. A thumb held to the side is always to the side of the picture: the picture
			would go round and round after it. Only what brings it no nearer to her counts, and after Config.CHASE it stays.
		look = { solids, tall, height = fn(x, z), low = fn(x, z)?, bodies = { body }, through = fn(thing) -> boolean, skip = { [critter] = true }? }
			body = { x, z, r, low, high, large }: an upright drum, or { x, y, z, rx, rz, tall, large, hull }: her feet, where her right
			hand is, her height; vx, vz, grows = studs a second, goal = the height she is about to have (all four may be missing)

	A thing that is thin or small is seen through. Before a large one the eye comes forward, unless that would put it on her neck:
	then it is seen through as well. Ground is never seen through; there the eye rises.
]]

local Config = require(script.Parent.Config)
local Hulls = require(script.Parent.Hulls) :: any

local abs, clamp, exp, log, max, min, sqrt =
	math.abs, math.clamp, math.exp, math.log, math.max, math.min, math.sqrt

local V3 = Vector3.new
local UP = V3(0, 1, 0)

local Sight = {}

local FAT = 0.035 -- the line is so thick, share of its length: a corner of the picture is not filled either
local SMALL, THIN = 1.5, 0.22 -- times her height; share of the way
local CLOSE = 0.42 -- nearer than this share the eye does not come for a thing that can be seen through
local STEPS = 16 -- looks at the ground along the line

local function between(name: string, as: number): number
	local rows = Config.EYE
	local i = clamp(as // 1, 0, 2)
	local a, b = (rows[i + 1] :: any)[name], (rows[i + 2] :: any)[name]
	local t = as - i -- a spring may go a little past both ends
	return if name == "far" then a * exp(log(b / a) * t) else a + (b - a) * t
end

function Sight.rig(as: number, near: number, tall: number, head: Vector3?, seats: any?): any
	local rig = {
		up = tall * between("up", as),
		ahead = 0,
		side = 0,
		far = between("far", as),
		pitch = between("pitch", as),
		fov = between("fov", as),
		rush = between("rush", as),
		lag = max(between("lag", as), 0.03),
	}
	local house, hill = Config.NEAR[2] :: any, Config.NEAR[3] :: any
	if seats then
		if seats[2] ~= nil then
			house = seats[2]
		end
		if seats[3] ~= nil then
			hill = seats[3]
		end
	end
	local up = clamp(as - 2, 0, 1)
	-- false: from nowhere near does one see him
	local k = near * clamp(as - 1, 0, 1) * ((if house then 1 - up else 0) + (if hill then up else 0))
	if k > 0 and head then
		house, hill = house or hill, hill or house
		local function own(i: number): number
			return house[i] + (hill[i] - house[i]) * up
		end
		local back, over, pitch, fov = own(1), own(2), own(3), own(4)
		local tilt = math.rad(pitch)
		rig.up += (head.Y + over - back * math.tan(tilt) - rig.up) * k
		rig.ahead, rig.side = -head.Z * k, (head.X + Config.LEFT * (1 - up)) * k
		rig.far = rig.far * exp(log(back / math.cos(tilt) / rig.far) * k)
		rig.pitch += (pitch - rig.pitch) * k
		rig.fov += (fov - rig.fov) * k
		rig.lag += (Config.NEAR_LAG - rig.lag) * k
	end
	return rig
end

-- Where a line goes into an upright drum and out of it.
local function drum(focus: Vector3, dir: Vector3, body: any, pad: number): (number?, number)
	local px, pz = focus.X - body.x, focus.Z - body.z
	local r = body.r + pad
	local a, b, c = dir.X * dir.X + dir.Z * dir.Z, px * dir.X + pz * dir.Z, px * px + pz * pz - r * r
	local enter, leave = -math.huge, math.huge
	if a > 1e-9 then
		local d = b * b - a * c
		if d <= 0 then
			return nil, 0
		end
		d = sqrt(d)
		enter, leave = (-b - d) / a, (-b + d) / a
	elseif c > 0 then
		return nil, 0
	end
	local low, high = body.low - pad, body.high + pad
	if abs(dir.Y) > 1e-6 then
		local y0, y1 = (low - focus.Y) / dir.Y, (high - focus.Y) / dir.Y
		enter, leave = max(enter, min(y0, y1)), min(leave, max(y0, y1))
	elseif focus.Y < low or focus.Y > high then
		return nil, 0
	end
	return if leave > max(enter, 0) then enter else nil, leave
end

-- Decoded when somebody of that kind is near for the first time.
local known: { [string]: any } = {}
function Sight.hull(line: string, form: number): any
	local letters = Hulls[line] and Hulls[line][form]
	if not letters then
		return nil
	end
	local key = line .. form
	local hull = known[key]
	if not hull then
		hull = { rows = {}, r = 0, low = math.huge, high = 0 }
		for i = 1, #letters, 5 do
			local x, z, r, low, high = string.byte(letters, i, i + 4)
			local row = {
				x = (x - 79) * 0.04,
				z = (z - 79) * 0.04,
				r = (r - 48) * 0.04,
				low = (low - 48) * 0.04,
				high = (high - 48) * 0.04,
			}
			table.insert(hull.rows, row)
			hull.r = max(hull.r, sqrt(row.x * row.x + row.z * row.z) + row.r)
			hull.low, hull.high = min(hull.low, row.low), max(hull.high, row.high)
		end
		known[key] = hull
	end
	return hull
end

local enters: { number }, leaves: { number }, larges: { boolean } = {}, {}, {}
local one = { x = 0, z = 0, r = 0, low = 0, high = 0 }

-- Where the line is in this body: written behind the first `count` of the three lists; how many there are now.
local function cross(
	focus: Vector3,
	dir: Vector3,
	body: any,
	pad: number,
	count: number,
	later: number
): number
	local hull, tall = body.hull, body.tall
	local bx, bz = body.x, body.z
	if later > 0 then
		bx += (body.vx or 0) * later
		bz += (body.vz or 0) * later
		if tall then
			tall = max(body.goal or 0, tall + (body.grows or 0) * later)
		end
	end
	if not hull then
		one.x, one.z, one.r, one.low, one.high = bx, bz, body.r, body.low, body.high
		local enter, leave = drum(focus, dir, one, pad)
		if enter then
			count += 1
			enters[count], leaves[count], larges[count] = enter, leave, body.large == true
		end
		return count
	end
	one.x, one.z, one.r = bx, bz, hull.r * tall
	one.low, one.high = body.y + hull.low * tall, body.y + hull.high * tall
	if not drum(focus, dir, one, pad) then
		return count
	end
	local rx, rz = body.rx, body.rz
	for _, row in hull.rows do
		one.x, one.z = bx + (row.x * rx - row.z * rz) * tall, bz + (row.x * rz + row.z * rx) * tall
		one.r = row.r * tall
		one.low, one.high = body.y + row.low * tall, body.y + row.high * tall
		local enter, leave = drum(focus, dir, one, pad)
		if enter then
			count += 1
			enters[count], leaves[count], larges[count] = enter, leave, body.large == true
		end
	end
	return count
end

-- The way along `dir` between the bodies, in studs: from `out` (0: the focus is in nobody) to `wall`.
local function air(look: any, focus: Vector3, dir: Vector3, far: number, pad: number): (number, number)
	local count = 0
	local skip = look.skip
	for _, body in look.bodies do
		if not (skip and skip[body.critter]) then
			count = cross(focus, dir, body, pad, count, 0)
		end
	end
	local out, wall = 0, math.huge
	for _ = 1, count do -- out of all in which the focus is, one behind the other
		local was = out
		for i = 1, count do
			if enters[i] <= out and leaves[i] > out then
				out = leaves[i]
			end
		end
		if was == out then
			break
		end
	end
	for i = 1, count do
		local enter = enters[i]
		if enter > out and enter < max(far, out) and (larges[i] or leaves[i] > max(far, out)) then
			wall = min(wall, enter)
		end
	end
	return out, wall
end

local FUR = 0.1 -- studs: so near to a body one is not in it yet

function Sight.wall(look: any, focus: Vector3, dir: Vector3, far: number, at: number, later: number): number
	local pad, skip = far * FAT + 0.3, look.skip
	local stop, small = at, false
	for _, body in look.bodies do
		if skip and skip[body.critter] then
			continue
		end
		local count = cross(focus, dir, body, pad, 0, later)
		for i = 1, count do
			local enter = enters[i]
			if enter > 0 then
				if larges[i] then
					stop = min(stop, enter)
				else
					small = true
				end
			end
		end
		-- She stands right beside it: only its fur is in the way, not the air around it.
		if count > 0 then
			for i = 1, cross(focus, dir, body, FUR, 0, later) do
				if enters[i] > 0 and larges[i] then
					stop = min(stop, enters[i])
				end
			end
		end
	end
	if small then
		for _, body in look.bodies do
			if not body.large and not (skip and skip[body.critter]) then
				for i = 1, cross(focus, dir, body, pad, 0, later) do
					if enters[i] > 0 and enters[i] < stop and leaves[i] > stop then
						stop = enters[i]
					end
				end
			end
		end
	end
	return stop
end

function Sight.blocks(focus: Vector3, dir: Vector3, at: number, body: any): boolean
	for i = 1, cross(focus, dir, body, FUR, 0, 0) do
		if enters[i] < at and (larges[i] or leaves[i] > at) then
			return true
		end
	end
	return false
end

-- Is a small one anywhere between the eye and the hero, or nearly? Who hides him is glass, whatever its size.
function Sight.between(focus: Vector3, dir: Vector3, at: number, body: any): boolean
	for i = 1, cross(focus, dir, body, at * 0.06, 0, 0) do
		if enters[i] < at and leaves[i] > 0 then
			return true
		end
	end
	return false
end

function Sight.clear(
	look: any,
	focus: Vector3,
	from: Vector3,
	alone: boolean?
): (number, { [any]: boolean }, number, number)
	local see: { [any]: boolean } = {}
	local way = from - focus
	local far = way.Magnitude
	if far < 0.5 then
		return 1, see
	end
	local dir = way / far
	local fat = far * FAT
	local stop = far

	-- the ground: from the focus outwards, and halved until it is known where the line goes under
	local height = look.height
	local function under(t: number): boolean
		return focus.Y + dir.Y * t
			< height(focus.X + dir.X * t, focus.Z + dir.Z * t) + min(fat, 0.05 * t + 0.1)
	end
	if not under(0) then
		for i = 1, STEPS do
			local t = far * i / STEPS
			if under(t) then
				local good, bad = far * (i - 1) / STEPS, t
				for _ = 1, 6 do
					local mid = (good + bad) / 2
					if under(mid) then
						bad = mid
					else
						good = mid
					end
				end
				stop = good
				break
			end
		end
	end

	-- the things
	local found: { [any]: number } = {}
	local tall, through = look.tall, look.through
	look.solids:Cast(focus, dir, far, fat, function(thing: any, enter: number, broad: number)
		local can = through(thing)
		local small = thing.soft or thing.tall <= tall * SMALL or broad <= max(far * THIN, tall * 0.6)
		if can and (small or enter - fat < far * CLOSE) then
			found[thing] = min(found[thing] or enter, enter)
		elseif not thing.soft and enter > 0 then
			stop = min(stop, enter - fat)
		end
	end)

	-- the others: never through their fur, and never inside it
	local out, wall = air(look, focus, dir, far, fat + 0.3)
	if not alone then
		stop = max(min(stop, wall), out)
	end
	for thing, enter in found do
		if enter < stop + fat then
			see[thing] = true
		end
	end
	return max(stop / far, 0.06), see, out / far, wall / far
end

function Sight.within(body: any, at: Vector3, pad: number): boolean
	for i = 1, cross(at, UP, body, pad, 0, 0) do
		if enters[i] <= 0 and leaves[i] > 0 then
			return true
		end
	end
	return false
end

function Sight.inside(look: any, at: Vector3, pad: number?): boolean
	for _, body in look.bodies do
		local count = cross(at, UP, body, pad or 0, 0, 0)
		for i = 1, count do
			if enters[i] <= 0 and leaves[i] > 0 then
				return true
			end
		end
	end
	return false
end

-- Nearest first; as good as free is good enough. Before her there should be air as well, or one looks at a leg.
function Sight.air(look: any, rig: any, focus: Vector3, yaw: number, pitch: number): number
	local best, most = yaw, -1
	for i = 0, 15 do
		local turn = (if i % 2 == 0 then -1 else 1) * ((i + 1) // 2) * math.pi / 8
		local from = Sight.from(rig, focus, yaw + turn, pitch, look.height)
		local share, _, least = Sight.clear(look, focus, from)
		local good = if least > 1.2 then 0.1 else min(share, 1)
		if good > 0.7 then
			local ahead = focus + (focus - from) * V3(1.6, 0, 1.6)
			local _, _, _, wall = Sight.clear(look, focus, ahead)
			good += 0.35 * min(wall, 1)
		end
		good -= abs(turn) * 0.09
		if good > most + 0.02 then
			best, most = yaw + turn, good
		end
	end
	return best
end

local STEEP = math.rad(32) -- how far down it looks at the most because of the ground
local NEARER, WORTH = 6, math.rad(7) -- tenths of its way it comes nearer for that; and how much it has to help
local PARTS = { 0.22, 0.4, 0.6, 0.82 }

-- How steeply the eye looks down from this share of its way, over the ground there and over what rises before it.
local function down(at: any, k: number): number
	local focus: Vector3, dx, dz, height = at.focus, at.dx * k, at.dz * k, at.height
	local y = focus.Y + at.up * k
	for _, part in PARTS do
		y = max(
			y,
			focus.Y + (height(focus.X + dx * part, focus.Z + dz * part) + at.pad * part - focus.Y) / part
		)
	end
	y = max(y, at.low(focus.X + dx, focus.Z + dz) + at.pad)
	return math.atan2(y - focus.Y, at.flat * k)
end

local at: any = {}
local function aim(rig: any, focus: Vector3, yaw: number, pitch: number)
	local tilt = clamp(math.rad(rig.pitch) + pitch, math.rad(-24), math.rad(74))
	at.focus, at.tilt, at.pad = focus, tilt, max(0.5, rig.far * 0.045)
	at.flat, at.up = max(math.cos(tilt) * rig.far, 0.01), math.sin(tilt) * rig.far
	at.dx, at.dz = math.sin(yaw) * at.flat, math.cos(yaw) * at.flat
end

-- With a slope at her back the eye does not climb up there and look down at the ground: it comes nearer, as far as that helps.
-- low = how deep an eye may be there, when that is more than the ground: a black line lies around the dog. Whoever asks goes there softly.
function Sight.nearer(
	rig: any,
	focus: Vector3,
	yaw: number,
	pitch: number,
	height: (number, number) -> number,
	low: ((number, number) -> number)?
): number
	aim(rig, focus, yaw, pitch)
	at.height, at.low = height, low or height
	local steep = max(STEEP, at.tilt) + 0.01
	local whole = down(at, 1)
	if whole <= steep then
		return 1
	end
	local best, least, far = 1, whole - WORTH, 1
	for n = 1, NEARER do
		local k = 1 - n * 0.1
		local now = down(at, k)
		if now <= steep then
			for _ = 1, 4 do -- as far out as it is good
				local mid = (k + far) / 2
				if down(at, mid) <= steep then
					k = mid
				else
					far = mid
				end
			end
			return k
		elseif now < least then
			best, least = k, now
		end
		far = k
	end
	return best
end

-- near = the share of the way it comes nearer (Sight.nearer), 1 = all of it.
function Sight.from(
	rig: any,
	focus: Vector3,
	yaw: number,
	pitch: number,
	height: (number, number) -> number,
	near: number?
): Vector3
	aim(rig, focus, yaw, pitch)
	local k = near or 1
	local x, z = focus.X + at.dx * k, focus.Z + at.dz * k
	return Vector3.new(x, max(focus.Y + at.up * k, height(x, z) + at.pad), z)
end

local function wrap(a: number): number
	return (a + math.pi) % (2 * math.pi) - math.pi
end

function Sight.follow(chase: any, yaw: number, ahead: number, k: number, dt: number): number
	local off = wrap(ahead - yaw)
	if chase.off then
		chase.sum = (chase.sum or 0) + max(chase.turn - max(chase.off - abs(off), 0), 0)
	end
	if abs(off) < 0.3 then
		chase.sum = (chase.sum or 0) * exp(-2 * dt)
	end
	-- not when she runs towards the picture, or it would spin
	local turn = math.sin(off) * Config.BEHIND * k * dt * (if abs(off) > 2.4 then 0.3 else 1)
	turn *= clamp(2 - 2 * (chase.sum or 0) / Config.CHASE, 0, 1)
	chase.off, chase.turn = abs(off), abs(turn)
	return wrap(yaw + turn)
end

-- The lowest height that is good enough; a higher one is given up only when the lower one is really good.
function Sight.rise(
	look: any,
	rig: any,
	focus: Vector3,
	yaw: number,
	pitch: number,
	now: number,
	near: number?
): number
	local best, most = 0, 0
	for _, lift in Config.LIFTS do
		local from = Sight.from(rig, focus, yaw, pitch + math.rad(lift), look.height, near)
		local share = Sight.clear(look, focus, from)
		if share >= (if lift < now then 0.85 else 0.62) then
			return lift
		elseif share > most + 0.08 then
			best, most = lift, share
		end
	end
	return best
end

return Sight
