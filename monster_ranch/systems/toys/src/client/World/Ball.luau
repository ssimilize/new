--[[
	Ball: throw, run, bring back. The nearest pet runs before it lands, two more run because she does. A giant now and then hops over
	the fence, right onto it, and everything flies. What breaks (a snowball) breaks on whoever stands there.
]]

local replicated = game:GetService("ReplicatedStorage")
local Config = require(replicated.Systems.Toys.Config)
local Rules = require(replicated.Systems.Toys.Rules)

local Ball = {}
Ball.__index = Ball

local FLAT = Vector3.new(1, 0, 1)
local MOST = 3 -- balls on the grass
local LIES = 9 -- seconds before one that nobody wants is gone
local GIANT = 26 -- a bigger one would hide everything: she stamps behind the fence
local BREAKS = { snow = "splat", paint = "splat", smoke = "bang" }
local GOLD = Color3.fromRGB(255, 226, 120)

function Ball.new(hand: any, row: any, kind: string)
	return setmetatable({
		hand = hand,
		ctx = hand.ctx,
		crew = hand.crew,
		row = row,
		disc = kind == "disc",
		balls = {},
		count = 0,
		random = Random.new(),
		ring = nil,
	}, Ball)
end

local function world(self: any, at: Vector3): Vector3
	return self.hand.plot * at
end

local function play(self: any, name: string, at: Vector3, pitch: number?, volume: number?)
	self.ctx.Stage.Sound:Play(name, { at = world(self, at), pitch = pitch, volume = volume })
end

-- ─── The finger ──────────────────────────────────────────────────────────────────────

function Ball:_aim(ground: Vector3)
	local from = self.hand:Rest()
	local path = Rules.path(from, ground, self.row)
	self.goal = path.hops[1].to
	if not self.ring then
		local ring = Instance.new("Part")
		ring.Name = "ToysRing"
		ring.Shape = Enum.PartType.Cylinder
		ring.Anchored, ring.CanCollide, ring.CanQuery, ring.CanTouch, ring.CastShadow =
			true, false, false, false, false
		ring.Material = Enum.Material.SmoothPlastic
		ring.Color, ring.Transparency = GOLD, 0.35
		ring.Size = Vector3.new(0.14, 5, 5)
		ring.Parent = self.hand.folder
		self.ring = ring
	end
	self.ring.CFrame = CFrame.new(world(self, self.goal * FLAT + Vector3.new(0, 0.1, 0)))
		* CFrame.Angles(0, 0, math.pi / 2)
end

function Ball:Down(ground: Vector3)
	if self.hand.thing then
		self:_aim(ground)
	end
end
function Ball:Move(ground: Vector3)
	if self.ring then
		self:_aim(ground)
	end
end
function Ball:Up()
	if not self.ring then
		return
	end
	self.ring:Destroy()
	self.ring = nil
	self:Throw(self.goal)
	self.hand:Learned()
end

-- ─── In the air ──────────────────────────────────────────────────────────────────────

function Ball:Throw(goal: Vector3)
	local hand = self.hand
	if not hand.thing then
		return
	end
	local from = hand:Rest()
	hand:Empty()
	hand:Fill()
	local ball = { thing = hand:Put(hand.recipe, 1), state = "fly", at = from }
	table.insert(self.balls, ball)
	if #self.balls > MOST then
		self:_away(self.balls[1])
	end
	self:_fly(ball, Rules.path(from, goal, self.row))
	self.ctx.Stage.Sound:Play("whoosh", { pitch = 1.3, volume = 0.7 })
	self.ctx.Stage.Buzz("light")
	self.ctx.Cue:Publish("Threw", self.row.id)
	self:_chase(ball)
	if not self.row.breaks and self.random:NextNumber() < Config.GIANTS then
		self:_giant(ball)
	end
end

function Ball:_fly(ball: any, path: any)
	ball.path, ball.t, ball.hop, ball.state = path, 0, 1, "fly"
end

function Ball:_away(ball: any)
	local index = table.find(self.balls, ball)
	if index then
		table.remove(self.balls, index)
		self.hand:Drop(ball.thing)
		ball.state = "gone"
	end
end

-- Two more run after the first, too late, and that is the fun of it.
function Ball:_chase(ball: any)
	local free = self.crew:Free()
	local goal = ball.path.stop
	table.sort(free, function(a, b)
		return (a:At() - goal).Magnitude < (b:At() - goal).Magnitude
	end)
	for index = 1, math.min(3, #free) do
		local member = free[index]
		member:Hold(ball.path.seconds + 5)
		member.body:Mood("excited")
		if index == 1 then
			ball.runner = member
			member:Say("effort")
			local jump = if self.disc then ball.path.seconds - 1 else nil
			local off = (member:At() - goal) * FLAT
			-- A disc is caught in the air: she waits under it, a little behind.
			local wait = if jump and off.Magnitude > 1 then goal + off.Unit * 3 else goal
			member:Run(wait, function()
				member.there = true
			end)
			member.there = false
		else
			local side = if index == 2 then 4 else -4
			member:Run(goal + Vector3.new(side, 0, 1.5), function()
				member:Do(if self.random:NextNumber() < 0.45 then "tumble" else "hop", nil, function()
					member:Hold(1)
				end)
			end)
		end
	end
end

function Ball:_giant(ball: any)
	local path = ball.path
	local giant = self.crew:Giant(path.stop)
	if not giant then
		return
	end
	local body = giant.body
	local small = body.height <= GIANT
	local spot = small and Vector3.new(path.stop.X, 0, math.max(path.stop.Z, self.hand.look.Z + 10))
		or giant:At()
	local function crash()
		local strong = math.clamp(body.height / 30, 0.4, 1)
		self.ctx.Stage.Ground:Jolt(world(self, spot), strong)
		self.ctx.Stage.Camera:Shake(0.35 * strong, world(self, spot))
		for _, member in self.crew:Free() do
			member:Hold(1.4)
			member:Do("tumble")
		end
		if ball.state == "fly" or ball.state == "lie" then
			-- Straight up out from under her, and somewhere else.
			local away = Vector3.new(self.random:NextNumber(-18, 18), 0, self.random:NextNumber(-8, 12))
			self:_fly(ball, Rules.path(ball.at, self.hand.look + away, self.row))
			ball.path.hops[1].high += 8
			play(self, "bounce", ball.at, 0.8, 1)
			if ball.runner and not ball.runner:Gone() then
				ball.runner.there = false
				ball.runner:Run(ball.path.stop, function()
					ball.runner.there = true
				end)
			end
		end
	end
	if small then
		giant:Do("jump", { to = spot, height = 12, seconds = 1.1, crouch = 0.2 }, function()
			crash()
			giant:Do("proud", nil, function()
				giant.guest.Give()
			end)
		end)
	else
		giant:Do("hop", nil, function()
			crash()
			giant.guest.Give()
		end)
	end
end

function Ball:_land(ball: any)
	local at = ball.at
	local breaks = self.row.breaks
	if not breaks then
		return
	end
	local Fx = self.ctx.Stage.Fx
	Fx:Burst(breaks, world(self, at), { size = 1.6 })
	play(self, BREAKS[breaks], at, 1.2)
	local member, far = self.crew:Near(at)
	if member and far < math.max(4, member.body.height * 0.6) and not member.giant then
		member:Hold(2)
		member.body:Squash(0.35)
		member:Do("shake", nil, function()
			member:Say("giggle")
			member.body:Mood("excited")
		end)
	end
	if ball.runner and not ball.runner:Gone() then
		ball.runner:Hold(0.5)
	end
	self:_away(ball)
end

-- ─── And back ────────────────────────────────────────────────────────────────────────

function Ball:_take(ball: any)
	local member = ball.runner
	ball.state = "mouth"
	member:Hold(12)
	member.body:Gulp(0.5)
	play(self, "pick", ball.at)
	-- To the player: just before the lens, where everybody sees how proud she is.
	member:Run(self.hand.look + Vector3.new(self.random:NextNumber(-3, 3), 0, -9), function()
		if ball.state ~= "mouth" then
			return
		end
		self:_away(ball)
		self.count += 1
		local Stage = self.ctx.Stage
		member.body:Face(workspace.CurrentCamera.CFrame.Position)
		member:Do("cheer")
		member:Hold(1.6)
		member:Say("proud")
		Stage.Fx:Burst("hearts", member.body:Anchor("head"), { size = math.max(0.6, member.body.height / 6) })
		Stage.Fx:Pop(
			tostring(self.count),
			member.body:Anchor("head").WorldPosition + Vector3.new(0, 1.5, 0),
			{
				colour = GOLD,
				size = 1.3,
				life = 1.1,
			}
		)
		Stage.Sound:Note(self.count)
		Stage.Buzz("light")
		self.ctx.Cue:Publish("Fetched", member.line)
	end)
end

function Ball:_step(ball: any, dt: number)
	if ball.state == "fly" then
		ball.t += dt
		local path = ball.path
		local at, turn = Rules.at(path, ball.t)
		local way = (at - ball.at) * FLAT
		ball.at = at
		if way.Magnitude > 0.001 then
			ball.way = way.Unit
		end
		local hop = path.hops[ball.hop]
		if hop and ball.t >= hop.t + hop.seconds then
			play(self, "bounce", at, 0.9 + 0.12 * ball.hop, 1 / ball.hop)
			self.ctx.Stage.Fx:Burst("dust", world(self, at * FLAT), { size = 0.8 / ball.hop })
			ball.hop += 1
			if ball.hop == 2 then
				self:_land(ball)
				if ball.state == "gone" then
					return
				end
			end
		end
		local look = ball.way or Vector3.zAxis
		local side = CFrame.lookAt(Vector3.zero, look).Rotation
		ball.thing:PivotTo(
			self.hand.plot
				* (
					CFrame.new(at)
					* (
						if self.disc
							then CFrame.Angles(0, ball.t * 16, 0)
							else side * CFrame.Angles(-turn, 0, 0)
					)
				)
		)
		local runner = ball.runner
		if self.disc and runner and runner.there and ball.t > path.lands - 0.45 and not ball.caught then
			ball.caught = true
			runner:Do(
				"jump",
				{ to = path.hops[1].to * FLAT, height = 5, seconds = 0.8, crouch = 0.05 },
				function()
					if ball.state == "fly" or ball.state == "lie" then
						self:_take(ball)
					end
				end
			)
		end
		if ball.t >= path.seconds then
			ball.state, ball.t = "lie", 0
		elseif runner and runner.there and ball.hop > 2 and not self.disc and not runner:Gone() then
			-- It rolls right to her: she does not wait until it is quite still.
			local reach = 2.4 + runner.body.height * 0.4
			if ((runner:At() - at) * FLAT).Magnitude < reach and at.Y < runner.body.height + 1.5 then
				self:_take(ball)
			end
		end
	elseif ball.state == "lie" then
		ball.t += dt
		local runner = ball.runner
		if runner and runner:Gone() then
			runner, ball.runner = nil, nil
		end
		if runner and runner.there and not ball.caught then
			self:_take(ball)
		elseif not runner and #self.crew:Free() > 0 then
			ball.path = { stop = ball.at, seconds = 0 }
			self:_chase(ball)
		elseif ball.t > LIES then
			self.ctx.Stage.Fx:Burst("smoke", world(self, ball.at), { size = 0.6 })
			self:_away(ball)
		end
	elseif ball.state == "mouth" then
		local runner = ball.runner
		if runner:Gone() then
			self:_away(ball)
			return
		end
		local body = runner.body
		local mouth = body:Anchor("mouth").WorldPosition
		-- A kitten carries it before herself, a big one has it between her teeth.
		local ahead = body.place.LookVector * 0.6
		ball.thing:PivotTo(CFrame.new(mouth + ahead) * body.place.Rotation)
	end
end

function Ball:Step(dt: number): CFrame?
	local middle, flying = Vector3.zero, 0
	for index = #self.balls, 1, -1 do
		local ball = self.balls[index]
		if ball then
			self:_step(ball, dt)
			if ball.state == "fly" then
				middle += ball.at
				flying += 1
			end
		end
	end
	-- The picture leans after the ball a little.
	local home = self.home or self.hand.want
	self.home = home
	self.hand.want = if flying > 0 then home:Lerp(middle / flying * FLAT, 0.28) else home
	if self.ring then
		-- Drawn back to throw.
		local shiver = math.sin(self.hand.clock * 40) * 0.05
		return CFrame.new(self.hand:Rest() + Vector3.new(shiver, -0.5, -0.5))
			* CFrame.Angles(-0.3, math.pi, 0)
	end
	return nil
end

function Ball:Clear()
	for _, ball in table.clone(self.balls) do
		self:_away(ball)
	end
	if self.ring then
		self.ring:Destroy()
		self.ring = nil
	end
	self.hand.want = self.home or self.hand.want
end

return Ball
