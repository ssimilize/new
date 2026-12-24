--[[
	Lights: where the golden lights called Big are. What somebody has free circles him; what goes into a body flies there on a bow, what
	comes out of it flies home; some lie in the grass or in a bag. Everybody sees everybody's. No rule is in here: how many there are is
	told. What one looks like is the business of Glow.

		local lights = Lights.new(ctx, glow, body(user) -> { at = Vector3 feet, tall } | nil)
		lights:Hand(user, count)                         so many circle him
		lights:Fly({ from = user | Vector3 | fn, to = the same, count, tall?, each = fn(number)?, colour? }) -> seconds until the first is there
		lights:Try(user, where, count)                   too few: they fly half the way, shake their heads and come back
		lights:Lay(name, { at = Vector3 | fn, count, size, wide? } | nil)       so many lie there, a hand above the ground, and breathe;
		                                                 wide = how far they lie apart, in studs (default: side by side)
		lights:Ring(name, { at = its middle, tall, wide?, colours = { colour | false }, missing } | nil)      they circle over a thing that
		                                                 several hands fill (Fill); pale ones for those that are still missing
		lights:Step(dt)
		lights:Count() -> balls that are used
]]

local V3 = Vector3.new
local sin, cos, min, max, sqrt, clamp, exp =
	math.sin, math.cos, math.min, math.max, math.sqrt, math.clamp, math.exp
local TAU = math.pi * 2

local SPARE = 14 -- balls that others leave for my own hand
local FAR = 420 -- studs: the lights of others are drawn up to here, further for hills

local Lights = {}
Lights.__index = Lights

function Lights.new(ctx: any, glow: any, body: any): any
	return setmetatable({
		ctx = ctx,
		glow = glow,
		body = body,
		hands = {}, -- [user] = { count, coming = on the way to him, balls, turn }
		flights = {},
		piles = {}, -- [name] = { at, count, size, balls }
		rings = {}, -- [name] = { how, balls, spin }
		clock = 0,
	}, Lights)
end

function Lights:_take(size: number, spare: number?): any
	local light = self.glow:Light(size, spare)
	return light and { light = light, at = Vector3.zero, fresh = true } or nil
end

function Lights:_back(ball: any)
	ball.light:Stop()
end

function Lights:Count(): number
	return self.glow:Count()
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

local function put(ball: any, at: Vector3, size: number)
	ball.at, ball.fresh = at, false
	ball.light:Put(at, size)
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

function Lights:Fly(how: any): number
	local count = min(how.count, 12)
	local from, tall = self:_where(how.from)
	local to, other = self:_where(how.to)
	if not from or not to then
		if how.each then
			how.each(count)
		end
		return 0
	end
	local first = 0
	local giver = type(how.from) == "number" and self.hands[how.from]
	local taker = type(how.to) == "number" and self:_hand(how.to)
	local size = thick(max(tall, other, (how.tall or 0) * 0.6))
	local mine = self.hands[self.ctx.Player.UserId]
	if taker and not how.inside then
		taker.coming += count
	end
	for i = 1, count do
		local ball = nil
		if giver and not how.outside and #giver.balls > 0 then
			ball = table.remove(giver.balls) -- the very ones that circled him
		end
		ball = ball or self:_take(size, if giver == mine or taker == mine then 0 else SPARE)
		if ball then
			ball.light:Tint(how.colour or nil)
			ball.light:Tail(true)
		end
		local start = if ball and not ball.fresh then ball.at else from
		local way = to - start
		local side = V3(-way.Z, 0, way.X)
		side = if side.Magnitude > 0.1 then side.Unit else V3(1, 0, 0)
		local long = clamp(0.28 + way.Magnitude / 420, 0.28, 0.75)
		first = if i == 1 then long else first
		local out = (i % 2 * 2 - 1) * (0.25 + 0.3 * ((i * 0.618) % 1))
		table.insert(self.flights, {
			ball = ball, -- without one it still counts
			from = start,
			to = how.to,
			last = to,
			bow = side * out * way.Magnitude + V3(0, way.Magnitude * 0.3 + size * 4, 0),
			t = -(i - 1) * 0.05,
			long = long,
			size = size,
			taker = taker and not how.inside and taker or nil,
			each = how.each,
			try = how.try,
			n = i,
		})
	end
	return first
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
				put(one.ball, at, one.size)
			end
		elseif one.ball and one.t > 0 then
			local e = t * t * (3 - 2 * t)
			e = e * 0.6 + t * t * 0.4 -- slow out of the hand, fast into the thing
			put(one.ball, bezier(one.from, one.bow, goal, e), one.size * (1.35 - 0.5 * t))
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
					one.ball.light:Tail(false)
					one.ball.light:Tint(nil)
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
		local ball = self:_take(thick(body.tall), if mine then 0 else SPARE)
		if not ball then
			break
		end
		table.insert(hand.balls, ball)
	end
	local n = #hand.balls
	if mine then
		-- their light falls on her, and at night on the grass around her
		local tall = hand.tall
		self.glow:Lamp(
			"mine",
			if n > 0 and body then body.at + V3(0, tall * 0.7, 0) else nil,
			8 + tall * 1.6,
			0.5 + 0.12 * n
		)
	end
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
		put(ball, now + (at - now) * pull, size * (1 + 0.1 * sin(self.clock * 5 + i * 2)))
	end
end

function Lights:Lay(name: string, how: any)
	local pile = self.piles[name]
	if not how then
		if pile then
			for _, ball in pile.balls do
				self:_back(ball)
			end
			self.piles[name] = nil
		end
		return
	end
	if not pile then
		pile = { balls = {}, seed = (#name * 0.37 + string.byte(name, -1) * 0.13) % 1 }
		self.piles[name] = pile
	end
	pile.at, pile.count, pile.size = how.at, how.count or 1, how.size or 0.6
	pile.wide = how.wide or pile.size * 0.62
end

function Lights:Ring(name: string, how: any)
	local ring = self.rings[name]
	if how then
		if not ring then
			ring = { balls = {}, spin = 0 }
			self.rings[name] = ring
		end
		ring.how = how
	elseif ring then
		for _, ball in ring.balls do
			self:_back(ball)
		end
		self.rings[name] = nil
	end
end

-- A crown of lights over the thing, once around in five seconds. The pale ones breathe: here is room for one more.
function Lights:_rings(dt: number, eye: Vector3)
	for _, ring in self.rings do
		local how = ring.how
		local own = #how.colours
		local n = own + how.missing
		if (how.at - eye).Magnitude > FAR + how.tall * 8 then
			n = 0
		end
		while #ring.balls > n do
			self:_back(table.remove(ring.balls))
		end
		local size = thick(how.tall) * 0.8
		local crown = how.at + V3(0, how.tall * 0.62, 0)
		while #ring.balls < n do
			local ball = self:_take(size, SPARE)
			if not ball then
				break
			end
			ball.at = crown
			table.insert(ring.balls, ball)
		end
		ring.spin += dt * TAU / 5
		local wide = clamp((how.wide or how.tall) * 0.3, size * (0.6 + n * 0.32), 40)
		local pull = 1 - exp(-dt * 7)
		for i, ball in ring.balls do
			local a = ring.spin + (i - 1) / n * TAU
			local at = crown + V3(cos(a) * wide, size * (0.9 + 0.35 * sin(a * 2 + self.clock)), sin(a) * wide)
			local pale = i > own
			ball.light:Tint(if pale then nil else how.colours[i] or nil)
			ball.light:Show(if pale then 0.3 + 0.12 * sin(self.clock * 3) else 1)
			put(ball, ball.at + (at - ball.at) * pull, size * (if pale then 0.7 else 1))
		end
	end
end

-- What lies about: each breathes a little above its place, one after the other. The nearest pile throws light and glints.
function Lights:_piles(dt: number, eye: Vector3)
	local best, near = nil, 90
	for _, pile in self.piles do
		local at = self:_where(pile.at)
		local far = at and (at - eye).Magnitude or math.huge
		local want = if far < FAR then pile.count else 0
		while #pile.balls > want do
			self:_back(table.remove(pile.balls))
		end
		while #pile.balls < want do
			local ball = self:_take(pile.size, SPARE)
			if not ball then
				break
			end
			table.insert(pile.balls, ball)
		end
		for i, ball in pile.balls do
			-- as seeds lie in a sunflower
			local a, r = i * 2.399963, sqrt(i - 0.5) * pile.wide
			if want == 1 then
				r = 0
			end
			local up = pile.size * (1.15 + 0.22 * sin(self.clock * 1.9 + i * 1.3 + pile.seed * TAU))
			put(ball, at + V3(cos(a) * r, up, sin(a) * r), pile.size)
		end
		if far < near and #pile.balls > 0 then
			best, near = pile, far
		end
	end
	local at = best and self:_where(best.at)
	self.glow:Lamp("lies", at and at + V3(0, best.size * 1.5, 0), at and 6 + best.size * 7 or 0, 0.9)
	self.glint = (self.glint or 1) - dt
	if at and self.glint <= 0 and near < 45 then
		self.glint = 2.2 + 1.3 * ((self.clock * 7.3) % 1)
		self.ctx.Stage.Sound:Play("light.lies", { at = at })
	end
end

function Lights:Step(dt: number)
	self.clock += dt
	local camera = workspace.CurrentCamera
	local eye = camera and camera.CFrame.Position or Vector3.zero
	self:_flights(dt)
	for _, hand in self.hands do
		self:_circle(hand, dt, eye)
	end
	self:_piles(dt, eye)
	self:_rings(dt, eye)
	self.glow:Step(dt)
end

return Lights
