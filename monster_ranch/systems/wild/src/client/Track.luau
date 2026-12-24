--!strict
--!native
--[[
	Track: where one wild monster is between two packets. Packets come ten times a second for those who move and twice a second for
	those who stand; they may be late or lost. The picture runs LATE seconds behind the server, so it nearly always lies between two.

		local track = Track.new()
		track:Told(at, x, z, r, act, moves)          a packet says so (at = server time)
		track:At(now) -> x, z, r, act, speed, turn     studs a second along the ground, radians a second
		track.last                                     time of the newest packet
]]

local LATE = 0.2
local ON = 0.25 -- so long it goes on without news
local BEAT = 0.1 -- the server's tenth of a second
local KEEP = 4
local TAU = 2 * math.pi

local Track = {}
Track.__index = Track

type Told = { at: number, x: number, z: number, r: number, act: number, moves: boolean }

function Track.new(): any
	local list: { Told } = {}
	for i = 1, KEEP do
		list[i] = { at = -1e9, x = 0, z = 0, r = 0, act = 1, moves = false }
	end
	return setmetatable({ list = list, count = 0, last = -1e9 }, Track)
end

function Track.Told(self: any, at: number, x: number, z: number, r: number, act: number, moves: boolean)
	local list = self.list
	if at <= self.last then
		return
	end
	-- The oldest row is used again: a hundred monsters make a thousand of these a second.
	local one = table.remove(list, 1) :: Told
	one.at, one.x, one.z, one.r, one.act, one.moves = at, x, z, r, act, moves
	table.insert(list, one)
	self.count += 1
	self.last = at
	if self.count == 1 then
		for i = 1, KEEP - 1 do
			local old = list[i]
			old.at, old.x, old.z, old.r, old.act, old.moves = at - (KEEP - i), x, z, r, act, false
		end
	end
end

local function between(a: number, b: number, k: number): number
	return a + ((b - a + math.pi) % TAU - math.pi) * k
end

function Track.At(self: any, now: number): (number, number, number, number, number, number)
	local list = self.list :: { Told }
	local t = now - LATE
	local newest = list[KEEP]
	if t >= newest.at then
		if not newest.moves then
			return newest.x, newest.z, newest.r, newest.act, 0, 0
		end
		local before = list[KEEP - 1]
		local span = math.clamp(newest.at - before.at, BEAT / 2, 0.6)
		local on = math.min(t - newest.at, ON)
		local vx, vz = (newest.x - before.x) / span, (newest.z - before.z) / span
		local speed = if t - newest.at > ON then 0 else math.sqrt(vx * vx + vz * vz)
		return newest.x + vx * on, newest.z + vz * on, newest.r, newest.act, speed, 0
	end
	for i = KEEP - 1, 1, -1 do
		local a = list[i]
		if t >= a.at then
			local b = list[i + 1]
			local from = a.at
			if not a.moves and b.at - from > 2.5 * BEAT then
				from = b.at - BEAT -- it stood until just before
				if t < from then
					return a.x, a.z, a.r, a.act, 0, 0
				end
			end
			local span = b.at - from
			local k = (t - from) / span
			local dx, dz = b.x - a.x, b.z - a.z
			local r = between(a.r, b.r, k)
			local speed = math.sqrt(dx * dx + dz * dz) / span
			if speed * span < 0.09 then -- a sixteenth of a stud is as exactly as they are told
				speed = 0
			end
			-- What it does begins with the way there, and ends when it has arrived.
			return a.x + dx * k,
				a.z + dz * k,
				r,
				if b.moves then b.act else (if k > 0.5 then b.act else a.act),
				speed,
				(between(a.r, b.r, 1) - a.r) / span
		end
	end
	local first = list[1]
	return first.x, first.z, first.r, first.act, 0, 0
end

return Track
