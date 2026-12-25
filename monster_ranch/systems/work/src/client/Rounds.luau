--[[
	Rounds: 20 to 40 seconds with whoever works at garden, mill or oven (shared/Rounds has the rules, the server says what it was worth).
	One finger anywhere: held for the roots, touched for the sail, drawn sideways for the tray (A and D, or the stick, do it as well). A
	small hand at the lower edge shows it. The cross or walking off ends it, and nothing is lost. An Extra of one's own yard.

		local rounds = Rounds.new(ctx, yard, crew)
		rounds:Look(at)            four times a second: is somebody at work here? Then a hand floats over her
		rounds:Start(place) -> ok, why            rounds.On = the place one plays at | nil
		rounds:Down() rounds:Up() rounds:Steer(x)      what the finger does; specs play with these and rounds:Want()
		rounds:Want() -> { down = boolean?, x = number? }      what a good hand would do now
		rounds:Step(dt)            rounds:Destroy()

	Everything is counted in the frame of the place: +z to the front, y = 0 the ground.
]]
local replicated = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Live = require(replicated.Packages.Live)
local Plan = require(replicated.Systems.Work.Rounds)

local Rounds = {}
Rounds.__index = Rounds

local V, CF = Vector3.new, CFrame.new
local TAU = 2 * math.pi
local WHY = "round"
local REACH = 17 -- studs from the place
local BEGIN, REST, AFTER = 0.7, 0.75, 2.2 -- seconds: until the first one, between two, and the feast at the end
local GRAVITY = 40
-- Where the eye is and what it looks at, in the frame of the place.
local EYES = {
	garden = { V(11, 8, 19), V(0, 3, 2) },
	mill = { V(9, 8, 27), V(1.5, 5.5, 2) },
	oven = { V(0, 10, 27), V(0, 7, 4) },
}
local ROOTS = { -3, 1.5, -1.2, 3, 0 } -- where in the bed they stand
local SAIL = 2.9 -- studs from the hub
local HUB = V(0, 8.2, 3.7)
local HEAP = V(7.2, 0, 6)
local TRAY = 6.6 -- over her head

function Rounds.new(ctx: any, yard: any, crew: any): any
	local self = setmetatable({
		ctx = ctx,
		yard = yard,
		crew = crew,
		clock = 0,
		things = {},
		down = Live.Value(false),
		slide = Live.Value(0),
		sign = Live.Value(nil),
	}, Rounds)
	return self
end

-- The hand that shows what to do, in the lower middle; the way out is the ribbon of the hud (B on a pad).
function Rounds:_hud()
	local UI, Hud = self.ctx.UI, self.ctx:Get("Hud")
	self.shows = Hud:Put("tray", function()
		return UI.Make("Frame", {
			Name = "WorkRound",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(150, 66),
			Children = {
				UI.Icon(function()
					return self.sign() or "hand"
				end, {
					Name = "Shows",
					Size = 54,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Visible = function()
						return self.sign() ~= nil
					end,
					Position = function()
						return UDim2.fromOffset(75 + self.slide(), if self.down() then 42 else 30)
					end,
					Rotation = function()
						return if self.down() then -12 else 0
					end,
				}),
			},
		})
	end)
	self.door = Hud:Door(function()
		self:Stop()
	end)
end

-- ─── The offer ───────────────────────────────────────────────────────────────────────

function Rounds:_quiet()
	if self.offer then
		self.offer.stop()
		self.offer = nil
	end
end

local function able(self: any, place: string): any
	local worker, row = self.crew.workers[place], self.crew.rows[place]
	if not Plan.OPEN[place] or not worker or not row or row.on or row.away or row.done then
		return nil
	end
	return worker
end

function Rounds:Look(at: Vector3?)
	local Hud, Mount = self.ctx:Get("Hud"), self.ctx:Get("Mount")
	local found, where, best = nil, nil, REACH
	if at and Hud and not self.On and not self.busy and not (Mount and Mount:Busy()) then
		for place in Plan.OPEN do
			local slot = able(self, place) and self.crew:Slot(place)
			local piece = slot and self.yard.pieces[slot]
			if piece then
				local far = ((piece.At.Position - at) * V(1, 0, 1)).Magnitude
				-- Once a day it is worth something; the hand waits for that. Whoever comes again rides up close.
				local row = (self.ctx.Store:Get("profile.Work.places") or {})[place]
				local again = row and row.joined == Plan.day(workspace:GetServerTimeNow())
				if far < (if again then REACH * 0.6 else best) then
					found, where, best = place, piece:Spot(-3.4, 6, 6), far
				end
			end
		end
	end
	if (self.offer and self.offer.place) == found then
		return
	end
	self:_quiet()
	if found then
		self.offer = {
			place = found,
			stop = Hud:Offer("work.join", {
				icon = "hand",
				x = where.X,
				y = where.Y,
				z = where.Z,
				reach = REACH,
				order = 2,
				fn = function()
					task.spawn(function()
						self:Start(found)
					end)
				end,
			}),
		}
	end
end

-- ─── Begin and end ───────────────────────────────────────────────────────────────────

function Rounds:_world(x: number, y: number, z: number): Vector3
	return self.piece:Out(self.piece:Spot(x, y, z))
end

-- On the ground in front of the place, looking at it.
function Rounds:_stand(x: number, z: number, at: Vector3?): CFrame
	local where = self:_world(x, 0, z)
	local Land = self.ctx:Get("Land")
	where = V(where.X, if Land then Land:Height(where.X, where.Z) else where.Y, where.Z)
	local to = at or self:_world(0, 0, 0)
	return CFrame.lookAt(where, V(to.X, where.Y, to.Z))
end

function Rounds:_put(recipe: string, cframe: CFrame, scale: number?): any
	local Kit = self.ctx.World.Kit
	if not Kit:Has(recipe) then
		return nil
	end
	local thing = Kit:Put(recipe, cframe, { parent = self.yard.folder, scale = scale or 1 })
	self.things[thing] = true
	return thing
end

function Rounds:_drop(thing: any)
	if thing and self.things[thing] then
		self.things[thing] = nil
		self.ctx.World.Kit:Drop(thing)
	end
end

function Rounds:Start(place: string): (boolean, any)
	local worker = able(self, place)
	local slot = worker and self.crew:Slot(place)
	local piece = slot and self.yard.pieces[slot]
	if not piece or self.On or self.busy then
		return false, "Not just now."
	end
	self:_quiet()
	self.busy = true
	local ok, why = self.ctx.Net:Request("Join", { place = place })
	self.busy = false
	if not ok then
		self.ctx.UI.Toast({ Text = tostring(why), Icon = "hand", Kind = "bad" })
		return false, why
	end
	local ctx = self.ctx
	local Mount = ctx:Get("Mount")
	if Mount and Mount:Busy() then
		return false, "Not just now." -- a fight was quicker than the answer
	end
	self.On, self.piece, self.worker = place, piece, worker
	self.clock, self.n, self.good, self.wait, self.over = 0, 0, 0, BEGIN, nil
	self.pose, self.air, self.fall, self.walk = nil, nil, nil, nil -- nothing of the last round
	self.seed = (ctx.Player.UserId + workspace:GetServerTimeNow() // 1) % 997
	self.size, self.x, self.now = worker.row.size, 0, nil
	self.tempo = Plan.tempo(self.size)
	self.guest = self.crew:Take(worker, Plan.MOST + 20)
	self.studs = if Mount and Mount:Body() then Mount:Body().height else 0
	if Mount then
		Mount:Take(WHY)
	end
	local eye = EYES[place]
	self.camera = ctx.Stage.Camera:Take({
		name = "Work.Round",
		priority = 7,
		blend = 0.5,
		step = function()
			local at = self:_world(eye[2].X, eye[2].Y, eye[2].Z)
			return CFrame.lookAt(self:_world(eye[1].X, eye[1].Y, eye[1].Z), at), 58, at
		end,
	})
	self.glass = ctx.UI.Glass({
		Down = function()
			self:Down()
		end,
		Up = function()
			self:Up()
		end,
		Move = function(finger)
			self.stroke = (self.stroke or self.x - finger.Moved.X / 14)
			self:Steer(self.stroke + finger.Moved.X / 14)
		end,
		Keys = { "Space", "ButtonA" },
	})
	ctx.UI.Hud:Only(WHY, {})
	self.sign("hand")
	self:_hud()
	if place == "mill" then
		self.heap = self:_put("toon/round_flour", self:_level(HEAP))
		self.angle = math.pi
	elseif place == "oven" then
		self.tray = self:_put("toon/round_tray", self:_stand(0, 11))
	end
	self:_bodies()
	ctx.Stage.Sound:Play("pop", { at = piece.At.Position })
	return true, nil
end

-- A thing on the ground at a point of the place's frame, looking to the front as the place does.
function Rounds:_level(at: Vector3): CFrame
	return CF(self:_stand(at.X, at.Z).Position) * self.piece.At.Rotation
end

function Rounds:Stop()
	if not self.On then
		return
	end
	local ctx = self.ctx
	self.On, self.over, self.now = nil, nil, nil
	self.down(false)
	self.sign(nil)
	self.slide(0)
	self.glass()
	self.camera:Release(0.5)
	ctx.UI.Hud:Only(WHY, nil)
	self.shows()
	self.door()
	for thing in table.clone(self.things) do
		self:_drop(thing)
	end
	self.heap, self.tray, self.stroke = nil, nil, nil
	if self.guest then
		self.worker.back = 0 -- the crew has her again with its next step
		self.guest = nil
	end
	local Mount = ctx:Get("Mount")
	if Mount and Mount:Busy() == WHY then -- else somebody else carries her by now
		Mount:Carry(nil)
		Mount:Give(WHY)
	end
end

-- All done: everybody cheers, and the server says what it was worth.
function Rounds:_feast()
	local ctx, place, piece = self.ctx, self.On, self.piece
	self.over = AFTER
	self.sign(nil)
	self.pose = "cheer"
	self:_does("cheer")
	piece:Kick("all", "fat", 0.25)
	ctx.Stage.Fx:Burst("confetti", self:_world(0, 9, 3), { size = 1.4 })
	ctx.Stage.Sound:Play("proud", { at = piece.At.Position })
	ctx.Stage.Buzz("medium")
	task.spawn(function()
		local ok, news = ctx.Net:Request("Joined", { place = place })
		if ok and news.gave and self.On == place then
			-- Finished on the spot, or an hour sooner: the thought over the place says the rest.
			ctx.Stage.Fx:Burst("hearts", self:_world(0, 10, 2), { size = 1.4 })
			ctx.Stage.Sound:Play("bell", { at = piece.At.Position })
		end
	end)
end

function Rounds:_does(act: string, seconds: number?)
	local body = self.guest and self.guest.Body
	if body and not body.gone then
		body:Do(act, { seconds = seconds })
	end
end

-- ─── The hands ───────────────────────────────────────────────────────────────────────

function Rounds:Down()
	if not self.On or self.over then
		return
	end
	self.down(true)
	self.stroke = nil
	local now = self.now
	if self.On == "garden" and now and now.state == "stuck" then
		now.held = 0
	elseif self.On == "mill" and now and now.state == "rides" then
		self:_leap(now)
	end
end

function Rounds:Up()
	self.down(false)
	self.stroke = nil
	local now = self.now
	if self.On == "garden" and now and now.state == "stuck" and now.held then
		self:_pull(now)
	end
end

function Rounds:Steer(x: number)
	self.x = math.clamp(x, -Plan.WIDE - 1, Plan.WIDE + 1)
	self.slide(math.round(self.x) * 2)
end

function Rounds:Want(): any
	local now = self.now
	if not self.On or not now then
		return {}
	elseif self.On == "garden" then
		return { down = now.state == "stuck" and (now.held or 0) < now.ripe + 0.15 }
	elseif self.On == "mill" then
		return { down = now.state == "rides" and Plan.top(self.angle) }
	end
	return { x = now.x }
end

function Rounds:_done(good: boolean)
	self.now, self.wait = nil, REST * self.tempo
	if good then
		self.good += 1
		self.ctx.Stage.Sound:Play("clink", { at = self:_world(0, 4, 4), pitch = 1 + 0.12 * self.good })
	end
	if self.good >= Plan.turns[self.On] then
		self:_feast()
	end
end

-- ─── Garden ──────────────────────────────────────────────────────────────────────────

function Rounds:_garden(now: any, dt: number)
	if not now.thing then
		now.x, now.state = ROOTS[(now.n - 1) % #ROOTS + 1], "stuck"
		now.ripe = Plan.ripe(self.seed, now.n, self.size)
		now.thing = self:_put("toon/round_root", CFrame.identity)
		self.piece:Kick("plants", "fat", 0.3)
	end
	local up, shake = 0, 0
	if now.state == "stuck" then
		if now.held then
			now.held += dt
			local share = math.min(1, now.held / now.ripe)
			up, shake = 0.9 * share * share, 0.05 + 0.1 * share
			if now.held >= now.ripe and not now.squeaked then
				now.squeaked = true
				self.ctx.Stage.Sound:Play("squeak", { body = 0, at = self:_world(now.x, 3, 2) })
				self.ctx.Stage.Fx:Burst("sparkle", self:_world(now.x, 5, 2.4), { size = 0.9 })
				self.ctx.Stage.Buzz("light")
			end
			if now.squeaked then
				shake = 0.22
			end
			if Plan.pulled(now.held, now.ripe) == "late" then
				self:_pull(now)
			end
		end
		if now.thing then
			local a = math.sin(self.clock * 38) * shake
			now.thing:PivotTo(
				CF(self:_world(now.x, 0.7 + up, 2)) * self.piece.At.Rotation * CFrame.Angles(0, 0, a)
			)
		end
	else -- it flies over her head and lies behind her
		now.t += dt
		local u = math.min(1, now.t / 0.7)
		local at = self:_world(now.x, 1.6 + 7 * u - 8.2 * u * u, 2 + 9 * u)
		if now.thing then
			now.thing:PivotTo(CF(at) * self.piece.At.Rotation * CFrame.Angles(-u * 5, 0, 0))
		end
		if now.mole then
			now.mole:PivotTo(
				CF(at + V(0, -1.4 + 0.2 * math.sin(self.clock * 14), 0))
					* self.piece.At.Rotation
					* CFrame.Angles(0, 0, 0.5 * math.sin(self.clock * 12))
			)
		end
		if now.t >= 0.7 and not now.fell then
			now.fell = true
			self.ctx.Stage.Fx:Burst("dust", at, { size = 0.8 })
			self.ctx.Stage.Sound:Play("land", { at = at, volume = 0.6 })
		end
		if now.t > (if now.mole then 1.5 else 0.8) then
			self:_drop(now.thing)
			if now.mole then
				self.ctx.Stage.Fx:Burst("dust", at, { size = 1 })
				self:_drop(now.mole)
			end
			self:_done(true)
		end
	end
end

function Rounds:_pull(now: any)
	local how = Plan.pulled(now.held, now.ripe)
	now.held = nil
	if how == "early" then -- it slips back and sticks its tongue out
		now.squeaked = nil
		self.piece:Kick("plants", "fat", -0.25)
		self.ctx.Stage.Sound:Play("bounce", { at = self:_world(now.x, 3, 2), volume = 0.6 })
		return
	end
	now.state, now.t = "flies", 0
	self.fall = 0.9 -- plop, she sits
	self.piece:Kick("plants", "up", 0.8)
	self.ctx.Stage.Fx:Burst("crumbs", self:_world(now.x, 3, 2), { size = 1 })
	self.ctx.Stage.Sound:Play("pop", { at = self:_world(now.x, 3, 2), pitch = 0.9 + 0.08 * now.n })
	if how == "late" then
		now.mole = self:_put("toon/round_mole", CFrame.identity)
		self.ctx.Stage.Sound:Play("squeak", { body = 1, at = self:_world(now.x, 3, 2) })
	end
	self:_does("hop")
end

-- ─── Mill ────────────────────────────────────────────────────────────────────────────

function Rounds:_seat(): Vector3
	return self:_world(HUB.X + SAIL * math.sin(self.angle), HUB.Y + SAIL * math.cos(self.angle) - 0.4, HUB.Z)
end

function Rounds:_mill(now: any, dt: number)
	if not now.state then
		now.state = "rides"
		self.ctx.Stage.Sound:Play("whoosh", { at = self:_seat(), volume = 0.5 })
	end
	if now.state == "rides" then
		local top = Plan.top(self.angle)
		if top and not now.top and self.heap then
			self.ctx.Stage.Fx:Burst("sparkle", self.heap:GetPivot().Position + V(0, 3, 0), { size = 1.2 })
			self.ctx.Stage.Sound:Play("tick", { at = self:_seat() })
		end
		now.top = top
		return
	end
	now.t += dt
	local u = math.min(1, now.t / now.seconds)
	self.air = now.from:Lerp(now.to, u) + V(0, 4 * now.high * u * (1 - u), 0)
	if u >= 1 and not now.fell then
		now.fell, self.pose = true, if now.good then "sit" else "knock"
		self.ctx.Stage.Fx:Burst("dust", now.to + V(0, 1, 0), { size = if now.good then 2.4 else 1 })
		self.ctx.Stage.Sound:Play("land", { at = now.to })
		if not now.good then
			self.ctx.Stage.Fx:Burst("dizzy", now.to + V(0, 5, 0), { size = 0.8 })
		else
			self.ctx.Stage.Sound:Play("sneeze", { body = 0, at = now.to })
			self:_does("hop")
		end
	end
	if now.t > now.seconds + 0.8 * self.tempo then
		self.air, self.pose = nil, nil
		self:_done(now.good)
	end
end

function Rounds:_leap(now: any)
	now.good = Plan.top(self.angle)
	now.state, now.t, now.from = "flies", 0, self:_seat()
	local heap = self:_level(HEAP).Position
	now.to = if now.good
		then heap + V(0, 1.2, 0)
		else self:_stand(HUB.X + 3.5 * math.sin(self.angle), 7.5).Position
	now.high = if now.good then 3 else 0.6
	now.seconds = if now.good then 0.75 else 0.5
	self.pose = "open"
	self.ctx.Stage.Sound:Play("whoosh", { at = now.from, pitch = 1.3 })
end

-- ─── Oven ────────────────────────────────────────────────────────────────────────────

function Rounds:_oven(now: any, dt: number)
	if not now.thing then
		now.x, now.high, now.seconds = Plan.dough(self.seed, now.n, self.size)
		now.t = 0
		now.thing = self:_put("toon/round_dough", CFrame.identity)
		self.piece:Kick("fire", "fat", 0.6)
		self.piece:Kick("all", "fat", 0.1)
		self.ctx.Stage.Sound:Play("whoosh", { at = self:_world(0, 3, 4) })
		self:_does("hop")
	end
	now.t += dt
	local u = now.t / now.seconds
	local from, to = V(0, 2, 5), V(now.x, TRAY, 11)
	local at = from:Lerp(to, math.min(1, u)) + V(0, 4 * now.high * u * (1 - math.min(1, u)), 0)
	if u >= 1 and now.caught == nil then
		now.caught = Plan.caught(self.x, now.x)
		if now.caught then
			self.piece:Kick("all", "up", 0.4)
			self.ctx.Stage.Fx:Burst("stars", self:_world(self.x, TRAY + 1, 11), { size = 0.9 })
			self.ctx.Stage.Sound:Play(
				"pop",
				{ at = self:_world(self.x, TRAY, 11), pitch = 0.9 + 0.1 * now.n }
			)
			self.ctx.Stage.Buzz("light")
		else
			self.ctx.Stage.Fx:Burst("splat", self:_world(now.x, 1, 11), { size = 0.8 })
			self.ctx.Stage.Sound:Play("splat", { at = self:_world(now.x, 1, 11) })
			self.pose = "knock"
		end
	end
	if now.caught then
		at = V(self.x, TRAY + 0.3, 11)
	elseif now.caught == false then
		at = V(now.x, math.max(0, TRAY - GRAVITY * (now.t - now.seconds) ^ 2), 11)
	end
	if now.thing then
		local flat = if now.caught == false and at.Y <= 0 then 0.6 else 0
		now.thing:PivotTo(
			CF(self:_world(at.X, at.Y, at.Z))
				* self.piece.At.Rotation
				* CFrame.Angles(0, 0, if u < 1 then u * TAU else flat)
		)
	end
	if now.t > now.seconds + 0.8 then
		self:_drop(now.thing)
		self.pose = nil
		if now.caught then
			self.ctx.Stage.Fx:Burst("smoke", self:_world(0, 3, 6), { size = 0.7 })
		end
		self:_done(now.caught)
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

-- Where she stands or sits, and the one she rides beside the place.
function Rounds:_bodies()
	local Mount = self.ctx:Get("Mount")
	if not Mount or not Mount.Carry then
		return
	end
	local hero, pose
	if self.On == "garden" then
		local x = if self.now then self.now.x or 0 else 0
		self.walk = (self.walk or x) + (x - (self.walk or x)) * 0.2
		hero, pose = self:_stand(self.walk, 6.4), if self.down() then "brace" else "stand"
		if (self.fall or 0) > 0 then
			hero, pose = self:_stand(self.walk, 8.4), "sit"
		end
	elseif self.On == "mill" then
		local at = self.air or self:_seat()
		hero = CF(at) * self.piece.At.Rotation * CFrame.Angles(0, math.pi, 0)
		pose = if self.air then "open" else "sit"
	else
		hero, pose = self:_stand(self.x, 11), "carry"
	end
	local side = 9 + self.studs * 0.6
	Mount:Carry({
		hero = hero,
		pose = self.pose or pose,
		body = if self.studs > 0 then self:_stand(side, 5) else nil,
		studs = if self.studs > 0 then self.studs else nil,
	})
	if self.tray then
		self.tray:PivotTo(CF(self:_world(self.x, TRAY, 11)) * self.piece.At.Rotation)
	end
end

local function stick(): number
	local x = 0
	if UserInputService:GetFocusedTextBox() then
		return 0 -- she writes to somebody
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
		x += 1
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
		x -= 1
	end
	if x == 0 and UserInputService.GamepadEnabled then
		for _, input in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
			if input.KeyCode == Enum.KeyCode.Thumbstick1 and math.abs(input.Position.X) > 0.18 then
				x = input.Position.X
			elseif input.UserInputState == Enum.UserInputState.Begin then
				if input.KeyCode == Enum.KeyCode.DPadRight then
					x = 1
				elseif input.KeyCode == Enum.KeyCode.DPadLeft then
					x = -1
				end
			end
		end
	end
	return x
end

function Rounds:Step(dt: number)
	if not self.On then
		return
	elseif self.piece.gone or self.yard.pieces[self.crew:Slot(self.On) or ""] ~= self.piece then
		self:Stop() -- somebody has put the place away
		return
	end
	local Mount = self.ctx:Get("Mount")
	if Mount and Mount:Busy() ~= WHY then
		self:Stop() -- a fight has begun
		return
	end
	self.clock += dt
	self.fall = math.max(0, (self.fall or 0) - dt)
	if self.On == "mill" then
		self.angle = (self.angle + TAU * dt / (Plan.SPIN * self.tempo)) % TAU
		-- The sails turn the way she goes round: to the right over the top.
		self.piece.State.angle, self.piece.State.speed, self.piece.State.quick = -self.angle % TAU, 0, 0
	elseif self.On == "oven" then
		local way = stick()
		if way ~= 0 then
			self:Steer(self.x + way * 13 * dt)
		end
	end
	if self.over then
		self.over -= dt
		if self.over <= 0 then
			self:Stop()
			return
		end
	elseif self.clock > Plan.MOST and not (self.now and self.now.state == "flies") then
		if self.good > 0 then
			self.now = nil
			self:_feast() -- she has played along, that is enough
		else
			self:Stop()
			return
		end
	elseif self.now then
		if self.On == "garden" then
			self:_garden(self.now, dt)
		elseif self.On == "mill" then
			self:_mill(self.now, dt)
		else
			self:_oven(self.now, dt)
		end
	else
		self.wait -= dt
		if self.wait <= 0 then
			self.n += 1
			self.now = { n = self.n }
		end
	end
	self:_bodies()
end

function Rounds:Destroy()
	self:_quiet()
	self:Stop()
end

return Rounds
