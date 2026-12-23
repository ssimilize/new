--[[
	Mama: Big Mama, the mother of all pets. She sleeps under her quilt on her hill, birds on her back; once a day one eye is open.

		local mama = Mama.new(ctx, plot, { put, drop, toss, hill })
		mama:Tap()                 what a finger on her does: the jump of the day, or she turns over
		mama:Yawn()                a big one: hats fly, small pets tumble (morning)
		mama:Lend() -> body?       somebody else's show needs her (the opening); nil: she is up already
		mama:Back()                and home to bed
		mama:Step(dt, me)
		mama.State                 "sleep", "doze", "up" (a launch or somebody else has her), "home"

	The launch starts in the frame of the tap (Seesaw:Launch with her body), the server is asked afterwards, its answer goes to the
	show. Afterwards she walks home, turns around three times and lies down.
]]

local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)
local Ranch = require(replicated.Content.Ranch)
local Config = require(replicated.Systems.Ranch.Config)
local Rules = require(replicated.Systems.Ranch.Rules)

local Ask = require(script.Parent.Ask)
local Ground = require(script.Parent.Ground)

local Mama = {}
Mama.__index = Mama

local STUDS = 34
local KG = 90000 -- how deep she speaks
local TURN = math.rad(-35) -- where she looks when she lies: at the seesaw, her open eye to the lawn
local BIRDS = {
	{ at = Vector3.new(-2.5, 11.4, 3), tint = 0x5CC6FF, turn = 150 },
	{ at = Vector3.new(1.4, 11.2, 0.6), tint = 0xFFC93C, turn = 200 },
	{ at = Vector3.new(0.6, 12.1, 7.4), tint = 0xFF8FB8, turn = 30 },
}
local HATS = { 0xFF6B6B, 0xFFD23F, 0x4DB8FF, 0xB78BFF, 0x62D96B }
-- Why she did not jump, as far as a player should hear it.
local QUIET = { ["Big Mama is asleep. She jumps once a day."] = true }

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- How high the grass of her hill is, so far from its middle.
local RISE = { { 0, 6 }, { 9, 5.8 }, { 13.4, 4.6 }, { 16.4, 2 }, { 18, 0 } }
local function height(far: number): number
	for index = 2, #RISE do
		local a, b = RISE[index - 1], RISE[index]
		if far <= b[1] then
			return a[2] + (b[2] - a[2]) * (far - a[1]) / (b[1] - a[1])
		end
	end
	return 0
end

function Mama.new(ctx: any, plot: CFrame, tools: any)
	local bed = plot
		* CFrame.new(Ranch.HILL + Vector3.new(0, Ground.HILL - 0.35, 0))
		* CFrame.Angles(0, TURN, 0)
	local self = setmetatable({
		ctx = ctx,
		plot = plot,
		tools = tools,
		bed = bed,
		State = "sleep",
		time = 0,
		birds = {},
		pokes = 0,
		since = 0,
	}, Mama)
	self.body = ctx.Critters.New({
		line = "staticat",
		form = 4,
		size = STUDS,
		own = false,
		still = true,
		outfit = { hat = "nightcap", scarf = Color3.fromRGB(255, 127, 150) },
	})
	self.body:Place(bed)
	self.glasses = tools.put("toon/glasses", self:_local(bed), { shadow = false })
	for index, row in BIRDS do
		self.birds[index] = {
			row = row,
			home = true,
			thing = tools.put("toon/bird", CFrame.identity, { colour = rgb(row.tint), shadow = false }),
			hop = 0,
			wait = 2 + index * 1.7,
		}
	end
	self:_lie()
	self.stop = ctx.UI.Touch({
		Name = "Mama",
		At = function()
			return self.body.place.Position + Vector3.new(0, 7, 0)
		end,
		Size = 21,
		Far = 140,
		Near = 30,
		Icon = "paw",
		On = function()
			return self.State == "sleep" or self.State == "doze"
		end,
		Press = function(on)
			if on then
				self.body:Squash(0.1)
			end
		end,
		Do = function()
			self:Tap()
		end,
	})
	return self
end

function Mama:Awake(): boolean
	local session = self.ctx.Store:Get("session.Ranch")
	return session ~= nil and session.mama == true and not self.spent
end

function Mama:_local(cframe: CFrame): CFrame
	return self.plot:ToObjectSpace(cframe)
end

-- ─── Asleep ──────────────────────────────────────────────────────────────────────────

function Mama:_quilt(name: string)
	if self.quilt then
		self.tools.drop(self.quilt)
	end
	self.quilt = self.tools.put(name, self:_local(self.bed), { shadow = false })
end

function Mama:_lie()
	local body = self.body
	body:Quiet(false)
	self:_quilt("toon/quilt")
	self.State = if self:Awake() then "doze" else "sleep"
	body:Do(self.State)
	self.eyes = nil
	self.moved = nil
end

-- Asleep, somebody touches her: she turns over, or sneezes, or smiles. Always something, never a no.
function Mama:_turnOver()
	local ctx, body = self.ctx, self.body
	local Stage = ctx.Stage
	self.pokes += 1
	self.since = 0
	local head = (self.bed * CFrame.new(0, 13, -20)).Position
	Stage.Buzz("light")
	ctx.Cue:Publish("MamaStirred", false)
	if self.pokes % 4 == 3 then
		-- It tickled.
		Stage.Sound:Voice("staticat", "sneeze", { at = head, kg = KG })
		Stage.Fx:Burst("feathers", head, { size = 4 })
		Stage.Camera:Shake(0.35, head)
		ctx.Critters.Thump(self.bed.Position, 0.7)
		self:_scare()
		body:Squash(0.25)
	else
		Stage.Sound:Voice("staticat", if self.pokes % 2 == 1 then "purr" else "yawn", { at = head, kg = KG })
		Stage.Fx:Burst("zzz", head, { size = 3 })
		body:Squash(0.14)
	end
	-- The quilt rolls with her.
	self.moved = 0
end

-- The birds go up, and come back when it is quiet.
function Mama:_scare()
	for index, bird in self.birds do
		if bird.home then
			bird.home = false
			local from = bird.thing:GetPivot()
			local a = index * 2.2
			self.ctx.Stage.Sound:Play(
				"squeak",
				{ at = from.Position, pitch = 1.5 + index * 0.12, volume = 0.5 }
			)
			self.tools.toss:Throw(nil, from, Vector3.new(math.cos(a) * 9, 26 + index * 4, math.sin(a) * 9), {
				thing = bird.thing,
				gravity = 7,
				spin = Vector3.new(0, 5, 0),
				seconds = 5 + index * 0.4,
				done = function()
					bird.back = 0
					bird.from = bird.thing:GetPivot().Position
				end,
			})
		end
	end
end

function Mama:_hats()
	local ctx = self.ctx
	local mouth = self.bed * CFrame.new(0, 9, -26)
	ctx.Stage.Sound:Voice("staticat", "yawn", { at = mouth.Position, kg = KG })
	ctx.Stage.Sound:Play("whoosh", { at = mouth.Position, pitch = 0.6 })
	ctx.Stage.Fx:Burst("feathers", mouth.Position, { size = 5 })
	for index, tint in HATS do
		local side = (index - 3) * 7
		self.tools.toss:Throw(
			"toon/hat",
			mouth * CFrame.new(side * 0.4, index % 2 * 2, 0),
			mouth:VectorToWorldSpace(Vector3.new(side, 24 + index % 3 * 6, -26 - index % 2 * 9)),
			{
				colour = rgb(tint),
				scale = 1.5,
				gravity = 34,
				spin = Vector3.new(4 + index, 3, 5 - index),
				seconds = 4.5,
				ground = self.plot.Y + 0.2,
				bounce = 0.35,
			}
		)
	end
end

function Mama:Yawn()
	if self.State ~= "sleep" and self.State ~= "doze" then
		return
	end
	self.body:Do("yawn")
	self:_hats()
	self:_scare()
	self.ctx.Critters.Thump(self.bed.Position, 0.6)
end

-- ─── The jump of the day ─────────────────────────────────────────────────────────────

function Mama:_predict(): any
	local ctx = self.ctx
	local dealt = ctx.Store:Get("session.Flight.next")
	if type(dealt) ~= "table" then
		return nil
	end
	local Pets = ctx:Get("Pets")
	local Timing = replicated.Systems:FindFirstChild("Seesaw")
	if not Timing then
		return nil
	end
	local fall = Config.MAMA.fall
	return {
		id = dealt.id,
		seed = dealt.seed,
		by = "mama",
		jumpers = { { body = Config.MAMA.body, fall = fall, kg = 0 } },
		crew = if Pets then table.clone(Pets:Team().fly) else {},
		ruler = Rules.mamaHeight(ctx.Store:Get("profile.Worlds.best") or 0),
		last = require(Timing.Rules).timetable({ fall }).last,
	}
end

function Mama:Tap()
	if self.State ~= "sleep" and self.State ~= "doze" then
		return
	end
	local ctx = self.ctx
	local Seesaw, Flight = ctx:Get("Seesaw"), ctx:Get("Flight")
	local launch = self:Awake() and Seesaw and not (Flight and Flight:Busy()) and self:_predict()
	local handle
	if launch then
		self.State = "up"
		handle = Seesaw:Launch(launch, {
			bodies = { self.body },
			done = function()
				self:_home()
			end,
		})
	end
	if not handle then
		self.State = if self:Awake() then "doze" else "sleep"
		self:_turnOver()
		return
	end
	self.spent = true -- until the server has said so, too
	self:_quilt("toon/quilt_heap")
	self:_hats()
	self:_scare()
	ctx.Critters.Thump(self.bed.Position, 1)
	ctx.Stage.Camera:Shake(0.5, self.bed.Position)
	ctx.Stage.Fx:Burst("dust", self.bed.Position, { size = 7 })
	ctx.Cue:Publish("MamaStirred", true)
	task.spawn(function()
		local ok, answer = Ask(ctx, "Mama", { id = launch.id })
		if ok then
			handle:Answer(true, answer)
		else
			self.spent = false
			handle:Answer(false, if QUIET[answer] then nil else answer)
		end
	end)
end

-- ─── Lent ────────────────────────────────────────────────────────────────────────────

-- Without a sound: it is the first picture of the game. Her birds are somewhere else and come back when she lies again.
function Mama:Lend(): any
	if self.State ~= "sleep" and self.State ~= "doze" or self.body.gone then
		return nil
	end
	self.State = "up"
	self.lent = true
	self.moved, self.eyes = nil, nil
	self:_quilt("toon/quilt_heap")
	for index, bird in self.birds do
		if bird.home then
			local a = index * 2.2
			bird.home, bird.back = false, 0
			bird.from = (self.bed * CFrame.new(math.cos(a) * 60, 150, math.sin(a) * 60)).Position
			bird.thing:PivotTo(CFrame.new(bird.from))
		end
	end
	self.body:Stop()
	self.body:LookAt(nil)
	self.body:Place(self.bed)
	return self.body
end

-- Only who was lent comes back: her own jump of the day ends by itself.
function Mama:Back()
	if self.lent then
		self.lent = nil
		self.body:LookAt(nil)
		self:_home()
	end
end

-- ─── The way home ────────────────────────────────────────────────────────────────────

function Mama:_home()
	local body = self.body
	if body.gone then
		return
	end
	self.State = "home"
	body:Quiet(false)
	local here = self:_local(body.place).Position - Ranch.HILL
	local flat = here * Vector3.new(1, 0, 1)
	local way = {}
	if flat.Magnitude > 19 then
		table.insert(way, 18)
	end
	for _, far in { 16.4, 13.4, 9 } do
		if flat.Magnitude > far then
			table.insert(way, far)
		end
	end
	local side = if flat.Magnitude > 0.1 then flat.Unit else Vector3.xAxis
	local index = 0
	local function next()
		index += 1
		local far = way[index]
		if far then
			local at = self.plot * CFrame.new(Ranch.HILL + side * far + Vector3.new(0, height(far) - 0.2, 0))
			body:WalkTo(at.Position, { speed = 21 }):Then(function(walk)
				if not walk.Cut and self.State == "home" then
					next()
				end
			end)
		else
			body:WalkTo(self.bed.Position, { speed = 14 }):Then(function(walk)
				if not walk.Cut and self.State == "home" then
					self.turns = 0
				end
			end)
		end
	end
	next()
end

-- Around three times, as everybody does who lies down in earnest.
function Mama:_around(dt: number)
	self.turns += dt / 0.95
	if self.turns >= 3 then
		self.turns = nil
		self.body:Place(self.bed)
		self.ctx.Critters.Thump(self.bed.Position, 0.8)
		self.ctx.Stage.Sound:Play("thud", { at = self.bed.Position, pitch = 0.7, volume = 0.6 })
		self.ctx.Stage.Fx:Burst("dust", self.bed.Position, { size = 6 })
		self:_lie()
		return
	end
	local a = self.turns * 2 * math.pi
	self.body:Place(self.bed * CFrame.Angles(0, a, 0) * CFrame.new(3, 0, 0))
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Mama:_flock(dt: number, breath: number)
	local Kit = self.bed
	local busy = self.State == "up" or self.State == "home"
	for index, bird in self.birds do
		if bird.back then
			if busy then
				continue
			end
			bird.back = math.min(1, bird.back + dt / 2.2)
			local to = (Kit * CFrame.new(bird.row.at)).Position
			local u = bird.back * bird.back * (3 - 2 * bird.back)
			local at = bird.from:Lerp(to, u) + Vector3.new(0, 5 * math.sin(u * math.pi), 0)
			bird.thing:PivotTo(
				CFrame.new(at) * CFrame.Angles(0, self.time * 4, 0.3 * math.sin(self.time * 26))
			)
			if bird.back >= 1 then
				bird.back, bird.home = nil, true
				self.body:Squash(0.02)
			end
		elseif bird.home and not busy then
			bird.wait -= dt
			if bird.wait <= 0 then
				bird.wait = 3 + 4 * (math.sin(self.time * 7 + index) + 1)
				bird.hop = 1
				bird.turn = (bird.turn or 0) + math.rad(110 * math.sin(self.time * 3 + index * 2))
			end
			bird.hop = math.max(0, bird.hop - dt / 0.35)
			local up = 4 * bird.hop * (1 - bird.hop) * 1.4
			bird.thing:PivotTo(
				Kit
					* CFrame.new(bird.row.at + Vector3.new(0, breath + up, 0))
					* CFrame.Angles(0, math.rad(bird.row.turn) + (bird.turn or 0), 0)
			)
		end
	end
end

-- She woke while somebody was away or beside her: when they stand on the ranch again she yawns so that hats fly, and
-- a picture over her says what she would like to do.
function Mama:_greet(dt: number)
	local ctx = self.ctx
	local Flight = ctx:Get("Flight")
	if ctx.UI.Hud.Current() ~= "ranch" or Flight and Flight:Busy() then
		self.fresh = 0
		return
	end
	self.fresh += dt
	if self.fresh < 1.2 then
		return
	end
	self.fresh = nil
	self:Yawn()
	ctx.Stage.Fx:Burst("dust", self.bed.Position, { size = 5 })
	self:_unsay()
	local _, unsay = Live.Scope(function()
		ctx.UI.Bubble({
			At = self.body:Anchor("head"),
			Up = 9,
			Kind = "main",
			Wants = true,
			Far = 220,
			Size = Vector2.new(58, 54),
			Children = ctx.UI.Icon("jump", {
				Size = 40,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
			}),
		})
	end)
	self.unsay = unsay
end

function Mama:_unsay()
	if self.unsay then
		self.unsay()
		self.unsay = nil
	end
end

function Mama:Step(dt: number, me: Vector3?)
	self.time += dt
	local session = self.ctx.Store:Get("session.Ranch")
	if self.spent and session and session.mama == false then
		self.spent = false -- the server knows
	end
	if self.turns then
		self:_around(dt)
	end
	local lies = self.State == "sleep" or self.State == "doze"
	if self.unsay and self.State ~= "doze" then
		self:_unsay()
	end
	local breath = 0.28 * math.sin(self.time * 1.5)
	if lies then
		local state = if self:Awake() then "doze" else "sleep"
		if state ~= self.State then
			self.fresh = state == "doze" and 0 or nil
			self.State = state
			self.body:Stop()
			self.body:Do(state)
		end
		if state == "doze" then
			if self.fresh then
				self:_greet(dt)
			end
			-- The open eye goes with the player.
			local part = me and self.ctx.Player.Character and self.ctx.Player.Character.PrimaryPart
			if part ~= self.eyes then
				self.eyes = part
				self.body:LookAt(part)
			end
		end
		local roll = 0
		if self.moved then
			self.moved += dt / 1.6
			if self.moved >= 1 then
				self.moved = nil
			else
				roll = 0.13 * math.sin(self.moved * 4 * math.pi) * (1 - self.moved)
			end
		end
		self.body:Place(self.bed * CFrame.new(0, breath * 0.6, 0) * CFrame.Angles(0, roll * 0.5, roll))
		self.quilt:PivotTo(self.bed * CFrame.new(0, breath - 0.2, 0) * CFrame.Angles(0, roll, roll * 1.3))
	end
	-- They sit low on her nose, as grandmothers wear them.
	self.glasses:PivotTo(
		self.body.place * self.body:Local("eyes") * CFrame.new(0, -0.5, -1.2) * CFrame.Angles(0.12, 0, 0)
	)
	self:_flock(dt, if lies then breath else 0)
end

function Mama:Destroy()
	self:_unsay()
	self.stop()
	if not self.body.gone then
		self.body:Destroy()
	end
end

return Mama
