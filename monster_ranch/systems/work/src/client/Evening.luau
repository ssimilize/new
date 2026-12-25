--[[
	Evening: the lantern beside my gate. Touched, it shows the whole ranch from above at dusk: over every place floats what will be there in the
	morning. A finger on a worker slides it up or down like everything else, the thought changes, and the lights of the home fly from one to
	the other. Whoever walks in the team stays at home as soon as somebody slides it here. The moon says good night. An Extra of the yard.

		local evening = Evening.new(ctx, yard, crew, thoughts)
		evening:Open()      evening:Close(good?)      good = good night: they yawn, and the lantern burns
		evening.On          is it open?
		evening:Slide(place, size)                    what the finger does -> asks the server

	On a pad: left and right choose the worker, up and down drag it, A lets go (the cross or the left stick). Sparkles stand over the
	chosen one. With nobody chosen A stays with what is selected on the screen.
		evening:Pad(name)      "left" "right" "up" "down" "A"; evening.pick = the place that is chosen | nil
]]
local replicated = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local HomeConfig = require(replicated.Systems.Home.Config)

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
local LIGHTS = 12 -- balls that are drawn, two rows of six
local FIRST = 2600 -- before powers, friends and the prompts, as home's build mode
local ACTION = "WorkEvening"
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
	self.stop = ctx.UI.Touch({
		At = function()
			return self.at * GLASS
		end,
		Size = 3.4,
		Near = 16,
		Far = 60,
		Icon = "moon",
		Name = "WorkLantern",
		On = function()
			return self:_may()
		end,
		Do = function()
			self:Open()
		end,
	})
end

function Evening:_may(): boolean
	return not self.On and not self.yard.quiet and not self:_has() and next(self.crew.rows) ~= nil
end

-- A finger may touch the lantern from afar. Pad and keys have a prompt as with everything else: only right before it.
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
				self:Open()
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
		self.stop()
		self.ctx.World.Kit:Drop(self.post)
		self.ctx.World.Kit:Drop(self.moon)
		self.post, self.moon = nil, nil
		self:_offers()
	end
end

-- ─── From above ──────────────────────────────────────────────────────────────────────

-- As the player sees it at once; the server says it a moment later.
function Evening:Size(place: string): number
	local row = self.crew.rows[place]
	local sent = self.sent[place] -- the server has said yes, its rows are on their way
	if sent and (os.clock() - sent.at > 1.5 or row and row.size == sent.size) then
		self.sent[place], sent = nil, nil
	end
	return self.wish[place] or sent and sent.size or row and row.size or 0
end

-- Under the ranch at dusk: the lights of the home nobody uses, and the moon. B on a pad is the moon as well.
function Evening:_tray(): () -> ()
	local ctx = self.ctx
	local Make, Hud = ctx.UI.Make, ctx:Get("Hud")
	local Kit = Hud.Kit
	local function night()
		self:Close(true)
	end
	return Hud:Put("tray", function()
		local free = ctx:Use("session.Home.free")
		local children: { any } = {}
		for n = 1, LIGHTS do
			children[n] = Kit.Bead({
				Name = "Light" .. n,
				Size = 14,
				Free = true,
				Position = UDim2.fromOffset(((n - 1) % 6) * 19, (n - 1) // 6 * 20 + 12),
				Visible = function()
					return (free() or 0) >= n
				end,
			})
		end
		table.insert(
			children,
			Kit.Button({
				Name = "WorkGoodNight",
				Icon = "moon",
				Tone = "main",
				Position = UDim2.fromOffset(126, 0),
				Do = night,
			})
		)
		return Make("Frame", {
			Name = "WorkEvening",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(186, 58),
			Children = children,
		})
	end, { Back = night })
end

function Evening:Open()
	if self.On then
		return
	end
	local ctx, yard = self.ctx, self.yard
	local Mount, Land = ctx:Get("Mount"), ctx:Get("Land")
	if Mount and Mount:Take("evening") == false then
		return
	end
	self.On = true
	yard:Quiet(true)
	ctx.UI.Hud:Only("evening", {})
	self.tray = self:_tray()
	self.hour = if Land and Land.Hour then Land:Hour() else DUSK
	self.dusk = 0
	local ground = yard:Frame({ x = 0, z = 0, turn = 0 }).Position.Y
	self.camera = ctx.Stage.Camera:Take({
		name = "Work.Evening",
		priority = 9,
		blend = 0.9,
		step = function(dt: number)
			local most = 0
			for place, row in self.crew.rows do
				most = math.max(most, if row.on or row.away then 0 else self:Size(place))
			end
			local soft = 1 - math.exp(-3 * dt)
			self.eye = (self.eye or EYE[most + 1]):Lerp(EYE[most + 1], soft)
			self.high = (self.high or LOOK[most + 1])
				+ (LOOK[most + 1] - (self.high or LOOK[most + 1])) * soft
			local up = Vector3.new(0, ground, 0)
			return yard.plot * CFrame.lookAt(self.eye + up, Vector3.new(0, self.high, -4) + up), 55
		end,
	})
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

function Evening:Close(good: boolean?)
	if not self.On then
		return
	end
	local ctx = self.ctx
	self.On, self.hold, self.eye, self.high = false, nil, nil, nil
	self:_unbind()
	self.away()
	self.camera:Release(0.9)
	self.camera = nil
	self.yard:Quiet(false)
	ctx.UI.Hud:Only("evening", nil)
	self.tray()
	local Mount, Land = ctx:Get("Mount"), ctx:Get("Land")
	if Mount then
		Mount:Give("evening")
	end
	if Land and Land.Ask then
		Land:Ask(nil)
	end
	table.clear(self.wish)
	if good then
		self.crew:Yawn()
		if self.post then
			self:_glass(true)
			ctx.Stage.Fx:Burst("stars", self.at * GLASS, { size = 1.8 })
		end
		ctx.Stage.Sound:Play("yawn", { body = 1 })
		ctx.Stage.Buzz("light")
	end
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
			while self.On and next(self.wish) do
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
	if not self.On then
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
	if self.On then
		local Land = self.ctx:Get("Land")
		self.dusk = math.min(1, self.dusk + dt / 2.2)
		if Land and Land.Ask then
			local way = (DUSK - self.hour + 12) % 24 - 12 -- the short way round the clock
			Land:Ask((self.hour + way * self.dusk ^ 0.7) % 24)
		end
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
