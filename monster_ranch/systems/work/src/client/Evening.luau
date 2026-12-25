--[[
	Evening: the lantern beside my gate. At night its moon is offered (by day nothing is). Touched, she and her friend lie down beside each
	other where they are and sleep; one line says that it is until morning, and how long. Nobody can skip a night, for the clock is
	everybody's: she sleeps through it and wakes at dawn, or one press (or a push of the stick) gets her up at once.
	Whoever has workers finds a second button there: the whole ranch from above, and over every place floats what will be there in the
	morning. A finger on a worker slides it up or down like everything else, the thought changes, and the lights of the home fly from one to
	the other. Whoever walks in the team stays at home as soon as somebody slides it here. The moon is back to sleep. An Extra of the yard.

		local evening = Evening.new(ctx, yard, crew, thoughts)
		evening:Lie()       to bed, also back from above           evening:Open()      from above      evening:Close()      she gets up
		evening.On          is she in one of the two?              evening.Above       is it the second?
		evening:Slide(place, size)                    what the finger does -> asks the server

	On a pad: left and right choose the worker, up and down drag it, A lets go (the cross or the left stick). Sparkles stand over the
	chosen one. With nobody chosen A stays with what is selected on the screen.
		evening:Pad(name)      "left" "right" "up" "down" "A"; evening.pick = the place that is chosen | nil
]]
local replicated = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local Live = require(replicated.Packages.Live)
local Big = require(replicated.Content.Big)
local Lands = require(replicated.Content.Lands)
local HomeConfig = require(replicated.Systems.Home.Config)
local Night = require(replicated.Systems.Work.Night)

local REACH = 9 -- studs from the lantern at which it has the button

local Evening = {}
Evening.__index = Evening

local SEEN = 150
local GLASS = Vector3.new(1.5, 5.4, 0)
local STEP = 46 -- points for one size, as in systems/big
local THICK = 88 -- points: so far a finger may be off
local DUSK = 19.6
local EYE =
	{ Vector3.new(0, 54, 92), Vector3.new(0, 54, 92), Vector3.new(0, 66, 112), Vector3.new(0, 118, 196) } -- by the largest at work
local LOOK = { 5, 5, 11, 40 }
local WIDE = 340 -- points: what stands under it
local LIGHTS = 12 -- balls that are drawn, two rows of six
local FIRST = 2600 -- before powers, friends and the prompts, as home's build mode
local ACTION = "WorkEvening"
local BREATH = 3.4 -- seconds from one z to the next
local FIRST_LINE = 4 -- seconds the first line stays, then it says how long the night is
local HORSE = Big.SIZES[2].studs -- larger nobody sleeps beside her: a house would hide her
local PUSHED, FREE = 0.5, 0.4 -- of the stick; seconds after which a new push is a wish to get up
local TILT, BACK = 0.6, 0.3 -- of the stick: so far is one step, and so near its middle it is ready for the next
local CODES = {
	[Enum.KeyCode.DPadLeft] = "left",
	[Enum.KeyCode.DPadRight] = "right",
	[Enum.KeyCode.DPadUp] = "up",
	[Enum.KeyCode.DPadDown] = "down",
	[Enum.KeyCode.ButtonA] = "A",
}

function Evening.new(ctx: any, yard: any, crew: any, thoughts: any): any
	return setmetatable({
		ctx = ctx,
		yard = yard,
		crew = crew,
		thoughts = thoughts,
		On = false,
		look = 0,
		wish = {}, -- [place] = the size just asked for
		sent = {}, -- [place] = { size, at }: granted, not seen in the rows yet
	}, Evening)
end

function Evening:_frame(): CFrame
	local gate = HomeConfig.GATE
	local flat = self.yard.plot * CFrame.new(gate.x - 9.5, 0, gate.z + 4)
	local Land, at = self.ctx:Get("Land"), flat.Position
	return flat.Rotation + Vector3.new(at.X, if Land then Land:Height(at.X, at.Z) else 0, at.Z)
end

-- ─── The lantern ─────────────────────────────────────────────────────────────────────

function Evening:_glass(lit: boolean)
	local Kit = self.ctx.World.Kit
	if self.moon then
		Kit:Drop(self.moon)
	end
	self.lit = lit
	self.moon = Kit:Put(
		if lit then "toon/work_moon_lit" else "toon/work_moon",
		self.at * CFrame.new(GLASS),
		{ parent = self.yard.folder, shadow = false }
	)
end

function Evening:_put()
	local ctx = self.ctx
	self.at = self:_frame()
	self.post = ctx.World.Kit:Put("toon/work_lantern", self.at, { parent = self.yard.folder })
	self:_glass(false)
end

function Evening:_hour(): number?
	local Land = self.ctx:Get("Land")
	return if Land and Land.Hour then Land:Hour() else nil
end

function Evening:_may(): boolean
	local hour = self:_hour()
	return hour ~= nil and Night.on(hour) and not self.On and not self.yard.quiet and not self:_has()
end

-- One prompt, right before it, for fingers, keys and pads.
function Evening:_offers()
	local Hud = self.ctx:Get("Hud")
	local may = Hud ~= nil and Hud.Offer ~= nil and self.post ~= nil and self:_may()
	if may and not self.offer then
		local at = (self.at * GLASS) :: Vector3
		self.offer = Hud:Offer("work.lantern", {
			icon = "moon",
			x = at.X,
			y = at.Y + 2,
			z = at.Z,
			reach = REACH,
			order = 2.5,
			fn = function()
				self:Lie()
			end,
		})
	elseif not may and self.offer then
		self.offer()
		self.offer = nil
	end
end

function Evening:_has(): string?
	local Mount = self.ctx:Get("Mount")
	return Mount and Mount:Busy()
end

function Evening:_clear()
	if self.post then
		self.ctx.World.Kit:Drop(self.post)
		self.ctx.World.Kit:Drop(self.moon)
		self.post, self.moon = nil, nil
		self:_offers()
	end
end

-- As the player sees it at once; the server says it a moment later.
function Evening:Size(place: string): number
	local row = self.crew.rows[place]
	local sent = self.sent[place] -- the server has said yes, its rows are on their way
	if sent and (os.clock() - sent.at > 1.5 or row and row.size == sent.size) then
		self.sent[place], sent = nil, nil
	end
	return self.wish[place] or sent and sent.size or row and row.size or 0
end

-- ─── To bed ──────────────────────────────────────────────────────────────────────────

-- How long it is until morning on her clock, in whole minutes.
function Evening:Minutes(): number
	local Story, world = self.ctx:Get("Story"), nil
	if Story and Story.Hour and Story:Hour() then
		world = self.ctx:Now() % Lands.DAY / Lands.DAY * 24
	end
	return math.max(1, math.ceil(Night.minutes(self:_hour() or Night.TILL, world)))
end

-- She has the lantern in her hand from now on: nobody else moves her. false = not now.
function Evening:_take(): boolean
	if self.On then
		return true
	end
	local ctx = self.ctx
	local Mount = ctx:Get("Mount")
	if not Mount or Mount:Take("evening") == false then
		return false
	end
	self.On, self.time = true, 0
	self.yard:Quiet(true)
	ctx.UI.Hud:Only("evening", {})
	self.bed = Mount:Place()
	self.free, self.breath, self.carry = false, 1, { hero = self.bed, pose = "nap" }
	self:_sleeps()
	return true
end

-- Both lie there, she close beside her friend: said again in every frame, for it may be drawn anew meanwhile.
function Evening:_sleeps()
	local Mount, carry = self.ctx:Get("Mount"), self.carry
	local critter = Mount:Body()
	if critter then
		if critter:Doing() ~= "sleep" then
			self.nap = critter:Do("sleep")
			critter:Mood("sleepy")
		end
		carry.body = self.bed
		carry.studs = math.min(Big.SIZES[Mount:Size() + 1].studs, HORSE)
		carry.hero = self.bed * CFrame.new(carry.studs * 0.42 + 1.5, 0, -0.5) * CFrame.Angles(0, 0.35, 0)
	else
		carry.body, carry.studs, carry.hero = nil, nil, self.bed
	end
	Mount:Carry(carry)
end

-- From a little above, the lantern behind the two.
function Evening:_look(): (CFrame, number, Vector3)
	local tall = if self.carry.body then self.carry.studs else 3
	local middle = (self.carry.hero.Position + self.bed.Position) / 2 + Vector3.new(0, 0.8 + tall * 0.12, 0)
	local to = self.at or self:_frame()
	local way = (to.Position - middle) * Vector3.new(1, 0, 1)
	way = if way.Magnitude > 1 then way.Unit else self.yard.plot.LookVector
	local side = Vector3.new(way.Z, 0, -way.X)
	local far = 6 + tall * 1.35
	local turn = 0.35 + 0.16 * math.sin(self.time * 0.16)
	local from = middle + (side * math.sin(turn) - way * math.cos(turn)) * far + Vector3.new(0, far * 0.52, 0)
	-- they lie in the upper half: under it stand the line and the buttons
	return CFrame.lookAt(from, middle - Vector3.new(0, 1.6 + far * 0.07, 0)), 48, middle
end

function Evening:_film(name: string, step: (number) -> (CFrame, number, Vector3?))
	if self.camera then
		self.camera:Release(0.9)
	end
	self.camera = self.ctx.Stage.Camera:Take({ name = name, priority = 9, blend = 0.9, step = step })
end

-- What stands under the picture: one line, and the way up. B on a pad is the way up as well, from above it is the moon.
function Evening:_tray()
	if self.tray then
		self.tray()
	end
	local ctx, above = self.ctx, self.Above
	local Make, Hud = ctx.UI.Make, ctx:Get("Hud")
	local Kit = Hud.Kit
	local function up()
		self:Close()
	end
	local function night()
		self:Lie()
	end
	self.line = self.line or Live.Value("Sleep until morning.")
	self:_say()
	self.tray = Hud:Put("tray", function()
		local children: { any } = {
			Kit.Label({
				Name = "WorkNightLine",
				Text = self.line,
				Tall = 12,
				Most = WIDE + 60,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
			}),
		}
		local function button(name: string, x: number, does: () -> (), more: any)
			more.Name, more.Do = name, does
			more.Position = UDim2.new(0.5, x, 0, 42)
			table.insert(children, Kit.Button(more))
		end
		if above then
			local free = ctx:Use("session.Home.free")
			for n = 1, LIGHTS do
				table.insert(
					children,
					Kit.Bead({
						Name = "Light" .. n,
						Size = 14,
						Free = true,
						Position = UDim2.new(0.5, -158 + ((n - 1) % 6) * 19, 0, (n - 1) // 6 * 20 + 56),
						Visible = function()
							return (free() or 0) >= n
						end,
					})
				)
			end
			button("WorkGoodNight", -36, night, { Icon = "moon", Tone = "main" })
			button("WorkUp", 30, up, { Text = "Get up", Width = 130, Tone = "soft" })
		elseif next(self.crew.rows) then
			button("WorkUp", -200, up, { Text = "Get up", Width = 130 })
			button("WorkTonight", -60, function()
				self:Open()
			end, { Text = "Who works tonight?", Width = 260, Tone = "soft" })
		else
			button("WorkUp", -65, up, { Text = "Get up", Width = 130 })
		end
		return Make("Frame", {
			Name = "WorkEvening",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(WIDE, 98),
			Children = children,
		})
	end, { Back = if above then night else up })
end

-- The one line: that they sleep, then how long; from above what a light does.
function Evening:_say()
	local line: any
	if self.Above then
		local free = self.ctx.Store:Get("session.Home.free") or 0
		line = if free > 0
			then "Slide a friend up. Your lamps make it bigger."
			else "No lamp is free. Slide a friend down to get one back."
	elseif self.time < FIRST_LINE then
		line = "Sleep until morning."
	else
		line = { "The night lasts %d more min. Get up any time.", self:Minutes() }
	end
	local key = if type(line) == "table" then line[1] .. line[2] else line
	if key ~= self.said then
		self.said = key
		self.line(line)
	end
end

function Evening:Lie()
	if self.lies or not self:_take() then
		return
	end
	local ctx = self.ctx
	self:_down_again()
	self.lies = true
	self:_tray()
	self:_film("Work.Night", function()
		return self:_look()
	end)
	self.crew:Yawn()
	if self.post then
		self:_glass(true)
		ctx.Stage.Fx:Burst("stars", self.at * GLASS, { size = 1.8 })
	end
	ctx.Stage.Sound:Play("yawn", { body = 1 })
	ctx.Stage.Buzz("light")
end

-- Away from what one has from above.
function Evening:_down_again()
	if self.Above then
		self.Above, self.hold, self.eye, self.high, self.dusk = false, nil, nil, nil, nil
		self:_unbind()
		self.away()
		table.clear(self.wish)
	end
end

-- She gets up. morning: by herself, for it is light.
function Evening:Close(morning: boolean?)
	if not self.On then
		return
	end
	local ctx = self.ctx
	self:_down_again()
	self.On, self.lies, self.said = false, nil, nil
	self.camera:Release(0.9)
	self.camera = nil
	self.yard:Quiet(false)
	ctx.UI.Hud:Only("evening", nil)
	self.tray()
	self.tray = nil
	local Mount, Land = ctx:Get("Mount"), ctx:Get("Land")
	local critter, mine = Mount:Body(), Mount:Busy() == "evening"
	if self.nap then
		self.nap:Stop()
		self.nap = nil
	end
	if critter then
		critter:Mood("happy")
		if mine then
			critter:Do("stretch")
		end
	end
	Mount:Give("evening")
	if Land and Land.Ask then
		Land:Ask(nil)
	end
	if self.post then
		self:_glass(false)
	end
	if morning then
		ctx.UI.Toast({ Text = "Good morning." })
		ctx.Stage.Sound:Play("proud", { volume = 0.6 })
	end
	ctx.Stage.Buzz("light")
end

-- ─── From above ──────────────────────────────────────────────────────────────────────

function Evening:Open()
	if self.Above or not self:_take() then
		return
	end
	local ctx, yard = self.ctx, self.yard
	local Land = ctx:Get("Land")
	self.Above, self.lies = true, nil
	self:_tray()
	self.hour = self:_hour() or DUSK
	self.dusk = if Land and Land.Ask and not Night.on(self.hour) then 0 else nil
	local ground = yard:Frame({ x = 0, z = 0, turn = 0 }).Position.Y
	self:_film("Work.Evening", function(dt: number)
		local most = 0
		for place, row in self.crew.rows do
			most = math.max(most, if row.on or row.away then 0 else self:Size(place))
		end
		local soft = 1 - math.exp(-3 * dt)
		self.eye = (self.eye or EYE[most + 1]):Lerp(EYE[most + 1], soft)
		self.high = (self.high or LOOK[most + 1]) + (LOOK[most + 1] - (self.high or LOOK[most + 1])) * soft
		local up = Vector3.new(0, ground, 0)
		return yard.plot * CFrame.lookAt(self.eye + up, Vector3.new(0, self.high, -4) + up), 55
	end)
	self.away = ctx.UI.Glass({
		Down = function(finger)
			self:_down(finger)
		end,
		Move = function(finger)
			self:_move(finger)
		end,
		Up = function(finger)
			if self.hold and self.hold.finger == finger then
				self.hold = nil
			end
		end,
	})
	self:_bind()
	ctx.Stage.Sound:Play("open", { pitch = 0.8 })
end

-- Whose worker, place or thought the finger means.
function Evening:_under(at: Vector2): string?
	local camera = workspace.CurrentCamera
	local best, near = nil, THICK
	for place in self.crew.rows do
		local _, spot = self.crew:Slot(place)
		local points = {}
		if spot then
			table.insert(points, self.yard:Frame(spot).Position + Vector3.new(0, 5, 0))
		end
		local worker, thought = self.crew.workers[place], self.thoughts.all[place]
		if worker then
			table.insert(
				points,
				worker.critter.place.Position + Vector3.new(0, worker.critter.height * 0.5, 0)
			)
		end
		if thought then
			table.insert(points, thought.at)
		end
		for _, point in points do
			local seen, front = camera:WorldToScreenPoint(point)
			local far = (Vector2.new(seen.X, seen.Y) - at).Magnitude
			if front and far < near then
				best, near = place, far
			end
		end
	end
	return best
end

function Evening:_down(finger: any)
	if finger.Key or self.hold then
		return
	end
	local place = self:_under(finger.At)
	if place then
		self.hold = { finger = finger, place = place, from = self:Size(place), y = finger.At.Y }
		self.ctx.Stage.Sound:Play("light", { count = self:Size(place) + 1, volume = 0.5 })
		self.ctx.Stage.Buzz("light")
		self.crew:Nod(place)
	end
end

function Evening:_move(finger: any)
	local hold = self.hold
	if not hold or hold.finger ~= finger then
		return -- a second finger gives no lights
	end
	local steps = (hold.y - finger.At.Y) / STEP
	local now = self:Size(hold.place)
	if math.abs(hold.from + steps - now) > 0.62 then
		local want = math.clamp(hold.from + math.round(steps), 0, 3)
		if want ~= now and not self:Slide(hold.place, want) then
			hold.from, hold.y = now, finger.At.Y -- from here again: one hears no once, not in every frame
		end
	end
end

function Evening:Slide(place: string, size: number): boolean
	local row, ctx = self.crew.rows[place], self.ctx
	if not row or row.on then
		self.crew:Nod(place, true) -- her light is in what she sleeps on
		return false
	end
	self.wish[place] = size
	if not self.asking then
		self.asking = true
		task.spawn(function()
			while self.Above and next(self.wish) do
				local one, want = next(self.wish)
				local ok = ctx.Net:Request("Tonight", { place = one, size = want })
				if self.wish[one] == want then
					self.wish[one] = nil
					if ok then
						self.sent[one] = { size = want, at = os.clock() }
					else
						self.crew:Nod(one, true)
						if self.hold and self.hold.place == one then
							self.hold = nil
						end
					end
				end
			end
			self.asking = false
		end)
	end
	return true
end

-- ─── On a pad ────────────────────────────────────────────────────────────────────────

-- Where somebody sleeps over a place: the worker, else the place itself.
function Evening:_over(place: string): Vector3?
	local worker = self.crew.workers[place]
	if worker then
		return worker.critter.place.Position + Vector3.new(0, worker.critter.height + 1.5, 0)
	end
	local _, spot = self.crew:Slot(place)
	return if spot then self.yard:Frame(spot).Position + Vector3.new(0, 7, 0) else nil
end

-- The places with somebody, as they stand on the screen: the eye looks along the ranch, so left is the smaller x.
function Evening:_order(): { string }
	local list, x = {}, {}
	for place in self.crew.rows do
		local _, spot = self.crew:Slot(place)
		if spot then
			table.insert(list, place)
			x[place] = spot.x
		end
	end
	table.sort(list, function(a, b)
		return if x[a] ~= x[b] then x[a] < x[b] else a < b
	end)
	return list
end

function Evening:_choose(side: number)
	local list = self:_order()
	if #list == 0 then
		return
	end
	local had = self.pick and table.find(list, self.pick)
	local i = if had then (had - 1 + side) % #list + 1 elseif side > 0 then 1 else #list
	self.pick, self.mark = list[i], 0
	self.ctx.Stage.Sound:Play("light", { count = self:Size(self.pick) + 1, volume = 0.5 })
	self.ctx.Stage.Buzz("light")
	self.crew:Nod(self.pick)
end

function Evening:Pad(name: string)
	if not self.Above then
		return
	end
	if self.pick and not self.crew.rows[self.pick] then
		self.pick = nil
	end
	if name == "left" or name == "right" then
		self:_choose(if name == "left" then -1 else 1)
	elseif name == "A" then
		self.pick = nil
	elseif not self.pick then
		self:_choose(1) -- first who is meant
	else
		local now = self:Size(self.pick)
		local want = math.clamp(now + (if name == "up" then 1 else -1), 0, 3)
		if want ~= now then
			self:Slide(self.pick, want)
		end
	end
end

function Evening:_bind()
	local codes = {}
	for code in CODES do
		table.insert(codes, code)
	end
	ContextActionService:BindActionAtPriority(ACTION, function(_, state, input)
		local name = CODES[input.KeyCode]
		if name == "A" and not self.pick then
			return Enum.ContextActionResult.Pass -- the moon under the ranch is selected
		elseif state == Enum.UserInputState.Begin then
			self:Pad(name)
		end
		return Enum.ContextActionResult.Sink
	end, false, FIRST, table.unpack(codes))
	local held = false
	ContextActionService:BindActionAtPriority(ACTION .. "Stick", function(_, _, input)
		local at = input.Position
		local x, y = at.X, at.Y
		local far = math.max(math.abs(x), math.abs(y))
		if far < BACK then
			held = false
		elseif far > TILT and not held then
			held = true
			if math.abs(x) > math.abs(y) then
				self:Pad(if x < 0 then "left" else "right")
			else
				self:Pad(if y > 0 then "up" else "down")
			end
		end
		return Enum.ContextActionResult.Sink
	end, false, FIRST, Enum.KeyCode.Thumbstick1)
end

function Evening:_unbind()
	self.pick = nil
	ContextActionService:UnbindAction(ACTION)
	ContextActionService:UnbindAction(ACTION .. "Stick")
end

-- They breathe, the line counts, and dawn or a push of the stick ends it.
function Evening:_dreams(dt: number)
	self.time += dt
	self:_sleeps()
	self:_say()
	self.breath -= dt
	if self.breath <= 0 then
		self.breath = BREATH
		local tall = if self.carry.body then self.carry.studs else 2
		local over = self.bed.Position + Vector3.new(0, 0.7 * tall + 0.6, 0)
		self.ctx.Stage.Fx:Burst("zzz", over, { size = 1 + tall * 0.05 })
	end
	local hour = self:_hour()
	if hour and not Night.on(hour) and not self.dusk then
		self:Close(true)
		return
	elseif not self.lies then
		return
	end
	-- Whoever walked up to it still holds the stick: only letting go and pushing again is a wish to get up.
	local body = self.ctx.Player.Character
	local human = body and body:FindFirstChildOfClass("Humanoid")
	local pushed = human ~= nil and human.MoveDirection.Magnitude > PUSHED
	self.free = self.free or not pushed and self.time > FREE
	if pushed and self.free then
		self:Close()
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Evening:Step(dt: number)
	local has = self:_has()
	if self.On and has and has ~= "evening" then
		self:Close() -- a fight has begun: it is no longer mine to show her anything
	end
	if self.pick then
		self.mark -= dt
		local over = self.mark <= 0 and self:_over(self.pick)
		if over then
			self.mark = 0.55
			self.ctx.Stage.Fx:Burst("sparkle", over, { size = 1.2 })
		end
	end
	if self.Above and self.dusk then -- by day, for whoever opens it from code: a film
		self.dusk = math.min(1, self.dusk + dt / 2.2)
		local way = (DUSK - self.hour + 12) % 24 - 12 -- the short way round the clock
		self.ctx:Get("Land"):Ask((self.hour + way * self.dusk ^ 0.7) % 24)
	end
	if self.On then
		self:_dreams(dt)
	end
	self.look -= dt
	if self.look > 0 then
		return
	end
	self.look = 0.5
	local at = self.yard.at
	if self.On or at and ((self.yard.plot.Position - at) * Vector3.new(1, 0, 1)).Magnitude < SEEN then
		if not self.post then
			self:_put()
		end
	else
		self:_clear()
	end
	self:_offers()
end

function Evening:Destroy()
	self:Close()
	self:_clear()
end

return Evening
