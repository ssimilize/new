--!strict
--[[
	Hot Big on the server: whose the ball is, when it sneezes, who flies, and what folk think about it. The rules: shared/Games/Hot.

	How folk think. Greedy: always after it, also when its ears are back; never lets go. Timid: stays away, takes heart now and then, and
	wants to be rid of it as soon as he is a house. The fan: runs behind a player, and into whatever happens there.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Hot = require(ReplicatedStorage.Systems.Plays.Games.Hot)
local Config = require(ReplicatedStorage.Systems.Plays.Config)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Rules = require(ReplicatedStorage.Systems.Plays.Rules)
local Folk = require(script.Parent.Parent.Folk)

type Any = any

local Play = {}
Play.__index = Play

local Game = { FOLK = Hot.FOLK, ROUNDS = Hot.ROUNDS, LIGHTS = 8 }

function Game.new(lawn: Any): any
	return setmetatable({ lawn = lawn, held = 0 }, Play) :: any
end

function Play:Begin(round: number, seed: number, now: number)
	self.seed, self.rng = seed, Rng.new(seed)
	self.start, self.done = now, nil
	self.lawn.row.now =
		{ n = 0, born = false, hold = false, safe = false, jump = false, fly = false, at = now }
	for _, body in self.lawn.bodies do
		self.lawn:Size(body, 0)
	end
	-- The first one is never you: one sees first what it does to somebody else.
	local to = nil
	for _, body in self.lawn.bodies do
		if body.folk and round == 1 and (not to or body.key == "f_greedy") then
			to = body
		end
	end
	self:_throw(now, self.lawn.at.x, self.lawn.at.y + 9, self.lawn.at.z, to, Hot.JUMP)
end

-- To whoever has the least: that way nobody waits long for his turn.
function Play:_poorest(): any
	local best, least = nil, math.huge
	for key, body in self.lawn.bodies do
		local worth = self.lawn.row.who[key].points + self.rng:Next() * 6 + (if body.folk then 3 else 0)
		if not body.flies and worth < least then
			best, least = body, worth
		end
	end
	return best
end

function Play:_throw(now: number, x: number, y: number, z: number, to: Any?, seconds: number)
	local state, body = self.lawn.row.now, to or self:_poorest()
	if not body then
		return
	end
	state.hold = false
	state.n += 1
	state.jump = { x = x, y = y, z = z, to = body.key, at = now, till = now + seconds }
	self.lawn:Say()
end

function Play:_hold(key: string, now: number)
	local state = self.lawn.row.now
	state.jump = false
	state.hold = { key = key, since = now, sneeze = false }
	self.lawn:Say()
end

function Play:_give(from: Any, to: Any, now: number)
	local lawn = self.lawn
	local state = lawn.row.now
	lawn:Points(from.key, Hot.points(now - state.hold.since))
	lawn:Size(from, 0)
	local sneeze = state.hold.sneeze
	state.safe = { key = from.key, till = now + Hot.SAFE }
	self:_hold(to.key, now)
	state.hold.sneeze = sneeze -- its ears do not come up again: whoever takes it now is brave
end

function Play:_sneeze(now: number)
	local lawn = self.lawn
	local at, state = lawn.at, lawn.row.now
	local body = lawn.bodies[state.hold.key]
	local held = now - state.hold.since
	local size = Hot.size(held)
	local n = Hot.lands(at, self.seed + state.n, body.x, body.z)
	local tx, tz = Rules.cushion(at, n)
	state.fly = {
		key = body.key,
		x = body.x,
		y = at.y,
		z = body.z,
		tx = tx,
		ty = at.y + Config.SOFT * 0.6,
		tz = tz,
		cushion = n,
		size = size,
		lost = Hot.points(held),
		at = now,
		till = now + Hot.FLY,
	}
	body.flies = state.fly.till
	lawn:Flown(body, Hot.FLY)
	body.vx, body.vz = 0, 0
	lawn:Size(body, 0)
	if body.player then -- from here to the cushion she flies on her own phone
		lawn.env.Mount:Lend(body.player, { studs = 90 }, Hot.FLY + 2)
	end
	for _, other in lawn.bodies do -- and everybody near by is blown over
		if
			other.folk
			and other ~= body
			and (other.x - body.x) ^ 2 + (other.z - body.z) ^ 2 < Hot.BLOW ^ 2
		then
			Folk.trip(other, now, 1.4)
		end
	end
	state.hold, state.safe, state.born = false, false, false
	if now - self.start >= Hot.LONG then
		self.done = state.fly.till + 1.2
		lawn:Say()
	else
		self:_throw(now, body.x, at.y + 12 + size * 6, body.z, nil, Hot.DROP)
	end
end

function Play:Left(key: string)
	local lawn = self.lawn
	local state = lawn.row.now
	if not state or not self.start then
		return
	end
	local body, now = lawn.bodies[key], lawn.env.ctx:Exact()
	if state.fly and state.fly.key == key then
		state.fly = false
	end
	if (state.hold and state.hold.key == key) or (state.jump and state.jump.to == key) then
		body.flies = now -- not to her again
		self:_throw(now, body.x, lawn.at.y + 8, body.z, nil, Hot.JUMP)
	end
end

function Play:Close()
	for _, body in self.lawn.bodies do
		body.flies = nil
	end
	self.start = nil
end

-- ─── What folk want ──────────────────────────────────────────────────────────────────

local function apart(a: Any, b: Any): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- Away from somebody, and before the rim along it instead of into it.
local function away(at: Any, body: Any, from: Any): (number, number)
	local dx, dz = body.x - from.x, body.z - from.z
	local d = math.max(math.sqrt(dx * dx + dz * dz), 0.1)
	dx, dz = dx / d, dz / d
	local rx, rz = body.x - at.x, body.z - at.z
	local r = math.sqrt(rx * rx + rz * rz)
	local rim = math.clamp((r - 26) / 20, 0, 1)
	if rim > 0 and r > 0.1 then
		rx, rz = rx / r, rz / r
		local side = if dx * -rz + dz * rx >= 0 then 1 else -1
		dx = dx * (1 - rim) + (-rz * side - rx * 0.45) * rim
		dz = dz * (1 - rim) + (rx * side - rz * 0.45) * rim
	end
	return body.x + dx * 16, body.z + dz * 16
end

function Play:_near(body: Any, players: boolean?): (any, number)
	local best, far = nil, math.huge
	for _, other in self.lawn.bodies do
		local d = apart(body, other)
		if other ~= body and not other.flies and (not players or other.player) and d < far then
			best, far = other, d
		end
	end
	return best, far
end

function Play:_wish(body: Any, now: number): any
	local lawn = self.lawn
	local at, state, mind = lawn.at, lawn.row.now, body.mind
	local hold = state.hold
	local who = body.folk.key
	local pace = Hot.FOLKS[who] or 1
	if hold and hold.key == body.key then
		local held = now - hold.since
		local size = Hot.size(held)
		local speed = Hot.pace(size, true) * pace
		local near, far = self:_near(body)
		if not near then
			return nil
		end
		local gives = if who == "f_timid" then held > 7 or hold.sneeze else hold.sneeze and who ~= "f_greedy"
		if who == "f_fan" then
			if held < 0.9 then
				return nil -- he does not know what has happened to him
			end
			local you, there = self:_near(body, true)
			if you and there < 60 and held > 3 then
				near, gives = you, true -- a present!
			end
		end
		if gives then
			local x, z = Folk.look(body, now, near.x, near.z, near.vx, near.vz)
			return { x = x, z = z, speed = speed * 1.05, act = "panic" }
		elseif far > 34 then
			return { x = at.x, z = at.z, speed = speed * 0.5, act = "proud" }
		end
		local x, z = away(at, body, near)
		return { x = x, z = z, speed = speed }
	end
	local holder = hold and lawn.bodies[hold.key]
	local target = holder or state.jump and lawn.bodies[state.jump.to]
	if not target or target == body then
		-- everybody looks who flies
		return if state.fly then nil else { x = at.x, z = at.z, speed = 8 }
	end
	local d = apart(body, target)
	local late = state.born and now - state.born > 14 or hold and hold.sneeze
	if who == "f_timid" then
		if now > mind.mood then
			mind.brave = not late and hold and now - hold.since < 8 and mind.rng:Next() < 0.5
			mind.mood = now + (if mind.brave then 2.6 else 1.8)
		end
		if not mind.brave then
			if d < (if late then 44 else 24) then
				local x, z = away(at, body, target)
				return { x = x, z = z, speed = Hot.FREE * pace, act = late and "panic" or nil }
			end
			return if d > 40 then { x = target.x, z = target.z, speed = 9 } else nil
		end
	elseif who == "f_fan" then
		if now > mind.mood then -- and now and then he remembers what is being played
			mind.brave, mind.mood = mind.rng:Next() < 0.4, now + 3
		end
		local you = not (mind.brave and not late) and self:_near(body, true)
		if you and you ~= target and not (hold and hold.key == you.key) then
			local x, z = Folk.look(body, now, you.x - you.vx * 0.5, you.z - you.vz * 0.5, 0, 0)
			if apart(body, you) > 7 then
				return { x = x, z = z, speed = Hot.FREE * pace }
			end
			return nil
		elseif hold and hold.sneeze then
			local x, z = away(at, body, target)
			return { x = x, z = z, speed = Hot.FREE * pace, act = "panic" }
		end
	elseif who ~= "f_greedy" and late then
		local x, z = away(at, body, target)
		return { x = x, z = z, speed = Hot.FREE * pace }
	end
	local x, z = Folk.look(body, now, target.x, target.z, target.vx, target.vz)
	return { x = x, z = z, speed = Hot.FREE * pace }
end

function Play:_folk(dt: number, now: number, still: boolean?)
	local at = self.lawn.at
	for _, body in self.lawn.bodies do
		if body.folk and not body.flies then
			Folk.step(body, dt, now, if still then nil else self:_wish(body, now))
			local rx, rz = body.x - at.x, body.z - at.z
			local r = math.sqrt(rx * rx + rz * rz)
			if r > Config.PLAY then
				body.x, body.z = at.x + rx / r * Config.PLAY, at.z + rz / r * Config.PLAY
			end
		end
	end
end

function Play:Idle(dt: number, now: number)
	self:_folk(dt, now, true)
end

-- ─── The round ───────────────────────────────────────────────────────────────────────

function Play:Step(dt: number, now: number): boolean
	local lawn = self.lawn
	local state = lawn.row.now
	for _, body in lawn.bodies do
		if body.flies and now >= body.flies then
			body.flies = nil
			if body.folk then
				local at = lawn.at
				local fly = state.fly
				local x, z = if fly then fly.tx else body.x, if fly then fly.tz else body.z
				-- he rolls off the cushion onto the grass
				local rx, rz = x - at.x, z - at.z
				local r = math.max(math.sqrt(rx * rx + rz * rz), 0.1)
				body.x, body.z = at.x + rx / r * (Config.PLAY - 2), at.z + rz / r * (Config.PLAY - 2)
				body.yaw = math.atan2(rx, rz)
				Folk.trip(body, now, 0.9)
			end
		end
	end
	if state.fly and now >= state.fly.till + 0.6 then
		state.fly = false
		lawn:Say()
	end
	self:_folk(dt, now)
	if self.done then
		return now >= self.done
	end
	if state.jump then
		local to = lawn.bodies[state.jump.to]
		if not to or to.flies then
			self:_throw(now, lawn.at.x, lawn.at.y + 9, lawn.at.z, nil, Hot.JUMP)
		elseif now >= state.jump.till then
			self:_hold(state.jump.to, now)
			state.born = now
			self.blows = now + Hot.breath(self.seed, state.n)
		end
		return false
	end
	local hold = state.hold
	local holder = hold and lawn.bodies[hold.key]
	if not holder then
		self:_throw(now, lawn.at.x, lawn.at.y + 9, lawn.at.z, nil, Hot.JUMP)
		return false
	end
	if now >= self.blows then
		self:_sneeze(now)
		return false
	elseif not hold.sneeze and now >= self.blows - Hot.WARN then
		hold.sneeze = self.blows
		lawn:Say()
	end
	local size = Hot.size(now - hold.since)
	if holder.size ~= size then
		lawn:Size(holder, size)
	end
	if now - hold.since < Hot.FRESH then
		return false
	end
	-- Whoever is nearest of those who touch it.
	local best, near = nil, math.huge
	for _, body in lawn.bodies do
		if body == holder or body.flies or (body.mind and now < body.mind.down) then
			continue
		elseif state.safe and state.safe.key == body.key and now < state.safe.till then
			continue
		end
		local d = apart(body, holder)
		if body.player then -- her phone is a little ahead of what the server knows
			d = math.min(
				d,
				math.sqrt((body.x + body.vx * 0.12 - holder.x) ^ 2 + (body.z + body.vz * 0.12 - holder.z) ^ 2)
			)
		end
		if d <= Rules.half(size) + Rules.half(0) + Hot.REACH and d < near then
			best, near = body, d
		end
	end
	if best then
		self:_give(holder, best, now)
	end
	return false
end

return Game
