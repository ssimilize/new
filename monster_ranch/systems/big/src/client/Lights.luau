--[[
	Lights: the golden lights called Big, as one sees them. What somebody has free circles him; what goes into a body flies there on a
	bow, what comes out of it flies home. Everybody sees everybody's. No rule is in here: how many there are is told.

		local lights = Lights.new(ctx, body(user) -> { at = Vector3 feet, tall } | nil)
		lights:Hand(user, count)                         so many circle him
		lights:Fly({ from = user | Vector3 | fn, to = the same, count, tall?, each = fn(number)? })
		lights:Try(user, where, count)                   too few: they fly half the way, shake their heads and come back
		lights:Step(dt)
		lights:Count() -> balls that are used
]]

local V3 = Vector3.new
local sin, cos, min, max, sqrt, clamp, exp =
	math.sin, math.cos, math.min, math.max, math.sqrt, math.clamp, math.exp
local TAU = math.pi * 2

local MOST = 44 -- balls for all hands and flights together
local FAR = 420 -- studs: the lights of others are drawn up to here, further for hills
local GOLD, HOT = Color3.fromRGB(255, 196, 46), Color3.fromRGB(255, 236, 160)
local AWAY = CFrame.new(0, -4000, 0)

local Lights = {}
Lights.__index = Lights

function Lights.new(ctx: any, body: any): any
	local folder = Instance.new("Folder")
	folder.Name = "Lights"
	folder.Parent = workspace
	ctx.Bin:Add(folder)
	return setmetatable({
		ctx = ctx,
		body = body,
		folder = folder,
		idle = {},
		made = 0,
		hands = {}, -- [user] = { count, coming = on the way to him, balls, turn }
		flights = {},
		clock = 0,
		parts = {},
		places = {},
	}, Lights)
end

function Lights:_take(): any
	local ball = table.remove(self.idle)
	if ball then
		return ball
	elseif self.made >= MOST then
		return nil
	end
	self.made += 1
	local part = Instance.new("Part")
	part.Name = "Light"
	part.Shape = Enum.PartType.Ball
	part.Material = Enum.Material.Neon
	part.Color = GOLD
	part.Size = Vector3.one
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
	part.CFrame = AWAY
	part.Parent = self.folder
	return { part = part, size = 1, at = Vector3.zero, fresh = true }
end

function Lights:_back(ball: any)
	ball.part.CFrame = AWAY
	ball.fresh = true
	table.insert(self.idle, ball)
end

function Lights:Count(): number
	return self.made - #self.idle
end

function Lights:_hand(user: number): any
	local hand = self.hands[user]
	if not hand then
		hand = { user = user, count = 0, coming = 0, balls = {}, spin = user % 7, tall = 2, wild = 0 }
		self.hands[user] = hand
	end
	return hand
end

function Lights:Hand(user: number, count: number?)
	if count == nil then
		local hand = self.hands[user]
		if hand then
			for _, ball in hand.balls do
				self:_back(ball)
			end
			self.hands[user] = nil
		end
		return
	end
	self:_hand(user).count = count
end

-- The largest are as thick as an arm of the body they belong to, the smallest one still sees on a phone.
local function thick(tall: number): number
	return clamp(0.2 + tall * 0.055, 0.34, 5)
end

local function put(self: any, ball: any, at: Vector3, size: number)
	ball.at = at
	if math.abs(size - ball.size) > ball.size * 0.04 then
		ball.size = size
		ball.part.Size = Vector3.one * size
	end
	local n = #self.parts + 1
	self.parts[n], self.places[n] = ball.part, CFrame.new(at)
end

function Lights:_where(what: any): (Vector3?, number)
	if type(what) == "number" then
		local body = self.body(what)
		return body and body.at + V3(0, body.tall * 0.55, 0) or nil, body and body.tall or 2
	elseif type(what) == "function" then
		return what(), 4
	end
	return what, 4
end

function Lights:Fly(how: any)
	local count = min(how.count, 12)
	local from, tall = self:_where(how.from)
	local to, other = self:_where(how.to)
	if not from or not to then
		if how.each then
			how.each(count)
		end
		return
	end
	local giver = type(how.from) == "number" and self.hands[how.from]
	local taker = type(how.to) == "number" and self:_hand(how.to)
	local size = thick(max(tall, other, (how.tall or 0) * 0.6))
	if taker and not how.inside then
		taker.coming += count
	end
	for i = 1, count do
		local ball = nil
		if giver and not how.outside and #giver.balls > 0 then
			ball = table.remove(giver.balls) -- the very ones that circled him
		end
		ball = ball or self:_take()
		local start = if ball and not ball.fresh then ball.at else from
		local way = to - start
		local side = V3(-way.Z, 0, way.X)
		side = if side.Magnitude > 0.1 then side.Unit else V3(1, 0, 0)
		local out = (i % 2 * 2 - 1) * (0.25 + 0.3 * ((i * 0.618) % 1))
		table.insert(self.flights, {
			ball = ball, -- without one it still counts
			from = start,
			to = how.to,
			last = to,
			bow = side * out * way.Magnitude + V3(0, way.Magnitude * 0.3 + size * 4, 0),
			t = -(i - 1) * 0.05,
			long = clamp(0.28 + way.Magnitude / 420, 0.28, 0.75),
			size = size,
			taker = taker and not how.inside and taker or nil,
			each = how.each,
			try = how.try,
			n = i,
		})
	end
end

function Lights:Try(user: number, where: Vector3, count: number)
	self:Fly({ from = user, to = where, count = max(1, min(count, 3)), try = user })
end

local function bezier(a: Vector3, bow: Vector3, b: Vector3, t: number): Vector3
	local middle = (a + b) / 2 + bow
	local u = 1 - t
	return a * (u * u) + middle * (2 * u * t) + b * (t * t)
end

function Lights:_flights(dt: number)
	for index = #self.flights, 1, -1 do
		local one = self.flights[index]
		one.t += dt / one.long
		local goal = self:_where(one.to) or one.last
		one.last = goal
		local t = clamp(one.t, 0, 1)
		local done = one.t >= 1
		if one.try then
			-- there, a shake of the head, and home
			local home = self:_where(one.try) or one.from
			local share = sin(min(one.t / 1.6, 1) * math.pi) * 0.55
			local at = bezier(home, one.bow * 0.5, goal, share)
			at += V3(sin(one.t * 26) * one.size * 0.7 * share, 0, 0)
			done = one.t >= 1.6
			if one.ball then
				put(self, one.ball, at, one.size)
			end
		elseif one.ball and one.t > 0 then
			local e = t * t * (3 - 2 * t)
			e = e * 0.6 + t * t * 0.4 -- slow out of the hand, fast into the thing
			put(self, one.ball, bezier(one.from, one.bow, goal, e), one.size * (1.35 - 0.5 * t))
		end
		if done then
			table.remove(self.flights, index)
			local taker = one.taker
			if taker then
				taker.coming -= 1
			end
			if one.ball then
				local home = taker or (one.try and self.hands[one.try])
				if home and #home.balls < home.count then
					table.insert(home.balls, one.ball) -- it goes on circling from where it is
				else
					self:_back(one.ball)
				end
			end
			if one.each then
				one.each(1)
			end
		end
	end
end

function Lights:_circle(hand: any, dt: number, eye: Vector3)
	local body = self.body(hand.user)
	local mine = hand.user == self.ctx.Player.UserId
	local want = max(0, hand.count - hand.coming)
	if not body or not mine and (body.at - eye).Magnitude > FAR + body.tall * 8 then
		want = 0
	end
	while #hand.balls > want do
		self:_back(table.remove(hand.balls))
	end
	while #hand.balls < want do
		local ball = self:_take()
		if not ball then
			break
		end
		ball.fresh = true
		table.insert(hand.balls, ball)
	end
	local n = #hand.balls
	if n == 0 or not body then
		return
	end
	hand.tall += (body.tall - hand.tall) * (1 - exp(-dt * 10))
	local tall = hand.tall
	local wide = tall * 0.62 + 0.9
	local speed = body.speed or 0
	hand.wild += (min(speed / 60, 1) - hand.wild) * min(dt * 3, 1)
	-- once around in three seconds, more slowly the larger she is; faster while she runs
	hand.spin += dt * (2.2 + 2.6 * hand.wild) / (0.75 + sqrt(tall) * 0.16)
	local size = thick(tall)
	local pull = 1 - exp(-dt * 13)
	for i, ball in hand.balls do
		local a = hand.spin + (i - 1) / n * TAU
		local wave = sin(a * 2 + i * 1.7 + self.clock * 1.3)
		local r = wide * (1 + 0.07 * wave)
		local at = body.at + V3(cos(a) * r, tall * (0.62 + 0.17 * sin(a + 0.9) + 0.06 * wave), sin(a) * r)
		if ball.fresh then
			ball.fresh = false
			ball.at = at
		end
		-- they hang on by a thread: behind when she darts, over the top when she stops
		local lead = body.velocity or Vector3.zero
		local now = ball.at + lead * dt * 0.86
		put(self, ball, now + (at - now) * pull, size * (1 + 0.1 * sin(self.clock * 5 + i * 2)))
	end
end

function Lights:Step(dt: number)
	self.clock += dt
	table.clear(self.parts)
	table.clear(self.places)
	local camera = workspace.CurrentCamera
	local eye = camera and camera.CFrame.Position or Vector3.zero
	self:_flights(dt)
	for _, hand in self.hands do
		self:_circle(hand, dt, eye)
	end
	if #self.parts > 0 then
		workspace:BulkMoveTo(self.parts, self.places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

Lights.GOLD, Lights.HOT = GOLD, HOT

return Lights
