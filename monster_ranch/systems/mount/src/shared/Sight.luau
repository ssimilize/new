--!native
--[[
	Sight: where the eye is behind a body, and that nothing stands between the two. Pure: client/Eye asks it every frame, the spec
	in twenty places of Toon Meadows.

		Sight.rig(as, near, tall, head?, seats?) -> rig
			as = the size on its way (0 to 3), near = 0..1: a house and a hill are seen from right behind the hero on her head and not
			from behind her tail; head = where that is from her feet; seats = her row of shared/Seats
			rig = { up, ahead (what is looked at, over her feet and in front of them), far, pitch (degrees), fov, rush, lag }
		Sight.from(rig, focus, yaw, pitch, height) -> Vector3      where the eye wants to be; pitch: radians away from the rig's
		Sight.rise(look, rig, focus, yaw, pitch, now) -> degrees   so much higher it has to be, to look over what is in its way
		Sight.clear(look, focus, from) -> share, { [thing] = true }
			share of the way from the focus on which the eye has a free line; the things on it that have to be seen through.
			More than 1: the focus is inside a body and the eye steps back until it is out of the fur.
			A body that is large is never between them; one of her own size only never around the eye.
		Sight.follow(chase, yaw, ahead, k, dt) -> yaw              the picture comes round behind her who runs towards `ahead`, slowly
			chase = {} at first; k = 0..1 how much. A thumb held to the side is always to the side of the picture: the picture
			would go round and round after it. Only what brings it no nearer to her counts, and after Config.CHASE it stays.
		look = { solids, tall, height = fn(x, z), bodies = { { x, z, r, low, high, large } }, through = fn(thing) -> boolean }

	A thing that is thin or small is seen through. Before a large one the eye comes forward, unless that would put it on her neck:
	then it is seen through as well. Ground is never seen through; there the eye rises.
]]

local Config = require(script.Parent.Config)

local abs, clamp, exp, log, max, min, sqrt =
	math.abs, math.clamp, math.exp, math.log, math.max, math.min, math.sqrt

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

function Sight.clear(look: any, focus: Vector3, from: Vector3): (number, { [any]: boolean })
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
	local out = 0
	for _, body in look.bodies do
		local enter, leave = drum(focus, dir, body, fat)
		if enter then
			if enter > 0 then
				if enter < far and (body.large or leave > far) then
					stop = min(stop, enter)
				end
			elseif leave < far * 3 then
				out = max(out, leave)
			end
		end
	end
	if out > 0 and out > stop and stop == far then
		stop = out
	end
	for thing, enter in found do
		if enter < stop + fat then
			see[thing] = true
		end
	end
	return max(stop / far, 0.06), see
end

function Sight.from(
	rig: any,
	focus: Vector3,
	yaw: number,
	pitch: number,
	height: (number, number) -> number
): Vector3
	local tilt = clamp(math.rad(rig.pitch) + pitch, math.rad(-24), math.rad(74))
	local flat = math.cos(tilt) * rig.far
	local x, z = focus.X + math.sin(yaw) * flat, focus.Z + math.cos(yaw) * flat
	return Vector3.new(
		x,
		max(focus.Y + math.sin(tilt) * rig.far, height(x, z) + max(0.5, rig.far * 0.045)),
		z
	)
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
function Sight.rise(look: any, rig: any, focus: Vector3, yaw: number, pitch: number, now: number): number
	local best, most = 0, 0
	for _, lift in Config.LIFTS do
		local from = Sight.from(rig, focus, yaw, pitch + math.rad(lift), look.height)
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
