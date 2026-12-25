--[[
	Juggle, client: his balls go round over his arms; one flies out in a high arc, its shadow in the grass grows, and in it the small print waits.
	When it touches somebody who grows it goes up again; else it is flat on the grass for a moment, and rolls home.
]]

local Dusk = game:GetService("ReplicatedStorage").Systems.Dusk
local Kraken = require(script.Parent.Parent.Figures.Kraken)
local Mark = require(script.Parent.Parent.Mark)
local Config = require(Dusk.Config)
local Rule = require(Dusk.Own.Juggle)

local Juggle = {}
Juggle.__index = Juggle

local C, V = CFrame.new, Vector3.new
local AWAY = C(0, -4000, 0)
local MOST, IDLE = 3, 3 -- thrown ones, and those he keeps
local WIDE = 11 -- half of a ball
local SCALE = Config.ById.kraken.scale
local HAND = { 3, 6, 4 } -- the arm that throws the first, the second, the third

function Juggle.Names(): { string }
	return { "kraken/ball", "kraken/shade", table.unpack(Mark.Names()) }
end

function Juggle.new(ctx: any, ground: any): any
	local Kit, Life = ctx.World.Kit, ctx.World.Life
	local self = setmetatable({ ctx = ctx, ground = ground, balls = {}, idle = {}, touched = {} }, Juggle)
	local function put(name: string): any
		local thing = Kit:Put(name, AWAY)
		return { thing = thing, life = Life:Add(thing, { far = 1800 }) }
	end
	for i = 1, MOST do
		self.balls[i] =
			{ ball = put("kraken/ball"), shade = put("kraken/shade"), mark = Mark.new(ctx, 0, 2.6) }
	end
	for i = 1, IDLE do
		self.idle[i] = put("kraken/ball")
	end
	return self
end

local function move(one: any, at: CFrame, stretch: Vector3?)
	if one.life then
		one.life:Move(at)
		one.life:Stretch(stretch or V(1, 1, 1))
	else
		one.thing:PivotTo(at)
	end
end

function Juggle:Step(dt: number, now: number, see: any, up: number)
	local on = see.wish == "juggle" and see.play ~= nil and up > 0
	local foot = C(see.x, self.ground(see.x, see.z), see.z)
		* CFrame.Angles(0, math.atan2(-see.fx, -see.fz), 0)
	for i, one in self.idle do
		local t = (now * 0.55 + i / IDLE) % 1
		local a, b = Kraken.Hand(foot, SCALE, 3), Kraken.Hand(foot, SCALE, 6)
		if i % 2 == 0 then
			a, b = b, a
		end
		move(
			one,
			if on
				then C(a:Lerp(b, t) + V(0, 4 * 62 * t * (1 - t), 0)) * CFrame.Angles(now * 3, i, now * 2)
				else AWAY
		)
	end
	for i, row in self.balls do
		local play = if on then see.play[i] else nil
		if not play then
			move(row.ball, AWAY)
			move(row.shade, AWAY)
			row.mark:Place(nil, dt)
			continue
		end
		local hand = Kraken.Hand(foot, SCALE, HAND[i])
		local y = self.ground(play.x, play.z)
		local t = (now - play.from) / (play.at - play.from)
		local spot = V(play.x, y, play.z)
		if t < 0 then
			move(row.ball, C(hand))
			move(row.shade, AWAY)
			row.mark:Place(nil, dt)
		elseif t < 1 then
			-- Up into the sky, then it seems to hang, then it comes.
			local flat = hand:Lerp(spot, t)
			local high = hand.Y * (1 - t) + (y + WIDE + 4) * t + 4 * 95 * t * (1 - t)
			move(row.ball, C(flat.X, high, flat.Z) * CFrame.Angles(t * 9, i, t * 5))
			local size = 0.5 + 1.5 * t * t
			move(row.shade, C(spot + V(0, 0.2, 0)), V(size, 1, size))
			row.mark:Place(
				C(spot + V(0, 0.4, 0)) * CFrame.Angles(0, math.atan2(see.x - play.x, see.z - play.z), 0),
				dt,
				t > 0.86
			)
		else
			local since = now - play.at
			row.mark:Place(nil, dt)
			if play.done == "up" then
				local back = self.touched[i] or now
				self.touched[i] = back
				local u = math.clamp((now - back) / 1.2, 0, 1)
				local p = (spot + V(0, WIDE + 16, 0)):Lerp(hand, u) + V(0, 4 * 80 * u * (1 - u), 0)
				move(row.ball, C(p) * CFrame.Angles(-u * 14, i, 0))
				move(row.shade, AWAY)
			else
				-- It lies on whoever is there and is pressed flat; nobody came: it hops away.
				self.touched[i] = nil
				local press = 0.62 + 0.38 * math.clamp(since * 1.4, 0, 1)
				local out = math.max(0, since - Rule.AFTER)
				local hop = math.abs(math.sin(out * 5)) * 16 * math.max(0, 1 - out * 0.6)
				local home = V(see.x - play.x, 0, see.z - play.z).Unit * out * 34
				move(
					row.ball,
					C(spot + home + V(0, WIDE * press + hop, 0)) * CFrame.Angles(0, i, 0),
					V(1 / math.sqrt(press), press, 1 / math.sqrt(press))
				)
				move(row.shade, C(spot + home + V(0, 0.2, 0)))
			end
		end
	end
end

function Juggle:Pose(how: any, see: any, now: number)
	local play = if see.wish == "juggle" and see.mood == "wish" and see.play then see.play[1] else nil
	if play then
		-- He looks after the ball he has thrown.
		how.eyes = V(play.x, self.ground(play.x, play.z) + 20, play.z)
	end
end

function Juggle:Fact(fact: any, mine: boolean?)
	local Stage = self.ctx.Stage
	if fact.what == "up" then
		local at = V(fact.x, self.ground(fact.x, fact.z) + 24, fact.z)
		Stage.Fx:Burst("stars", at, { size = 5 })
		Stage.Sound:Play("bounce", { at = at, pitch = 1.1 })
		if mine then
			Stage.Camera:Shake(0.2)
		end
	elseif fact.what == "splat" then
		local at = V(fact.x, self.ground(fact.x, fact.z), fact.z)
		Stage.Fx:Burst("dust", at, { size = 4, ground = at.Y })
		Stage.Sound:Play("bounce", { at = at, pitch = 0.7 })
	end
end

function Juggle:Destroy()
	local Kit = self.ctx.World.Kit
	for _, row in self.balls do
		Kit:Drop(row.ball.thing)
		Kit:Drop(row.shade.thing)
		row.mark:Destroy()
	end
	for _, one in self.idle do
		Kit:Drop(one.thing)
	end
end

return Juggle
