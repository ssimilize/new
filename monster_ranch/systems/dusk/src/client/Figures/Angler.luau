--[[
	Angler: the fish with the lamp. He swims through the evening air as if it were the sea: his tail wags, his fins paddle, the lamp swings behind
	what he does. He is afraid of the dark, holds his whale tight, and trembles as soon as the lamp is out. He blinks, he chatters with his teeth,
	he looks after whoever is near; happy, his mouth is wide open.

		Angler.Names()  Angler.new(ctx, scale) -> figure  figure:Pose(foot, how)  figure:Destroy()      as Figures/King
		how.dark = the lamp is out       how.fly = how high he is in his stroke
]]

local Joy = require(game:GetService("ReplicatedStorage").Systems.Dusk.Joy)

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local AWAY = C(0, -4000, 0)
local HIGH = 17 -- his middle over the ground, in studs of the kit
local LOOKS = { "worry", "glad", "shut" }

local Angler = {}
Angler.__index = Angler

function Angler.Names(): { string }
	return {
		"angler/angler",
		"angler/angler_jaw",
		"angler/angler_worry",
		"angler/angler_glad",
		"angler/angler_shut",
		"angler/angler_fin",
		"angler/angler_tail",
		"angler/lamp",
		"angler/lamp_off",
		"angler/nightcap",
		"angler/whale",
	}
end

function Angler.new(ctx: any, scale: number): any
	local Kit, Life = ctx.World.Kit, ctx.World.Life
	local self = setmetatable({ ctx = ctx, scale = scale, things = {}, looks = {} }, Angler)
	local function put(name: string, big: number?): any
		local thing = Kit:Put("angler/" .. name, AWAY, { scale = scale * (big or 1) })
		table.insert(self.things, thing)
		return { thing = thing, life = Life:Add(thing, { far = 6000 }) }
	end
	self.body, self.jaw = put("angler"), put("angler_jaw")
	for _, name in LOOKS do
		self.looks[name] = put("angler_" .. name)
	end
	self.fins = { put("angler_fin"), put("angler_fin") }
	self.tail, self.cap = put("angler_tail"), put("nightcap")
	self.on, self.off = put("lamp"), put("lamp_off")
	self.whale = put("whale", 1.25)
	self.yaw, self.open, self.swing, self.lag = 0, 0, 0, 0
	return self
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

function Angler:Pose(foot: CFrame, how: any)
	local s, now, mood = self.scale, how.now, how.mood
	local dt = math.clamp(now - (self.last or now), 0, 0.1)
	self.last = now
	local dark = how.dark == true
	local happy = mood == "glad" or mood == "joy" or mood == "goes" and how.way ~= 0
	local swims = (how.way or 0) ~= 0 or mood == "joy"
	local beat = now * (if mood == "joy" then 7 elseif swims then 4.4 else 2)

	-- His middle hangs in the air; it never quite stands still.
	local middle = foot * C(0, (HIGH + 1.1 * math.sin(now * 1.3)) * s, 0)
	if mood == "joy" then
		local n, share = Joy.beat(how.see, now)
		local x, z, up, turn = Joy.swims(how.see, n + share)
		middle = C(x, foot.Position.Y + up + (HIGH + math.sin(now * 2)) * s, z)
			* A(0, turn, 0)
			* A(-0.16 * math.cos((n + share) * math.pi), 0, 0.3 * math.clamp(up / 46, 0, 1))
	elseif swims then
		middle *= A(-0.22 * math.cos(now * 2), 0, 0.05 * math.sin(now * 1.7))
	end

	-- He turns after what he looks at, on the spot.
	local yaw, pitch = 0.1 * math.sin(now * 0.6), 0.03 * math.sin(now * 0.9)
	if how.eyes and not swims then
		local to = middle:PointToObjectSpace(how.eyes)
		if to.Z > 0 then
			yaw = math.clamp(math.atan2(to.X, to.Z), -0.7, 0.7)
			pitch = math.clamp(math.atan2(-to.Y, math.sqrt(to.X ^ 2 + to.Z ^ 2)), -0.2, 0.34)
		end
	end
	if how.bare then
		yaw, pitch = 0.75 * math.sin(now * 1.2), 0.3
	elseif how.wish == "hug" then
		pitch = 0.06
	end
	local ease = 1 - math.exp(-dt * 4)
	local before = self.yaw
	self.yaw += (yaw - self.yaw) * ease
	self.pitch = (self.pitch or 0) + (pitch - (self.pitch or 0)) * ease
	local at = middle * A(0, self.yaw, 0) * A(self.pitch, 0, 0)
	if dark then
		at *= C(0.28 * s * math.sin(now * 46), 0, 0) -- he trembles
	end

	-- The mouth: shut, but his teeth chatter in the dark; he laughs with all of it.
	local open = if mood == "joy"
		then 0.65 + 0.25 * math.sin(now * 5)
		elseif happy then 0.7
		elseif dark then 0.1 + 0.09 * math.abs(math.sin(now * 17))
		elseif how.bare then 0.2 + 0.2 * math.max(0, math.sin(now * 2.6))
		elseif how.wish == "shade" then 0.3 * how.share + 0.06
		else 0.05
	self.open += (open - self.open) * (1 - math.exp(-dt * 14))
	local tall = how.squash or 1
	local wide = 1 / math.sqrt(math.max(0.3, tall))
	local head = at * A(-0.2 * self.open, 0, 0)
	local size = V(wide, tall, wide)
	move(self.body, head, size)
	move(self.jaw, at * C(0, -4 * s * tall, -8 * s * wide) * A(0.52 * self.open, 0, 0), size)

	local look = if happy or how.wish == "shade" or how.wish == "hug" then "glad" else "worry"
	if now % 4.3 < 0.16 or now % 11 < 0.14 or mood == "joy" and now % 5 < 1.4 then
		look = "shut"
	end
	for _, name in LOOKS do
		move(self.looks[name], if name == look then head else AWAY, size)
	end

	-- The lamp comes after what his head does, like something on a spring.
	local pull = (self.yaw - before) / math.max(dt, 1 / 120)
	self.lag += (-pull * 0.35 - self.swing * 26 - self.lag * 3.2) * math.min(dt, 1 / 30)
	self.swing = math.clamp(self.swing + self.lag * math.min(dt, 1 / 30) * 6, -0.5, 0.5)
	local nod = (if swims then 0.12 else 0.05) * math.sin(now * (if swims then 4.4 else 1.7) - 0.8)
	local lamp = head
		* C(0, 13.4 * s * tall, 3 * s)
		* A(nod + (if dark then 0.5 else 0), 0, self.swing + 0.04 * math.sin(now * 1.1))
	move(self.on, if dark then AWAY else lamp)
	move(self.off, if dark then lamp else AWAY)
	move(self.cap, head * C(0, 12.4 * s * tall, -5.6 * s) * A(-0.3, 0, -0.12 + 0.05 * math.sin(now * 2.1)))

	-- Fins: they paddle; they reach out for a hug; dark: he holds them before his mouth.
	for side = 1, 2 do
		local x = if side == 1 then 1 else -1
		local flap = 0.32 * math.sin(beat + (if swims then 0 else x * 0.5))
		local fold = 0
		if dark then
			flap, fold = 0.1, -1.05
		elseif how.wish == "hug" then
			flap, fold = 0.5 + 0.12 * math.sin(now * 2.4), -0.7 * (how.open or 0)
		elseif happy then
			flap = 0.55 + 0.4 * math.sin(now * 8 + x)
		end
		local root = at * C(x * 12.4 * s * wide, -3 * s * tall, 2 * s) * A(0, if x < 0 then math.pi else 0, 0)
		move(self.fins[side], root * A(0, fold, 0) * A(0, 0, -0.3 + flap))
	end
	local wag = (if swims then 0.5 elseif happy then 0.6 else 0.22) * math.sin(beat * 1.2)
	move(self.tail, head * C(0, 1.6 * s * tall, -23.4 * s * wide) * A(0, wag, 0))

	-- His whale is in his arm, unless it is lost.
	move(
		self.whale,
		if how.bare
			then AWAY
			else at * C(12.4 * s, -7.4 * s, 8.6 * s) * A(0.1, -0.55, 0.22 + 0.06 * math.sin(now * 2))
	)
end

function Angler:Destroy()
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
end

return Angler
