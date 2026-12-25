--!strict
--[[
	The floor is soup on the server: who stands on what, what goes under, whom a bubble throws out, whom the ladle carries. The rules: shared/
	Games/Soup.

	How folk play. Greedy goes straight to the middle and makes himself large there, until it goes under with everybody on it. Timid stays on
	the first thing he has found and holds it large. The fan stands where a player stands. Sleepy notices it when his feet are wet.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)
local Soup = require(ReplicatedStorage.Systems.Plays.Games.Soup)
local Folk = require(script.Parent.Parent.Folk)

type Any = any

local SPEED = 19

local Play = {}
Play.__index = Play

local Game = { FOLK = Soup.FOLK, ROUNDS = Soup.ROUNDS, LIGHTS = Soup.HAND, LADDER = true }

function Game.new(lawn: Any): any
	local self = setmetatable({ lawn = lawn, sink = {}, wet = {}, aim = {} }, Play) :: any
	lawn.row.now = { saved = false, fed = {}, pops = {} }
	return self
end

function Play:Key(n: number): string
	return "l_" .. self.lawn.at.land .. "_" .. n
end

function Play:_size(n: number): number
	local size = self.lawn.env.Big:Size(self:Key(n))
	return if self.lawn.row.now.fed[tostring(n)] then math.min(size + 1, 2) else size
end

function Play:Begin(_round: number, seed: number, now: number)
	local lawn = self.lawn
	self.rng, self.start, self.done = Rng.new(seed), now, nil
	lawn.row.now = { saved = false, fed = {}, pops = {} }
	self.wet, self.aim, self.sink = {}, {}, {}
	for n = 1, #Soup.THINGS do
		lawn.env.Big:Forget(self:Key(n))
		self.sink[n] = 0
	end
	for _, body in lawn.bodies do
		lawn:Size(body, 0)
	end
end

function Play:Tell(): any
	local list = {}
	for n, s in self.sink do
		list[n] = math.floor(s * 20 + 0.5) / 20
	end
	return list
end

-- ─── What folk want ──────────────────────────────────────────────────────────────────

function Play:_near(x: number, z: number, t: number, ring: number?): number
	local best, far = 1, math.huge
	for n, one in Soup.THINGS do
		local tx, tz = Soup.thing(n, t)
		local d = math.sqrt((x - tx) ^ 2 + (z - tz) ^ 2)
		if (not ring or one.r <= ring) and d < far then
			best, far = n, d
		end
	end
	return best
end

-- The next thing on the way to the middle: one ring further in, whichever comes closest.
function Play:_inward(x: number, z: number, t: number, at: number?): number
	local r = if at then Soup.THINGS[at].r else 99
	if r <= 13 then
		return at :: number
	end
	return self:_near(x, z, t + 0.6, r - 1)
end

function Play:_wish(body: Any, now: number, t: number): any
	local lawn, mind, who = self.lawn, body.mind, body.folk.key
	local at = lawn.at
	local x, z = body.x - at.x, body.z - at.z
	local on = Soup.on(x, z, t, function(n)
		return self:_size(n)
	end)
	local aim = self.aim[body.key]
	local late = t > Soup.LADLE - 8
	if not aim or now > aim.till then
		local n
		if who == "f_greedy" then
			n = self:_inward(x, z, t, on)
			if on and Soup.THINGS[on].r <= 13 then
				self:_grow(body, if body.mind.rng:Next() < 0.4 and not late then 1 else 0)
			end
		elseif who == "f_fan" then
			local other = nil
			for _, one in lawn.bodies do
				other = if one.player then one else other
			end
			if other then
				n = Soup.on(other.x - at.x, other.z - at.z, t, function(k)
					return self:_size(k)
				end)
			end
			n = n or (if late then self:_inward(x, z, t, on) else on)
		elseif who == "f_sleepy" and not on and t < Soup.WARN + 2 then
			n = nil -- is something the matter?
		else
			n = if late then self:_inward(x, z, t, on) else on
		end
		if not n and not (who == "f_sleepy" and t < Soup.WARN + 2) then
			n = self:_near(x, z, t)
		end
		aim = {
			n = n,
			till = now + 0.8 + mind.rng:Next() * 1.4,
			dx = (mind.rng:Next() - 0.5) * 5,
			dz = (mind.rng:Next() - 0.5) * 5,
		}
		self.aim[body.key] = aim
		if who == "f_timid" and on and t > Soup.WARN + 6 and lawn.row.now.fed[tostring(on)] == nil then
			lawn.row.now.fed = { [tostring(on)] = true }
			lawn:Say()
		end
	end
	if not aim.n then
		return nil
	end
	local tx, tz = Soup.thing(aim.n, t + 0.25)
	local wet = self.wet[body.key]
	return {
		x = at.x + tx + aim.dx,
		z = at.z + tz + aim.dz,
		speed = if wet and wet > 0.3 then SPEED * 0.55 else SPEED,
		act = if wet and wet > 0.3 then "panic" else nil,
	}
end

function Play:_grow(body: Any, size: number)
	if body.size ~= size then
		self.lawn:Size(body, size)
	end
end

function Play:Idle(dt: number, now: number)
	for _, body in self.lawn.bodies do
		if body.folk then
			Folk.step(body, dt, now, nil)
		end
	end
end

-- ─── The round ───────────────────────────────────────────────────────────────────────

-- A bubble as large as she is: up, and down again on the thing that is nearest.
function Play:_pop(body: Any, now: number, t: number)
	local lawn = self.lawn
	local at = lawn.at
	local n = self:_near(body.x - at.x, body.z - at.z, t + Soup.POP)
	local tx, tz = Soup.thing(n, t + Soup.POP)
	self.wet[body.key] = -Soup.POP - 0.6
	lawn.row.now.pops[body.key] = { at = now, x = at.x + tx, z = at.z + tz }
	lawn:Size(body, 0)
	lawn:Flown(body, Soup.POP)
	if body.player then
		lawn.env.Mount:Lend(body.player, { studs = 70 }, Soup.POP + 1.5)
	else
		body.hop = {
			till = now + Soup.POP,
			vx = (at.x + tx - body.x) / Soup.POP,
			vz = (at.z + tz - body.z) / Soup.POP,
		}
	end
	lawn:Say()
end

function Play:Step(dt: number, now: number): boolean
	local lawn, state = self.lawn, self.lawn.row.now
	if self.done then
		self:Idle(dt, now)
		return now >= self.done
	end
	local at, t = lawn.at, now - self.start
	local level = Soup.level(t)
	local weight, on = {}, {}
	local function size(n: number): number
		return self:_size(n)
	end
	for key, body in lawn.bodies do
		if body.folk then
			if body.hop then
				body.vx, body.vz = body.hop.vx, body.hop.vz
				body.x += body.vx * dt
				body.z += body.vz * dt
				body.mind.act = "pop"
				if now >= body.hop.till then
					body.hop = nil
					Folk.trip(body, now, 0.5)
				end
			else
				Folk.step(body, dt, now, self:_wish(body, now, t))
			end
		end
		local n = Soup.on(body.x - at.x, body.z - at.z, t, size)
		on[key] = n
		if n and not body.hop then
			weight[n] = (weight[n] or 0) + Soup.WEIGHS[body.size + 1]
		end
	end
	for n = 1, #Soup.THINGS do
		local over = (weight[n] or 0) > Soup.BEARS[size(n) + 1]
		self.sink[n] = math.clamp(self.sink[n] + (if over then dt else -dt * 1.6) / Soup.SINKS, 0, 1)
	end
	for key, body in lawn.bodies do
		local n = on[key]
		local tall = ({ 2, 8, 26, 96 })[body.size + 1]
		local dry = level < 0.7
			or (n ~= nil and self.sink[n] < 0.95)
			or level < tall * 0.45
			or body.hop ~= nil
		if not dry and body.player then
			local where = lawn.env.Mount:Where(body.player)
			dry = where ~= nil and (where.y or at.y) > at.y + level + 1.5 -- she jumps over it
		end
		local wet = self.wet[key] or 0
		self.wet[key] = if wet < 0 then math.min(wet + dt, 0) elseif dry then 0 else wet + dt
		if self.wet[key] > Soup.HOT then
			self:_pop(body, now, t)
		end
	end
	if t >= Soup.LONG then
		local saved, many = {}, 0
		for key, body in lawn.bodies do
			local r = math.sqrt((body.x - at.x) ^ 2 + (body.z - at.z) ^ 2)
			local n = on[key]
			if n and self.sink[n] < 0.95 and r < Soup.REACH and body.size < 2 then
				saved[key] = true
				many += 1
				if body.player then
					lawn.env.Mount:Lend(body.player, { studs = 90 }, Soup.SHOW + 2)
					lawn:Flown(body, Soup.SHOW)
				end
			end
		end
		for key in saved do -- the more there are in it, the more each of them has done
			lawn:Points(key, many)
		end
		state.saved = saved
		self.saved = many
		self.done = now + Soup.SHOW
		lawn.news = 0
		lawn:Say()
	end
	return false
end

function Play:Left(key: string)
	self.wet[key], self.aim[key] = nil, nil
end

function Play:Close()
	for n = 1, #Soup.THINGS do
		self.lawn.env.Big:Forget(self:Key(n))
	end
	for _, body in self.lawn.bodies do
		body.hop = nil
	end
end

function Game.Look(lawn: Any, player: Any?, key: string): any
	local play = lawn.play
	local n = tonumber(string.match(key, "_(%d+)$"))
	if not play or not play.start or not n or not Soup.THINGS[n] or lawn.row.phase ~= "play" then
		return nil
	end
	local x, z = Soup.thing(n, lawn.env.ctx:Exact() - play.start)
	return {
		natural = 1,
		cap = 2,
		owner = false,
		may = player == nil or lawn.bodies["u" .. player.UserId] ~= nil,
		x = lawn.at.x + x,
		z = lawn.at.z + z,
	}
end

return Game
