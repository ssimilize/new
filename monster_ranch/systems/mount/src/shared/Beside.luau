--!native
--!optimize 2
--[[
	Beside: the monster at the side of its hero while she is on her own feet: pure numbers like Motion, and it moves by Motion, with
	the same ground and walls. Every client works it out for himself from where she is; nothing of it goes over the line.

		local pal = Beside.new(me)                the state of Motion of the body she has just hopped off, as it goes on by itself
		Beside.step(pal, her, dt, world) -> did   her = { x, y, z, vx, vz, yaw }; what happened comes back as from Motion.step
		Beside.near(pal, her) -> boolean          so near that she can leap up
		Beside.out(pal, x, y, z, tall) -> x, z    her place, out of its fur
		Beside.shape(pal, hull | nil)             its measured drums (Sight.hull): so wide it really is where she stands. Again when it grows
		Beside.put(pal, her, world)               it is at her side now, wherever it was
		pal.called = why                          it comes to her and does not stop beside her: she wants to be on it
		pal.cuddle = studs between her and its fur just now: she strokes it. It comes so near that her hand gets there, turns to her and stays
		pal.mood                                  "goes" "waits" "sits" "asks" (she has stood there for so long: it nudges her)
		pal.jumps                                 how often it was simply there (too far, stuck): whoever draws it makes a puff

	It goes on the side where it is, never through her, starts late and stops late, so that she can turn round without it dancing
	about her. A hill does not move for a few steps of hers.
]]

local Rules = require(game:GetService("ReplicatedStorage").Content.Big)
local Config = require(script.Parent.Config)
local Motion = require(script.Parent.Motion)

local max, min, sqrt, sin, cos, abs, atan2, clamp =
	math.max, math.min, math.sqrt, math.sin, math.cos, math.abs, math.atan2, math.clamp
local PAL = Config.PAL

local Beside = {}

-- Half of its width: what one sees of it, a little more than what fits between two trees.
local function round(pal: any): number
	return Config.FEEL[pal.size + 1].wide * 1.25 * pal.tall
end

function Beside.new(me: any): any
	local pal = table.clone(me)
	pal.foot, pal.law, pal.flat, pal.run, pal.climbs, pal.glides = nil, nil, 0, 0, false, false
	pal.want, pal.mood, pal.goes = 0, "waits", false
	-- `side` and `stuck` in here are Motion's own (which way round a wall): for a day both files wrote into them, and nobody got round a house
	pal.side, pal.stuck = 0, 0
	pal.rests, pal.flank, pal.jumps, pal.waited, pal.best = 0, 0, 0, 0, math.huge
	return pal
end

-- The paws of a hill are 46 studs from its middle. It waited at 32, she stood between them, and the eye looked through all of it: her own
-- monster was gone. Low = what could be in the way of her and of the eye behind her.
local LOW, MOST = 16, 1.8
function Beside.shape(pal: any, hull: any)
	pal.hull, pal.reach, pal.shaped = hull, nil, pal.tall
	if hull then
		local reach = 0
		for _, row in hull.rows do
			if row.low * pal.tall < LOW then
				reach = max(reach, sqrt(row.x * row.x + row.z * row.z) + row.r)
			end
		end
		pal.reach = min(reach * pal.tall, round(pal) * MOST) -- a tail as long as a street is not how wide it is
	end
end

local function wide(pal: any): number
	return max(round(pal), pal.reach or 0)
end

function Beside.near(pal: any, her: any): boolean
	local dx, dz = pal.x - her.x, pal.z - her.z
	return dx * dx + dz * dz < (wide(pal) + PAL.gap + 5) ^ 2 and her.y < pal.y + pal.tall * 1.4
end

local HERS = 0.9 -- studs: half of her own width
function Beside.out(pal: any, x: number, y: number, z: number, tall: number): (number, number)
	if pal.size == 0 or y > pal.y + pal.tall * 0.8 or y + tall < pal.y then
		return x, z
	end
	if pal.hull and not pal.called and not pal.cuddle then
		-- its paws and its belly, one by one: under a hill there is room for her
		local rx, rz, high = cos(pal.yaw), -sin(pal.yaw), pal.tall
		for _ = 1, 2 do
			for _, row in pal.hull.rows do
				if pal.y + row.low * high < y + tall and pal.y + row.high * high > y + 0.7 then
					local ox = pal.x + (row.x * rx - row.z * rz) * high
					local oz = pal.z + (row.x * rz + row.z * rx) * high
					local dx, dz, r = x - ox, z - oz, row.r * high + HERS
					local d = sqrt(dx * dx + dz * dz)
					if d < r then
						if d < 1e-3 then
							dx, dz, d = rx, rz, 1
						end
						x, z = ox + dx / d * r, oz + dz / d * r
					end
				end
			end
		end
		return x, z
	end
	local dx, dz = x - pal.x, z - pal.z
	local d, r = sqrt(dx * dx + dz * dz), round(pal) * 0.85
	if d >= r then
		return x, z
	elseif d < 1e-3 then
		dx, dz, d = cos(pal.yaw), -sin(pal.yaw), 1
	end
	return pal.x + dx / d * r, pal.z + dz / d * r
end

-- Out of it, and round it at her own pace: what the push took from her way she gets along its side. Off the head of a hill she sailed
-- against its back and stood in the air. -> x, z
function Beside.past(pal: any, me: any, dt: number): (number, number)
	local x, z = Beside.out(pal, me.x, me.y, me.z, me.tall)
	local px, pz = x - me.x, z - me.z
	local push = sqrt(px * px + pz * pz)
	if push < 1e-4 then
		pal.round = nil
		return x, z
	end
	local nx, nz = px / push, pz / push
	local lost = -(me.vx * nx + me.vz * nz) * dt
	if lost <= 0 then
		return x, z
	end
	-- the side on which she goes round it: once chosen it stays, else she trembles before the middle
	local along = me.vz * nx - me.vx * nz
	pal.round = pal.round or (if along >= 0 then 1 else -1)
	return Beside.out(pal, x - nz * pal.round * lost, me.y, z + nx * pal.round * lost, me.tall)
end

function Beside.put(pal: any, her: any, world: any)
	local ax, az = -sin(her.yaw), -cos(her.yaw)
	local gap = wide(pal) + PAL.gap
	local side = if pal.flank == 0 then 1 else pal.flank
	local x, z = her.x + (-az * side - ax) * gap, her.z + (ax * side - az) * gap
	local wide, step = Config.FEEL[pal.size + 1].wide * pal.tall, Config.FEEL[pal.size + 1].step
	local y = max(world.ground(x, z, her.y), -1e3)
	x, z = world.push(x, z, wide, y + step, y + pal.tall * 0.92, pal.tall)
	pal.x, pal.y, pal.z = x, max(world.ground(x, z, her.y), -1e3), z
	pal.vx, pal.vy, pal.vz, pal.air, pal.on = 0, 0, 0, false, nil
	pal.yaw = atan2(pal.x - her.x, pal.z - her.z)
	pal.goes, pal.best, pal.waited = false, math.huge, 0
end

local input = { x = 0, z = 0, hold = false, press = false }

function Beside.step(pal: any, her: any, dt: number, world: any): { any }
	local r = round(pal)
	local gap = wide(pal) + PAL.gap
	local walks = sqrt(her.vx * her.vx + her.vz * her.vz)
	-- her way, or where she looks
	local ax, az = -sin(her.yaw), -cos(her.yaw)
	if walks > 2 then
		ax, az = her.vx / walks, her.vz / walks
	end
	local rx, rz = -az, ax -- to her right
	local dx, dz = pal.x - her.x, pal.z - her.z
	local far = sqrt(dx * dx + dz * dz)
	local across = dx * rx + dz * rz
	if pal.flank == 0 or abs(across) > gap * 0.4 then
		pal.flank = if across >= 0 then 1 else -1
	end
	-- beside her and a little behind, so that she is seen from the eye behind her
	local gx = her.x + rx * pal.flank * gap - ax * gap * 0.35
	local gz = her.z + rz * pal.flank * gap - az * gap * 0.35
	if pal.called then
		gx, gz = her.x, her.z
	end
	local love = pal.cuddle
	if love then
		gx, gz = her.x, her.z
	end
	local tox, toz = gx - pal.x, gz - pal.z
	local off = if love then max(love - PAL.touch, 0) else sqrt(tox * tox + toz * toz)
	local rule = Rules.SIZES[pal.size + 1]

	-- does it get up at all?
	if love then
		pal.goes = love > PAL.touch + (if pal.goes then 0 else 0.5)
	elseif pal.goes and not pal.called then
		if
			off < 1 + gap * 0.15
			or walks < 2 and far > max(gap * 0.75, pal.reach or 0) and far < gap * 1.4
		then
			pal.goes = false
		end
	elseif pal.called or far > gap * 1.7 + 3 or far < r * 0.8 and walks < 2 then
		pal.goes = true
	end

	input.x, input.z, input.press, input.hold = 0, 0, false, false
	if pal.goes and off > 1e-3 then
		local way = max(sqrt(tox * tox + toz * toz), 1e-3)
		local wx, wz = tox / way, toz / way
		if not pal.called and not love and far < gap and far > 1e-3 then -- round her, not over her
			local toward = -(wx * dx + wz * dz) / far
			if toward > 0 then
				wx += dx / far * toward * 1.4
				wz += dz / far * toward * 1.4
				local l = max(sqrt(wx * wx + wz * wz), 1e-3)
				wx, wz = wx / l, wz / l
			end
		end
		local pace = (walks + off * (if pal.called then 6 else 1.6)) / rule.speed
		local much = clamp(pace, 0.18, 1)
		input.x, input.z = wx * much, wz * much
		-- a step it does not get over: it jumps, as anybody would with a thumb
		if pal.wall < 0.05 and not pal.air then
			input.press = true
		end
		input.hold = pal.air
	end
	local wasx, wasz = pal.x, pal.z
	local did = Motion.step(pal, input, dt, world)
	if pal.called and pal.goes then -- it is in a hurry
		local more = PAL.called - 1
		local vx, vz = (pal.x - wasx) * more, (pal.z - wasz) * more
		pal.x, pal.z = world.push(
			pal.x + vx,
			pal.z + vz,
			Config.FEEL[pal.size + 1].wide * pal.tall,
			pal.y + Config.FEEL[pal.size + 1].step,
			pal.y + pal.tall * 0.92,
			pal.tall
		)
	end

	-- too far, or there is no way: it is simply there
	if pal.goes and far > gap * 2.5 then
		if off < pal.best - 0.5 then
			pal.best, pal.waited = off, 0
		else
			pal.waited += dt
		end
	else
		pal.best, pal.waited = math.huge, 0
	end
	if far > PAL.lost + pal.tall * 0.5 or pal.waited > (if pal.called then PAL.waits else PAL.stuck) then
		Beside.put(pal, her, world)
		pal.jumps += 1
	end

	-- standing: it looks at her, sits down, and asks after a while whether she has forgotten it
	if pal.goes or pal.air then
		pal.rests, pal.mood = 0, "goes"
	else
		pal.rests += dt
		if pal.size < 3 and pal.rests > 0.4 then
			local want = atan2(pal.x - her.x, pal.z - her.z)
			-- halfway between her and where she looks; the hand that strokes it gets a cheek
			local aside = if not love
				then nil
				elseif pal.nose then 0
				elseif Motion.wrap(pal.yaw - want) < 0 then -0.5
				else 0.5
			local turn = Motion.wrap((aside or Motion.wrap(her.yaw - want) * 0.35) + want - pal.yaw)
			pal.yaw = Motion.wrap(pal.yaw + clamp(turn, -2.4 * dt, 2.4 * dt))
		end
		local asks = PAL.asks
		pal.mood = if love
			then "waits"
			elseif pal.rests % (asks * 2) > asks and pal.rests % (asks * 2) < asks + 1.6 then "asks"
			elseif pal.rests > PAL.sits then "sits"
			else "waits"
	end
	return did
end

return Beside
