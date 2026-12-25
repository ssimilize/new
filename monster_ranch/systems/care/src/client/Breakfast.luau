--[[
	Breakfast, client: the pan and all that goes into it, the turn of the pancake, the face behind it. What happens is shared/Breakfast.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local B = require(ReplicatedStorage.Systems.Care.Breakfast)
local Site = require(ReplicatedStorage.Systems.Care.Site)

local Breakfast = {}
Breakfast.__index = Breakfast

local sin, cos, pi, clamp, max, min, exp =
	math.sin, math.cos, math.pi, math.clamp, math.max, math.min, math.exp
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local CREAM = Color3.fromRGB(255, 241, 205)
local FACES = { "care/pancake_smile", "care/pancake_paw" }

function Breakfast.new(scene: any): any
	local self = setmetatable(
		{ s = scene, ctx = scene.ctx, time = 0, tilt = 0, tip = 0, wide = 0, bump = 0, dip = 0 },
		Breakfast
	) :: any
	for _, name in
		{
			"pan",
			"mushroom",
			"pancake_smile",
			"pancake_paw",
			"dough",
			"stack",
			"egg",
			"yolk",
			"sack",
			"berry",
			"bush",
			"mouth",
			"tongue",
		}
	do
		scene:Name("care/" .. name)
	end
	return self
end

function Breakfast:Build()
	local s = self.s
	self.pan = s:Put("care/pan")
	for i = 0, 7 do
		local a = pi + (i - 3.5) * 0.68
		local x, z = sin(a) * 33, cos(a) * 33
		s:Put("care/mushroom")
			:At(s:At(x, s:Floor(x, z) * 0.5 - 0.2, z) * ANG(0, i * 1.3, 0), 1.2 + (i % 3) * 0.12)
	end
	self.bushes = {}
	for i, p in B.BUSHES do
		local bush = s:Put("care/bush")
		table.insert(
			self.bushes,
			{ thing = bush, at = s:At(p[1], s:Floor(p[1], p[2]) - 0.4, p[2]) * ANG(0, i * 1.7, 0), shake = 0 }
		)
	end
	self.sack, self.press, self.sink = s:Put("care/sack"), 0, 0
	self.egg, self.roll = s:Put("care/egg"), CFrame.identity
	self.dough = s:Put("care/dough")
	self.steam = {}
	for n, what in { "care/berry", "care/egg", "care/sack" } do
		self.steam[n] = { thing = s:Put(what, false), scale = ({ 2.2, 0.62, 0.42 })[n], on = 0 }
	end
	self.carried = {}
end

local function towards(was: number, want: number, dt: number, fast: number): number
	return was + (want - was) * (1 - exp(-dt * fast))
end

-- Over the pan, under everything that happens in it: it tips when houses come down on the handle.
function Breakfast:_in(x: number, y: number, z: number): CFrame
	return self.frame * CF(x, y, z)
end

function Breakfast:_puff(what: string, at: Vector3, size: number, colour: any?)
	self.ctx.Stage.Fx:Burst(what, at, { size = size, colour = colour, ground = self.s.site.y })
end

function Breakfast:_mine(): boolean
	local me = self.s:Me()
	local x, z = Site.into(self.s.site, me.X, me.Z)
	return x * x + z * z < (B.RING + 40) ^ 2
end

function Breakfast:Fact(fact: any)
	local s, Stage = self.s, self.ctx.Stage
	local what = fact.what
	local mine = Players.LocalPlayer ~= nil and fact.user == Players.LocalPlayer.UserId
	local from: any = fact.user and s:Who(fact.user)
	from = if from
		then from.Position
		elseif fact.x then s:At(fact.x, 3, fact.z).Position
		else s:At(0, 9, 0).Position
	local pan = s:At(0, 9, 0).Position
	if what == "pick" then
		self.bushes[fact.n].shake = 1
		self:_puff("petals", self.bushes[fact.n].at.Position + V3(0, 8, 0), 1.4)
		Stage.Sound:Play("pick", { at = from })
		if mine then
			Stage.Buzz("light")
		end
	elseif what == "bush" then
		self.bushes[fact.n].shake = 2
		Stage.Sound:Play("rustle", { at = from, pitch = 0.8 })
	elseif what == "squash" then
		self:_puff("splat", from + V3(0, 6, 0), 3, Color3.fromRGB(242, 65, 122))
		Stage.Sound:Play("splat", { at = from })
	elseif what == "berry" then
		s:Throw("care/berry", from + V3(0, 3, 0), pan, 0.7, {
			high = 14,
			turns = 2,
			scale = 1.2,
			done = function(at)
				self.bump = 1
				self:_puff("splash", at, 1.6, Color3.fromRGB(255, 120, 160))
				Stage.Sound:Play("plink", { at = at, pitch = 0.9 + 0.06 * fact.n })
			end,
		})
	elseif what == "heavy" then
		Stage.Sound:Play("effort", { at = from })
	elseif what == "scare" then
		self:_puff("dust", from, 3)
		Stage.Sound:Play("squeak", { at = from })
	elseif what == "push" then
		Stage.Sound:Play("bump", { at = from, volume = 0.5 })
	elseif what == "egg" then
		s:Throw("care/egg", s:At(fact.x, 9, fact.z).Position, pan, 0.75, {
			high = 16,
			turns = 1,
			done = function(at)
				self.bump = 2
				self:_puff("shatter", at, 3, Color3.fromRGB(255, 244, 224))
				Stage.Sound:Play("crack", { at = at })
				self.yolk = self.yolk or s:Put("care/yolk")
				self.yolked = self.time
			end,
		})
	elseif what == "flour" then
		self.press = 1
		local sack = s:At(B.SACK.x, B.SACK.high, B.SACK.z).Position
		self:_puff("poof", sack, 7, CREAM)
		self:_puff("snow", pan + V3(0, 14, 0), 4, CREAM)
		Stage.Sound:Play("poof", { at = sack, pitch = 0.7 })
		Stage.Camera:Shake(0.3, sack)
		self.bump = 1.5
	elseif what == "boing" then
		self.press = 0.3
		Stage.Sound:Play("bounce", { at = from })
		if mine then
			self.ctx:Get("Mount"):Fling(60, 0, 0)
		end
	elseif what == "mixed" then
		self.sniff = self.time
		Stage.Sound:Play("sniff", { at = s:Head().Position, volume = 1 })
	elseif what == "pour" then
		for n = 1, min(fact.n, 5) do
			s:Throw(
				"care/berry",
				from + V3(0, 6 + n * 2, 0),
				pan + V3(sin(n * 2) * 9, 0, cos(n * 2) * 9),
				0.45 + n * 0.07,
				{ high = 18, scale = 0.7 }
			)
		end
		self:_puff("sparkle", from + V3(0, 8, 0), 3)
		self.bump = 1 + fact.n * 0.3
		Stage.Sound:Play("pour", { at = pan, pitch = 1.2 - fact.n * 0.06 })
	elseif what == "rise" then
		self:_puff("poof", pan, 9, CREAM)
		Stage.Sound:Play("sizzle", { at = pan })
	elseif what == "good" then
		self.tip = 1
		self.hop = self.time
		self.good = fact.n
		Stage.Sound:Play("ratchet", { at = pan, pitch = 0.8 + 0.25 * fact.n })
		Stage.Camera:Shake(0.25, pan)
		self:_puff("crumbs", pan, 3)
	elseif what == "off" or what == "small" then
		self.tip = if what == "off" then 0.4 else 0.12
		Stage.Sound:Play("clunk", { at = from })
	elseif what == "flop" then
		self.tip = 1
		Stage.Sound:Play("slide", { at = pan })
	elseif what == "fly" then
		self.tip = 1.6
		Stage.Sound:Play("launch", { at = pan })
		Stage.Camera:Shake(0.5, pan)
		self:_puff("poof", pan, 8, CREAM)
	elseif what == "more" then
		Stage.Sound:Play("asks", { at = s:Head().Position, volume = 1 })
	elseif what == "done" then
		Stage.Sound:Play("purr", { at = s:Head().Position, volume = 1 })
	end
end

-- Where the pancake is and how it lies. The share of its flight is slow above: everybody looks up.
function Breakfast:_flight(share: number): (CFrame, number)
	local slow = share + 0.11 * sin(2 * pi * share) -- quick, slow, quick
	local high = 4 * 104 * slow * (1 - slow)
	local z = 46 * sin(pi * slow)
	-- half a turn, that dwells with its lower side towards who stands there; a whole one more on the way up
	local turn = 180 * slow + 26 * sin(2 * pi * slow)
	return self.s:At(6 * sin(pi * slow), 8 + high, z) * ANG(math.rad(-turn), 0, 0.12 * sin(slow * 9)), high
end

function Breakfast:_cake(play: any, now: number, dt: number)
	local s, step, since = self.s, play.step, now - play.at
	local face = FACES[(play.round - 1) % #FACES + 1]
	local there = step == "turn" or step == "flop" or step == "fly" or step == "eat" and since < 2.4
	if not there then
		if self.cake then
			s:Drop(self.cake)
			self.cake = nil
		end
		return
	end
	if not self.cake then
		self.cake = s:Put(face)
	end
	local cake, flat = self.cake, V3(1, 1, 1)
	if step == "turn" then
		local up, hop = 0, self.hop and self.time - self.hop or 9
		if hop < 1 then
			up = 4 * (5 + 7 * (self.good or 1)) * hop * (1 - hop)
		end
		local soft = 0.08 * sin(self.time * 14) * exp(-max(hop - 1, 0) * 4)
		cake:At(
			self:_in(0, 7.4 + up, 0) * ANG(0.1 * sin(hop * 9) * (if hop < 1 then 1 else 0), 0, 0),
			1,
			V3(1 - soft, 1 + soft * 3, 1 - soft)
		)
	elseif step == "flop" then
		local t = clamp(since / 1.1, 0, 1)
		local back = clamp((since - B.FLOP + 0.9) / 0.9, 0, 1)
		local goal: CFrame
		local who = play.on and s:Who(play.on)
		if who then
			local _, tall = s:Who(play.on)
			goal = who * CF(0, max(tall * 0.62, 1.4), 0) * ANG(0.12 * sin(self.time * 5), 0, 0.1)
			flat = V3(0.8, 1.2, 0.8)
		else
			goal = s:Mouth(0, 15, 2.6) * ANG(pi / 2 + 0.16, 0, 0) -- over its nose
			flat = V3(0.86, 1, 0.86)
		end
		local pan = self:_in(0, 7.4, 0)
		local share = t * (1 - back)
		local at = pan:Lerp(goal, share) + V3(0, 4 * (if back > 0 then 26 else 44) * share * (1 - share), 0)
		cake:At(at, 1, V3(1, 1, 1):Lerp(flat, share))
		if t >= 1 and not self.flopped then
			self.flopped = true
			self:_puff("splat", goal.Position, 6, CREAM)
			self.ctx.Stage.Sound:Play("splat", { at = goal.Position })
		end
	elseif step == "fly" then
		local at = self:_flight(clamp(since / (B.FLY - 0.7), 0, 1))
		local wave = 0.05 * sin(self.time * 7)
		cake:At(at, 1, V3(1 + wave, 1, 1 - wave))
		if since > B.FLY - 0.7 and not self.landed then
			self.landed = true
			self.tip = 0.8
			local pan = self:_in(0, 9, 0).Position
			self:_puff("poof", pan, 10, CREAM)
			self:_puff("confetti", pan + V3(0, 20, 0), 6)
			self.ctx.Stage.Sound:Play("plush", { at = pan })
			self.ctx.Stage.Sound:Play("cheer", { at = pan })
			self.ctx.Stage.Camera:Shake(0.5, pan)
		end
	else -- in one bite
		local t = clamp((since - 1) / 1.1, 0, 1)
		local goal = s:Mouth(0, -6, -4)
		local at = (self:_in(0, 7.4, 0) * ANG(pi, 0, 0)):Lerp(goal * ANG(0.4, 0, 0), t)
			+ V3(0, 4 * 30 * t * (1 - t), 0)
		cake:At(at, 1 - 0.72 * clamp((t - 0.55) / 0.45, 0, 1))
		if t >= 1 then
			s:Drop(cake)
			self.cake = nil
			if not self.bitten then
				self.bitten = self.time
				self:_puff("crumbs", s:Mouth(0, -4, 6).Position, 9)
				self.ctx.Stage.Sound:Play("gulp", { at = goal.Position, volume = 1 })
				self.ctx.Stage.Camera:Shake(0.4, goal.Position)
			end
		end
	end
end

function Breakfast:_film(play: any, now: number)
	local s = self.s
	if play.step == "fly" and not self.filmed and self:_mine() and not self.ctx:Get("Mount"):Busy() then
		self.filmed = true
		local since = play.at
		s:Film("Care", function()
			local share = clamp((self.ctx:Now() - since) / (B.FLY - 0.7), 0, 1)
			local cake, high = self:_flight(share)
			-- from low behind the handle: all of them, the cake over their heads, its face behind
			local eye = s:At(30 - 10 * share, 9 + 8 * share, 142).Position
			local face = s:Mouth(0, 12).Position
			local aim = face:Lerp(cake.Position, 0.28 + 0.3 * min(high / 104, 1))
			return self.ctx.Stage.Camera.look(eye, aim), 66, aim
		end)
	elseif play.step ~= "fly" and self.filmed then
		if play.step == "eat" and now - play.at < 3 then
			return -- the bite as well
		end
		self.filmed = nil
		s:Cut()
	end
end

function Breakfast:_mouth(play: any, now: number)
	local s, since = self.s, now - play.at
	local open = play.step == "eat" and since > 0.5 and since < 2.25
	local licks = play.step == "eat" and since > 3 and since < 6.2
		or play.step == "turn"
		or play.step == "mix" and self.time % 13 < 2.2
	if open and not self.mouth then
		self.mouth = s:Put("care/mouth", false)
	elseif not open and self.mouth then
		s:Drop(self.mouth)
		self.mouth = nil
	end
	if self.mouth then
		local wide = min((since - 0.5) / 0.3, 1)
			* (if since > 2.05 then max(0.1, 1 - (since - 2.05) * 5) else 1)
		self.mouth:At(s:Mouth(0, 3, 0.4), 1.75, V3(1, max(wide, 0.05), 1))
	end
	if licks and not self.lick then
		self.lick = s:Put("care/tongue", false)
		self.licked = self.time
	elseif not licks and self.lick then
		s:Drop(self.lick)
		self.lick = nil
	end
	if self.lick then
		local t = self.time - self.licked
		local big = play.step == "eat"
		local a = sin(t * (if big then 4.6 else 3)) * 0.9
		local out = 0.55 + 0.45 * math.abs(sin(t * (if big then 4.6 else 3) / 2))
		self.lick:At(
			s:Mouth(-sin(a) * 2, -1.6, -1.5) * ANG(0.15, a, 0),
			if big then 1.5 else 0.85,
			V3(1, 1, out)
		)
		if big and not self.kissed and t > 1.2 and self:_mine() then
			self.kissed = true
			local me = s:Me()
			self:_puff("splash", me + V3(0, 3, 0), 3)
			self:_puff("hearts", me + V3(0, 5, 0), 2)
			self.ctx.Stage.Sound:Play("squeak", { at = me })
		end
	end
end

-- A drum in the pan: a ring runs together on the paw of the handle and is there when the beat is.
function Breakfast:_drum(play: any, now: number)
	if play.step ~= "turn" then
		self.drummed = nil
		return
	end
	local n, share = B.beat(play, now)
	if n ~= self.drummed then
		if self.drummed and n >= -1 then
			local at = self:_in(0, 7, 66).Position
			self.dip = 1
			self.ctx.Stage.Sound:Play("thud", { at = at, volume = 1, pitch = if n >= 0 then 0.8 else 1.2 })
			self.ctx.Stage.Fx:Wave(at + V3(0, 0.6, 0), { size = 5, colour = Color3.fromRGB(255, 210, 80) })
		end
		self.drummed = n
	end
	if self.ctx.Stage.Sound and share > 0.66 and self.warned ~= n and n >= -1 then
		self.warned = n
		self.ctx.Stage.Sound:Play("tick", { at = self:_in(0, 7, 66).Position })
	end
end

function Breakfast:_steam(play: any, dt: number)
	local berries, flour = B.wants(play)
	local wants = { play.berries < berries, not play.egg.out, play.flour < flour }
	local n, all = 0, 0
	for i = 1, 3 do
		all += if wants[i] and play.step == "mix" then 1 else 0
	end
	for i, one in self.steam do
		local on = wants[i] and play.step == "mix"
		one.on = towards(one.on, if on then 1 else 0, dt, 5)
		if one.on > 0.02 then
			n += if on then 1 else 0
			local x = (n - (all + 1) / 2) * 17
			one.x = towards(one.x or x, x, dt, 4)
			local k = one.scale * one.on * (1 + 0.06 * sin(self.time * 3 + i))
			one.thing:At(
				self.s:At(one.x, 30 + 1.6 * sin(self.time * 1.7 + i * 2), 0)
					* ANG(0, 0.3 * sin(self.time + i), 0),
				k
			)
			one.thing:Show(true)
		else
			one.thing:Show(false)
		end
	end
	self.smoke = (self.smoke or 0) - dt
	if self.smoke < 0 then
		self.smoke = 0.55
		self:_puff(
			"smoke",
			self:_in(sin(self.time * 9) * 16, 10, cos(self.time * 7) * 16).Position,
			3.4,
			Color3.fromRGB(255, 250, 240)
		)
	end
end

function Breakfast:_hot(play: any)
	local me, size = self.s:Me()
	local x, z = Site.into(self.s.site, me.X, me.Z)
	local r = math.sqrt(x * x + z * z)
	if
		r < B.RIM - 1
		and me.Y < self.s.site.y + B.DEEP + 3
		and play.step ~= "done"
		and self.time - (self.ouch or -9) > 1.2
	then
		self.ouch = self.time
		local out = 26 / max(r, 1)
		local wx, wz = Site.out(self.s.site, x + x * out + 1, z + z * out + 8)
		self.ctx:Get("Mount"):Fling(50 + 14 * size, (wx - me.X) * 1.1, (wz - me.Z) * 1.1)
		self.ctx.Stage.Sound:Play("sizzle", { at = me })
		self:_puff("smoke", me, 2)
	end
end

function Breakfast:Step(dt: number, now: number, see: any)
	local s, play = self.s, see.play
	self.time += dt
	local step = play.step
	if step ~= self.was then
		self.was, self.flopped, self.landed, self.bitten, self.kissed = step, nil, nil, nil, nil
	end
	-- the pan
	self.tip = max(0, self.tip - dt * 2.4)
	self.dip = max(0, self.dip - dt * 4)
	self.bump = max(0, self.bump - dt * 3)
	self.tilt = 0.17 * sin(min(self.tip, 1) * pi) * max(1, self.tip) + 0.018 * self.dip
	self.frame = s:At(0, 0, 32) * ANG(self.tilt, 0, 0) * CF(0, 0, -32)
	self.pan:At(self.frame)
	-- bushes, sack, egg
	for _, bush in self.bushes do
		bush.shake = max(0, bush.shake - dt * 2)
		bush.thing:At(
			bush.at * ANG(0, 0, 0.12 * sin(self.time * 26) * bush.shake),
			1,
			V3(1, 1 - 0.1 * bush.shake, 1)
		)
	end
	self.press = max(0, self.press - dt * 2.2)
	local _, flour, wants = B.wants(play)
	self.sink = towards(self.sink, min(play.flour / flour, 1) * 0.55, dt, 6)
	local here = step == "mix"
	self.sack:Show(here or self.sink < 0.5)
	local flat = 1 - self.sink - 0.3 * sin(self.press * pi)
	self.sack:At(
		s:At(B.SACK.x, s:Floor(B.SACK.x, B.SACK.z), B.SACK.z) * ANG(0, -0.5, 0),
		1,
		V3(1 + (1 - flat) * 0.25, max(flat, 0.2), 1 + (1 - flat) * 0.25)
	)
	if play.egg.out then
		self.egg:Show(false)
	else
		local x, z = B.egg(play, now)
		local lx, lz = self.eggX or x, self.eggZ or z
		self.eggX, self.eggZ = x, z
		local dx, dz = x - lx, z - lz
		local d = math.sqrt(dx * dx + dz * dz)
		if d > 1e-3 and d < 20 then
			self.roll = CFrame.fromAxisAngle(V3(dz / d, 0, -dx / d), d / 7.6) * self.roll
		end
		self.egg:Show(true)
		self.egg:At(s:At(x, s:Floor(x, z) + 7.8, z) * self.roll)
	end
	-- the dough
	local share = 0
	if step == "mix" then
		local berries = B.wants(play)
		share = 0.34
			* (min(play.berries / berries, 1) + min(play.flour / flour, 1) + (if play.egg.out then 1 else 0))
			/ 3
	elseif step == "dough" then
		share = 0.34 + 0.66 * play.dough / wants
	end
	self.wide = towards(self.wide, share, dt, 5)
	self.dough:Show(self.wide > 0.03)
	if self.wide > 0.03 then
		local wave = 0.06 * sin(self.time * 11) * self.bump
		self.dough:At(self:_in(0, 7.1, 0), self.wide, V3(1 + wave, 1 / max(self.wide, 0.3) ^ 0.6, 1 - wave))
	end
	if self.yolk then
		if step ~= "mix" or self.time - self.yolked > 5 then
			s:Drop(self.yolk)
			self.yolk = nil
		else
			local t = self.time - self.yolked
			self.yolk:At(self:_in(0, 8.4, 0), min(t * 6, 1), V3(1, 1 + 0.3 * sin(t * 13) * exp(-t * 2.4), 1))
		end
	end
	-- a berry on every back that carries one
	for user in self.carried do
		if not play.carry["u" .. user] then
			s:Drop(self.carried[user])
			self.carried[user] = nil
		end
	end
	for key in play.carry do
		local user = tonumber(string.sub(key, 2)) :: number
		local at, tall = s:Who(user)
		if at then
			self.carried[user] = self.carried[user] or s:Put("care/berry")
			self.carried[user]:At(
				at * CF(0, tall * 0.94, tall * 0.12) * ANG(0, pi, 0.12 * sin(self.time * 9)),
				0.62
			)
		end
	end
	self:_cake(play, now, dt)
	self:_drum(play, now)
	if step ~= "done" then
		self:_steam(play, dt)
	else
		self:_steam(play, dt)
		if not self.rest then
			self.rest = s:Put("care/stack")
			self.rest:At(self:_in(0, 7.2, 0), 1.25)
		end
	end
	self:_mouth(play, now)
	self:_film(play, now)
	self:_hot(play)
	-- whoever stands there and does nothing sees which size helps
	local me, size = s:Me()
	local x, z = Site.into(s.site, me.X, me.Z)
	local user = Players.LocalPlayer and Players.LocalPlayer.UserId
	local hint = if x * x + z * z < B.RING ^ 2
		then B.hint(play, { x = x, z = z, size = size, carry = play.carry["u" .. tostring(user)] }, now)
		else nil
	s:Finger(if hint and hint.size ~= size then hint.size else nil)
end

-- How it lies: hungry, sniffing, all eyes, happy.
function Breakfast:Mood(play: any, now: number): any
	local t, step, since = self.time, play.step, now - play.at
	local look = self.s:Look(0, 0)
	local pose: any = { look = look * 0.6, nod = 0, up = 0, ear = { 0, 0 } }
	if step == "mix" then
		local rumble = t % 9
		if rumble < 1.3 then
			pose.up = 0.5 * sin(t * 40) * sin(rumble / 1.3 * pi)
			if not self.rumbled then
				self.rumbled = true
				self.ctx.Stage.Sound:Play(
					"thunder",
					{ at = self.s:Head().Position, volume = 0.6, pitch = 0.7 }
				)
			end
		else
			self.rumbled = false
		end
		pose.face = if play.berries + play.flour > 0 then "peek" else "asleep"
		pose.nod = -3 * max(0, sin(t * 1.3))
	elseif step == "dough" then
		pose.face = "peek"
		pose.nod = -5 + 1.6 * sin(t * 9) * max(0, sin(t * 0.9))
		pose.ear = { 10, 14 }
	elseif step == "turn" then
		local _, share = B.beat(play, now)
		pose.face = "awake"
		pose.look = look
		pose.nod = -6 + 5 * exp(-share * 4)
		pose.ear = { 16 * exp(-share * 3), 16 * exp(-share * 3) }
	elseif step == "flop" then
		pose.face, pose.look = "awake", look
		pose.nod = if since > B.FLOP - 1.1 then -14 else 3 * sin(t * 4)
	elseif step == "fly" then
		local slow = clamp(since / (B.FLY - 0.7), 0, 1)
		pose.face, pose.look = "awake", look
		pose.nod = -4 - 15 * sin(pi * slow)
		pose.ear = { 24, 24 }
	elseif step == "eat" then
		pose.face, pose.look = (if since > 2.3 and since < 4.6 then "asleep" else "awake"), look
		pose.nod = if since < 2.1
			then -8 * min(since, 1)
			elseif since < 4.6 then 3 * sin((since - 2.1) * 11)
			else 0
		pose.ear = { 8 * sin(t * 6), -8 * sin(t * 6) }
	else
		pose.face, pose.look = "asleep", look * 0.4
		pose.nod = 2 * sin(t * 0.8)
	end
	self.s.nod, self.s.look = pose.nod, pose.look
	return pose
end

return Breakfast
