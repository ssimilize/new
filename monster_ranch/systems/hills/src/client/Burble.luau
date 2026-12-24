--[[
	Burble: what lives in her Hollow (shared/Deep, Kit/deep). Only a picture on each screen, and bubbles that carry one.

		Burble.new(cave) -> den        cave = client/Cave: frame, _put, lit
		den:Step(now, at)              at = where I am, in the frame of the cave
		den:Destroy()

	- Overhead ducks swim, and have no idea. Their feet work hard.
	- Four clams hold a bubble each. Whoever steps in is carried up; it bursts beside a shelf, and on the shelf somebody sleeps in a cup. Woken
	  they sing, each its own note. When all four sing, the whale at the bottom of the deep opens an eye.
	- A shoal lives in the middle. It comes to whoever stands there and swims round her; when all four sing, it is a heart.
	- The tea pot in the sand takes itself for a whale and blows. Who lands on it is thrown, and it blows a lot.
	- The round window is kept clean by Pip, who lives in a tea cup himself. Whoever lands on it from above rings it like a bell.
]]

local Players = game:GetService("Players")

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Deep = require(Hills.Deep)
local Toss = require(Hills.Toss)
local Inside = require(script.Parent.Inside)

local Burble = {}
Burble.__index = Burble

local C, A = CFrame.new, CFrame.Angles
local sin, cos, clamp, rad = math.sin, math.cos, math.clamp, math.rad
local AWAY = C(0, -500, 0)
local GLASS, ROOF = Deep.GLASS, Deep.ROOF
local AWAKE = 75 -- seconds until one in a cup is asleep again
local NOTES = { 1, 3, 5, 8 }
local BEAT = 0.55
local LIFT, WAIT, GROW = 9, 0.35, 1.8 -- a bubble: studs a second, seconds until it leaves, seconds until the next one is as large
local CUP = 0.85
local WHALE = C(GLASS.x - 2, 10 - GLASS.deep, GLASS.z)
local FISH, SHOAL = 24, Vector3.new(3, 12, 8) -- how many, and round what they swim
local FACE = C(13, 11.6, -2) * A(0, 0, -0.38) -- where her eye is, on the skin of Kit/deep's whale

function Burble.new(cave: any): any
	local ctx, frame = cave.ctx, cave.frame
	local Life = ctx.World.Life
	local self = setmetatable({
		ctx = ctx,
		cave = cave,
		frame = frame,
		own = {},
		cups = {},
		bubbles = {},
		ducks = {},
		rays = {},
		drift = {},
		kelp = {},
		shoal = {},
		peek = -99,
		beat = 0,
		air = 0,
	}, Burble)

	local function put(name: string, at: CFrame, options: any?): any
		return cave:_put("burble/" .. name, at, options)
	end
	local function alive(name: string, at: CFrame, options: any?): any
		return Life:Add(put(name, at, options), { far = 4000 })
	end
	for _, name in { "walls", "sand", "rim", "shaft", "glow" } do
		put(name, C())
	end
	self.surface = put("surface", C(0, ROOF + 1.5, 0))
	put("ship", C(GLASS.x + 15, -47, GLASS.z - 7) * A(0.25, 0.6, 0.3))
	self.whale = alive("whale", WHALE)
	self.shut, self.open = put("whale_shut", WHALE * FACE), put("whale_open", AWAY)

	local holder = Inside.holder(frame)
	table.insert(self.own, holder)
	local function lamp(
		x: number,
		y: number,
		z: number,
		range: number,
		bright: number,
		r: number,
		g: number,
		b: number
	)
		Inside.lamp(holder, frame * Vector3.new(x, y, z), range, Color3.fromRGB(r, g, b)).Brightness = bright
	end
	lamp(0, 33, 6, 60, 0.9, 235, 255, 236)
	lamp(GLASS.x, 6, GLASS.z, 26, 0.7, 130, 240, 255)
	lamp(GLASS.x, -26, GLASS.z, 46, 1.5, 120, 230, 255)
	lamp(GLASS.x, -66, GLASS.z, 50, 1.3, 120, 150, 255)
	self.low = Inside.lamp(
		holder,
		frame * Vector3.new(GLASS.x, 26 - GLASS.deep, GLASS.z),
		50,
		Color3.fromRGB(190, 150, 255)
	)
	self.sun = Inside.beam(holder, frame * Vector3.new(4, 38, 10), 58, 120, Color3.fromRGB(240, 255, 225))

	for i, shelf in Deep.shelves do
		local at = C(shelf.x, shelf.y, shelf.z) * A(0, rad(shelf.turn), 0)
		put("shelf", at)
		local name = if i % 2 == 1 then "pup" else "seal"
		local place = at * C(0, 0, -2.6)
		self.cups[i] = {
			shut = alive(name, place, { scale = CUP }),
			open = alive(name .. "_awake", AWAY, { scale = CUP }),
			at = place,
			shelf = shelf,
			level = 0,
			awake = false,
			changed = -9,
			sang = -9,
		}
	end
	for i, vent in Deep.vents do
		local low = Deep.height(vent.x, vent.z)
		local look = math.atan2(-vent.x, -vent.z)
		put("vent", C(vent.x, low - 0.3, vent.z) * A(0, look, 0))
		self.bubbles[i] = {
			thing = alive("bubble", AWAY),
			vent = vent,
			shelf = Deep.shelves[i],
			deck = Deep.decks[#Deep.shelves + i],
			low = low + 0.9,
			y = low + 0.9,
			doing = "grow",
			since = -9,
		}
	end
	for _, row in Deep.Crumbs do
		local at = C(row[2], Deep.height(row[2], row[3]) - 0.2, row[3]) * A(0, rad(row[4]), 0)
		local thing = cave:_put(row[1], at, { scale = row[5] })
		if row[1] == "burble/kelp" then
			table.insert(self.kelp, { thing = thing, at = at })
		end
	end
	for i, row in Deep.DUCKS do
		self.ducks[i] = {
			body = put("duck", AWAY, { scale = row[4] }),
			feet = { put("foot", AWAY, { scale = row[4] }), put("foot", AWAY, { scale = row[4] }) },
			row = row,
		}
	end
	for i = 1, 4 do
		self.rays[i] = put("ray", AWAY)
	end
	for i = 1, 7 do
		self.drift[i] = put("medusa", AWAY, { scale = 0.8 + i % 3 * 0.35 })
	end
	for i = 1, FISH do
		self.shoal[i] =
			{ thing = put("fish" .. i % 3 + 1, AWAY, { scale = 0.85 + i % 4 * 0.14 }), at = SHOAL, yaw = 0 }
	end
	self.pip = {
		body = alive("crab", AWAY),
		glad = alive("crab_glad", AWAY),
		sponge = put("sponge", AWAY),
		share = 0.2,
		since = 0,
		doing = "wipe",
		met = -99,
	}
	return self
end

function Burble:_wake(one: any, i: number)
	if one.level < 0.5 then
		local Stage = self.ctx.Stage
		local at = (self.frame * one.at * C(0, 7, 0)).Position
		Stage.Sound:Play("squeak", { at = at, pitch = 0.8 + i * 0.12 })
		Stage.Fx:Burst("bubbles", at, { size = 1.6 })
	end
	one.level = 1
end

function Burble:_cups(now: number, dt: number, at: Vector3)
	local Stage = self.ctx.Stage
	local least = 1
	for i, one in self.cups do
		local shelf = one.shelf
		one.level = math.max(0, one.level - dt / AWAKE)
		if
			math.abs(at.Y - shelf.y) < 1.4 and (at.X - shelf.x) ^ 2 + (at.Z - shelf.z) ^ 2 < shelf.r * shelf.r
		then
			self:_wake(one, i)
		end
		least = math.min(least, one.level)
		local awake = one.level > 0
		if awake ~= one.awake then
			one.awake, one.changed = awake, now
			one.shut:Move(if awake then AWAY else self.frame * one.at)
			one.open:Move(if awake then self.frame * one.at else AWAY)
		end
		local s, note = now - one.changed, now - one.sang
		local tall = 1 + math.exp(-s * 4) * sin(s * 16) * 0.2
		if awake then
			tall += if note < 0.5 then 0.13 * sin(note / 0.5 * math.pi) else 0
		else
			tall += 0.022 * sin(now * 1.5 + i * 1.6)
		end
		(if awake then one.open else one.shut):Stretch(
			Vector3.new(1 / math.sqrt(tall), tall, 1 / math.sqrt(tall))
		)
	end
	-- One after the other, and nobody sings what is not his.
	local beat = now // BEAT
	if beat ~= self.beat then
		self.beat = beat
		local i = beat % #self.cups + 1
		local one = self.cups[i]
		if one.awake then
			one.sang = now
			Stage.Sound:Note(NOTES[i], { volume = 0.4 })
		end
	end
	if least > 0 and not self.full then
		self.full = true
		self.peek, self.cave.lit = now + 14, now
		Stage.Sound:Voice(self.cave.row.line, "happy", { kg = 8000, volume = 0.8 })
		Stage.Camera:Shake(0.12)
		for i = 1, 5 do
			local a = i * 1.26
			Stage.Fx:Burst(
				"bubbles",
				self.frame * Vector3.new(GLASS.x + cos(a) * 8, GLASS.y, GLASS.z + sin(a) * 8),
				{ size = 3 }
			)
		end
	elseif least == 0 then
		self.full = nil
	end
end

function Burble:_carry(now: number, dt: number, at: Vector3)
	local Mount, Stage = self.ctx:Get("Mount"), self.ctx.Stage
	for i, one in self.bubbles do
		local s, vent = now - one.since, one.vent
		local out = (at.X - vent.x) ^ 2 + (at.Z - vent.z) ^ 2
		local rider = one.doing ~= "grow"
			and out < vent.r * vent.r
			and math.abs(at.Y - one.y) < 1.5
			and Mount:Size() <= 1
		local size, wide = 1, 1
		if one.doing == "grow" then
			local t = clamp(s / GROW, 0, 1)
			size = 0.15 + 0.85 * t + 0.08 * sin(t * math.pi)
			one.y = one.low
			if t == 1 then
				one.doing, one.inside = "sit", nil
			end
		elseif one.doing == "sit" then
			one.inside = if rider then one.inside or now else nil
			if one.inside and now - one.inside > WAIT then
				one.doing, one.since = "rise", now
				Stage.Sound:Play("bubble", { at = (self.frame * C(vent.x, one.y, vent.z)).Position })
			end
		else
			one.y += math.min(LIFT, 2 + s * 12) * dt
			if one.y > one.shelf.y + 3 then
				local spot = (self.frame * C(vent.x, one.y + 4, vent.z)).Position
				Stage.Sound:Play("pop", { at = spot })
				Stage.Fx:Burst("bubbles", spot, { size = 3 })
				if rider then
					local way =
						self.frame:VectorToWorldSpace(Vector3.new(one.shelf.x - at.X, 0, one.shelf.z - at.Z))
					-- Not onto the cup: a little before it.
					way *= 1 - 2 / math.max(4, way.Magnitude)
					local vx, vz = Toss(math.min(Mount:Size(), 1), way.X, way.Z, one.shelf.y - at.Y, 34, 60)
					local seen = Mount:Seen(Players.LocalPlayer.UserId)
					local v = seen and seen.velocity or Vector3.zero
					Mount:Fling(34, vx - v.X, vz - v.Z)
				end
				one.doing, one.since, one.y = "grow", now, one.low
				size = 0.15
			end
		end
		one.deck.y = if one.doing == "grow" then Deep.AWAY else one.y
		local wobble = 0.03 * sin(now * 3.4 + i)
			+ (if one.inside and one.doing == "sit" then 0.08 * sin(now * 20) else 0)
		wide = size * (1 - wobble)
		one.thing:Move(self.frame * C(vent.x, one.y, vent.z))
		one.thing:Stretch(Vector3.new(wide, size * (1 + wobble), wide))
	end
end

function Burble:_pip(now: number, dt: number, at: Vector3)
	local one, Stage = self.pip, self.ctx.Stage
	local x, z, turn = Deep.rim(one.share)
	local far = (Vector3.new(x, GLASS.y, z) - at).Magnitude
	local s = now - one.since
	if one.doing == "wipe" then
		-- Sideways, of course; now and then it looks at what it has done.
		local busy = s % 6 < 4.6
		if busy then
			one.share = (one.share + dt * 0.016) % 1
			if far < 22 and now > (one.squeak or 0) then
				one.squeak = now + 0.9
				Stage.Sound:Play(
					"squeak",
					{ at = (self.frame * C(x, 1, z)).Position, pitch = 1.7, volume = 0.18 }
				)
			end
		end
		if far < 11 and now - one.met > 16 then
			one.doing, one.since, one.met = "glad", now, now
			Stage.Sound:Play("squeak", { at = (self.frame * C(x, 2, z)).Position, pitch = 1.4, volume = 0.7 })
		end
	elseif s > 2.6 then
		one.doing, one.since = "wipe", now
		Stage.Fx:Burst("sparkle", (self.frame * C(x, 2, z)).Position, { size = 1.2 })
	end
	local glad = one.doing == "glad"
	local hop = if glad then math.abs(sin(s * 7)) * 1.3 else 0.12 * math.abs(sin(now * 9))
	local face = if glad then math.atan2(at.X - x, at.Z - z) else turn
	local place = self.frame
		* C(x, GLASS.y + hop, z)
		* A(0, face, if glad then 0.12 * sin(s * 14) else 0.05 * sin(now * 9))
	one.body:Move(if glad then AWAY else place)
	one.glad:Move(if glad then place else AWAY)
	local wipe = if glad then 0 else 1.3 * sin(now * 8)
	one.sponge:PivotTo(
		self.frame * C(x, GLASS.y + 0.05, z) * A(0, turn, 0) * C(2.8 + wipe, 0, 3 + 0.4 * cos(now * 16))
	)
end

function Burble:_swim(now: number, dt: number, at: Vector3)
	local near = at.Y < 16
		and (at.X - SHOAL.X) ^ 2 + (at.Z - SHOAL.Z) ^ 2 < (if self.curious then 20 else 13) ^ 2
	if near and not self.curious then
		self.ctx.Stage.Sound:Play("bubble", { at = self.frame * SHOAL, pitch = 1.6, volume = 0.4 })
	end
	self.curious = near
	for i, one in self.shoal do
		local a = i / FISH * 2 * math.pi
		local want
		if self.full then -- a heart over the window, and it turns
			a += now * 0.35
			local x = 9 * sin(a) ^ 3
			local y = (13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) * 0.56
			local turn = 0.5 * sin(now * 0.4)
			want = Vector3.new(GLASS.x + x * cos(turn), 21 + y, GLASS.z + x * sin(turn))
		elseif near then
			a += now * 1.5
			local far = 5 + i % 3 * 1.6
			want = at + Vector3.new(cos(a) * far, 2 + i % 5 * 1.3 + sin(now * 2 + i), sin(a) * far)
		else
			a += now * 0.42
			local far = 9.5 + 3 * sin(a * 3 - now * 0.3)
			want = SHOAL + Vector3.new(cos(a) * far, 2.6 * sin(a * 2 + now * 0.5) + i % 3 * 0.9, sin(a) * far)
		end
		local way = (want - one.at) * math.min(1, dt * (2.6 + i % 3 * 0.7))
		one.at += way
		if way.X * way.X + way.Z * way.Z > 1e-5 then
			local look = math.atan2(way.X, way.Z)
			one.yaw += ((look - one.yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 9)
		end
		one.thing:PivotTo(self.frame * C(one.at) * A(0, one.yaw + 0.22 * sin(now * 13 + i * 2), 0))
	end
end

function Burble:_blow(now: number)
	local Stage = self.ctx.Stage
	if not self.pot then
		for _, sock in self.cave.socks do
			self.pot = if sock.t.thing then sock else self.pot
		end
	end
	local pot = self.pot
	local hit = now - pot.hit < 0.1
	if now > (self.puff or 0) or hit and self.puffed ~= pot.hit then
		self.puff, self.puffed = now + 1.6 + sin(now) * 0.8, pot.hit
		local tip = self.frame * pot.at * Vector3.new(9.7, 8.2, 0)
		Stage.Fx:Burst("bubbles", tip, { size = if hit then 4 else 1.7 })
		if hit then
			Stage.Sound:Play("splash", { at = tip, pitch = 1.3, volume = 0.6 })
		end
	end
end

function Burble:Step(now: number, at: Vector3)
	local Stage = self.ctx.Stage
	local dt = clamp(now - (self.now or now), 0, 0.1)
	self.now = now
	self:_cups(now, dt, at)
	self:_carry(now, dt, at)
	self:_pip(now, dt, at)
	self:_swim(now, dt, at)
	self:_blow(now)

	-- The window rings when somebody comes down on it.
	local over = (at.X - GLASS.x) ^ 2 + (at.Z - GLASS.z) ^ 2 < GLASS.r * GLASS.r
	if at.Y > GLASS.y + 5 then
		self.air = now
	elseif over and at.Y < GLASS.y + 0.5 and now - self.air < 0.6 then
		self.air, self.peek = 0, math.max(self.peek, now + 5)
		local spot = self.frame * Vector3.new(at.X, GLASS.y, at.Z)
		Stage.Sound:Play("bell", { at = spot, pitch = 0.6 })
		Stage.Fx:Burst("bubbles", spot, { size = 2.5 })
	end

	-- The whale: breathes, and looks up when there is a reason.
	local awake = now < self.peek
	local air = 0.5 + 0.5 * sin(now * 0.9)
	self.whale:Stretch(Vector3.new(1, 1 + 0.035 * air, 1 + 0.02 * air))
	local eye = self.frame * WHALE * C(0, 0.4 * air, 0) * FACE
	self.shut:PivotTo(if awake then AWAY else eye)
	self.open:PivotTo(if awake then eye else AWAY)
	self.bright = (self.bright or 0) + ((if awake then 1 else 0) - (self.bright or 0)) * math.min(1, dt * 3)
	self.low.Brightness = 0.9 + 0.2 * air + 1.6 * self.bright
	self.sun.Brightness = 3.4 + 0.5 * sin(now * 1.3) + 0.3 * sin(now * 3.1)

	self.surface:PivotTo(self.frame * C(0, ROOF + 1.5 + 0.4 * sin(now * 0.7), 0) * A(0, now * 0.012, 0))
	for i, one in self.ducks do
		local row = one.row
		local a = row[3] + now * row[2]
		local on = C(cos(a) * row[1], ROOF + 0.4 + 0.4 * sin(now * 0.7 + i), sin(a) * row[1])
			* A(0, -a + (if row[2] > 0 then 0 else math.pi), 0)
			* A(0.05 * sin(now * 1.9 + i), 0, 0.07 * sin(now * 1.4 + i))
		one.body:PivotTo(self.frame * on)
		for k, foot in one.feet do
			local side = if k == 1 then 1 else -1
			foot:PivotTo(
				self.frame
					* on
					* C(side * 2 * row[4], -2.6 * row[4], -0.6)
					* A(0.75 * side * sin(now * 5 + i), 0, 0)
			)
		end
	end
	for i, ray in self.rays do
		-- They wander over the sand, as light does under waves.
		local a = i * 1.7 + now * (0.05 + i * 0.012)
		local far = 14 + i * 4 + 7 * sin(now * 0.17 + i * 2)
		ray:PivotTo(
			self.frame
				* C(cos(a) * far, ROOF + 1, sin(a) * far)
				* A(0.22 * sin(now * 0.33 + i), 0, 0.2 * sin(now * 0.41 + i * 2))
		)
	end
	for i, one in self.drift do
		local a = i * 2.4 + now * 0.05
		local y = -14 - i * 11 + 5 * sin(now * 0.35 + i)
		local far = 8 + i % 3 * 4
		one:PivotTo(
			self.frame
				* C(GLASS.x + cos(a) * far, y, GLASS.z + sin(a) * far)
				* A(0.2 * sin(now * 0.8 + i), a, 0.2 * cos(now * 0.7 + i))
		)
	end
	for i, one in self.kelp do
		one.thing:PivotTo(
			self.frame * one.at * A(0.05 * sin(now * 0.8 + i), 0, 0.08 * sin(now * 0.6 + i * 1.3))
		)
	end
	if now > (self.rise or 0) then -- out of the deep, small ones
		self.rise = now + 3.5
		local a = now * 2.3
		Stage.Fx:Burst(
			"bubbles",
			self.frame * Vector3.new(GLASS.x + cos(a) * 7, -6, GLASS.z + sin(a) * 7),
			{ size = 1.4 }
		)
	end
end

function Burble:Destroy()
	for _, one in self.bubbles do
		one.deck.y = Deep.AWAY
	end
	for _, part in self.own do
		part:Destroy()
	end
	table.clear(self.own)
end

return Burble
