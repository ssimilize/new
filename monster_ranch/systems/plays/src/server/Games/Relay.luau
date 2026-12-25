--!strict
--[[
	Relay of lights on the server: who runs, how far he has come, what he ran into, when the baton goes over. The rules: shared/Games/Relay.

	A lap counts only along the track: the place that is reached moves on by itself behind the runner, so that a way through the middle brings nothing.
	How folk run. Greedy takes the inner side and jumps too late. Timid starts too early when it is his turn. The fan and the others do it well,
	mostly.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)
local Rules = require(ReplicatedStorage.Systems.Plays.Rules)
local Relay = require(ReplicatedStorage.Systems.Plays.Games.Relay)
local Folk = require(script.Parent.Parent.Folk)
local Teams = require(script.Parent.Parent.Teams)

type Any = any

local Play = {}
Play.__index = Play

local Game = { FOLK = Relay.FOLK, ROUNDS = Relay.ROUNDS, LIGHTS = 8 }

function Game.new(lawn: Any): any
	return setmetatable({ lawn = lawn, teams = {}, race = {} }, Play) :: any
end

function Play:_members(team: number): { string }
	local list = {}
	for key in self.lawn.bodies do
		if self.teams[key] == team then
			table.insert(list, key)
		end
	end
	table.sort(list)
	return list
end

-- Who runs this lap: in turn, and another one begins each round.
function Play:_who(team: number, lap: number): any
	local list = self:_members(team)
	if lap > Relay.LAPS or #list == 0 then
		return false
	end
	return list[(lap + self.lawn.row.round - 2) % #list + 1]
end

function Play:Begin(round: number, seed: number, now: number)
	local lawn = self.lawn
	self.rng, self.start, self.done, self.over = Rng.new(seed), now, nil, nil
	Teams.choose(lawn, self.teams, self.rng)
	local state = { teams = {}, seed = seed % 997, won = false }
	lawn.row.now = state
	for _, body in lawn.bodies do
		lawn:Size(body, 0)
	end
	for team = 1, 2 do
		state.teams[team] = {
			lap = 1,
			run = self:_who(team, 1),
			next = self:_who(team, 2),
			push = false,
			till = now,
			since = now,
			hit = {},
			back = false,
		}
		self.race[team] = { far = 0 }
	end
	for key, body in lawn.bodies do -- everybody to his flag; whoever plays is shown hers
		local team = self.teams[key]
		if body.folk and round == 1 then
			local x, z = Relay.at(
				lawn.at.turn + Relay.gate(team) - 0.12,
				Relay.R - (if state.teams[team].run == key then 0 else 8)
			)
			body.x, body.z = lawn.at.x + x, lawn.at.z + z
		end
	end
end

function Play:_push(team: number, how: string, now: number)
	local one = self.lawn.row.now.teams[team]
	one.push, one.till = how, now + (if how == "fast" then Relay.FAST else Relay.SLOW)
	self.lawn:Say()
end

-- How far he has come. Only a step straight on from there counts.
function Play:_along(team: number, body: Any)
	local race, at = self.race[team], self.lawn.at
	local x, z = body.x - at.x, body.z - at.z
	if x * x + z * z < Relay.INSIDE ^ 2 then
		return
	end
	local step = Relay.ahead(Relay.gate(team) + race.far, math.atan2(x, z) - at.turn)
	if step > 0 and step < 0.7 then
		race.far = math.min(race.far + step, 2 * math.pi)
	end
end

function Play:_hits(team: number, body: Any, now: number)
	local lawn, one = self.lawn, self.lawn.row.now.teams[team]
	local kind = Relay.KINDS[one.lap]
	local up = 0
	if body.player then
		local where = lawn.env.Mount:Where(body.player)
		up = where and (where.y or lawn.at.y) - lawn.at.y or 0
	elseif body.leaps and now < body.leaps then
		up = 4
	end
	for n, thing in Relay.things(one.lap, lawn.row.now.seed) do
		local id = tostring(n)
		if one.hit[id] then
			continue
		end
		local a = lawn.at.turn + Relay.gate(team) + thing.a
		local x, z = Relay.at(a, thing.r)
		local dx, dz = body.x - lawn.at.x - x, body.z - lawn.at.z - z
		local near = math.min(Rules.half(body.size), 7)
		local on
		if kind.wide then -- across the whole track: before it, behind it
			local along = dx * math.cos(a) - dz * math.sin(a)
			local over = dx * math.sin(a) + dz * math.cos(a)
			on = math.abs(along) < kind.half + near * 0.4 and math.abs(over) < Relay.WIDE + 1
		else
			on = dx * dx + dz * dz < (kind.half + near) ^ 2
		end
		if on and up < kind.high then
			one.hit[id] = true
			self:_push(team, if kind.good then "fast" else "slow", now)
			if body.folk and not kind.good and body.mind.rng:Next() < 0.35 then
				Folk.trip(body, now, 0.6)
			end
		end
	end
end

function Play:_over(team: number, from: Any, to: Any, now: number)
	local lawn, one = self.lawn, self.lawn.row.now.teams[team]
	local runs = math.sqrt(to.vx ^ 2 + to.vz ^ 2) > Relay.RUNS
		and math.sqrt(from.vx ^ 2 + from.vz ^ 2) > Relay.RUNS * 0.7
	lawn:Size(from, 0)
	one.lap += 1
	one.run, one.next = to.key, self:_who(team, one.lap + 1)
	one.hit, one.back, one.since = {}, false, now
	-- He may already be past the flag: from there he runs on, that stretch has been run by the one behind him.
	local at = lawn.at
	local on = Relay.ahead(Relay.gate(team), math.atan2(to.x - at.x, to.z - at.z) - at.turn)
	self.race[team].far = if from ~= to and on < 1.6 then math.max(on, 0) else 0
	lawn:Size(to, Relay.KINDS[one.lap].size)
	if runs then -- in full flight
		lawn:Points(from.key, 1)
		lawn:Points(to.key, 1)
		self:_push(team, "fast", now)
	end
	self.race[team].perfect = runs
	lawn:Say()
end

-- ─── What folk want ──────────────────────────────────────────────────────────────────

function Play:_wish(body: Any, now: number): any
	local lawn, who = self.lawn, body.folk.key
	local at, team = lawn.at, self.teams[body.key]
	local state = lawn.row.now
	local one = team and state.teams[team]
	if not one then
		return nil
	end
	local gate = at.turn + Relay.gate(team)
	local x, z = body.x - at.x, body.z - at.z
	local angle = math.atan2(x, z)
	local function go(a: number, r: number, speed: number, act: string?): any
		local gx, gz = Relay.at(a, r)
		return { x = at.x + gx, z = at.z + gz, speed = speed, act = act }
	end
	if one.run == body.key then
		local mate = one.back and one.next and lawn.bodies[one.next]
		if mate then
			return {
				x = mate.x + mate.vx * 0.3,
				z = mate.z + mate.vz * 0.3,
				speed = Relay.pace(body.size, one.push),
			}
		end
		if self.race[team].far <= 0 then -- first to the flag
			local off = Relay.ahead(angle, gate)
			if off < -0.05 or off > 0.5 then
				return go(gate - 0.08, Relay.R, 17)
			end
		end
		local kind = Relay.KINDS[one.lap]
		local r = Relay.R + (if who == "f_greedy" then -5 else 0)
		for n, thing in Relay.things(one.lap, state.seed) do
			local far = Relay.ahead(angle, gate + thing.a) * Relay.R
			if far > -1 and far < 15 and not one.hit[tostring(n)] then
				if kind.jump then
					local wants = far < (if who == "f_greedy" then 3 else 6) + Rules.half(body.size)
					if wants and now > (body.leaps or 0) + 0.6 then
						body.leaps = now + 0.75
						if body.mind.rng:Next() < 0.22 then
							body.leaps = now -- he has slept through it
						end
					end
				elseif kind.good then
					r = thing.r
				elseif math.abs(thing.r - r) < 3.5 then
					r = thing.r + (if thing.r > Relay.R then -5.5 else 5.5)
					r = if math.abs(r - Relay.R) > 7 then Relay.R else r
				end
			end
		end
		return go(
			angle + 0.3,
			r,
			Relay.pace(body.size, one.push),
			if body.leaps and now < body.leaps then "hop" else nil
		)
	elseif one.next == body.key then
		local runner = one.run and lawn.bodies[one.run]
		local far = self.race[team].far
		if runner and far > 5.2 then
			local early = if who == "f_timid" then 1.1 else 0.55
			if 2 * math.pi - far < early or one.back then -- off, and he looks back
				return go(angle + 0.25, Relay.R, 14)
			end
		end
		return go(gate + 0.12, Relay.R, 17)
	end
	return go(gate + 0.4, Relay.INSIDE - 6, 15, if one.lap > 2 then "proud" else nil) -- and cheers
end

function Play:Idle(dt: number, now: number)
	for _, body in self.lawn.bodies do
		local team = self.teams[body.key]
		if body.folk and team then -- to his flag, for the next one
			local x, z = Relay.at(self.lawn.at.turn + Relay.gate(team) - 0.15, Relay.R - 4)
			Folk.step(body, dt, now, { x = self.lawn.at.x + x, z = self.lawn.at.z + z, speed = 17 })
		end
	end
end

-- ─── The race ────────────────────────────────────────────────────────────────────────

function Play:Step(dt: number, now: number): boolean
	local lawn, state = self.lawn, self.lawn.row.now
	for _, body in lawn.bodies do
		if body.folk then
			Folk.step(body, dt, now, if self.done then nil else self:_wish(body, now))
		end
	end
	if self.done then
		return now >= self.done
	end
	for team = 1, 2 do
		local one = state.teams[team]
		local body = one.run and lawn.bodies[one.run]
		if not body then
			local waits = one.next and lawn.bodies[one.next] and one.next -- whoever is next stands ready
			one.run, one.next = waits or self:_who(team, one.lap), self:_who(team, one.lap + 1)
			body = one.run and lawn.bodies[one.run]
			if not body then
				continue
			end
			lawn:Size(body, Relay.KINDS[one.lap].size)
			lawn:Say()
		end
		if one.push and now >= one.till then
			one.push = false
			lawn:Say()
		end
		self:_along(team, body)
		if not one.off and self.race[team].far > 0.03 then
			one.off = true
			lawn:Say()
		end
		self:_hits(team, body, now)
		local home = self.race[team].far > 2 * math.pi - 0.14
		if home and one.lap == Relay.LAPS then
			state.won = team
			for key in lawn.row.who do
				if self.teams[key] == team then
					lawn:Points(key, 2)
				end
			end
			self.done = now + Relay.SHOW
			lawn:Say()
			return false
		elseif home then
			if not one.back then
				one.back = true
				lawn:Say()
			end
			local mate = one.next and lawn.bodies[one.next]
			if mate == body then -- alone in the team: she hands it to herself
				self:_over(team, body, body, now)
			elseif mate then
				local d = math.sqrt((mate.x - body.x) ^ 2 + (mate.z - body.z) ^ 2)
				if d < math.min(Rules.half(body.size), 9) + Rules.half(0) + Relay.TOUCH then
					self:_over(team, body, mate, now)
				end
			end
		end
	end
	if now - self.start > Relay.LONG + 20 then
		self.done = now
	end
	return false
end

function Play:Left(key: string)
	local team = self.teams[key]
	self.teams[key] = nil
	local one = team and self.lawn.row.now and self.lawn.row.now.teams and self.lawn.row.now.teams[team]
	if not one then
		return
	elseif one.run == key then -- the next step finds somebody else, who has to go to where the light is
		one.run = false
	elseif one.next == key then -- whoever runs keeps running
		local list = self:_members(team)
		local at = table.find(list, key)
		if at then
			table.remove(list, at)
		end
		one.next = if one.lap >= Relay.LAPS
			then false
			else (list[1] ~= one.run and list[1] or list[2] or list[1] or false)
	end
end

function Play:Close()
	for _, body in self.lawn.bodies do
		body.leaps = nil
	end
end

return Game
