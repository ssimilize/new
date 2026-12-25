--[[
	Sock football as one sees it: the shoes that swallow and burp, the sock, the colour under every body, the lights that a team still has round
	the mouth of its shoe. The ball runs here by the same numbers as on the server; my own kick is seen at once and corrected softly.
	The rules: shared/Games/Sock. A game module of Lawn: see there.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Sock = require(ReplicatedStorage.Systems.Plays.Games.Sock)
local Reach = require(script.Parent.Parent.Reach)
local Thing = require(script.Parent.Parent.Thing)

local Game = {}
Game.__index = Game

local COLOURS = { Color3.fromRGB(96, 170, 255), Color3.fromRGB(255, 160, 84) }
local FAR = { 6, 12, 26, 70 }
local STEP = 1 / 60

function Game.new(view: any): any
	local ctx = view.ctx
	local self = setmetatable({
		view = view,
		ctx = ctx,
		LONG = Sock.LONG,
		QUIET = "task", -- the ladder stays
		shoes = { Thing.new(ctx, "plays/shoe_a"), Thing.new(ctx, "plays/shoe_b") },
		sock = Thing.new(ctx, "plays/sock"),
		rings = {},
		bulbs = { {}, {} },
		out = 0, -- 0: both shoes stand in the middle, 1: each at its end
		gulp = { 0, 0 },
		turned = CFrame.new(),
		kicked = 0,
		clock = 0,
	}, Game)
	for team = 1, 2 do
		for n = 1, Sock.HAND do
			self.bulbs[team][n] = Thing.new(ctx, "plays/bulb")
		end
	end
	self.reach = Reach.new(ctx, "plays_" .. view.at.land, function()
		local thing = self:_thing()
		return if thing then { thing } else {}
	end)
	return self
end

function Game:_thing(): any
	local ball, sock = self.ball, self.sock.thing
	if not ball or not sock or not self.playing or not self.view.row.who[self.view.my] then
		return nil
	end
	local r = Sock.RADIUS[ball.size + 1]
	return {
		key = "l_" .. self.view.at.land,
		natural = 1,
		at = self.seen - Vector3.new(0, r, 0),
		tall = r * 2,
		root = sock,
	}
end

function Game:_shoe(team: number, now: number, sad: boolean?): CFrame
	local view = self.view
	local side = if team == 1 then -1 else 1
	local out = self.out * self.out * (3 - 2 * self.out)
	local wide = self.wide or 1
	-- in the middle they stand side by side and look at whoever comes; at their ends they look at each other
	local x = side * (9 + (Sock.GOAL - 9) * out)
	local turn = -side * math.pi / 2 * out
	local hop = math.sin(math.pi * self.out) * 16
	local gulp = self.gulp[team]
	local scale = (0.62 + 0.38 * out) * (1 + (wide - 1) * out) * (1 + 0.16 * math.sin(gulp * math.pi))
	local nod = 0.02 * math.sin(now * 1.7 + team * 2) + (if sad then 0.12 else 0)
	local at = view.base
		* CFrame.new(x, hop, 0)
		* CFrame.Angles(0, turn, 0)
		* CFrame.Angles(-nod, 0, 0.015 * math.sin(now * 1.3 + team))
	self.shoes[team]:Put(at, scale)
	self.mouth = scale
	return at
end

function Game:_lights(team: number, at: CFrame, left: number)
	for n = 1, Sock.HAND do
		local bulb = self.bulbs[team][n]
		if n <= left then
			local a = math.rad(-105 + (n - 1) * 30)
			bulb:Put(
				at * CFrame.new(math.sin(a) * 13.6 * self.mouth, (11 + math.cos(a) * 13.6) * self.mouth, 1.5),
				self.mouth * (1 + 0.08 * math.sin(self.clock * 4 + n))
			)
		else
			bulb:Hide()
		end
	end
end

function Game:Sign(dt: number, now: number, row: any, at: CFrame, scale: number, landed: boolean)
	self.clock += dt
	self.playing = false
	self.out = math.max(self.out - dt * 1.4, 0)
	for team = 1, 2 do
		self:_shoe(team, now)
		self:_lights(team, CFrame.new(), 0)
	end
	-- the sock hops from one to the other
	local t = now * 0.7 % 2
	local s = if t < 1 then t else 2 - t
	local up = at.Position.Y - self.view.base.Position.Y
	self.turned *= CFrame.Angles(0, 0, (if t < 1 then -1 else 1) * dt * 5)
	self.sock:Put(
		self.view.base * CFrame.new(-9 + 18 * s, 29 + 15 * (4 * s * (1 - s)) + up, 2) * self.turned,
		3.2 * scale
	)
	if landed or (math.floor(now * 0.7) ~= self.beat and row.phase ~= "run") then
		self.beat = math.floor(now * 0.7)
		if self.view:Near() then
			self.ctx.Stage.Sound:Play("bounce", { at = self.view.base.Position, pitch = 1.2, volume = 0.4 })
		end
	end
end

function Game:Photo(dt: number, now: number, _row: any, at: CFrame, high: number)
	self:_bare()
	self.playing = false
	self.out = math.max(self.out - dt * 1.4, 0)
	for team = 1, 2 do
		local side = if team == 1 then -1 else 1
		self.shoes[team]:Put(
			at
				* CFrame.new(side * 13, 0, -7)
				* CFrame.Angles(0, -side * 0.35, 0)
				* CFrame.Angles(-0.03 * math.sin(now * 4), 0, 0),
			0.42
		)
	end
	self.sock:Put(at * CFrame.new(0, high / 2, 0), high / 2)
end

function Game:Points(key: string, _now: number, row: any): number
	return row.who[key].points
end

function Game:Over(): number
	return 0
end

-- Instead of numbers over the heads: how many goals each shoe has.
function Game:Marks(_now: number, row: any): { any }
	local goals = row.now and row.now.goals
	if not goals or not self.playing then
		return {}
	end
	local list = {}
	for team = 1, 2 do
		local side = if team == 1 then 1 else -1 -- what one team has scored is in the shoe of the other
		table.insert(list, {
			key = "goals" .. team,
			n = goals[team],
			colour = COLOURS[team],
			big = true,
			at = self.view.base * Vector3.new(side * (Sock.GOAL + 12), 50 * (self.wide or 1), 0),
		})
	end
	return list
end

function Game:Look(key: string, _now: number, row: any): any
	local size = self.view.Mount:Size()
	local rule = Big.SIZES[size + 1]
	local ball = self.seen
	local _ = key
	return {
		far = FAR[size + 1],
		share = 0.2,
		towards = if row.phase == "play" then ball else nil,
		pace = math.clamp((1 - Sock.PACE[size + 1] / rule.speed) * 2, 0, 1),
	}
end

function Game:Told(more: any)
	local ball =
		{ x = more[1], z = more[2], h = more[3], vx = more[4], vz = more[5], vh = more[6], size = more[7] }
	local mine = self.ball
	if mine and self.seen then
		-- what one saw until now runs over into what is true
		self.off = (self.off or Vector3.zero) + Vector3.new(mine.x - ball.x, mine.h - ball.h, mine.z - ball.z)
		if self.off.Magnitude > 45 then
			self.off = Vector3.zero
		end
		local dv = math.abs(mine.vx - ball.vx) + math.abs(mine.vz - ball.vz)
		if dv > 14 and self.clock - self.kicked > 0.35 then
			self:_kicked(ball)
		end
		if ball.size ~= mine.size then
			self.ctx.Stage.Sound:Play(if ball.size > mine.size then "grow" else "deflate", { at = self.seen })
			self.ctx.Stage.Fx:Burst("poof", self.seen, { size = 2 + ball.size * 3 })
		end
	end
	self.ball = ball
end

function Game:_kicked(ball: any)
	self.kicked = self.clock
	local Stage = self.ctx.Stage
	local v = math.sqrt(ball.vx ^ 2 + ball.vz ^ 2)
	if not self.view:Near() or v < 8 then
		return
	end
	Stage.Sound:Play(
		"thud",
		{ at = self.seen, pitch = 1.5 - ball.size * 0.25, volume = math.clamp(v / 60, 0.3, 1.1) }
	)
	Stage.Sound:Play("squeak", { at = self.seen, pitch = 1.2, volume = 0.4 })
	Stage.Fx:Burst("smack", self.seen, { size = 1.4 + v / 26 })
	if v > 55 then
		Stage.Fx:Burst("impact", self.seen, { size = 3 })
		Stage.Camera:Shake(0.16, self.seen)
	end
end

function Game:_mine(now: number)
	local ball, view = self.ball, self.view
	local body = view:Body(view.my)
	if not body or self.clock - self.kicked < Sock.REST or view.row.now.scored then
		return
	end
	local at = body.at.Position
	local was = self.was or at
	self.was = at
	local x, z = Sock.into(view.at, at.X, at.Z)
	local px, pz = Sock.into(view.at, was.X, was.Z)
	local dt = math.max(now - (self.when or now - 0.03), 0.01)
	self.when = now
	if Sock.kick(ball, x, z, (x - px) / dt, (z - pz) / dt, view.Mount:Size()) then
		self:_kicked(ball)
		self.ctx.Stage.Buzz("light")
	end
end

function Game:_goal(row: any)
	local team, Stage, view = row.now.scored, self.ctx.Stage, self.view
	local shoe = 3 - team
	self.gulp[shoe] = 1
	local side = if shoe == 1 then -1 else 1
	local at = view.base * Vector3.new(side * Sock.GOAL, 12, 0)
	local high = view.base * Vector3.new(side * (Sock.GOAL + 14), 44, 0)
	Stage.Sound:Play("gulp", { at = at })
	Stage.Sound:Play("fanfare", { at = at })
	Stage.Sound:Play("cheer", { at = view.base.Position })
	Stage.Fx:Burst("confetti", high, { size = 9 })
	Stage.Fx:Burst("stars", at, { size = 7, colour = COLOURS[team] })
	Stage.Camera:Shake(0.4, at)
	local mine = row.who[view.my]
	if mine and mine.team == team then
		Stage.Buzz("heavy")
	end
	for key, who in row.who do
		local body = view:Body(key)
		if body then
			body.critter:Do(if who.team == team then "cheer" else "shake")
		end
	end
	self.burp = 1.1
end

function Game:Step(dt: number, now: number, row: any)
	local view, state = self.view, row.now
	if not state or not state.hands then
		return
	end
	self.clock += dt
	if not self.playing then
		self.playing = true
		self.ball, self.off, self.seen = Sock.new(), Vector3.zero, view.base.Position + Vector3.new(0, 16, 0)
		self.round = nil
	end
	if self.round ~= row.round then
		self.round, self.scored = row.round, nil
		self.ball, self.off = Sock.new(), Vector3.zero
		local mine = row.who[view.my]
		if mine and mine.team then -- she looks where she shoots
			local yaw = view.at.turn + (if mine.team == 1 then -math.pi / 2 else math.pi / 2)
			view.Mount:Eye():Look(yaw - view.Mount:Eye().yaw, 0)
		end
	end
	self.out = math.min(self.out + dt * 1.1, 1)
	self.wide = Sock.wide(now - row.at) / Sock.MOUTH
	self.wide = 1 + (self.wide - 1) * 0.72
	for team = 1, 2 do
		self.gulp[team] = math.max(self.gulp[team] - dt * 0.9, 0)
		self:_lights(team, self:_shoe(team, now, state.scored == 3 - team), state.hands[team])
	end
	if state.scored and self.scored ~= state.scored then
		self.scored = state.scored
		self:_goal(row)
	end
	-- the sock
	local ball = self.ball
	if state.scored then
		self:_burp(dt, state.scored)
	else
		self:_mine(now)
		local left = math.min(dt, 0.1)
		while left > 1e-4 do
			local step = math.min(left, STEP)
			local said = Sock.step(ball, step, Sock.wide(now - row.at))
			if
				(said == "bounce" or said == "hat")
				and view:Near()
				and self.clock - (self.bounced or 0) > 0.12
			then
				self.bounced = self.clock
				self.ctx.Stage.Sound:Play(
					if said == "hat" then "honk" else "bounce",
					{ at = self.seen, pitch = 1.4 - ball.size * 0.3, volume = 0.6 }
				)
			end
			left -= step
		end
		self.off *= math.exp(-dt * 9)
		local r = Sock.RADIUS[ball.size + 1]
		self.r = (self.r or r) + (r - (self.r or r)) * math.min(dt * 10, 1)
		local wx, wz = Sock.out(view.at, ball.x + self.off.X, ball.z + self.off.Z)
		self.seen = Vector3.new(wx, view.at.y + math.max(ball.h + self.off.Y, 0) + self.r, wz)
		local v = Vector3.new(ball.vx, 0, ball.vz)
		if v.Magnitude > 0.5 then -- it rolls
			local axis = Vector3.new(0, 1, 0):Cross(v.Unit)
			self.turned = CFrame.fromAxisAngle(axis, v.Magnitude * dt / self.r) * self.turned
		end
		self.sock:Put(CFrame.new(self.seen) * CFrame.Angles(0, view.at.turn, 0) * self.turned, self.r)
	end
	self:_rings(row)
	for key in view.cast.all do
		view.cast:Size(key, Big.SIZES[(row.who[key].size or 0) + 1].studs)
	end
end

-- It comes out again where a foot goes in, high over the toe.
function Game:_burp(dt: number, team: number)
	self.burp = (self.burp or 0) - dt
	local side = if team == 1 then 1 else -1
	if self.burp > 0 then
		self.sock:Hide()
		self.spat = nil
		return
	end
	local view = self.view
	local t = math.min(-self.burp / 1.4, 1)
	if not self.spat then
		self.spat = true
		self.ctx.Stage.Sound:Play("burp", { at = view.base * Vector3.new(side * Sock.GOAL, 20, 0) })
		self.gulp[if side == 1 then 2 else 1] = 0.8
	end
	local x = side * (Sock.GOAL - 2) * (1 - t)
	self.r = Sock.RADIUS[2]
	self.sock:Put(
		view.base * CFrame.new(x, 12 + 80 * t * (1 - t) + 4 * t, 0) * CFrame.Angles(0, 0, side * t * 12),
		self.r
	)
	self.seen = view.base * Vector3.new(x, 12, 0)
end

function Game:_rings(row: any)
	local view = self.view
	for key, who in row.who do
		local body = view:Body(key)
		if body and who.team then
			local ring = self.rings[key]
			if ring and ring.team ~= who.team then
				ring.thing:Destroy()
				ring = nil
			end
			if not ring then
				ring = {
					team = who.team,
					thing = Thing.new(self.ctx, if who.team == 1 then "plays/ring_a" else "plays/ring_b"),
				}
				self.rings[key] = ring
			end
			local at = body.at.Position
			ring.thing:Put(
				CFrame.new(at.X, view:Floor(at.X, at.Z) + 0.06, at.Z),
				1.1 + body.tall * 0.3 + (if body.mine then 0.12 * math.sin(self.clock * 6) + 0.3 else 0)
			)
		end
	end
	for key, ring in self.rings do
		if not row.who[key] then
			ring.thing:Destroy()
			self.rings[key] = nil
		end
	end
end

function Game:_bare()
	for key, ring in self.rings do
		ring.thing:Destroy()
		self.rings[key] = nil
	end
	for team = 1, 2 do
		self:_lights(team, CFrame.new(), 0)
	end
end

function Game:Rest() end

-- Between two rounds the field stays as it is and the sock lies in the middle, ready.
function Game:Pause(dt: number, now: number, row: any)
	self.clock += dt
	self.wide = 1 + ((self.wide or 1) - 1) * math.exp(-dt * 3)
	for team = 1, 2 do
		self.gulp[team] = math.max(self.gulp[team] - dt * 0.9, 0)
		self:_lights(team, self:_shoe(team, now), Sock.HAND)
	end
	self.r = Sock.RADIUS[2]
	self.sock:Put(
		self.view.base
			* CFrame.new(0, self.r + 1.2 * math.abs(math.sin(now * 4)), 0)
			* CFrame.Angles(0, now * 0.8 % (2 * math.pi), 0),
		self.r
	)
	self:_rings(row)
end

function Game:Clear()
	self.reach:Destroy()
	self:_bare()
	for team = 1, 2 do
		self.shoes[team]:Destroy()
		for _, bulb in self.bulbs[team] do
			bulb:Destroy()
		end
	end
	self.sock:Destroy()
end

return Game
