--[[
	Beats: the steps after the first minute. Each shows once in a life what to do next, and it is always a pet that shows it.

		friend   the second pet runs to the plank and asks for the seat beside the player; a touch, or some seconds, and she has it
		trick    in that flight the ghost thumb touches the trick when it is ready for the first time
		place    a pet sits down beside the empty place that the jar can pay, and looks from it to the player
		teen     close to the next form she shivers; when she has grown Big Mama gets up, is proud, and lies down again
		jelly    after the first time in the Lagoon it rains jelly on the ranch

		local beats = Beats.new(ctx, plot, thumb)      beats:Step(dt)      beats.Done      beats:Destroy()

	What the player has done already counts as seen. Whoever jumps, feeds or opens a screen is never held up.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Live = require(ReplicatedStorage.Packages.Live)
local Config = require(ReplicatedStorage.Systems.Opening.Config)

local Guide = require(script.Parent.Guide)
local Look = require(script.Parent.Look)
local Rain = require(script.Parent.Rain)
local Thumb = require(script.Parent.Thumb)

local STEPS = { "friend", "trick", "place", "teen", "jelly" }
local EVERY = 0.4 -- seconds between two looks at what is due

local Beats = {}
Beats.__index = Beats

local function plain(fn: () -> any): any
	return Live.Untrack(fn)
end

function Beats.new(ctx: any, plot: CFrame, thumb: any)
	local self = setmetatable({
		ctx = ctx,
		plot = plot,
		thumb = thumb,
		wait = 0,
		seen = {},
		Done = false,
		connections = {},
	}, Beats) :: any
	for step in (ctx.Store:Get("profile.Opening") or {}).seen or {} do
		self.seen[step] = true
	end
	self:_past()
	local function hear(name: string, fn: (...any) -> ())
		table.insert(self.connections, ctx.Cue:Subscribe(name, fn))
	end
	hear("Seesaw.Called", function()
		self:_drop() -- before the show looks for its jumpers
		-- Somebody quick: she has waited for one jump in vain. Back home she takes the seat without asking.
		self.hurried = not self.seen.friend and self:_idle() ~= nil
	end)
	hear("Seesaw.Bought", function(what)
		if what == "place" then
			self:_filled()
		end
	end)
	hear("Pets.Evolved", function(_, from, form)
		if form > from and form == 2 then
			self:_proud()
		end
	end)
	hear("Flight.Began", function(plan)
		self.crew = plan.crew ~= nil and #plan.crew > 0
	end)
	hear("Flight.TrickReady", function(slot)
		if self.crew and not self.seen.trick then
			self.slot = slot
		end
	end)
	hear("Flight.Trick", function()
		if self.slot then
			self.slot = nil
			self.thumb:Hide()
			self:_mark("trick")
		end
	end)
	hear("Flight.Peak", function()
		if self.slot then
			self.slot = nil
			self.thumb:Hide()
		end
	end)
	return self
end

-- ─── What was seen ───────────────────────────────────────────────────────────────────

function Beats:_mark(step: string)
	if self.seen[step] then
		return
	end
	self.seen[step] = true
	self.ctx.Cue:Publish("Step", step, false)
	task.spawn(function()
		for try = 1, 4 do
			if self.ctx.Net:Request("Seen", { step = step }) then
				return
			end
			task.wait(try)
		end
	end)
	self:_check()
end

function Beats:_check()
	for _, step in STEPS do
		if not self.seen[step] then
			return
		end
	end
	self.Done = true
end

-- Somebody who comes back, or who was quicker than we: done is done.
function Beats:_past()
	local store = self.ctx.Store
	local pets = store:Get("profile.Pets.pets") or {}
	for _, pet in pets do
		if Laws.form(Laws.kg(pet.eaten or 0)) >= 2 then
			self:_mark("teen")
			break
		end
	end
	local seesaw = store:Get("profile.Seesaw") or {}
	if (seesaw.places or 1) >= 2 then
		self:_mark("place")
	end
	if (store:Get("profile.Worlds.open") or 1) >= 3 then
		self:_mark("jelly")
	end
	self:_check()
end

-- ─── Who is free ─────────────────────────────────────────────────────────────────────

-- The heaviest that neither jumps nor flies; nil: everybody has something to do.
function Beats:_idle(): string?
	local Pets = self.ctx:Get("Pets")
	return plain(function()
		local team, best, most = Pets:Team(), nil, 0
		for _, line in Pets:Lines() do
			local kg = Pets:Kg(line)
			if kg > most and not table.find(team.jump, line) and not table.find(team.fly, line) then
				best, most = line, kg
			end
		end
		return best
	end)
end

function Beats:_landed(): boolean
	local Flight = self.ctx:Get("Flight")
	return self.ctx.UI.Hud.Now() == "ranch" and not (Flight and plain(function()
		return Flight:Busy()
	end))
end

function Beats:_home(): boolean
	return self:_landed()
		and self.ctx.Router:Current() == nil
		and not self.ctx.Store:Get("profile.Eggs.shell")
end

function Beats:_drop()
	if self.guide then
		self.guide:Destroy()
		self.guide = nil
	end
	self.asks = nil
	if self.look then
		self.look:At(nil)
		self.look = nil
	end
end

function Beats:_send(step: string, options: any): boolean
	self.guide = Guide.new(self.ctx, options)
	if self.guide then
		self.asks = step
		-- A glance, as long as nobody walks: she may be running behind the player's back.
		local body = self.guide.body
		self.look = Look.new(self.ctx)
		self.look:At(function()
			return body.place.Position + Vector3.new(0, body.height / 2, 0)
		end, 13)
		self.ctx.Cue:Publish("Step", step, true)
	end
	return self.guide ~= nil
end

local function add(list: { string }, line: string): { string }
	local new = table.clone(list)
	table.insert(new, line)
	return new
end

-- ─── The second pet: beside the player ───────────────────────────────────────────────

function Beats:_friend(): boolean
	local Pets = self.ctx:Get("Pets")
	local team = plain(function()
		return Pets:Team()
	end)
	if #team.fly > 0 then
		self:_mark("friend")
		return false
	end
	local line = self:_idle()
	local _, seats = Pets:Places()
	if not line or #team.jump == 0 or seats < 1 then
		return false
	end
	if self.hurried then
		self:_sit(line)
		return true
	end
	local low = Ranch.ends(4)
	return self:_send("friend", {
		line = line,
		at = self.plot * (Vector3.new(low.X, 0, low.Z) + Vector3.new(3.5, 0, 5)),
		towards = self.plot * low,
		icon = "feather",
		tap = function()
			self:_sit(line)
		end,
	})
end

function Beats:_sit(line: string)
	local Pets = self.ctx:Get("Pets")
	local body = if self.guide then self.guide.body else Pets:Body(line)
	self:_drop()
	if body and not body.gone then
		body:Do("cheer")
		self.ctx.Stage.Fx:Burst("hearts", body:Anchor("head"), { size = 0.8 })
		self.ctx.Stage.Sound:Play("cheer", { at = body.place.Position })
	end
	local team = plain(function()
		return Pets:Team()
	end)
	if #team.fly == 0 then
		Pets:Order({ jump = team.jump, fly = { line } })
	end
	self:_mark("friend")
end

-- ─── The first place ─────────────────────────────────────────────────────────────────

function Beats:_place(): boolean
	local Pets, Seesaw = self.ctx:Get("Pets"), self.ctx:Get("Seesaw")
	local spot = Seesaw and Seesaw.Spot and Seesaw:Spot("place")
	if not spot or not plain(function()
		return Seesaw:CanBuy()
	end) then
		return false
	end
	local line = self:_idle() or plain(function()
		return Pets:Team().fly[1]
	end)
	return line ~= nil
		and self:_send("place", {
			line = line,
			at = spot + self.plot:VectorToWorldSpace(Vector3.new(5, 0, 3)),
			towards = spot, -- its price hangs over it: that is the bubble
		})
end

-- An empty place is no fun: who pointed at it takes it.
function Beats:_filled()
	local Pets = self.ctx:Get("Pets")
	local line = self.guide and self.asks == "place" and self.guide.options.line or self:_idle()
	self:_drop()
	local first = not self.seen.place
	self:_mark("place")
	if not line or not first then
		return
	end
	local team = plain(function()
		return Pets:Team()
	end)
	if #team.jump ~= 1 then
		return
	end
	local fly = table.clone(team.fly)
	local at = table.find(fly, line)
	if at then
		table.remove(fly, at)
	end
	local body = Pets:Body(line)
	if body then
		body:Do("cheer")
	end
	-- The seesaw tells the server first that there are two places now.
	task.delay(0.1, function()
		Pets:Order({ jump = add(team.jump, line), fly = fly })
	end)
end

-- ─── Growing up ──────────────────────────────────────────────────────────────────────

function Beats:_shiver(dt: number)
	self.cold = (self.cold or 1) - dt
	if self.cold > 0 then
		return
	end
	self.cold = Config.SHIVER
	local Pets = self.ctx:Get("Pets")
	plain(function()
		for _, line in Pets:Lines() do
			local kg = Pets:Kg(line)
			local body = Pets:Body(line)
			if
				body
				and Laws.form(kg) == 1
				and kg >= Laws.FORMS[2].kg * Config.TEEN_NEAR
				and not body:Doing()
			then
				body:Do("shiver")
				self.ctx.Stage.Fx:Burst("sparks", body:Anchor("head"), { size = 0.5 })
				self.ctx.Cue:Publish("Step", "teen", true)
				return nil
			end
		end
		return nil
	end)
end

-- Her mother has seen it.
function Beats:_proud()
	if self.seen.teen then
		return
	end
	self:_mark("teen")
	local home = self.ctx:Get("Ranch")
	if not home or not home.BorrowMama then
		return
	end
	task.delay(1.2, function()
		local body = self:_home() and home:BorrowMama("Opening")
		if not body then
			return
		end
		body:Do("proud")
		self.ctx.Critters.Thump(body.place.Position, 0.7)
		self.ctx.Stage.Sound:Play("purr", { at = body.place.Position, pitch = 0.45 })
		self.ctx.Stage.Fx:Burst("hearts", body:Anchor("head"), { size = 4 })
		task.wait(3)
		home:MamaBack()
	end)
end

-- ─── The second world ────────────────────────────────────────────────────────────────

function Beats:_jelly()
	if (self.ctx.Store:Get("profile.Worlds.open") or 1) >= 2 and not self.rain then
		self.rain = Rain.new(self.ctx, self.plot, Config.RAIN)
		self:_mark("jelly")
		self.Done = false -- until it is dry again
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Beats:Step(dt: number)
	if self.rain and not self.rain:Step(dt) then
		self.rain:Destroy()
		self.rain = nil
		self:_check()
	end
	if self.slot then
		self.thumb:Show("tap", Thumb.control(self.ctx.UI.Hud:Find("trick" .. self.slot)))
	end
	if self.guide then
		self.guide:Step(dt)
		if self.look then
			self.look:Step(dt)
			if self.guide.Sits > Config.GLANCE then
				self.look:At(nil)
				self.look = nil
			end
		end
		if self.guide.body.gone or not self:_home() then
			self:_drop()
		elseif self.asks == "friend" and self.guide.Sits > Config.SIT then
			self:_sit(self.guide.options.line)
		end
	end
	self.wait -= dt
	if self.wait > 0 then
		return
	end
	self.wait = EVERY
	if self.hurried and not self.seen.friend and not self.guide and self:_landed() then
		self:_friend()
	end
	if not self:_home() then
		return
	end
	if not self.seen.jelly then
		self:_jelly()
	end
	if not self.seen.teen then
		self:_shiver(EVERY)
	end
	if self.guide or not self.ctx:Get("Pets") then
		return
	end
	if not self.seen.friend and self:_friend() then
		return
	end
	if self.seen.friend and not self.seen.place then
		self:_place()
	end
end

function Beats:Destroy()
	self:_drop()
	if self.rain then
		self.rain:Destroy()
	end
	for _, connection in self.connections do
		if type(connection) == "function" then
			connection()
		else
			connection:Disconnect()
		end
	end
end

return Beats
