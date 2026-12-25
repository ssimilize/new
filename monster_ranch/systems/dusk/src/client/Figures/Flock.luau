--[[
	Flock: five round sheep, two below and three on top, in one coat, and the uppermost wears the hat, the monocle and the moustache. From the horizon
	it is a stout gentleman who wobbles. Every one of them looks where she likes and blinks when she likes; when they hop they come apart like an
	accordion and land one after the other; in their joy the coat flies up and each hops by herself.

		Flock.Names()  Flock.new(ctx, scale) -> figure  figure:Pose(foot, how)  figure:Destroy()      as Figures/King
		how.lift = studs they are thrown (client/Own/Thump)       how.away = one of them is not here (client/Own/Leap)
]]

local Joy = require(game:GetService("ReplicatedStorage").Systems.Dusk.Joy)

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local AWAY = C(0, -4000, 0)
-- wool, scale, x, y, z of her middle, and where she looks when nothing happens
local FLOCK = {
	{ "rose", 0.8, -18, 24, 2, -0.42 },
	{ "sky", 0.8, 18, 24, 2, 0.42 },
	{ "cream", 0.78, 0, 60, 3, 0.12 },
	{ "rose", 0.62, 0, 89, 4, -0.2 },
	{ "cream", 0.56, 0, 114.5, 4, 0 },
}
local LOOKS = { "look", "joy", "shut" }

local Flock = {}
Flock.__index = Flock
Flock.List = FLOCK

function Flock.Names(): { string }
	return {
		"sheep/cream",
		"sheep/rose",
		"sheep/sky",
		"sheep/cream_head",
		"sheep/rose_head",
		"sheep/sky_head",
		"sheep/look",
		"sheep/joy",
		"sheep/shut",
		"sheep/coat",
		"sheep/hat",
		"sheep/monocle",
	}
end

local function putter(self: any): any
	local Kit, Life = self.ctx.World.Kit, self.ctx.World.Life
	return function(name: string, scale: number): any
		local thing = Kit:Put("sheep/" .. name, AWAY, { scale = scale })
		table.insert(self.things, thing)
		return { thing = thing, life = Life:Add(thing, { far = 6000 }) }
	end
end

-- One sheep by herself: also the one that comes running in client/Own/Leap.
function Flock.sheep(put: any, wool: string, scale: number): any
	local one = { body = put(wool, scale), head = put(wool .. "_head", scale), looks = {} }
	for _, name in LOOKS do
		one.looks[name] = put(name, scale)
	end
	return one
end

local function move(one: any, cframe: CFrame, stretch: Vector3?)
	if one.life then
		one.life:Move(cframe)
		if stretch then
			one.life:Stretch(stretch)
		end
	else
		one.thing:PivotTo(cframe)
	end
end

function Flock.pose(one: any, at: CFrame, head: CFrame, look: string, size: Vector3)
	move(one.body, at, size)
	move(one.head, head, size)
	for name, eyes in one.looks do
		move(eyes, if name == look then head else AWAY, size)
	end
end

function Flock.new(ctx: any, scale: number): any
	local self =
		setmetatable({ ctx = ctx, scale = scale, things = {}, sheep = {}, yaw = {}, fell = 0 }, Flock)
	local put = putter(self)
	for i, row in FLOCK do
		self.sheep[i], self.yaw[i] = Flock.sheep(put, row[1], row[2] * scale), row[6]
	end
	self.coat, self.hat = put("coat", scale), put("hat", 0.86 * scale)
	self.glass = put("monocle", FLOCK[5][2] * scale)
	return self
end

function Flock:Pose(foot: CFrame, how: any)
	local s, now, mood = self.scale, how.now, how.mood
	local dt = math.clamp(now - (self.last or now), 0, 0.1)
	self.last = now
	local happy = mood == "glad" or mood == "joy" or mood == "goes"
	local beat, share = Joy.beat(how.see or {}, now)
	local tall = how.squash or 1
	local wide = 1 / math.sqrt(math.max(0.3, tall))
	local fly = (how.fly or 0) + (how.lift or 0) / 70
	-- The heap wobbles, the upper ones more and later.
	local much = if how.wish == "race" or happy then 1.5 elseif how.bare then 1.3 else 1

	local top = foot
	local apart = 0
	for i, row in FLOCK do
		local size = row[2] * s
		local h = row[4] * s
		local lean = (h / (100 * s)) ^ 1.4
		local x = row[3] * s + 5.5 * s * much * lean * math.sin(now * 1.7 - i * 0.55)
		local gap = fly * (i - 2) * 6 * s -- like an accordion
		local at = foot
			* C(x, h * tall + (if i > 2 then math.max(0, gap) else 0) + (how.lift or 0), row[5] * s)
			* A(0, 0, -0.05 * much * lean * math.sin(now * 1.7 - i * 0.55))
		local yaw, pitch = row[6] + 0.22 * math.sin(now * (0.5 + 0.07 * i) + i * 2), 0
		if how.eyes and i ~= 1 + math.floor(now / 3) % 5 then -- one of them always looks elsewhere
			local to = at:PointToObjectSpace(how.eyes)
			if to.Z > 0 then
				yaw = math.clamp(math.atan2(to.X, to.Z), -0.6, 0.6)
				pitch = math.clamp(math.atan2(-to.Y, math.sqrt(to.X ^ 2 + to.Z ^ 2)), -0.3, 0.38)
			end
		end
		if how.bare then
			yaw, pitch = 0.6 * math.sin(now * 1.4 + i * 1.3), 0.25
		end
		self.yaw[i] += (yaw - self.yaw[i]) * (1 - math.exp(-dt * 5))
		self["p" .. i] = (self["p" .. i] or 0) + (pitch - (self["p" .. i] or 0)) * (1 - math.exp(-dt * 5))
		local stretch = V(wide, tall, wide)
		local out = 0
		if mood == "joy" then
			local px, pz, far, hop = Joy.flock(how.see, i, beat + share)
			local up = 4 * hop * (1 - hop) * 34 * (0.35 + 0.65 * far)
			local flat = math.max(0, 1 - math.min(hop, 1 - hop) * 14) * 0.24 * far -- pressed when she comes down
			local ground = 32 * size * (1 - flat)
			local mine = C(px, foot.Position.Y + ground + up, pz)
				* foot.Rotation
				* A(0, 0.7 * math.sin(now * 1.3 + i), 0)
				* A(0, 0, 0.16 * math.sin(now * 5 + i * 2))
			at = at:Lerp(mine, far)
			stretch = V(1 + flat * 0.6, 1 - flat, 1 + flat * 0.6)
			out = far
			apart = math.max(apart, far)
		end
		local head = at * A(self["p" .. i], self.yaw[i], 0)
		local look = if happy or how.wish == "thump" and (how.lift or 0) > 4
			then "joy"
			elseif (now + i * 1.37) % (3.6 + i * 0.4) < 0.17 then "shut"
			else "look"
		if out > 0.3 and (now + i) % 3 < 0.5 then
			look = "shut"
		end
		Flock.pose(self.sheep[i], at, head, look, stretch)
		if i == 5 then
			top = head
			move(self.glass, if out < 0.02 then head else AWAY, stretch)
		end
	end

	-- The coat stands round them; thrown up it flaps; when they fall apart it sails up and waits over the meadow.
	local sway = 0.022 * much * math.sin(now * 1.7 - 1.6)
	local flap = math.clamp((how.lift or 0) / 60 + fly * 0.25, 0, 0.6)
	local coat = foot * C(0, 6 * s * flap + (how.lift or 0) * 1.04, 0) * A(0, 0, -sway)
	local wideness = 1 + 0.16 * flap + 0.03 * math.sin(now * 13) * flap
	if apart > 0 then
		coat = coat
			* C(0, 74 * apart + 6 * math.sin(now * 1.9) * apart, 0)
			* A(0, 0.5 * math.sin(now * 0.8) * apart, 0.22 * math.sin(now * 1.6) * apart)
		wideness = 1 + 0.12 * apart * (1 + 0.5 * math.sin(now * 7))
	end
	move(self.coat, coat, V(wide * wideness, tall * (1 - 0.1 * apart), wide * wideness))
	-- The hat jumps higher than whoever wears it.
	local jump = fly * 12 + (if mood == "joy" then 10 * math.abs(math.sin(now * 5)) * apart else 0)
	move(
		self.hat,
		top * C(-1 * s, (31 * FLOCK[5][2] + jump) * s, 5 * s) * A(-0.12, 0, 0.1 + 0.06 * math.sin(now * 2.3)),
		V(1, 1, 1)
	)
end

function Flock:Destroy()
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
end

return Flock
