--[[
	Farewell: the whole show of one birth on the own ranch, from her leap onto the plank to the newborn on the grass.

		local show = Farewell.new(ctx, {
			plot, line, name, critter,          critter = her body, borrowed from the pets
			studs, plank,                       how tall she is; the biggest body that stands on the plank
			rank,                               her new one
			at = fn() -> CFrame                 where her picture belongs (the slot may still come from the server)
			launch = fn(rider)                  she stands on the plank: the others may run now
			known = fn() -> "born" | "off" | nil     what the server says
			draw = fn()                         the picture of the kit takes the place of the drawn one
			say = fn(title | nil, below)        words at the foot of the screen
			ended = fn(born)                    everything is as before
		})
		show:Step(dt)   show:Tap()   show:Cancel()   show:Destroy()

	The acts, each a function of the same name; `clock` runs in stage time since the act began:
		come     she leaves her meadow and lands on the light end; dusk falls
		wait     the seesaw's own show runs: friends, drum, bang (rider:Pose("fly") ends it)
		rise     into the night, smaller and smaller, to the place of her picture; there she turns round and waves
		burst    she closes into a ball of light and bursts; the picture is drawn, she opens her eyes and winks
		stay     nothing happens. That is on purpose. A tap goes on
		fall     the new star lets go of an egg, the camera comes home with it
		egg      two cracks, a hatch, the night goes
		love     the kitten: a jump, a sneeze, a wave. A tap ends it
		back     the server says nothing came of it, or never says anything: she floats home as heavy as she was
	She does not burst before the server has said that she is born: whatever happens, nobody sees a pet go that is still there.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Lines = require(ReplicatedStorage.Content.Lines)
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Bin = require(ReplicatedStorage.Packages.Bin)
local Ease = require(ReplicatedStorage.Packages.Ease)

local Drawing = require(script.Parent.Drawing)

local Farewell = {}
Farewell.__index = Farewell

local LEAP = 1.9 -- seconds from the meadow to the plank
local RISE = 2.9
local WAVE = 1.5
local PATIENT = 9 -- seconds she waves without a word from the server
local LIGHT = 1.25 -- she closes and bursts; the burst is at 0.74 of it, with the flash of the moment
local OPEN = 0.925
local STAY = 3.4
local FALL = 2.1
local NEST = Vector3.new(9, 0, -9) -- where the egg comes down, in front of the seesaw
local LOW, HIGH = Vector3.new(20, 5, 40), Vector3.new(4, 58, 26) -- the camera, while she rises and once she is up there
local SCALE = 0.9 -- of the egg: she is 2 studs, it is 4

function Farewell.new(ctx: any, o: any): any
	local self: any = setmetatable({
		ctx = ctx,
		o = o,
		bin = Bin.new(),
		act = "come",
		clock = 0,
		over = false,
		born = false,
	}, Farewell)
	local row = Lines.ById[o.line]
	self.glow = row.glow
	local mark = Instance.new("Part") -- what the effects hang on
	mark.Name = "Star"
	mark.Anchored, mark.CanCollide, mark.CanQuery, mark.CanTouch = true, false, false, false
	mark.Transparency, mark.Size, mark.CastShadow = 1, Vector3.one, false
	mark.Parent = workspace
	self.mark = self.bin:Add(mark)

	local low = Ranch.ends(o.plank)
	local body = o.critter
	body:Stop()
	self.home = body.place
	self.low = (o.plot * CFrame.new(low)).Position
	self.from = body.place.Position
	ctx.UI.Hud:Only("Starbirth", { "starbirth.words" })
	self.night = ctx.Stage.Light:Push("birth", nil, 2.6)
	ctx.Stage.Band:Energy(0.2)
	ctx.Stage.Band:Hush({ chord = true })
	body:Do("jump", {
		seconds = LEAP,
		from = self.from,
		to = self.low,
		crouch = 0.7,
		height = 8 + 0.4 * o.studs,
	})
	ctx.Stage.Sound:Play("bend", { at = self.from, pitch = 0.5, volume = 0.9 })
	self:_film()
	return self
end

local function to(self: any, act: string)
	self.act, self.clock, self.said = act, 0, nil
end

-- ─── Camera ──────────────────────────────────────────────────────────────────────────

-- One camera for all of it but the launch itself. `eye` and `aim` glide, so no act has a cut.
function Farewell:_film()
	local plot = self.o.plot
	local function shot(): (Vector3, Vector3, number)
		local act, t = self.act, self.clock
		local her = self.o.critter.place.Position
		local h = self.o.studs
		if act == "come" or act == "wait" then
			local eye = plot * Vector3.new(66, 5 + h * 0.12, 6)
			return eye, her + Vector3.yAxis * h * 0.42, 58
		elseif act == "rise" or act == "back" then
			-- From the grass up over the heads of her friends, through a longer and longer lens.
			local far = (her - self.low).Magnitude
			local eye = plot * LOW:Lerp(HIGH, Ease.inOutSine(math.clamp(far / 90, 0, 1)))
			return eye, her + Vector3.yAxis * h * 0.45, 64 - 42 * Ease.inOutSine(math.clamp(far / 230, 0, 1))
		elseif act == "burst" or act == "stay" then
			local eye = plot * HIGH
			local drift = if act == "stay" then 2 * Ease.inOutSine(math.clamp(t / STAY, 0, 1)) else 0
			return eye, self.at.Position - self.at.UpVector * 7, 23 + drift
		end
		-- The egg and the newborn: low, close, the seesaw behind them.
		local spot = plot * NEST
		local near = plot * (NEST + Vector3.new(-3.6, 2.7, 9.5))
		if act == "fall" then
			local u = Ease.inOutSine(math.clamp(t / FALL, 0, 1))
			local eye = (plot * HIGH):Lerp(near, u ^ 1.5)
			return eye, self.mark.Position, 25 + 27 * u
		end
		return near,
			spot + Vector3.yAxis * (if act == "love" then 0.35 else 1.6),
			46 - (if act == "love" then 6 * math.min(1, t / 2) else 0)
	end
	self.camera = self.ctx.Stage.Camera:Take({
		name = "Starbirth",
		priority = 25,
		blend = 0.7,
		step = function()
			local eye, aim, fov = shot()
			return CFrame.lookAt(eye, aim), fov, nil
		end,
	})
end

function Farewell:_letGo(seconds: number)
	if self.camera then
		self.camera:Release(seconds)
		self.camera = nil
	end
end

-- ─── She stands on the light end ─────────────────────────────────────────────────────

function Farewell:_come()
	if self.clock < LEAP then
		return
	end
	local ctx, o = self.ctx, self.o
	local body = o.critter
	body:Place(CFrame.new(self.low) * body.place.Rotation)
	ctx.Stage.Moment("land.giant", self.low, { size = math.clamp(o.studs / 12, 1, 2.6), ground = o.plot.Y })
	ctx.Critters.Thump(self.low, 0.9)
	to(self, "wait")
	body:Quiet(true)
	self:_letGo(0.5)
	local rider = { Studs = o.studs }
	rider.Place = function(_, cframe: CFrame)
		if self.act == "wait" and not body.gone then
			body:Place(cframe)
		end
	end
	rider.Pose = function(_, pose: string)
		if pose == "fly" and self.act == "wait" then
			self:_go()
		elseif pose == "brace" then
			body:Do("curl", { seconds = 0.5 })
		end
	end
	o.launch(rider)
end

-- A friend has landed on the other end, or the player has drummed: she waves back.
function Farewell:Cheer(loud: boolean)
	local body = self.o.critter
	if self.act == "wait" and not body.gone then
		body:Squash(if loud then 0.3 else 0.12)
		if loud and not body:Doing() then
			body:Do("wave", { seconds = 0.8 })
		end
	end
end

-- ─── Into the night ──────────────────────────────────────────────────────────────────

function Farewell:_go()
	local ctx = self.ctx
	to(self, "rise")
	local body = self.o.critter
	self.from = body.place.Position
	self.turn = body.place.Rotation
	self.at = self.o.at()
	body:Do("fly")
	-- On top once more: the evening of the ranch may have begun meanwhile.
	self.night = ctx.Stage.Light:Push("birth", nil, 0.7)
	self.tail = ctx.Stage.Fx:Loop(
		"comet",
		self.mark,
		{ size = math.clamp(self.o.studs / 6, 1.5, 6), colour = self.glow }
	)
	self.bin:Add(function()
		self:_tail()
	end)
	self:_film()
	self.glass = ctx.UI.Glass({
		Keys = { "Space", "ButtonA" },
		Down = function()
			self:Tap()
		end,
	})
end

function Farewell:_tail()
	if self.tail then
		self.tail:Stop()
		self.tail = nil
	end
end

-- Where she is on her way: straight up first, then in a long bow to her place.
local function way(from: Vector3, over: Vector3, goal: Vector3, u: number): Vector3
	return from:Lerp(over, u):Lerp(over:Lerp(goal, u), u)
end

function Farewell:_rise()
	local ctx, body = self.ctx, self.o.critter
	local t = self.clock
	-- The server may give her another place than we thought.
	self.at = self.o.at()
	-- Her middle, not her feet, belongs into the middle of the picture.
	local goal = self.at.Position - Vector3.yAxis * self.o.studs * 0.5
	local over = Vector3.new(self.from.X, self.from.Y + (goal.Y - self.from.Y) * 0.9, self.from.Z)
	local u = Ease.outCubic(math.clamp(t / RISE, 0, 1))
	local here = way(self.from, over, goal, u)
	local round = Ease.inOutSine(math.clamp((t - RISE * 0.55) / 0.9, 0, 1))
	local facing = CFrame.lookAt(Vector3.zero, (self.o.plot.Position - here) * Vector3.new(1, 0, 1))
	if t >= RISE then
		here += Vector3.yAxis * math.sin((t - RISE) * 2.2) * 1.2
	end
	body:Place(
		CFrame.new(here) * self.turn:Lerp(facing.Rotation, round) * CFrame.Angles(0, (1 - round) * t * 1.4, 0)
	)
	self.mark.CFrame = CFrame.new(here + Vector3.yAxis * self.o.studs * 0.4)
	if self.tail then
		self.tail:Set(math.clamp(1.1 - u, 0.12, 1))
	end
	if t >= RISE - 0.5 and not self.waved then
		self.waved = true
		body:Do("wave", { seconds = 1.4 })
		ctx.Stage.Band:Hush({ chord = true })
	end
	if t < RISE + WAVE then
		return
	end
	local known = self.o.known()
	if known == "born" then
		return self:_open()
	elseif known == "off" or t > RISE + PATIENT then
		to(self, "back")
		return
	end
	if not body:Doing() then
		body:Do("wave", { seconds = 1.4 })
	end
end

-- ─── The picture ─────────────────────────────────────────────────────────────────────

function Farewell:_open()
	local ctx, o = self.ctx, self.o
	self.born = true
	to(self, "burst")
	self:_tail()
	local middle = self.at.Position
	ctx.Stage.Moment("birth", middle, { colour = self.glow, size = math.clamp(o.studs / 5, 3, 9) })
	-- She is the newborn from the burst on: 2 studs at 250 studs from here, nobody sees her.
	o.critter:Evolve(1, { kg = Laws.NEWBORN_KG, seconds = LIGHT })
	o.critter:Rank(o.rank)
end

function Farewell:_burst(dt: number)
	local ctx, o = self.ctx, self.o
	local t = self.clock
	if t < OPEN then
		return
	end
	if not self.drawing then
		-- The moment brought a night of the same name and takes it away again: ours goes on.
		self.night = ctx.Stage.Light:Push("birth", nil, 0.7)
		self.drawing = self.bin:Add(Drawing.new(ctx, self.at, o.line, self.glow))
		ctx.Stage.Fx:Burst("stars", self.at.Position, { size = 12, colour = self.glow, count = 2 })
	end
	self.drawing:Step(dt)
	if self.drawing.done then
		o.draw()
		self.drawing:Destroy()
		ctx.Stage.Fx:Burst("ring", self.at.Position, { size = 14, normal = self.at.LookVector })
		ctx.Stage.Sound:Play("fanfare", { volume = 0.7 })
		ctx.Stage.Buzz("medium")
		o.say({ "%s is in the stars now", o.name }, "Everybody can see her, and she stays for good.")
		to(self, "stay")
	end
end

function Farewell:_stay()
	if self.clock < STAY then
		return
	end
	local ctx, o = self.ctx, self.o
	o.say(nil)
	to(self, "fall")
	self.egg = ctx.World.Kit:Put("birth/egg", self.at, { scale = SCALE, shadow = true })
	self.bin:Add(function()
		self:_shells()
	end)
	self.mark.CFrame = self.at
	self.tail = ctx.Stage.Fx:Loop("comet", self.mark, { size = 1.4, colour = self.glow })
	ctx.Stage.Sound:Play("fall")
end

function Farewell:_shells()
	for _, name in { "egg", "cup", "top" } do
		if self[name] then
			self.ctx.World.Kit:Drop(self[name])
			self[name] = nil
		end
	end
end

-- ─── Home again ──────────────────────────────────────────────────────────────────────

function Farewell:_fall()
	local ctx, plot = self.ctx, self.o.plot
	local ground = plot * NEST
	local rest = ground + Vector3.yAxis * 2 * SCALE
	local u = math.clamp(self.clock / FALL, 0, 1)
	local over = ground + Vector3.yAxis * 90
	local here = way(self.at.Position, over, rest, Ease.inOutSine(u))
	local spin = CFrame.Angles(self.clock * 7 * (1 - u), self.clock * 3, 0)
	self.mark.CFrame = CFrame.new(here)
	self.egg:PivotTo(CFrame.new(here) * spin:Lerp(self:_front(rest).Rotation, u ^ 3))
	if u < 1 then
		return
	end
	self:_tail()
	to(self, "egg")
	self.steps = 0
	self.egg:PivotTo(self:_front(rest))
	ctx.Stage.Moment("land.light", ground, { size = 1.4, ground = plot.Y })
	ctx.Stage.Fx:Burst("stars", rest, { size = 2, colour = self.glow })
	-- She waits inside.
	self.o.critter:Stop()
	self.o.critter:Place(CFrame.new(ground) * self:_front(rest).Rotation * CFrame.Angles(0, math.pi, 0))
end

-- The face of the egg (+z) looks at the camera.
function Farewell:_front(at: Vector3): CFrame
	local eye = self.o.plot * (NEST + Vector3.new(-3.6, 0, 9.5))
	local flat = Vector3.new(eye.X - at.X, 0, eye.Z - at.Z)
	return CFrame.lookAt(at, at - flat)
end

local CRACKS = { 0.7, 1.25, 1.75 }

function Farewell:_egg()
	local ctx, plot = self.ctx, self.o.plot
	local t = self.clock
	local rest = plot * NEST + Vector3.yAxis * 2 * SCALE
	-- It rocks after every knock from inside.
	local last = CRACKS[self.steps] or 0
	local rock = math.sin((t - last) * 22) * math.exp(-(t - last) * 6) * 0.16
	self.egg:PivotTo(
		self:_front(rest)
			* CFrame.new(0, -2 * SCALE, 0)
			* CFrame.Angles(0, 0, rock)
			* CFrame.new(0, 2 * SCALE, 0)
	)
	local next = CRACKS[self.steps + 1]
	if not next or t < next then
		return
	end
	self.steps += 1
	if self.steps < #CRACKS then
		ctx.Stage.Moment("crack", rest, { colour = self.glow, pitch = 1 + 0.15 * self.steps })
		return
	end
	-- Out. The night goes with the shell: it is a new day.
	self:_hatch(rest)
end

function Farewell:_hatch(rest: Vector3)
	local ctx, o = self.ctx, self.o
	local Kit = ctx.World.Kit
	local front = self:_front(rest)
	ctx.Stage.Moment("hatch", rest, { colour = self.glow, size = 1.3 })
	self:_shells()
	self.cup = Kit:Put("birth/egg_cup", front, { scale = SCALE, shadow = true })
	self.top = Kit:Put("birth/egg_top", front, { scale = SCALE, shadow = true })
	self.night:Release(3)
	self.night = nil
	local body = o.critter
	body:Quiet(false)
	local eye = o.plot * (NEST + Vector3.new(-3.6, 0, 9.5))
	local out = o.plot * NEST + (eye - o.plot * NEST).Unit * 3.4
	self.out = Vector3.new(out.X, o.plot.Y, out.Z)
	body:Place(CFrame.lookAt(o.plot * NEST + Vector3.yAxis * 0.6, Vector3.new(eye.X, o.plot.Y + 0.6, eye.Z)))
	body:Do("jump", { to = self.out, height = 3.2, seconds = 0.8 }):Then(function(jump: any)
		if jump.Cut or body.gone or self.act ~= "love" then
			return
		end
		body:Do("sneeze"):Then(function()
			if body.gone or self.act ~= "love" then
				return
			end
			body:LookAt(eye + Vector3.yAxis * 2.7)
			body:Do("wave", { seconds = 1.6 })
			ctx.Stage.Fx:Burst("hearts", body:Anchor("head"), { size = 0.9 })
		end)
		ctx.Stage.Fx:Burst("stars", body:Anchor("mouth"), { size = 1.2, colour = self.glow })
	end)
	to(self, "love")
	o.say(
		{ "%s is home again!", o.name },
		{ "Every star makes her grow %s times as fast now.", tostring(4 ^ o.rank) }
	)
end

function Farewell:_love()
	local t = self.clock
	if self.top then
		-- The upper half flies off, tumbles and lies on the grass.
		local u = math.min(1, t / 0.9)
		local start = self:_front(self.o.plot * NEST + Vector3.yAxis * 2 * SCALE)
		local at = start * CFrame.new(3.4 * u, 3.4 * Ease.bell(u) - 1.35 * u, -2.2 * u)
		self.top:PivotTo(at * CFrame.Angles(-u * 2.6, 0, -u * 5.6))
	end
	if t > 5.2 then
		self:_end()
	end
end

-- Nothing came of it. She comes down like a balloon and is as heavy as before.
function Farewell:_back()
	local body = self.o.critter
	self:_tail()
	local u = math.clamp(self.clock / 3, 0, 1)
	if not self.began then
		self.began = body.place
		body:Do("fly")
	end
	local here = way(
		self.began.Position,
		self.home.Position + Vector3.yAxis * 60,
		self.home.Position,
		Ease.inOutSine(u)
	)
	body:Place(self.began.Rotation:Lerp(self.home.Rotation, u) + here)
	if u >= 1 then
		body:Stop()
		self.ctx.Stage.Moment("land.heavy", here, { size = 1.6, ground = self.o.plot.Y })
		self:_end()
	end
end

-- ─── Running ─────────────────────────────────────────────────────────────────────────

local ACTS = {
	come = Farewell._come,
	rise = Farewell._rise,
	burst = Farewell._burst,
	stay = Farewell._stay,
	fall = Farewell._fall,
	egg = Farewell._egg,
	love = Farewell._love,
	back = Farewell._back,
}

function Farewell:Step(dt: number)
	if self.over then
		return
	end
	if self.o.critter.gone then
		return self:_end()
	end
	self.clock += dt
	-- The seesaw gives the ranch back after its launch; its signs would hang in the picture.
	local Hud = self.ctx.UI.Hud
	if self.act ~= "come" and self.act ~= "wait" and Hud.Current() ~= "show" then
		Hud:Mode("show")
	end
	local act = ACTS[self.act]
	if act then
		act(self, dt)
	end
end

-- A finger, Space or A: on with it, where waiting is all that is left to do.
function Farewell:Tap()
	if self.act == "stay" and self.clock > 0.6 then
		self.clock = STAY
	elseif self.act == "love" and self.clock > 1.4 then
		self:_end()
	end
end

-- The server said no before anybody flew: she steps down again.
function Farewell:Cancel()
	if self.act == "come" or self.act == "wait" then
		self:_end()
	end
end

function Farewell:_end()
	if self.over then
		return
	end
	self.over = true
	local o = self.o
	o.say(nil)
	self:_letGo(1.2)
	if self.glass then
		self.glass()
		self.glass = nil
	end
	if self.night then
		self.night:Release(1.5)
		self.night = nil
	end
	if self.drawing then
		o.draw()
	end
	local body = o.critter
	if not body.gone then
		body:Quiet(false)
		body:LookAt(nil)
		if self.born and body.kg > Laws.NEWBORN_KG then
			body:Evolve(1, { kg = Laws.NEWBORN_KG, seconds = 0.5 })
		end
	end
	self.bin:Destroy()
	self.ctx.UI.Hud:Only("Starbirth", nil)
	if self.act ~= "come" and self.act ~= "wait" then
		self.ctx.UI.Hud:Mode("ranch")
	end
	self.ctx.Stage.Band:Resume()
	self.ctx.Stage.Band:Energy(0.1)
	o.ended(self.born)
end

function Farewell:Destroy()
	self:_end()
end

return Farewell
