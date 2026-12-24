--!strict
--[[
	Ride: the first twenty seconds, on Big Mama as tall as a hill. The player steers; she only leans to where the story is. Pure
	numbers, no parts: the client moves her by them, the spec plays them with hands that do nothing and hands that fight.

		local me = Ride.new()                       at the start of Config.WAY, looking along it
		Ride.step(me, x, z, dt) -> arrived          x, z = the way the player pushes, 0 to 1 (0, 0 = hands off: she finds it alone)
		me.x, me.z, me.yaw, me.turn, me.speed       yaw 0 = to -z, like a CFrame; turn in radians a second, for the lean
		me.share                                    how much of the way lies behind her, 0 to 1
		Ride.at(share) -> x, z, yaw                 a place on the way, for what has to stand beside it

	She cannot be led away: aside she goes at most ASIDE studs from the way, and never back. After PATIENCE seconds she follows
	her own nose more and more, so that everybody arrives.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Config = require(script.Parent.Config)

local Ride = {}

Ride.SPEED = Big.SIZES[4].speed
Ride.ASIDE = 130 -- studs beside the way
Ride.LEAN = math.rad(64) -- so far from the way the player may turn her
Ride.HOLD = 0.6 -- of her speed when the player pulls back
Ride.PATIENCE = { 34, 48 } -- seconds: until the first the player has all of it, from the second on nothing
Ride.STOP = 4 -- studs before the end she stands: she has seen him, and brakes by herself
Ride.AHEAD = 90

export type State = {
	x: number,
	z: number,
	yaw: number,
	turn: number,
	speed: number,
	share: number,
	time: number,
}

local points = { Config.START, table.unpack(Config.WAY) } :: { { x: number, z: number } }
local lengths, total = {}, 0
for i = 2, #points do
	local a, b = points[i - 1], points[i]
	lengths[i - 1] = math.sqrt((b.x - a.x) ^ 2 + (b.z - a.z) ^ 2)
	total += lengths[i - 1]
end
Ride.LONG = total

local function along(far: number): (number, number)
	local left = math.clamp(far, 0, total)
	for i, long in lengths do
		if left <= long or i == #lengths then
			local a, b = points[i], points[i + 1]
			local t = math.min(1, left / long)
			return a.x + (b.x - a.x) * t, a.z + (b.z - a.z) * t
		end
		left -= long
	end
	return points[#points].x, points[#points].z
end

local function wrap(a: number): number
	return (a + math.pi) % (2 * math.pi) - math.pi
end

local function yawTo(dx: number, dz: number): number
	return math.atan2(-dx, -dz)
end

function Ride.at(share: number): (number, number, number)
	local x, z = along(share * total)
	local nx, nz = along(math.min(total, share * total + 20))
	local px, pz = along(math.max(0, share * total - 20))
	return x, z, yawTo(nx - px, nz - pz)
end

function Ride.new(): State
	local x, z, yaw = Ride.at(0)
	return { x = x, z = z, yaw = yaw, turn = 0, speed = Ride.SPEED * 0.4, share = 0, time = 0 }
end

-- The nearest place on the way, not far from where she was: how far along, and how far she is beside it (left is negative).
local function nearest(me: State): (number, number)
	local best, least = me.share * total, math.huge
	for step = -2, 12 do
		local far = math.clamp(me.share * total + step * 8, 0, total)
		local x, z = along(far)
		local away = (x - me.x) ^ 2 + (z - me.z) ^ 2
		if away < least then
			best, least = far, away
		end
	end
	local x, z, yaw = Ride.at(best / total)
	return best, (me.x - x) * math.cos(yaw) - (me.z - z) * math.sin(yaw)
end

function Ride.step(me: State, x: number, z: number, dt: number): boolean
	me.time += dt
	local far, aside = nearest(me)
	me.share = math.max(me.share, far / total)
	local tx, tz = along(me.share * total + Ride.AHEAD)
	local home = yawTo(tx - me.x, tz - me.z)
	local _, _, way = Ride.at(me.share)

	local push = math.min(1, math.sqrt(x * x + z * z))
	local free = 1 - math.clamp((me.time - Ride.PATIENCE[1]) / (Ride.PATIENCE[2] - Ride.PATIENCE[1]), 0, 1)
	local want, speed = home, Ride.SPEED
	if push > 0.1 and free > 0 then
		local off = wrap(yawTo(x, z) - way)
		if math.abs(off) > math.rad(120) then -- pulled back: she slows down and goes on
			speed *= 1 - (1 - Ride.HOLD) * push * free
			off = 0
		end
		-- The nearer to the edge, the less further out. Positive yaw turns to the left.
		local edge = math.clamp(1 - math.abs(aside) / Ride.ASIDE, 0, 1)
		off = math.clamp(off, -Ride.LEAN, Ride.LEAN)
		if (off > 0) == (aside < 0) then
			off *= edge
		end
		want = way + off
		want = home + wrap(want - home) * push * free
	end
	local left = total - me.share * total
	speed *= math.clamp((left - Ride.STOP) / 60 + 0.12, 0, 1)

	local before = me.yaw
	local need = math.clamp(wrap(want - me.yaw) * 2.6, -1.5, 1.5)
	me.turn += (need - me.turn) * (1 - math.exp(-dt * 6))
	me.yaw = wrap(before + me.turn * dt)
	me.speed += math.clamp(speed - me.speed, -60 * dt, 34 * dt)
	me.x -= math.sin(me.yaw) * me.speed * dt
	me.z -= math.cos(me.yaw) * me.speed * dt
	return left <= Ride.STOP + 8
end

return Ride
