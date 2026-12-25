--[[
	Bath, client: brown spots with flies over them, foam that grows under kittens and slides down the back, arcs of water, and what lay
	underneath. What happens is shared/Bath.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local B = require(ReplicatedStorage.Systems.Care.Bath)
local Form = require(ReplicatedStorage.Systems.Hills.Form)

local Bath = {}
Bath.__index = Bath

local sin, cos, pi, clamp, max, exp = math.sin, math.cos, math.pi, math.clamp, math.max, math.exp
local V3, ANG = Vector3.new, CFrame.Angles
local WATER, SOAP = Color3.fromRGB(120, 214, 250), Color3.new(1, 1, 1)
local SCALE = { hat = 2.3, duck = 1.3, spoon = 1.1, stowaway = 1.15 }
local FLIES = 5

function Bath.new(scene: any): any
	local self = setmetatable(
		{ s = scene, ctx = scene.ctx, time = 0, spots = {}, lost = {}, wing = {}, drip = {} },
		Bath
	) :: any
	for _, name in
		{ "tub", "mud", "foam", "track", "fly", "butterfly", "drop", "hat", "duck", "spoon", "stowaway" }
	do
		scene:Name("care/" .. name)
	end
	return self
end

function Bath:Build()
	local s = self.s
	self.tub = s:Put("care/tub")
	self.tub:At(s:At(0, 0, 0))
	-- where it came from: out of the mud, past the tub, to bed
	for i = 0, 7 do
		local z = 118 - i * 15
		local x = -58 + 16 * sin(i * 0.7) + (i % 2) * 13
		s:Put("care/track"):At(s:At(x, s:Floor(x, z) + 0.25, z) * ANG(0, pi + 0.35 * cos(i * 0.7), 0), 1.05)
	end
	for n = 1, FLIES do
		self.wing[n] = { thing = s:Put("care/fly"), at = nil, seed = n * 1.7 }
	end
end

function Bath:_burst(what: string, at: Vector3, size: number, colour: any?)
	self.ctx.Stage.Fx:Burst(what, at, { size = size, colour = colour, ground = at.Y - 1 })
end

function Bath:Fact(fact: any)
	local s, Sound = self.s, self.ctx.Stage.Sound
	local what = fact.what
	local mine = Players.LocalPlayer ~= nil and fact.user == Players.LocalPlayer.UserId
	local spot = fact.n and s.see and self.play and self.play.spots[fact.n]
	local at = if spot then s:Back(spot.x, spot.z).Position else s:Head().Position
	if what == "foam" then
		self:_burst("bubbles", at + V3(0, 3, 0), 2.4)
		Sound:Play(if fact.share >= 1 then "pop" else "squeak", { at = at, pitch = 0.9 + fact.share * 0.5 })
		if mine then
			self.ctx.Stage.Buzz("light")
		end
	elseif what == "wet" then
		local who = s:Who(fact.user)
		self:_burst("splash", if who then who.Position else s:At(0, 8, 0).Position, 4, WATER)
		Sound:Play("splash", { at = s:At(0, 8, 0).Position })
	elseif what == "rinse" then
		self:_burst("splash", at, 5, WATER)
		Sound:Play("splash", { at = at, pitch = 1.1 })
	elseif what == "arc" or what == "spray" then
		local who, tall = s:Who(fact.user)
		local from = if who
			then (who * CFrame.new(0, tall * 0.7, -tall * 0.4)).Position
			else s:At(0, 12, 0).Position
		local goal = if what == "arc" then at else s:Mouth(0, 14).Position
		for n = 0, 8 do
			s:Throw("care/drop", from, goal + V3(sin(n * 2.4) * 4, 0, cos(n * 2.4) * 4), B.BLOW.air, {
				high = 44,
				wait = n * 0.055,
				scale = 1.25 - n * 0.07,
				done = if n % 4 == 0
					then function(there)
						self:_burst("splash", there, 4, WATER)
					end
					else nil,
			})
		end
		Sound:Play("whoosh", { at = from })
		if what == "spray" then
			task.delay(B.BLOW.air, function()
				Sound:Play("giggle", { at = goal })
			end)
			self.nosed = self.time + B.BLOW.air
		end
	elseif what == "found" then
		self:_burst("sparkle", at + V3(0, 5, 0), 5)
		Sound:Play("unwrap", { at = at })
	elseif what == "shake" then
		self.flung = false
		Sound:Play("giggle", { at = at, pitch = 0.6, volume = 1 })
		s:Voice("happy")
	elseif what == "turn" then
		Sound:Play("yawn", { at = s:Head().Position, volume = 1, pitch = 0.7 })
		s:Voice("happy")
	elseif what == "done" then
		Sound:Play("cheer", { at = s:Head().Position })
	end
end

function Bath:_spot(n: number, spot: any, now: number, dt: number)
	local s = self.s
	local one = self.spots[n]
	if not one then
		one = { foam = 0, seed = n * 2.1 }
		self.spots[n] = one
	end
	local gone = if spot.clean then now - spot.clean else -1
	if gone > 2 then
		if one.mud then
			s:Drop(one.mud)
			one.mud = nil
		end
		if one.white then
			s:Drop(one.white)
			one.white = nil
		end
		return
	end
	local at, down = s:Back(spot.x, spot.z, 0.3)
	one.mud = one.mud or s:Put("care/mud")
	one.foam += (spot.foam - one.foam) * (1 - exp(-dt * 7))
	-- the ticklish one cannot keep still
	local quiver = 0
	if spot.tickle and not spot.clean then
		local me = s:Me()
		quiver = if self.play.known then 0.09 elseif (me - at.Position).Magnitude < 34 then 0.05 else 0
	end
	local wave = quiver * sin(self.time * 24)
	local left = if gone > 0 then max(0, 1 - gone * 3) else 1 - 0.25 * one.foam
	one.mud:Show(left > 0.02)
	if left > 0.02 then
		one.mud:At(at * ANG(0, one.seed, 0), left, V3(1 + wave, 1, 1 - wave))
	end
	if one.foam > 0.04 or gone > 0 then
		one.white = one.white or s:Put("care/foam")
		local slide = if gone > 0 then 9 * gone + 13 * gone * gone else 0
		local size = (0.35 + 0.75 * one.foam) * (if gone > 0 then max(0.02, 1 - gone / 1.9) else 1)
		local puff = 0.05 * sin(self.time * 5 + one.seed) + wave
		one.white:At((at + down * slide) * ANG(0, one.seed, 0), size, V3(1 + puff, 1 - puff, 1 + puff))
		if gone > 0 and not one.shone then
			one.shone = true
			self:_burst("stars", at.Position + V3(0, 3, 0), 3.4)
			self.ctx.Stage.Sound:Play("plink", { at = at.Position })
		end
	end
end

function Bath:_flies(play: any, dt: number)
	local s = self.s
	local goals = {}
	for _, spot in play.spots do
		if not spot.clean and spot.foam < 1 then
			table.insert(goals, spot)
		end
	end
	local clean = play.step == "turn" or play.step == "done"
	if clean and not self.pretty then
		self.pretty = true
		for _, one in self.wing do
			s:Drop(one.thing)
			one.thing = s:Put("care/butterfly")
		end
	end
	for n, one in self.wing do
		local spot = if clean
			then play.spots[(n * 2 - 1) % #play.spots + 1]
			else goals[(n - 1) % max(#goals, 1) + 1]
		one.thing:Show(spot ~= nil)
		if spot then
			local t = self.time * (if clean then 0.7 else 2.3) + one.seed * 5
			local goal = s:Back(spot.x, spot.z).Position
				+ V3(cos(t) * 9, 8 + 3 * sin(t * 1.9 + one.seed), sin(t * 1.3) * 9)
			local was = one.at or goal
			one.at = was + (goal - was) * (1 - exp(-dt * 4))
			local way = one.at - was
			local flat = V3(way.X, 0, way.Z)
			one.way = if flat.Magnitude > 0.01 then flat.Unit else one.way or V3(0, 0, 1)
			local flap = 0.35 * sin(self.time * (if clean then 13 else 55) + one.seed)
			-- recipes look along +z
			one.thing:At(
				CFrame.lookAlong(one.at, -one.way),
				if clean then 1.7 else 1.25,
				V3(1 - math.abs(flap) * 0.5, 1 + flap, 1)
			)
		end
	end
	self.hum = (self.hum or 0) - dt
	if self.hum < 0 and not clean and #goals > 0 then
		self.hum = 2.2 + (self.time % 1.3)
		self.ctx.Stage.Sound:Play("giggle", { at = (self.wing[1].at or s:Head().Position), volume = 0.4 })
	end
end

-- The hat goes on its head, whoever lived there stays where it was found.
function Bath:_lost(play: any, now: number)
	local s = self.s
	for name, since in play.found do
		local one = self.lost[name]
		if not one then
			one = { thing = s:Put("care/" .. name) }
			for n, spot in play.spots do
				if n % 3 == 0 and B.LOST[(n // 3 - 1) % #B.LOST + 1] == name then
					one.spot = spot
				end
			end
			self.lost[name] = one
		end
		local t = clamp((now - since) / 1.6, 0, 1)
		one.thing:Show(now > since and one.spot ~= nil)
		if now > since and one.spot then
			local at = s:Back(one.spot.x, one.spot.z).Position
			local scale = SCALE[name]
			local head = s:Head()
			local form = s.site.form.head
			local top = Form.feet(s.site.form, form[1], form[3]) - form[2]
			local goal = if name == "hat"
				then head * CFrame.new(-8, max(top, 30) - 3, 2) * ANG(-0.08, 0, 0.2)
				else CFrame.new(at) * (head - head.Position) * CFrame.new(
					0,
					if name == "stowaway" then 3 * max(0, sin(self.time * 5)) else 0,
					0
				)
			local spin = ANG(0, (1 - t) * 9, 0)
			one.thing:At(
				CFrame.new(at:Lerp(goal.Position, t) + V3(0, 4 * 30 * t * (1 - t), 0)) * goal.Rotation * spin,
				scale
			)
		end
	end
end

function Bath:Step(dt: number, now: number, see: any)
	local s, play = self.s, see.play
	self.play = play
	self.time += dt
	for n, spot in play.spots do
		self:_spot(n, spot, now, dt)
	end
	self:_flies(play, dt)
	self:_lost(play, now)
	-- whoever carries water leaves a trail of it
	for key, till in play.wet do
		if till > now and self.time > (self.drip[key] or 0) then
			self.drip[key] = self.time + 0.22
			local who = s:Who(tonumber(string.sub(key, 2)) :: number)
			if who then
				self:_burst("splash", who.Position + V3(0, 3, 0), 1.5, WATER)
			end
		end
	end
	local since = now - play.at
	if play.step == "shake" and since < 3.4 then
		self.spray = (self.spray or 0) - dt
		if self.spray < 0 then
			self.spray = 0.12
			local a, form = self.time * 7, s.site.form
			local at = s:Back(form.middle[1] + cos(a) * 34, form.middle[2] + sin(a) * 34, 6).Position
			self:_burst(
				if self.time % 0.5 < 0.25 then "bubbles" else "splash",
				at,
				6,
				if self.time % 0.5 < 0.25 then SOAP else WATER
			)
		end
		if since > 0.8 and not self.flung then
			self.flung = true
			self.ctx.Stage.Camera:Shake(0.7, s:Me())
			local me = s:Mine()
			if me.on and not self.ctx:Get("Mount"):Busy() then
				local mid = s:Back(s.site.form.middle[1], s.site.form.middle[2]).Position
				local out = V3(me.at.X - mid.X, 0, me.at.Z - mid.Z)
				out = if out.Magnitude > 1 then out.Unit else V3(1, 0, 0)
				self.ctx:Get("Mount"):Fling(76, out.X * 70, out.Z * 70)
				self.ctx.Stage.Sound:Play("surprised", { at = me.at })
				self:_burst("bubbles", me.at, 4)
			end
		end
	end
	if play.step == "turn" or play.step == "done" then
		self.shine = (self.shine or 0) - dt
		if self.shine < 0 then
			self.shine = if play.step == "turn" then 0.2 else 0.9
			local spot = play.spots[math.floor(self.time * 7) % #play.spots + 1]
			self:_burst("sparkle", s:Back(spot.x, spot.z, 4).Position, 5)
		end
	elseif self.time % 0.7 < dt then -- soap on the water of the tub
		self:_burst("bubbles", s:At(sin(self.time) * 18, 9, cos(self.time * 1.3) * 18).Position, 2)
	end
	s:Help(B, play, now, B.RING)
end

-- It likes it: it hums, it sighs, one leg kicks along; and it cannot stand that one place.
function Bath:Mood(play: any, now: number): any
	local t, since = self.time, now - play.at
	local pose: any = { up = 0, nod = 0, look = 0, roll = 0, ear = { 0, 0 }, face = "asleep" }
	if play.step == "scrub" then
		local rubbed = false
		for _, spot in play.spots do
			rubbed = rubbed or spot.foam > 0.05 and spot.foam < 1
		end
		local me = self.s:Mine()
		if rubbed then
			pose.nod = 2.5 * sin(t * 2.2)
			pose.paw1 = 5 * max(0, sin(t * 11)) * max(0, sin(t * 1.1)) -- a paw that kicks along, like a dog's
			pose.ear = { 12 * sin(t * 2.2), 0 }
		elseif not me.on and me.x * me.x + me.z * me.z < 110 ^ 2 then
			pose.face = "peek" -- who is it that has brought a tub
			pose.look = 0.6 * self.s:Look(me.x, me.z)
			pose.ear = { 0, 14 }
		end
		if self.nosed and t - self.nosed > 0 and t - self.nosed < 2 then
			pose.face, pose.nod = "awake", 4 * sin(t * 17)
		end
	elseif play.step == "shake" then
		local k = clamp(since * 2, 0, 1) * clamp((3.6 - since) * 1.4, 0, 1)
		pose.face = if since < 3.8 then "awake" else "asleep"
		pose.roll = 5 * k * sin(t * 21)
		pose.look = -13 * k * sin(t * 21)
		pose.ear = { 40 * k * sin(t * 21), -40 * k * sin(t * 21) }
		pose.up = 2 * k
	elseif play.step == "turn" then
		local k = sin(clamp(since / 5, 0, 1) * pi)
		pose.face = if since < 4.4 then "awake" else "asleep"
		pose.roll = 7 * sin(clamp(since / 5, 0, 1) * 2 * pi)
		pose.up, pose.nod = 4 * k, -9 * k
		pose.ear = { 20 * k, 20 * k }
	else
		pose.nod = 1.5 * sin(t * 0.8)
	end
	return pose
end

return Bath
