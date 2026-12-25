--[[
	Kitten: the calico out of the Toy Room, as tall as a church, with her ball of wool. She sits, and her body is a chain of links: it gets as
	long as it has to, so she is a spring from her bottom to her ears. She turns on the spot after whatever runs, stretches beside the
	tower that grows, opens her arms for a hug. Without her wool she lets her head hang and looks left and right. In the air and in her joy she
	gets longer still: from the horizon one sees two ears and a neck that does not end.

		Kitten.Names() -> { recipe }
		Kitten.new(ctx, scale) -> figure
		figure:Pose(foot, how)             as King; how.eyes = a point of the world she looks at, how.wish, how.wool = where her ball is,
		                                   how.paw = { at, lift, share, n }: the paw that is over there (client/Own/Mouse)
		figure:Destroy()
]]

local Joy = require(game:GetService("ReplicatedStorage").Systems.Dusk.Joy)

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local AWAY = C(0, 0, 40000)
local LINKS, LEGS = 8, 2
local LOOKS = { "slit", "big", "shut", "meow" }

local Kitten = {}
Kitten.__index = Kitten

function Kitten.Names(): { string }
	local names = { "dusk/wool" }
	for _, name in { "base", "tail", "head", "link", "patch", "leg", "paw", "slit", "big", "shut", "meow" } do
		table.insert(names, "dusk/kitten_" .. name)
	end
	return names
end

local function move(one: any, cframe: CFrame, size: Vector3?)
	if one.life then
		one.life:Move(cframe)
		if size then
			one.life:Stretch(size)
		end
	else
		one.thing:PivotTo(cframe)
	end
end

function Kitten.new(ctx: any, scale: number): any
	local self = setmetatable(
		{ ctx = ctx, things = {}, scale = scale, links = {}, legs = {}, paws = {}, looks = {}, turn = 0 },
		Kitten
	)
	local function put(name: string, size: number?): any
		local thing = ctx.World.Kit:Put("dusk/" .. name, C(0, -4000, 0), { scale = scale * (size or 1) })
		table.insert(self.things, thing)
		return { thing = thing, life = ctx.World.Life:Add(thing, { far = 4000 }) }
	end
	self.base, self.tail, self.head = put("kitten_base", 0.95), put("kitten_tail", 0.95), put("kitten_head")
	for i = 1, LINKS do
		self.links[i] =
			put(if i % 3 == 2 then "kitten_patch" else "kitten_link", 1.12 - 0.26 * (i - 1) / (LINKS - 1))
	end
	for side = 1, 2 do
		self.legs[side] = {}
		for i = 1, LEGS do
			self.legs[side][i] = put("kitten_leg", 0.92)
		end
		self.paws[side] = put("kitten_paw", 1.12)
	end
	for _, name in LOOKS do
		self.looks[name] = put("kitten_" .. name)
	end
	self.wool = put("wool", 1.35)
	return self
end

local function hermite(p0: Vector3, m0: Vector3, p1: Vector3, m1: Vector3, t: number): (Vector3, Vector3)
	local t2, t3 = t * t, t * t * t
	return p0 * (2 * t3 - 3 * t2 + 1) + m0 * (t3 - 2 * t2 + t) + p1 * (3 * t2 - 2 * t3) + m1 * (t3 - t2),
		p0 * (6 * t2 - 6 * t) + m0 * (3 * t2 - 4 * t + 1) + p1 * (6 * t - 6 * t2) + m1 * (3 * t2 - 2 * t)
end

-- A frame at `spot` whose y goes along `up`, its z as near to `front` as it can be.
local function stand(spot: Vector3, up: Vector3, front: Vector3): CFrame
	local y = up.Unit
	local x = y:Cross(front)
	x = if x.Magnitude < 1e-3 then V(1, 0, 0) else x.Unit
	return CFrame.fromMatrix(spot, x, y, x:Cross(y))
end

function Kitten:_body(foot: CFrame, head: CFrame, left: CFrame, right: CFrame, wide: number, tall: number)
	local s = self.scale
	move(self.base, foot, V(wide, tall, wide))
	move(self.tail, foot, V(wide, tall, wide))
	move(self.head, head)
	local from, to = (foot * C(0, 28 * s * tall, 0)).Position, (head * C(0, -9 * s, -4 * s)).Position
	local long = (to - from).Magnitude
	local m0, m1 = foot.YVector * long, (head.YVector * 0.75 + (to - from).Unit * 0.5) * long
	local chest = foot
	for i, link in self.links do
		local t = (i - 1) / (LINKS - 1)
		local spot, way = hermite(from, m0, to, m1, t)
		local frame = stand(spot, way, foot.ZVector:Lerp(head.ZVector, t))
		move(link, frame, V(wide, math.max(1, long / (74 * s)), wide))
		chest = if i == LINKS - 1 then frame else chest
	end
	for side = 1, 2 do
		local x = if side == 1 then -1 else 1
		local shoulder = chest * C(x * 9.5 * s * wide, -4 * s, 5 * s)
		local wrist = if side == 1 then left else right
		-- Whoever reaches far does it from the side of her chest, not from under her chin.
		local out = math.clamp(((wrist.Position - shoulder.Position).Magnitude / s - 45) / 40, 0, 1)
		shoulder *= C(x * 4.5 * out * s, -13 * out * s, 0)
		local gone = wrist.Position - shoulder.Position
		-- Farther than her legs are long they get long like rubber.
		local far = gone.Magnitude
		local grow = math.max(1, far / (LEGS * 26 * s))
		local step = math.max(0, far - 27 * s * grow) / math.max(1, LEGS - 1)
		local along = CFrame.lookAt(shoulder.Position, shoulder.Position - gone, chest.YVector)
		for i, leg in self.legs[side] do
			move(leg, along * C(0, 0, (i - 1) * step), V(1, 1, grow))
		end
		move(self.paws[side], wrist)
	end
end

function Kitten:Pose(foot: CFrame, how: any)
	local s, now, mood = self.scale, how.now, how.mood
	local dt = math.clamp(now - (self.last or now), 0, 0.1)
	self.last = now
	local happy = mood == "glad" or mood == "joy" or mood == "goes"
	local tall = how.squash
	local wide = 1 / math.sqrt(math.max(0.3, tall))

	-- She turns after what runs, on her bottom; what stands still she only follows with her head.
	local local_ = if how.eyes then foot:PointToObjectSpace(how.eyes) else nil
	local want = 0
	if local_ and how.wish == "race" then
		want = math.atan2(local_.X, local_.Z)
	elseif local_ and how.paw then
		want = 0.45 * math.atan2(local_.X, local_.Z)
	end
	local off = (want - self.turn + math.pi) % (2 * math.pi) - math.pi
	self.turn += off * math.min(1, dt * 3)
	foot *= A(0, self.turn, 0)

	-- From sitting to long: beside the tower she makes herself as long as it is.
	local sway = math.sin(now * 5.6)
	local wobble = if how.wish == "wobble"
		then 0.25 + 0.75 * how.share
		elseif mood == "joy" then 0.6
		elseif happy then 0.4
		else 0
	local long = 52 + 1.2 * math.sin(now * 1.6) + (tall - 1) * 60
	local beat, share = Joy.beat(how.see or {}, now)
	if mood == "joy" then
		-- With every pat she gets longer, and looks who is flying up there.
		local up = math.min(beat + share, 20) * math.min(1, (how.see.till - now) / 3)
		long += math.max(0, up) * 4.5 + 5 * math.sin(share * math.pi)
	elseif (how.way or 0) ~= 0 then
		long += 46 * how.fly
	end
	if how.wish == "tower" then
		long += 14 * how.share + 3 * math.abs(math.sin(now * 2))
	elseif how.wish == "hug" then
		long += 4
	elseif how.bare then
		long -= 5
	end
	local neck = foot * C(12 * wobble * sway * s, long * s, 7 * s) * A(0, 0, -0.24 * wobble * sway)

	-- Her nose: to what she looks at, as far as a neck turns.
	local yaw, pitch = 0.16 * math.sin(now * 0.7), 0.04 * math.sin(now * 1.1)
	if how.bare then
		yaw, pitch = 0.7 * math.sin(now * 1.25), 0.34
	elseif how.eyes then
		local to = neck:PointToObjectSpace(how.eyes)
		local flat = math.sqrt(to.X ^ 2 + to.Z ^ 2)
		if to.Z > 0 then
			yaw = math.clamp(math.atan2(to.X, to.Z), -1, 1)
			pitch = math.clamp(math.atan2(-to.Y, flat), -0.5, 0.62)
		end
	end
	if mood == "joy" then
		pitch = 0.3
	end
	local ease = math.min(1, dt * 7)
	self.yaw = (self.yaw or yaw) + (yaw - (self.yaw or yaw)) * ease
	self.pitch = (self.pitch or pitch) + (pitch - (self.pitch or pitch)) * ease
	local tilt = if how.wish == "race" or how.bare then 0 else 0.1 * math.sin(now * 0.9)
	local head = neck * A(0, self.yaw, 0) * A(self.pitch, 0, tilt)

	-- Paws: they stand before her; they reach up, forward, or pat at what runs past.
	local paws: { CFrame }, patting = {}, false
	for side = 1, 2 do
		local x = if side == 1 then -1 else 1
		local rest = foot * C(x * 8.5 * s, 5.5 * s, 25 * s)
		local goal, much = rest, 0
		if how.wish == "hug" then
			goal, much = foot * C(x * 30 * s, 36 * s, 27 * s) * A(-0.7, x * 0.35, 0), how.open or 0
		elseif how.wish == "race" then
			local pat = math.max(0, math.sin(now * 6 + side * math.pi))
			goal, much = foot * C(x * 9 * s, (12 + 12 * pat) * s, 34 * s) * A(-0.5 + 0.8 * pat, 0, 0), 0.85
		elseif how.bare then
			local lift = math.max(0, math.sin(now * 2.5 + side * math.pi))
			goal, much = rest * C(0, 5 * s * lift, 3 * s * lift), 1
		elseif mood == "joy" then
			-- She pats the meadow like a drum, one paw and then the other.
			local mine = (beat + 1) % 2 == 1 == (side == 2)
			local hit = Joy.hit(how.see, beat + 1)
			local down = foot:PointToObjectSpace(V(hit.x, foot.Position.Y, hit.z))
			local up = if mine then math.sin(math.min(1, share * 1.04) * math.pi) else 0
			goal = foot * C(x * math.abs(down.X), 5.5 * s + 62 * s * up, down.Z) * A(-0.9 * up, x * 0.2, 0)
			patting, much = true, 1
		elseif happy then
			local wave = 0.5 + 0.5 * math.sin(now * 5.6 + side * math.pi)
			goal = foot * C(x * 22 * s, (56 + 12 * wave) * s, 17 * s) * A(-1.35, x * 0.25, 0)
			much = if mood == "goes" then 0.2 else 1
		elseif how.wish == "wobble" then
			goal, much =
				foot * C(x * 27 * s, (20 - 10 * x * sway * wobble) * s, 20 * s) * A(-0.3, x * 0.6, 0), wobble
		end
		paws[side] = rest:Lerp(goal, much)
		if how.paw then
			-- The paw on the side of the mouse; the other holds her upright.
			local there = foot:PointToObjectSpace(how.paw.at)
			if (there.X < 0) == (side == 1) then
				local out = math.atan2(there.X, there.Z)
				local over = foot * C(there.X, there.Y + (6 * s) + how.paw.lift, there.Z)
				goal = over * A(0, out, 0) * A(-0.012 * how.paw.lift, 0, 0) * C(0, 0, -8 * s)
				paws[side] = rest:Lerp(goal, how.paw.share)
				patting = true
			end
		end
	end
	self.was = self.was or paws
	for side = 1, 2 do
		paws[side] = self.was[side]:Lerp(paws[side], math.min(1, dt * (if patting then 40 else 12)))
		-- When she hops they go with her: no paw stays behind.
		if not patting and (paws[side].Position - foot.Position).Magnitude > 90 * s then
			paws[side] = foot * C((if side == 1 then -8.5 else 8.5) * s, 5.5 * s, 25 * s)
		end
	end
	self.was = paws
	self:_body(foot, head, paws[1], paws[2], wide, tall)

	local look = if how.bare
			or how.wish == "race"
			or how.wish == "mouse"
			or how.wish == "cradle"
			or how.wish == "tower"
		then "big"
		elseif happy then "shut"
		else "slit"
	-- A cat that likes you blinks slowly.
	if look == "slit" and now % 5.3 < 0.5 then
		look = "shut"
	end
	for _, name in LOOKS do
		local on = name == look
			or name == "meow" and (mood == "joy" or mood == "glad" or how.bare and now % 3 < 0.8)
		move(self.looks[name], if on then head else AWAY)
	end

	-- Her wool: between her paws; in her joy it goes up and comes down again.
	local wool = AWAY
	if how.wool then
		wool = how.wool
	elseif not how.bare then
		wool = foot * C(0, 0, 41 * s) * A(0, 0.4, 0)
		if mood == "joy" then
			local t = now * 0.9 % 1
			wool = foot * C(0, (long + 28 + 170 * t * (1 - t)) * s, 9 * s) * A(now * 4, 0, 0)
		elseif how.wish == "race" or how.wish == "hug" or how.wish == "mouse" then
			wool = foot * C(31 * s, 0, 25 * s)
		end
	end
	move(self.wool, wool)
end

function Kitten:Destroy()
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
end

return Kitten
