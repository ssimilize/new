--[[
	Hatch: the egg comes off the back, three taps, and somebody made of what the land is made of looks up at me.

		local hatch = Hatch.new(ctx, { egg, from = cframe, k, land, stuff, line, coat, at = Vector3, open = fn() -> born | nil, over = fn(ok) })
		hatch:Tap()              also from a finger, a key, or by itself after a while
		hatch:Step(dt) -> boolean     false: it is over          hatch:Destroy()
		Hatch.show(ctx, toys, born, at)      what somebody near me has hatched: shells fly, there it is, hearts

	States, a function each: hop (off the back), sit (three taps), glow (half a second), born (its gag, then it finds me).
	Every stuff is born in its own way: Gags. The server is asked with the first tap; the third one waits for its answer.
	Whoever walks away gets the short show: no camera, it opens by itself.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)

local Egg = require(script.Parent.Egg)
local Me = require(script.Parent.Me)
local Toys = require(script.Parent.Toys)

type Any = any

local Hatch = {}
Hatch.__index = Hatch

local K = 0.92
local HOP = 0.75
local PATIENT, HURRIED = 2.6, 0.35
local GLOW = 0.55
local LONG, SHORT = 6.4, 2.6
local STEP = 2 ^ (2 / 12)
local STUDS = 2 -- a newborn is a kitten
local GAG = 1.7 -- seconds until it looks for me
local WAITS = 12 -- seconds for the server
local FLAT = Vector3.new(1, 0, 1)

local rng = Rng.new()
Hatch.STUDS = STUDS

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local landOf: { [string]: string } = {}
for _, row in Lands.List do
	landOf[row.stuff] = row.id
end

-- ─── Nine ways to be born ────────────────────────────────────────────────────────────
-- fn(ctx, body, place, own) once; a function that comes back is called every frame with the seconds since.

local Gags: { [string]: (Any, Any, CFrame) -> any } = {}

function Gags.ink(ctx, body, place)
	-- A blot falls out, and shakes itself into somebody.
	body:Squash(0.9)
	ctx.Stage.Fx:Burst("splat", place.Position, { colour = Color3.fromRGB(43, 30, 60), size = 1.1 })
	ctx.Stage.Sound:Play("splat", { at = place.Position })
	return function(time, step)
		if step(0.5) then
			body:Do("shake")
			ctx.Stage.Fx:Burst(
				"splash",
				place.Position + Vector3.yAxis,
				{ colour = Color3.fromRGB(43, 30, 60), size = 0.8 }
			)
		end
	end
end

function Gags.jelly(ctx, body, place)
	-- It cannot stop bouncing. Each time is lower.
	return function(time, step)
		for index, at in { 0, 0.5, 0.92, 1.26 } do
			if step(at) then
				local high = ({ 3.4, 2.2, 1.3, 0.6 })[index]
				body:Do("jump", { to = place.Position, height = high, seconds = 0.2 + 0.09 * high })
				body:Squash(0.5 / index)
				ctx.Stage.Sound:Play("bounce", { at = place.Position, pitch = 1 + 0.18 * index })
			end
		end
	end
end

function Gags.clay(ctx, body, place)
	-- It comes out as a pancake, and pulls itself up.
	body:Squash(1)
	ctx.Stage.Sound:Play("thud", { at = place.Position, pitch = 1.5 })
	return function(time, step)
		if time < 0.7 then
			body:Squash(0.9)
		elseif step(0.72) then
			body:Squash(-0.7)
			ctx.Stage.Sound:Play("pop", { at = place.Position, pitch = 0.8 })
		end
	end
end

function Gags.plush(ctx, body, place)
	return function(time, step)
		if step(0.35) then
			body:Do("sneeze")
		elseif step(0.75) then
			-- half of its stuffing
			ctx.Stage.Fx:Burst("feathers", place.Position + Vector3.yAxis, { size = 1.3, craft = "plush" })
			ctx.Stage.Sound:Play("sneeze", { at = place.Position, pitch = 1.5 })
		elseif step(1.1) then
			body:Do("tumble")
		end
	end
end

function Gags.foil(ctx, body, place)
	-- Blown up like a balloon, a little too far.
	body:Resize(STUDS * 0.45, 0)
	return function(time, step)
		for index, at in { 0.1, 0.45, 0.8 } do
			if step(at) then
				body:Resize(STUDS * ({ 0.7, 1, 1.5 })[index], 0.25)
				ctx.Stage.Sound:Play("squeak", { at = place.Position, pitch = 0.8 + 0.25 * index })
			end
		end
		if step(1.2) then
			body:Resize(STUDS, 0.3)
			body:Squash(-0.3)
			ctx.Stage.Sound:Play("deflate", { at = place.Position, pitch = 1.4 })
		end
	end
end

function Gags.paint(ctx, body, place)
	-- Still wet.
	return function(time, step)
		if step(0.3) then
			body:Do("shake")
		end
		for index, at in { 0.45, 0.65, 0.85 } do
			if step(at) then
				ctx.Stage.Fx:Burst("paint", place.Position + Vector3.yAxis, {
					colour = Color3.fromHSV(({ 0.95, 0.55, 0.35 })[index], 0.6, 1),
					size = 0.9,
				})
				ctx.Stage.Sound:Play(
					"splat",
					{ at = place.Position, pitch = 1.1 + 0.15 * index, volume = 0.6 }
				)
			end
		end
	end
end

function Gags.film(ctx, body, place)
	-- The same take three times, until it is good.
	return function(time, step)
		for index, at in { 0, 0.45, 0.9 } do
			if step(at) then
				body:Place(place)
				body:Do(
					"jump",
					{ to = (place * CFrame.new(0, 0, -1)).Position, height = 1.6, seconds = 0.34 }
				)
				ctx.Stage.Sound:Play("click", { at = place.Position, pitch = 0.9 + 0.1 * index })
				ctx.Stage.Fx:Burst(
					"ring",
					place.Position + Vector3.yAxis,
					{ colour = Color3.new(1, 1, 1), size = 0.5 }
				)
			end
		end
	end
end

function Gags.fluff(ctx, body, place)
	-- A ball of wool. Then it has eyes.
	body:Squash(0.7)
	ctx.Stage.Fx:Burst(
		"feathers",
		place.Position + Vector3.yAxis,
		{ size = 1.5, craft = "fluff", colour = Color3.new(1, 1, 1) }
	)
	return function(time, step)
		if step(0.1) then
			body:Do("curl", { seconds = 0.9 })
		elseif step(1.05) then
			body:Do("stretch")
			ctx.Stage.Sound:Play("yawn", { at = place.Position, pitch = 1.6 })
		end
	end
end

function Gags.moon(ctx, body, place)
	-- Nobody has told it to come down.
	return function(time)
		local up = math.sin(math.clamp(time / GAG, 0, 1) * math.pi)
		body:Place(
			place
				* CFrame.new(0, 2.4 * up, 0)
				* CFrame.Angles(0.25 * up * math.sin(time * 3), 0, 0.2 * up * math.sin(time * 2))
		)
		if time < GAG and rng:Next() < 0.08 then
			ctx.Stage.Fx:Burst(
				"sparkle",
				body.place.Position,
				{ size = 0.5, colour = Color3.fromRGB(190, 214, 255) }
			)
		end
	end
end
Hatch.Gags = Gags

-- step(at): true once, in the frame that passes this second
local function clock(): (number) -> (number) -> boolean
	local last = -1
	return function(time)
		local from = last
		last = time
		return function(at)
			return at > from and at <= time
		end
	end
end

local function newborn(ctx: Any, born: Any, place: CFrame, own: boolean): (Any, () -> ())
	local body = ctx.Critters.New({
		line = born.line,
		form = 1,
		size = STUDS,
		coat = born.coat or nil,
		stuff = born.stuff,
		own = own,
		still = true,
	})
	body:Place(place)
	body:Mood("excited")
	if not born.cap then
		return body, function() end
	end
	-- It keeps its cap on. The recipe is in the measure of the egg: the brim, 2.7 wide, at y 1.
	local eyes = body.rig and body.rig.eyes
	local apart = if eyes then (eyes[1].at - eyes[2].at).Magnitude else 0.3
	local wide = math.clamp(apart * 1.75, 0.3, 0.75) * body.body.k
	local scale = math.max(0.08, wide / 2.7)
	local Kit = ctx.World.Kit
	local cap = Kit:Put("nest/cap", place, { scale = scale, parent = body.model })
	local letGo = body:Attach(cap, "head", CFrame.new(0, -0.9 * scale, 0))
	return body, function()
		if not body.gone then
			letGo()
			Kit:Drop(cap)
		end
	end
end

local function shells(toys: Any, at: CFrame, k: number, land: string, floor: number)
	local side = if rng:Next() < 0.5 then -1 else 1
	toys:Add(
		{ recipe = land .. "/egg_cup", half = "cup", scale = k, floor = floor },
		at,
		Vector3.new(-side * 5, 6, 3)
	)
	toys:Add(
		{ recipe = land .. "/egg_top", half = "top", scale = k, floor = floor },
		at,
		Vector3.new(side * 6, 24, -4)
	)
end

local function burst(ctx: Any, middle: Vector3, land: string)
	local colour = Egg.glow(land)
	ctx.Stage.Moment("hatch", middle, { size = 0.9, colour = colour })
	ctx.Stage.Fx:Burst("dust", middle, { craft = land, size = 1.3 })
	ctx.Stage.Fx:Burst("shatter", middle, { colour = colour, size = 0.9, craft = land })
end

-- ─── Mine ────────────────────────────────────────────────────────────────────────────

function Hatch.new(ctx: Any, what: Any): Any
	local self: Any = setmetatable({
		_ctx = ctx,
		_what = what,
		_egg = what.egg,
		_state = "hop",
		_time = 0,
		_idle = 0,
		_taps = 0,
		_toys = Toys.new(ctx),
		State = "hop",
	}, Hatch)
	local at = what.at
	local floor = Me.floor(ctx, at.X, at.Z)
	self._floor = floor
	local seat = Vector3.new(at.X, floor + 2 * K - 0.05, at.Z)
	local feet = Me.feet(ctx)
	local me = feet and feet.Position or seat + Vector3.zAxis * 5
	self._from = what.from
	-- Its face looks a little past me, to the camera that stands beside me.
	local way = (me - seat) * FLAT
	way = if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis
	self._way = CFrame.Angles(0, -0.55, 0):VectorToWorldSpace(way)
	self._seat = CFrame.lookAt(seat, seat - self._way) -- the face is +z
	what.egg:Look(landOf[what.stuff], 3)
	what.egg.Quiet = true
	ctx.World.Kit:Expect({
		landOf[what.stuff] .. "/egg_top",
		landOf[what.stuff] .. "/egg_cup",
		"toon/egg_crack2",
		"toon/egg_crack3",
		"toon/egg_rays",
	}, 60)
	task.spawn(ctx.Critters.Preload, what.line, 1) -- its body may have to be read first; the show does not wait
	ctx.Stage.Sound:Play("jump", { at = what.egg.Host, pitch = 1.3 })
	self:_film()
	return self
end

function Hatch:_film()
	local ctx = self._ctx
	local Mount = ctx:Get("Mount")
	if Mount then
		Mount:Take("nests")
	end
	local Hud = ctx:Get("Hud")
	if Hud then
		Hud:Quiet("nests", true)
	end
	self._held = true
	local near, time = 0, 0
	self._camera = ctx.Stage.Camera:Take({
		name = "Nests.Hatch",
		priority = 50,
		blend = 0.7,
		film = true,
		-- the egg, on its way from the back too; then the one who came out of it
		subject = function()
			local body = self._body
			if body and not body.gone then
				return body.place.Position + Vector3.new(0, STUDS / 2, 0), STUDS
			end
			return if self._egg then self._egg.Host.Position else self._seat.Position, 4 * K
		end,
		step = function(dt)
			time += dt
			local goal = if self._state == "hop"
				then 0
				elseif
					self._state == "born"
				then (if self._time > GAG then 1.65 else 0.8) -- it looks at me for the first time: close, half of the picture
				else 0.3 + 0.23 * self._taps
			near += (goal - near) * math.min(1, dt * 3.4)
			local look = self._seat.Position + Vector3.new(0, 0.1, 0)
			if self._body and not self._body.gone then
				-- the picture finds the one who came out; its hops are its own
				local at = self._body.place.Position * FLAT + Vector3.new(0, self._floor + 0.9, 0)
				self._her = if self._her then self._her:Lerp(at, math.min(1, dt * 4)) else look
				look = look:Lerp(self._her, smooth((self._time - 0.3) / 0.8))
			end
			local away = 12 - 4.6 * near
			local eye = look
				+ self._way * away
				+ Vector3.new(0, 2.6 - 0.9 * near + 0.12 * math.sin(time * 0.9), 0)
			return CFrame.lookAt(eye, look), 48
		end,
	})
	self._glass = ctx.UI.Glass({
		Keys = { "Space", "ButtonA", "ButtonX", "E", "Return" },
		Down = function(finger)
			finger.taken = true
			self:Tap()
		end,
		Move = function(finger)
			if finger.Moved.Magnitude > 60 and finger.Seconds > 0.15 then
				self:_letGo(0.5) -- a thumb on its way somewhere else
			end
		end,
	})
end

function Hatch:_letGo(seconds: number)
	if not self._held then
		return
	end
	self._held = false
	self._quick = true
	self._glass()
	self._camera:Release(seconds)
	local Mount, Hud = self._ctx:Get("Mount"), self._ctx:Get("Hud")
	if Mount then
		Mount:Give("nests")
	end
	if Hud then
		Hud:Quiet("nests", false)
	end
end

function Hatch:_ask()
	if self._asked then
		return
	end
	self._asked = true
	task.spawn(function()
		self._born = self._what.open()
		if not self._born then
			self._refused = true
		end
	end)
end

function Hatch:Tap()
	if self._state == "hop" then
		self._early = true
	elseif self._state == "sit" then
		self:_crack()
	elseif self._state == "born" and self._time > GAG then
		self._time = math.max(self._time, LONG - 0.9)
	end
end

function Hatch:_crack()
	local ctx, egg = self._ctx, self._egg
	self:_ask()
	self._idle = 0
	if self._taps == 2 and not self._born then
		-- Nobody knows yet who it is. Somebody in there giggles.
		egg:Touch(workspace.CurrentCamera.CFrame.Position)
		return
	end
	self._taps += 1
	egg:Crack(self._taps)
	egg:Hop(0.3 + 0.15 * self._taps)
	egg:Shake(0.2 * self._taps)
	ctx.Stage.Moment(
		"crack",
		egg.Host,
		{ size = K * (0.7 + 0.25 * self._taps), pitch = STEP ^ (self._taps * 2 - 2) }
	)
	if self._taps == 3 then
		self._state, self._time = "glow", 0
		egg:Shake(1)
		ctx.Stage.Sound:Play("charge", { at = egg.Host, pitch = 1.15 })
	end
end

local States: { [string]: (Any, number) -> any } = {}

function States.hop(self: Any)
	local u = math.min(1, self._time / HOP)
	local from, to = self._from, self._seat
	local flat = from.Position:Lerp(to.Position, u)
	local at = flat + Vector3.new(0, 9 * u * (1 - u), 0)
	local k = self._what.k + (K - self._what.k) * smooth(u)
	-- Once over its head, and it stands.
	local turn = from.Rotation:Lerp(to.Rotation, smooth(u)) * CFrame.Angles(2 * math.pi * smooth(u), 0, 0)
	self._egg:Place(CFrame.new(at) * turn, k)
	if u >= 1 then
		self._state, self._time = "sit", 0
		self._egg:Squash(-4)
		self._ctx.Stage.Sound:Play("land", { at = self._egg.Host, pitch = 1.4, volume = 0.7 })
		self._ctx.Stage.Fx:Burst("dust", Vector3.new(to.X, self._floor, to.Z), { size = 0.8 })
		if self._early then
			self:_crack()
		end
	end
end

function States.sit(self: Any, dt: number)
	self._idle += dt
	self._egg:Place(self._seat, K)
	if self._refused or (self._time > WAITS and not self._born) then
		self:_end(false)
	elseif self._idle >= (if self._quick then HURRIED else PATIENT) and (self._taps < 2 or self._born) then
		self:_crack()
	end
end

function States.glow(self: Any)
	self._egg:Place(self._seat, K)
	if self._time < GLOW then
		return
	end
	local ctx, born = self._ctx, self._born
	local land = landOf[born.stuff]
	local at = self._seat
	self._egg:Destroy()
	self._egg = nil
	self._state, self._time = "born", 0
	burst(ctx, at.Position, land)
	shells(self._toys, at, K, land, self._floor)
	local feet = CFrame.new(at.X, self._floor, at.Z) * at.Rotation * CFrame.Angles(0, math.pi, 0) -- a critter looks to -z
	self._place = feet
	self._body, self._uncap = newborn(ctx, born, feet, true)
	self._clock = clock()
	self._gag = Gags[born.stuff](ctx, self._body, feet)
	ctx.Cue:Publish("Hatched", born)
end

function States.born(self: Any)
	local ctx, body, time = self._ctx, self._body, self._time
	local step = self._clock(time)
	if time < GAG and self._gag then
		self._gag(time, step)
	end
	local hero = Me.hero(ctx)
	local function face(): Vector3
		if hero and hero:Ready() then
			return hero:Head().Position
		end
		local feet = Me.feet(ctx)
		return if feet then feet.Position + Vector3.new(0, 4, 0) else self._seat.Position
	end
	if step(GAG) then
		-- It looks up. That is me.
		body:LookAt(face)
		ctx.Stage.Sound:Voice(self._born.line, "surprised", { kg = 1, at = body.place.Position })
	elseif step(GAG + 0.9) then
		body:Mood("happy")
		body:Do("cheer")
		ctx.Stage.Fx:Burst("hearts", body:Anchor("head"), { size = 0.9 })
		ctx.Stage.Sound:Play("heart", { at = body.place.Position })
		if hero then
			hero:Feel("love")
		end
	elseif step(GAG + 2.2) then
		local feet = Me.feet(ctx)
		if feet then
			local way = (feet.Position - body.place.Position) * FLAT
			if way.Magnitude > 3 and way.Magnitude < 60 then
				body:WalkTo(feet.Position - way.Unit * 2.2 + Vector3.new(0, 0, 0), { speed = "run" })
			end
		end
	end
	if time >= (if self._quick then SHORT + GAG else LONG) then
		self:_end(true)
	end
end

function Hatch:_end(ok: boolean)
	if self.Over then
		return
	end
	self.Over = true
	self:_letGo(0.9)
	if self._body and not self._body.gone then
		-- From here on it walks with me, or waits at home: friends shows it.
		self._ctx.Stage.Fx:Burst("poof", self._body.place.Position + Vector3.yAxis, { size = 0.6 })
		self._ctx.Stage.Fx:Burst("hearts", self._body.place.Position + Vector3.yAxis, { size = 0.6 })
		self._uncap()
		self._body:Destroy()
	end
	if self._egg then
		self._egg:Destroy()
		self._egg = nil
	end
	self._what.over(ok)
end

function Hatch:Step(dt: number): boolean
	self._toys:Step(dt)
	if self.Over then
		return #self._toys._list > 0
	end
	self._time += dt
	if self._egg then
		self._egg:Step(dt)
	end
	local hero = Me.hero(self._ctx)
	if hero then
		hero:LookAt(
			if self._body and not self._body.gone then self._body.place.Position else self._seat.Position
		)
	end
	States[self._state](self, dt)
	self.State = self._state
	if self.Over and hero then
		hero:LookAt(nil)
	end
	return true
end

function Hatch:Destroy()
	self:_end(true)
	self._toys:Destroy()
end

-- ─── Somebody else's ─────────────────────────────────────────────────────────────────

function Hatch.show(ctx: Any, born: Any): Any
	local floor = Me.floor(ctx, born.x, born.z)
	local at = Vector3.new(born.x, floor, born.z)
	local user = Me.feet(ctx, born.user)
	local way = user and user.LookVector * FLAT or Vector3.zAxis
	way = if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis
	local place = CFrame.lookAt(at + way * 6, at)
	local land = landOf[born.stuff]
	local toys = Toys.new(ctx)
	burst(ctx, place.Position + Vector3.yAxis * 1.8, land)
	shells(toys, place * CFrame.new(0, 2 * K, 0), K, land, floor)
	local body, uncap = newborn(ctx, born, place, false)
	local tick = clock()
	local gag = Gags[born.stuff](ctx, body, place)
	local time = 0
	local show = {}
	function show.Step(_, dt: number): boolean
		time += dt
		toys:Step(dt)
		if body.gone then
			return #toys._list > 0
		end
		local step = tick(time)
		if time < GAG and gag then
			gag(time, step)
		elseif step(GAG + 0.4) then
			body:Do("cheer")
			ctx.Stage.Fx:Burst("hearts", body:Anchor("head"), { size = 0.8 })
		elseif time > GAG + 2.6 then
			ctx.Stage.Fx:Burst("poof", body.place.Position + Vector3.yAxis, { size = 0.6 })
			uncap()
			body:Destroy()
		end
		return true
	end
	function show.Destroy()
		if not body.gone then
			uncap()
			body:Destroy()
		end
		toys:Destroy()
	end
	return show
end

return Hatch
