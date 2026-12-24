--!strict
--[[
	Ride: the first half minute, on Big Mama. She trots to the lake by herself; as long as a hand pushes she gallops wherever it
	points, in any body. Pure numbers, no parts: the client moves her by them, the spec plays them with hands that do nothing
	and hands that fight.

		local me = Ride.new()                       at the start of Config.WAY, looking along it
		Ride.step(me, x, z, dt, size?) -> met       x, z = the way the player pushes, 0 to 1 (0, 0 = hands off: she finds it alone);
		                                            size = the body she has now, a hill if nothing is said. met = the Baron begins
		me.x, me.z, me.yaw, me.turn, me.speed       yaw 0 = to -z, like a CFrame; turn in radians a second, for the lean
		me.share                                    where on the way she is or was last, 0 to 1
		Ride.at(share) -> x, z, yaw                 a place on the way, for what has to stand beside it

	Nobody has to be on time. The Baron begins when she is near him; to whoever plays elsewhere he comes after PATIENCE seconds, and
	who is on the way to him by then still gets there.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Config = require(script.Parent.Config)

local Ride = {}

Ride.TROT = 0.5 -- of her speed while nobody pushes
Ride.NEAR = 142 -- studs from the Baron
Ride.PATIENCE = 40 -- seconds; and so long for who is nearly there:
Ride.LAST = 56
Ride.AHEAD = 90
Ride.EDGE = 588 -- studs from the middle of the land: here ends what she may tread on
Ride.TURN = { 6, 4, 2.6, 1.5 } -- radians a second, by size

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
	return { x = x, z = z, yaw = yaw, turn = 0, speed = Big.SIZES[4].speed * 0.4, share = 0, time = 0 }
end

-- How far along the way the place is that is nearest to her.
local function nearest(me: State): number
	local best, least = 0, math.huge
	for far = 0, total, 16 do
		local x, z = along(far)
		local away = (x - me.x) ^ 2 + (z - me.z) ^ 2
		if away < least then
			best, least = far, away
		end
	end
	return best
end

local function away(me: State): number
	return math.sqrt((me.x - Config.BARON.x) ^ 2 + (me.z - Config.BARON.z) ^ 2)
end

function Ride.step(me: State, x: number, z: number, dt: number, size: number?): boolean
	me.time += dt
	local body = size or 3
	local most = Big.SIZES[body + 1].speed
	local push = math.min(1, math.sqrt(x * x + z * z))
	local want, speed
	if push > 0.1 then
		want, speed = yawTo(x, z), most * (0.5 + 0.5 * push)
	else
		local far = nearest(me)
		me.share = far / total
		local tx, tz = along(far + Ride.AHEAD)
		want, speed = yawTo(tx - me.x, tz - me.z), most * Ride.TROT
	end
	local quick = Ride.TURN[body + 1]
	local need = math.clamp(wrap(want - me.yaw) * 2.6, -quick, quick)
	me.turn += (need - me.turn) * (1 - math.exp(-dt * 6))
	me.yaw = wrap(me.yaw + me.turn * dt)
	me.speed += math.clamp(speed - me.speed, -80 * dt, 40 * dt)
	me.x = math.clamp(me.x - math.sin(me.yaw) * me.speed * dt, -Ride.EDGE, Ride.EDGE)
	me.z = math.clamp(me.z - math.cos(me.yaw) * me.speed * dt, Config.START.z, Ride.EDGE)

	local left = away(me)
	return left <= Ride.NEAR or me.time >= Ride.PATIENCE and left > Ride.NEAR + 210 or me.time >= Ride.LAST
end

return Ride
