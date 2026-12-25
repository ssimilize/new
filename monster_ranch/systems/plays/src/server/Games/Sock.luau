--!strict
--[[
	Sock football on the server: the ball, two teams with one hand of lights each, and how folk play it. The rules: shared/Games/Sock.

	How folk play. Greedy runs after the ball and kicks from wherever he comes. Timid keeps the shoe, and makes himself a house when the ball is
	near. The fan plays for whoever is a player: he runs beside her. Sleepy stands about and wakes up when it hits him. Proud waits for
	it before the shoe of the others, and shows off when he has shot.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(ReplicatedStorage.Systems.Plays.Config)
local Sock = require(ReplicatedStorage.Systems.Plays.Games.Sock)
local Folk = require(script.Parent.Parent.Folk)

type Any = any

local Play = {}
Play.__index = Play

local Game = { FOLK = Sock.FOLK, ROUNDS = Sock.ROUNDS, LIGHTS = Sock.HAND, LADDER = true }

function Game.new(lawn: Any): any
	local self = setmetatable({ lawn = lawn, goals = { 0, 0 }, teams = {}, over = false }, Play) :: any
	lawn.row.now = self:_state()
	return self
end

function Play:_state(): any
	return { goals = self.goals, scored = false, by = false, hands = { Sock.HAND, Sock.HAND } }
end

-- Evenly, and players against each other rather than all on one side.
function Play:_choose()
	local count, people = { 0, 0 }, { 0, 0 }
	local who, order = self.lawn.row.who, {}
	for key, body in self.lawn.bodies do
		local team = self.teams[key]
		if team then
			count[team] += 1
			people[team] += if body.player then 1 else 0
		else
			table.insert(order, body)
		end
	end
	table.sort(order, function(a, b)
		if (a.player == nil) ~= (b.player == nil) then
			return a.player ~= nil
		end
		return a.key < b.key
	end)
	for _, body in order do
		local team = if body.player and people[1] ~= people[2]
			then (if people[1] < people[2] then 1 else 2)
			elseif count[1] ~= count[2] then (if count[1] < count[2] then 1 else 2)
			else self.rng:Int(1, 2)
		self.teams[body.key] = team
		count[team] += 1
		people[team] += if body.player then 1 else 0
	end
	for key, one in who do
		one.team = self.teams[key]
	end
end

function Play:Begin(round: number, seed: number, now: number)
	local lawn = self.lawn
	self.rng = Rng.new(seed)
	self:_choose()
	self.ball = Sock.new()
	self.ball.vz = (self.rng:Next() - 0.5) * 16
	self.start, self.kicked, self.done, self.last = now, {}, nil, nil
	self.size = 1
	lawn.row.now = self:_state()
	lawn.env.Big:Forget(self:Key())
	for key, body in lawn.bodies do
		lawn:Size(body, 0)
		if body.folk then -- everybody to his own half
			local team = self.teams[key]
			body.mind.post = (self.rng:Next() - 0.5) * 30
			body.mind.nap = now + 4 + self.rng:Next() * 6
			if round == 1 then
				body.x, body.z = Sock.out(
					lawn.at,
					(if team == 1 then -1 else 1) * (12 + self.rng:Next() * 22),
					body.mind.post
				)
			end
		end
	end
	self:_hands()
end

function Play:Key(): string
	return "l_" .. self.lawn.at.land
end

-- ─── One hand for a whole team ───────────────────────────────────────────────────────

-- What everybody has in use; what is left is there for each of them.
function Play:_hands()
	local env, lawn = self.lawn.env, self.lawn
	local left = { Sock.HAND, Sock.HAND }
	local used = {}
	for key, body in lawn.bodies do
		local team = self.teams[key]
		if not team then
			continue
		end
		local n = Big.cost(body.size)
		if body.player then
			n = math.max((body.lights or Sock.HAND) - env.Big:Free(body.player), 0)
		end
		used[key] = n
		left[team] -= n
	end
	for team = 1, 2 do -- too much: the folk give way
		if left[team] < 0 then
			for key, body in lawn.bodies do
				if left[team] < 0 and body.folk and self.teams[key] == team and body.size > 0 then
					left[team] += used[key]
					lawn:Size(body, 0)
				end
			end
		end
	end
	for key, body in lawn.bodies do
		local team = self.teams[key]
		if body.player and team then
			local folk = 0 -- what folk hold is hers as well when she wishes for it
			for other, one in lawn.bodies do
				folk += if one.folk and self.teams[other] == team then Big.cost(one.size) else 0
			end
			local lights = math.max(used[key] + left[team] + folk, used[key])
			if body.lights ~= lights then
				body.lights = lights
				env.Big:Play(body.player, lights, "plays")
			end
		end
	end
	local state = lawn.row.now
	if state and (state.hands[1] ~= left[1] or state.hands[2] ~= left[2]) then
		state.hands = left
		lawn:Say()
	end
end

function Play:_grow(body: Any, size: number)
	if body.size == size then
		return
	end
	local hands = self.lawn.row.now.hands
	local need = Big.cost(size) - Big.cost(body.size)
	-- they leave something for the players
	if need <= 0 or hands[self.teams[body.key]] - need >= 3 then
		self.lawn:Size(body, size)
		self:_hands()
	end
end

-- ─── What folk want ──────────────────────────────────────────────────────────────────

function Play:_wish(body: Any, now: number): any
	local lawn, ball, mind = self.lawn, self.ball, body.mind
	local at, team = lawn.at, self.teams[body.key]
	if not team then
		return nil
	end
	local way = if team == 1 then 1 else -1 -- where he shoots
	local x, z = Sock.into(at, body.x, body.z)
	local who, size = body.folk.key, body.size
	local speed = Sock.PACE[size + 1]
	local dx, dz = ball.x - x, ball.z - z
	local d = math.sqrt(dx * dx + dz * dz)
	local function go(tx: number, tz: number, share: number?, act: string?): any
		local wx, wz = Sock.out(at, tx, tz)
		return { x = wx, z = wz, speed = speed * (share or 0.92), act = act }
	end
	if self.done then
		return if self.lawn.row.now.scored == team
			then go(x + math.sin(now * 5 + #who) * 6, z, 0.5, "proud")
			else nil
	end
	-- behind the ball first, or one kicks it into the own shoe (greedy does not always think of that)
	local function shoot(): any
		local bx, bz = Folk.look(body, now, ball.x, ball.z, ball.vx, ball.vz)
		local behind = bx - way * (Sock.touch(size, ball.size) + 2)
		if (x - bx) * way > -1 and mind.think ~= false then
			return go(behind - way * 3, bz + (if z > bz then 6 else -6))
		end
		return go(bx + way * 3, bz + (bz - 0) * 0.08)
	end
	if who == "f_timid" then
		local home = -way * (Sock.GOAL - 5)
		local near = math.abs(ball.x - home) < 30 and ball.size < 3
		self:_grow(body, if near then 2 else 0)
		return go(home, math.clamp(ball.z, -7, 7), 0.9, near and "panic" or nil)
	elseif who == "f_sleepy" then
		if now > mind.nap then
			if d < 14 then
				mind.nap = now + 5 + mind.rng:Next() * 5 -- somebody has stepped on his nose
			end
			return nil
		end
		self:_grow(body, 1)
		return shoot()
	elseif who == "f_proud" then
		self:_grow(body, 1)
		if d < 26 or (ball.x * way) > 0 then
			return shoot()
		end
		return go(way * 22, mind.post, 0.7, "proud")
	elseif who == "f_fan" then
		self:_grow(body, 1)
		for key, other in lawn.bodies do
			if other.player and d > 16 then
				local px, pz = Sock.into(at, other.x, other.z)
				return go(px + (if self.teams[key] == team then way * 9 else 0), pz + 9)
			end
		end
		return shoot()
	end
	self:_grow(body, 1)
	if now > mind.mood then
		mind.think, mind.mood = mind.rng:Next() < 0.75, now + 3
	end
	return shoot()
end

function Play:_folk(dt: number, now: number, still: boolean?)
	local at = self.lawn.at
	for _, body in self.lawn.bodies do
		if body.folk then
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
	self:_folk(dt, now)
end

-- ─── The round ───────────────────────────────────────────────────────────────────────

function Play:Tell(): any
	local ball = self.ball
	if not ball then
		return nil
	end
	local function r(n: number): number
		return math.floor(n * 10 + 0.5) / 10
	end
	return { r(ball.x), r(ball.z), r(ball.h), r(ball.vx), r(ball.vz), r(ball.vh), ball.size }
end

function Play:_goal(team: number, now: number)
	local lawn, state = self.lawn, self.lawn.row.now
	self.goals[team] += 1
	state.scored, state.by = team, self.last or false
	for key in lawn.row.who do
		if self.teams[key] == team then
			lawn:Points(key, 1)
		end
	end
	self.over = self.goals[team] >= Sock.GOALS
	self.done = now + 2.6
	lawn.news = 0
	lawn:Say()
end

function Play:Step(dt: number, now: number): boolean
	local lawn = self.lawn
	local at, ball = lawn.at, self.ball
	self:_folk(dt, now)
	if self.done then
		return now >= self.done
	end
	self:_hands()
	local size = lawn.env.Big:Size(self:Key())
	if size ~= ball.size then -- somebody has changed it, also while it flies
		ball.size, ball.vh = size, math.max(ball.vh, 14)
		lawn.news = 0
	end
	local wide = Sock.wide(now - self.start)
	for _ = 1, 2 do
		local said = Sock.step(ball, dt / 2, wide)
		if type(said) == "number" then
			self:_goal(said, now)
			return false
		elseif said then
			lawn.news = 0
		end
	end
	for key, body in lawn.bodies do
		if now - (self.kicked[key] or 0) < Sock.REST or (body.mind and now < body.mind.down) then
			continue
		end
		local x, z = Sock.into(at, body.x + body.vx * 0.05, body.z + body.vz * 0.05)
		local s, c = math.sin(at.turn), math.cos(at.turn)
		local vx, vz = body.vx * c - body.vz * s, body.vx * s + body.vz * c
		if Sock.kick(ball, x, z, vx, vz, body.size) then
			self.kicked[key], self.last = now, key
			lawn.news = 0 -- everybody hears of it at once
			if body.folk and body.mind.rng:Next() < 0.12 then
				Folk.trip(body, now, 0.8) -- he has put his whole heart into it
			end
		end
	end
	if now - self.start > Sock.MOST then
		self.done = now
	end
	return false
end

function Play:Left(key: string)
	self.teams[key] = nil
end

function Play:Close()
	self.lawn.env.Big:Forget(self:Key())
	self.ball = nil
end

-- What the ball is for Big: everybody who plays may change it, with the lights of his team.
function Game.Look(lawn: Any, player: Any?): any
	local play = lawn.play
	if not play or not play.ball or not lawn.row.now or not lawn.row.now.hands then
		return nil
	end
	local x, z = Sock.out(lawn.at, play.ball.x, play.ball.z)
	return {
		natural = 1,
		cap = 3,
		owner = false,
		may = player == nil or lawn.bodies["u" .. player.UserId] ~= nil,
		x = x,
		z = z,
	}
end

return Game
