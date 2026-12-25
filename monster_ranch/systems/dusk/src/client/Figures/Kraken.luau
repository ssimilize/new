--[[
	Kraken: low and as wide as a village, and eight arms that never lie still. Two of them wave over his head: that is what one sees from the horizon.
	He walks on the others, one after the other; he pats with them, juggles, turns one round over the grass like a skipping rope and holds the
	rest up meanwhile; in his joy a wave runs round, arm by arm.

		Kraken.Names()  Kraken.new(ctx, scale) -> figure  figure:Pose(foot, how)  figure:Destroy()      as Figures/King
		how.rope = angle of the arm that is the rope, from his front to his left       how.throws = { [arm] = 0..1 }: it swings up a ball
		Kraken.Hand(foot, scale, i) -> Vector3     where the ball lies that arm i has (client/Own/Juggle)
]]

local Joy = require(game:GetService("ReplicatedStorage").Systems.Dusk.Joy)

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local AWAY = C(0, -4000, 0)
local ARMS, LINKS, STEPS = 8, 13, 18
local THICK, THIN = 1.24, 0.44 -- the first and the last piece of an arm

local Kraken = {}
Kraken.__index = Kraken

-- How an arm goes: so far from him and so high, five times. It lies in the grass, its end curled up; it waves; it lies out like a rope.
local LIES = { { 20, 3 }, { 46, 10 }, { 74, 4 }, { 102, 3 }, { 122, 13 } }
local WAVES = { { 20, 5 }, { 47, 14 }, { 66, 44 }, { 68, 78 }, { 56, 104 } }
local ROPE = { { 20, 5 }, { 62, 6 }, { 98, 4 }, { 134, 3.4 }, { 160, 3.4 } }

local sizes, total = {}, 0
for k = 1, LINKS do
	sizes[k] = THICK + (THIN - THICK) * (k - 1) / (LINKS - 1)
	total += sizes[k]
end

function Kraken.Names(): { string }
	return {
		"kraken/head",
		"kraken/sleepy",
		"kraken/big",
		"kraken/happy",
		"kraken/smile",
		"kraken/open",
		"kraken/hat",
		"kraken/link",
		"kraken/tip",
	}
end

function Kraken.new(ctx: any, scale: number): any
	local Kit, Life = ctx.World.Kit, ctx.World.Life
	local self = setmetatable(
		{ ctx = ctx, scale = scale, things = {}, arms = {}, looks = {}, mouths = {}, up = {} },
		Kraken
	)
	local function put(name: string, big: number?): any
		local thing = Kit:Put("kraken/" .. name, AWAY, { scale = scale * (big or 1) })
		table.insert(self.things, thing)
		return { thing = thing, life = Life:Add(thing, { far = 6000 }) }
	end
	self.head, self.hat = put("head"), put("hat")
	for _, name in { "sleepy", "big", "happy" } do
		self.looks[name] = put(name)
	end
	for _, name in { "smile", "open" } do
		self.mouths[name] = put(name)
	end
	for i = 1, ARMS do
		local arm = {}
		for k = 1, LINKS do
			arm[k] = put(if k == LINKS then "tip" else "link", sizes[k])
		end
		self.arms[i], self.up[i] = arm, 0
	end
	self.yaw = 0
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

local function curve(p: { Vector3 }, t: number): Vector3
	local n = #p
	local x = t * (n - 1)
	local i = math.clamp(math.floor(x) + 1, 1, n - 1)
	local u = x - (i - 1)
	local b, c = p[i], p[i + 1]
	local a = if i > 1 then p[i - 1] else b * 2 - c
	local d = if i + 2 <= n then p[i + 2] else c * 2 - b
	local m, k = (c - a) * 0.5, (d - b) * 0.5
	local u2, u3 = u * u, u * u * u
	return b * (2 * u3 - 3 * u2 + 1) + m * (u3 - 2 * u2 + u) + c * (3 * u2 - 2 * u3) + k * (u3 - u2)
end

-- The pieces of an arm along its curve; one that reaches far grows long like rubber. Its suckers look at `inner`.
local spots, far = {}, {}
local function lay(s: number, arm: { any }, points: { Vector3 }, inner: Vector3)
	spots[1], far[1] = points[1], 0
	for i = 1, STEPS do
		spots[i + 1] = curve(points, i / STEPS)
		far[i + 1] = far[i] + (spots[i + 1] - spots[i]).Magnitude
	end
	local grow = far[STEPS + 1] / (total * 9 * s)
	local at, i = 0, 1
	for k, one in arm do
		while i < STEPS and far[i + 1] < at do
			i += 1
		end
		local u = (at - far[i]) / math.max(1e-6, far[i + 1] - far[i])
		local spot = spots[i]:Lerp(spots[i + 1], u)
		local y = (spots[i + 1] - spots[i]).Unit
		if i < STEPS and u > 0.5 then
			y = y:Lerp((spots[i + 2] - spots[i + 1]).Unit, u - 0.5).Unit
		end
		local x = y:Cross(inner - spot)
		x = if x.Magnitude < 1e-3 then V(1, 0, 0) else x.Unit
		move(
			one,
			CFrame.fromMatrix(spot, x, y, x:Cross(y)),
			V(1, if k == LINKS then 1 else math.max(0.8, grow), 1)
		)
		at += sizes[k] * 9 * s * grow
	end
end

-- Over the arm i when it is up: there he has his balls.
function Kraken.Hand(foot: CFrame, s: number, i: number): Vector3
	local a = Joy.ARMS[i]
	return (foot * C(math.sin(a) * 58 * s, 118 * s, math.cos(a) * 58 * s)).Position
end

function Kraken:Pose(foot: CFrame, how: any)
	local s, now, mood = self.scale, how.now, how.mood
	local dt = math.clamp(now - (self.last or now), 0, 0.1)
	self.last = now
	local walks = (how.way or 0) ~= 0
	local happy = mood == "glad" or mood == "joy" or mood == "goes"
	local beat, share = Joy.beat(how.see or {}, now)

	-- He turns a little after what he looks at; the arms stay where they are.
	local want = 0
	if how.rope then
		want = math.clamp((how.rope + math.pi) % (2 * math.pi) - math.pi, -0.8, 0.8)
	elseif how.eyes and not walks then
		local to = foot:PointToObjectSpace(how.eyes)
		want = if to.Z > 0 then math.clamp(math.atan2(to.X, to.Z), -0.6, 0.6) else 0
	elseif how.bare then
		want = 0.7 * math.sin(now * 1.2)
	end
	self.yaw += (want - self.yaw) * (1 - math.exp(-dt * 4))

	local tall = how.squash or 1
	local sway = math.sin(now * 5.6)
	local wobble = if how.wish == "wobble" then 0.25 + 0.75 * how.share elseif mood == "joy" then 0.7 else 0
	if how.wish == "wobble" or mood == "joy" then
		tall *= 1 + 0.06 * wobble * math.sin(now * 11.2)
	end
	local high = 7 + 1.4 * math.sin(now * 1.4) + (if walks then 5 * math.abs(math.sin(now * 2.6)) else 0)
	if mood == "joy" then
		high += 9 * math.sin(share * math.pi)
	end
	local body = foot
		* C(6 * sway * wobble * s, high * s, 0)
		* A(0, self.yaw, 0)
		* A(
			if walks then 0.05 * math.sin(now * 5.2) else 0,
			0,
			-0.13 * wobble * sway + 0.02 * math.sin(now * 1.1)
		)
	local wide = 1 / math.sqrt(math.max(0.3, tall))
	local size = V(wide, tall, wide)
	move(self.head, body, size)

	local look = if happy or how.wish == "hug" and how.open == 1 and now % 5 < 2 then "happy" else "big"
	if look == "big" and (now % 4.7 < 0.18 or now % 13 < 0.16) then
		look = "sleepy"
	end
	for name, one in self.looks do
		move(one, if name == look then body else AWAY, size)
	end
	local mouth = if happy
			or how.wish == "juggle"
			or how.wish == "skip" and now % 6 < 3
		then "open"
		else "smile"
	for name, one in self.mouths do
		move(one, if name == mouth then body else AWAY, size)
	end
	-- Aslant on his mantle, like a gentleman; it hops when he does.
	local jump = if mood == "joy" then 5 * math.max(0, math.sin(share * math.pi * 2)) else 0
	move(self.hat, body * C(-3 * s, (60.6 * tall + jump) * s, -8 * s) * A(0.16, 0, 0.3), V(1, 1, 1))

	for i, arm in self.arms do
		local a = Joy.ARMS[i]
		local front = math.abs(a) < 1.4
		local up, reach, lift = 0, 1, 0
		if how.rope then
			-- One lies out in the grass, the other seven are held high; what is above the rope bends away from it.
			up = 1
		elseif how.wish == "juggle" then
			up = if i == 3 or i == 6 or i == 4 then 1 else 0.12
		elseif how.wish == "hug" then
			up = if front then 0.42 * (how.open or 0) else 0
			reach = if front then 1.15 else 1
		elseif mood == "joy" then
			-- Arm by arm round him: up, and down on the beat.
			local mine = (i - 1 - beat - share) % ARMS -- so many beats until it is my turn
			up = if mine < 1.6 then math.sin(math.min(1, mine / 1.6) * math.pi) ^ 0.7 else 0
			reach = 1.08
		elseif i == 3 or i == 6 then
			up = if mood == "stands" or walks
				then 0.9
				elseif happy then 1
				else 0.5 + 0.2 * math.sin(now * 0.8 + i)
		elseif happy then
			up = 0.35 + 0.35 * math.sin(now * 5 + i * 2)
		elseif how.wish == "wobble" then
			up = 0.12 + 0.12 * wobble * math.sin(now * 5.6 + i * math.pi / 2)
		end
		if walks and i ~= 3 and i ~= 6 then
			lift = math.max(0, math.sin(now * 5.2 + (i % 2) * math.pi + i * 0.4))
			reach = 0.86 + 0.16 * math.cos(now * 5.2 + (i % 2) * math.pi + i * 0.4)
		end
		self.up[i] += (up - self.up[i]) * (1 - math.exp(-dt * (if mood == "joy" then 24 else 7)))
		up = self.up[i]
		local points = table.create(5)
		-- A wave that runs through the arm, larger towards its end.
		for k = 1, 5 do
			local wave = math.sin(now * (2.2 + 1.6 * up) - k * 1.05 + i * 1.9)
			local r = (LIES[k][1] * (1 - up) + WAVES[k][1] * up) * (if k > 1 then reach else 1)
			local h = LIES[k][2] * (1 - up) + WAVES[k][2] * up + lift * (if k > 1 then 9 + 2 * k else 0)
			local side = wave * (k - 1) * (1.6 + 3 * up)
			if how.wish == "hug" and front then
				side += (if a > 0 then 1 else -1) * k * 6 * up
			end
			if k == 5 then
				h += 5 * math.max(0, wave) * (1 - up)
			end
			points[k] = (foot * A(0, a, 0) * C(side * s, h * s * (if k == 1 then 1 else tall), r * s)).Position
		end
		-- Suckers: down when it lies, to the front when it waves.
		local under = (foot * A(0, a, 0) * C(0, -50 * s, 70 * s)).Position
		local ahead = (foot * C(0, 60 * s, 260 * s)).Position
		if how.rope and i == 1 then
			for k = 1, 5 do
				points[k] = (foot * A(0, how.rope, 0) * C(0, ROPE[k][2] * s, ROPE[k][1] * s)).Position
			end
			under = (foot * A(0, how.rope + 1.5, 0) * C(0, 4 * s, 100 * s)).Position
			ahead = under
		end
		lay(s, arm, points, under:Lerp(ahead, up))
	end
end

function Kraken:Destroy()
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
end

return Kraken
