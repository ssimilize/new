--[[
	Thorn, client: what sticks in its paw, how it breathes and folds its ears, the flight on what came out, the paw that lifts everybody to
	its eye. What happens is shared/Thorn.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Costs = require(ReplicatedStorage.Content.Big)
local Looks = require(ReplicatedStorage.Systems.Folk.Looks)
local T = require(ReplicatedStorage.Systems.Care.Thorn)

local Thorn = {}
Thorn.__index = Thorn

local sin, cos, pi, clamp, max, exp = math.sin, math.cos, math.pi, math.clamp, math.max, math.exp
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local SUNK = { 9.5, 6.5, 3.5, 0 } -- studs of it that are in the paw at each stage
local WHY = "care"

function Thorn.new(scene: any): any
	local self = setmetatable(
		{ s = scene, ctx = scene.ctx, time = 0, out = { SUNK[1], SUNK[1] }, pain = 0 },
		Thorn
	) :: any
	for _, name in { "umbrella", "umbrella_open", "flag", "key", "hurt", "plaster" } do
		scene:Name("care/" .. name)
	end
	return self
end

function Thorn:Build()
	self.things, self.hurts, self.owners = {}, {}, {}
	for n = 1, T.ROUNDS do
		self.hurts[n] = self.s:Put("care/hurt", false)
	end
end

function Thorn:_owner(n: number, name: string): any
	local one = self.owners[n]
	if not one then
		local x, z = T.OWNER[1] + (n - 1) * 15 - 6, T.OWNER[2] - (n - 1) * 5
		one = {
			body = self.ctx:Get("Folk"):Body(workspace, (Looks :: any)[T.OWNERS[name]] or (Looks :: any).nib),
			x = x,
			z = z,
		}
		one.at = self.s:At(x, self.s:Floor(x, z), z)
		one.body:Place(one.at) -- they look along -z, where its paw is
		one.body:Mood("sulk")
		self.owners[n] = one
	end
	return one
end

function Thorn:_paw(round: number): CFrame
	local x, z = T.paw(self.s.site, round)
	return (self.s:Back(x, z))
end

-- Up like a cork, then down as slowly as whoever hangs on it likes it.
function Thorn:_flight(round: number, t: number): Vector3
	local x, z = T.paw(self.s.site, round)
	local from = self.s:Back(x, z).Position
	local lx, lz = T.lands(round)
	local owner = self.s:At(lx, self.s:Floor(lx, lz), lz).Position
	local k = clamp(t / T.FLY, 0, 1)
	local across = k * k * (3 - 2 * k)
	local up = if t < 1.1 then 92 * sin(t / 1.1 * pi / 2) else 92 * (1 - ((t - 1.1) / (T.FLY - 1.1)) ^ 1.35)
	local at = from:Lerp(owner, across) + V3(0, up, 0)
	local sway = 7 * sin(t * 1.9) * clamp(t - 1, 0, 1) * (1 - k)
	return at + self.s.site.cf:VectorToWorldSpace(V3(sway, 0, 0))
end

function Thorn:_burst(what: string, at: Vector3, size: number, colour: any?)
	self.ctx.Stage.Fx:Burst(what, at, { size = size, colour = colour, ground = at.Y - 1 })
end

function Thorn:Fact(fact: any)
	local s, Stage = self.s, self.ctx.Stage
	local what = fact.what
	local mine = Players.LocalPlayer ~= nil and fact.user == Players.LocalPlayer.UserId
	local paw = self:_paw(self.play and self.play.round or 1).Position
	if what == "creep" then
		Stage.Sound:Play("rustle", { at = paw, pitch = 1.3 })
	elseif what == "wedge" then
		Stage.Sound:Play("effort", { at = paw })
		self:_burst("dust", paw, 3)
		if mine then
			Stage.Buzz("light")
		end
	elseif what == "pinch" then
		Stage.Sound:Play("squeak", { at = paw })
		if mine and not self.ctx:Get("Mount"):Busy() then
			local way = s.site.cf.LookVector * -1
			self.ctx:Get("Mount"):Fling(62, way.X * 46, way.Z * 46)
		end
	elseif what == "slip" then
		self.pain = 1
		Stage.Sound:Play("pop", { at = paw, pitch = 0.6 + 0.2 * fact.n, volume = 1 })
		Stage.Sound:Play("squeak", { at = s:Head().Position, pitch = 0.5 })
		self:_burst("stars", paw + V3(0, 6, 0), 4)
		Stage.Camera:Shake(0.3, paw)
	elseif what == "hang" and mine then
		self.hangs = self.play and self.play.round or 1
	elseif what == "fly" then
		Stage.Sound:Play("launch", { at = paw, volume = 1 })
		s:Voice("happy")
		self:_burst("confetti", paw + V3(0, 10, 0), 6)
		Stage.Camera:Shake(0.5, paw)
	elseif what == "ease" or what == "thanks" then
		Stage.Sound:Play("cheer", { at = s:At(0, 4, 0).Position })
		Stage.Sound:Play("breath", { at = s:Head().Position, volume = 1 })
	elseif what == "other" then
		Stage.Sound:Play("asks", { at = s:Head().Position, volume = 1 })
	elseif what == "done" then
		Stage.Sound:Play("purr", { at = s:Head().Position, volume = 1 })
	end
end

function Thorn:_thing(n: number, play: any, now: number, dt: number)
	local s = self.s
	local name = play.things[n]
	local since = now - play.at
	local flying = play.step == "fly" and play.round == n
	local landed = play.round > n or play.step ~= "wedge" and play.step ~= "fly" and play.round == n
	local look = "care/" .. name
	if name == "umbrella" and (landed or flying and since > 0.9) then
		look = "care/umbrella_open"
	end
	local one = self.things[n]
	if not one or one.look ~= look then
		if one then
			s:Drop(one.thing)
			self:_burst("poof", one.last or s:At(0, 9, 0).Position, 6)
			self.ctx.Stage.Sound:Play("unwrap", { at = one.last or s:At(0, 9, 0).Position })
		end
		one = { look = look, thing = s:Put(look) }
		self.things[n] = one
	end
	local owner = self:_owner(n, name)
	if landed then
		one.last = (owner.at * CF(6, 0, 1)).Position
		if look == "care/umbrella_open" then
			one.thing:At(owner.at * CF(1.6, 7.6, 0) * ANG(0.12 * sin(self.time * 1.4), 0, 0.1), 0.42)
		else
			one.thing:At(owner.at * CF(6, -0.5, 1) * ANG(0, 0, -0.08), 0.62)
		end
		if not owner.glad then
			owner.glad = true
			owner.body:Mood("cheer")
			self:_burst("hearts", owner.at.Position + V3(0, 9, 0), 3)
		end
	elseif flying then
		local at = self:_flight(n, since)
		one.last = at
		if look == "care/umbrella_open" then
			one.thing:At(CF(at) * ANG(0.14 * sin(since * 1.9), since * 0.5, 0.18 * sin(since * 1.9)), 1)
		else -- down like the seed of a maple
			one.thing:At(CF(at) * ANG(0, since * 5, 0) * ANG(0.35, 0, 0), 1.1)
		end
		owner.body:Look(at)
	else
		local at = self:_paw(n)
		local goal = SUNK[(if play.round == n then play.stage else 0) + 1]
		self.out[n] += (goal - self.out[n]) * (1 - exp(-dt * 9))
		local throb = if play.round == n then self.pain * 0.12 * sin(self.time * 30) else 0
		one.last = at.Position
		one.thing:At(
			at * ANG(-0.16 + throb, n * 2, (if n == 1 then 0.2 else -0.2) + throb) * CF(0, -self.out[n], 0),
			1.1
		)
	end
	-- the gap: wide while it breathes out, that is when one grows
	local out, share = T.breath(now)
	local open = if out then 1 + 0.75 * sin(share * pi) else 0.8 - 0.1 * sin(share * pi)
	local gone = landed or flying and since > 0.4
	if gone and not one.patched then
		one.patched = true
		s:Drop(self.hurts[n])
		self.hurts[n] = s:Put("care/plaster")
	end
	self.hurts[n]:At(
		self:_paw(n) * CF(0, 0.3, 0) * ANG(0, n, 0),
		if gone then 1 elseif play.round == n then open else 0.8
	)
end

function Thorn:_carried(play: any, now: number)
	local Mount = self.ctx:Get("Mount")
	if not self.hangs then
		return
	end
	local since = now - play.at
	if play.step == "fly" and play.round == self.hangs and since < T.FLY then
		if not self.held and not Mount:Take(WHY) then
			self.hangs = nil
			return
		end
		self.held = true
		local at = self:_flight(self.hangs, since)
		local studs = Costs.SIZES[Mount:Size() + 1].studs
		local face = self.s.site.cf.Rotation * ANG(0, pi + 0.4 * sin(since), 0.16 * sin(since * 1.9))
		local hero = CF(at) * face * CF(0, -5, 0)
		Mount:Carry({ hero = hero, pose = "ready", body = hero * CF(0, -studs * 0.92, 0), studs = studs })
	elseif self.held then
		local x, z = T.lands(self.hangs)
		self.held, self.hangs = nil, nil
		local feet = self.s:At(x, self.s:Floor(x, z), z)
		Mount:Carry({ hero = feet, pose = "stand", body = feet, studs = nil })
		Mount:Give(WHY)
		self:_burst("land", feet.Position, 3)
	end
end

-- A twitch throws down whoever is larger than a hair; the paw at its eye throws where one looks.
function Thorn:_throw(play: any, now: number)
	local s = self.s
	local Mount = self.ctx:Get("Mount")
	local me = s:Mine()
	local px, pz = T.paw(s.site, if play.step == "thanks" then 1 else play.round)
	local d = math.sqrt((me.hx - px) ^ 2 + (me.hz - pz) ^ 2)
	local left = T.twitch(s.site, now)
	if play.step == "wedge" then
		if left < 0 and not self.twitched then
			self.twitched = true
			self.ctx.Stage.Sound:Play(
				"rustle",
				{ at = self:_paw(play.round).Position, volume = 1, pitch = 0.6 }
			)
			if
				d < T.PAW
				and me.size > 0
				and me.at.Y > s.site.y + 3
				and not play.inn["u" .. me.user]
				and not Mount:Busy()
			then
				local way = s.site.cf.LookVector * -1
				Mount:Fling(58, way.X * 60, way.Z * 60)
				self.ctx.Stage.Sound:Play("surprised", { at = me.at })
			end
		elseif left > 0 then
			self.twitched = false
		end
	elseif play.step == "thanks" then
		local since = now - play.at
		if since > T.LIFT.throw and not self.thrown then
			self.thrown = true
			self.ctx.Stage.Sound:Play("whoosh", { at = self:_paw(1).Position, volume = 1 })
			if d < 21 and me.at.Y > s.site.y + 5 and not Mount:Busy() then
				local look = workspace.CurrentCamera.CFrame.LookVector
				local way = V3(look.X, 0, look.Z)
				way = if way.Magnitude > 0.05 then way.Unit else V3(0, 0, 1)
				Mount:Fling(112, way.X * 72, way.Z * 72)
				self.ctx.Stage.Sound:Play("cheer", { at = me.at })
				self:_burst("hearts", me.at, 3)
			end
		end
	end
end

function Thorn:_film(play: any, now: number)
	local s = self.s
	local since = now - play.at
	local on = play.step == "thanks" and since > 1.4 and since < T.LIFT.throw - 0.3
	if on and not self.filmed then
		local me = s:Mine()
		local px, pz = T.paw(s.site, 1)
		if (me.hx - px) ^ 2 + (me.hz - pz) ^ 2 > 120 ^ 2 or self.ctx:Get("Mount"):Busy() then
			return
		end
		self.filmed = true
		s:Film("Care", function()
			-- over the shoulder of whoever stands on its paw, into its eye
			local paw = self:_paw(1) + V3(0, T.lift(play, self.ctx:Now(), s.site), 0)
			local face = s:Mouth(0, 24).Position
			local back = (paw.Position - face) * V3(1, 0, 1)
			back = if back.Magnitude > 1 then back.Unit else V3(0, 0, 1)
			local side = V3(-back.Z, 0, back.X)
			local eye = paw.Position + back * 46 + side * 24 + V3(0, 15, 0)
			local aim = paw.Position:Lerp(face, 0.5) + V3(0, 6, 0)
			return self.ctx.Stage.Camera.look(eye, aim), 64, paw.Position
		end)
	elseif not on and self.filmed then
		self.filmed = nil
		s:Cut()
	end
end

function Thorn:Step(dt: number, now: number, see: any)
	local s, play = self.s, see.play
	self.play = play
	self.time += dt
	self.pain = max(0, self.pain - dt * 1.6)
	for n = 1, T.ROUNDS do
		self:_thing(n, play, now, dt)
	end
	for _, owner in self.owners do
		owner.body:Step(dt)
		if owner.glad and play.step == "done" and not owner.calm then
			owner.calm = true
			owner.body:Mood("wave")
		end
	end
	self:_carried(play, now)
	self:_throw(play, now)
	self:_film(play, now)
	-- each breath out is seen before its nose
	local out = T.breath(now)
	if out and not self.blew and play.step == "wedge" then
		local at = s:Mouth(0, 6, 7).Position
		self:_burst("smoke", at, 5, Color3.new(1, 1, 1))
		self.ctx.Stage.Sound:Play("breath", { at = at, volume = 0.9 })
	end
	self.blew = out
	if play.step == "done" and self.time % 3 < dt then
		self:_burst("hearts", s:Head().Position + V3(0, 80, 0), 5)
	end
	s:Help(T, play, now)
end

function Thorn:Mood(play: any, now: number): any
	local s, t, since = self.s, self.time, now - play.at
	local pose: any = { up = 0, nod = 0, look = 0, roll = 0, ear = { 0, 0 }, face = "asleep" }
	local paw = "paw" .. ((play.round - 1) % 2 + 1)
	self.sore = if play.step == "wedge" then paw else nil -- it trembles when somebody asks
	local out, share = T.breath(now)
	if play.step == "wedge" then
		-- it breathes with its whole head, and the breath stumbles
		pose.nod = (if out then 6 * sin(share * pi) else -5 * sin(share * pi))
			+ 0.7 * sin(t * 13) * (if out then 0 else 1)
		local left = T.twitch(s.site, now)
		if left < 0 then
			pose[paw] = 9 * sin(-left / T.TWITCH.long * pi * 3) ^ 2
			pose.ear = { 46, 46 }
			pose.face = "peek"
		elseif left < T.TWITCH.warn then
			local k = clamp((T.TWITCH.warn - left) * 5, 0, 1)
			pose.ear = { 46 * k, 46 * k }
		end
		if next(play.inn) ~= nil then
			pose.face = "peek"
			pose.ear = { 18, 18 }
		end
		pose.nod -= 7 * self.pain
		if self.pain > 0.3 then
			pose.face = "awake"
		end
	elseif play.step == "fly" then
		local at = self:_flight(play.round, since)
		local head = s:Head().Position
		pose.face = "awake"
		pose.nod = clamp(-(at.Y - head.Y - 60) * 0.16, -14, 4)
		pose.look = 0.6 * s:Look(0, 0) * clamp(since / 3, 0, 1)
		pose.ear = { -12 * sin(t * 9), 12 * sin(t * 9) }
	elseif play.step == "ease" then
		pose.face = "asleep"
		pose.nod = 12 * sin(clamp(since / 1.2, 0, 1) * pi / 2) * (1 - clamp((since - 3) / 1, 0, 1))
			+ 3 * sin(t * 8)
		pose.look = (if play.round == 1 then -10 else 10)
	elseif play.step == "thanks" then
		local k = clamp((since - 0.6) / 2, 0, 1) * (1 - clamp((since - 9) / 1.6, 0, 1))
		pose.face = if since < 9.6 then "awake" else "asleep"
		pose.paw1 = T.lift(play, now, s.site)
		local px = T.paw(s.site, 1)
		pose.look = k * clamp(px * 0.32, -16, 16)
		pose.nod = k * (5 + 2 * sin(t * 1.6))
		pose.ear = { 10 * sin(t * 3) * k, -10 * sin(t * 3) * k }
	else
		pose.nod = 1.5 * sin(t * 0.8) + 0 * cos(t)
	end
	return pose
end

function Thorn:Destroy()
	if self.held then
		self.ctx:Get("Mount"):Give(WHY)
		self.held = nil
	end
	for _, owner in self.owners or {} do
		owner.body:Destroy()
	end
end

return Thorn
