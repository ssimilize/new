--[[
	Pile: the stars the pets grazed together. It grows while one watches, small pets nibble at it, one sleeps on top of a big
	one. Run into it and it bursts in the same frame; the server counts afterwards.

		local pile = Pile.new(ctx, plot, { put, drop, friends, own })
		pile:Amount() -> stars       what lies there now, counted like the server does
		pile:Burst()                 everything flies into the jar
		pile:Step(dt, me)            me = the player in the frame of the plot, or nil

	The truth is the save (`pile` at `at`, growing with session.Ranch.rate). From a burst until the save has caught up a stand-in
	counts instead: nothing left, growing from this second on. So the pile never comes back for a moment, and no star is counted
	twice: the jar shows what was promised until the server has paid it.
]]

local replicated = game:GetService("ReplicatedStorage")
local Ranch = require(replicated.Content.Ranch)
local Rules = require(replicated.Systems.Ranch.Rules)
local Spring = require(replicated.Packages.Spring)

local Pile = {}
Pile.__index = Pile

local SIZES = 9
local RADIUS = { 1.5, 2.3, 3.2, 4.2, 5.2, 6.3, 7.5, 8.9, 10.6 } -- of the recipes
local TOP = { 2.6, 3.6, 4.8, 6, 7, 8.2, 9.6, 11.2, 13.2 } -- where the star on top ends
local LOST = { ["Connection problem. Try again."] = true, TooFast = true, NotReady = true, Busy = true }
local TRIES = 14
local AGAIN = 1.05 -- the server takes one a second
local BED = 6 -- from this size on somebody sleeps on it
local LOOK = 0.25 -- seconds between two looks at how much there is

function Pile.new(ctx: any, plot: CFrame, tools: any)
	local self = setmetatable({
		ctx = ctx,
		at = plot * CFrame.new(Ranch.PILE),
		tools = tools,
		index = 0,
		scale = 1,
		thing = nil,
		grow = Spring.new(0, 2.4, 0.4),
		stand = nil, -- { at, old, till }: after a burst, until the save has caught up
		look = 0,
		time = 0,
		nibble = 3,
		away = true, -- the player has left it since the last burst
	}, Pile)
	self.stop = ctx.UI.Touch({
		Name = "Pile",
		At = function()
			return (self.at * CFrame.new(0, (TOP[self.index] or 2) * 0.4, 0)).Position
		end,
		Size = function()
			return (RADIUS[self.index] or 1) * 1.7
		end,
		Far = 120,
		Near = 12,
		Icon = "star",
		On = function()
			return self.index > 0
		end,
		Press = function(on)
			if on then
				self.grow:Kick(-1.4)
			end
		end,
		Do = function()
			self:Burst()
		end,
	})
	return self
end

-- ─── How much there is ───────────────────────────────────────────────────────────────

function Pile:_state(): (number, number, number, number)
	local store = self.ctx.Store
	local save, session = store:Get("profile.Ranch"), store:Get("session.Ranch")
	local rate = session and session.rate or 0
	if not save then
		return 0, 0, 0, 0
	end
	local stand = self.stand
	if stand then
		return 0, stand.grazed, stand.at, rate
	end
	return save.pile, save.grazed, save.at, rate
end

function Pile:Amount(): number
	local pile, grazed, at, rate = self:_state()
	return math.floor((Rules.graze(pile, grazed, self.ctx:Now() - at, rate)))
end

-- Hours of grazing, 0 to 8, with a fraction.
function Pile:_hours(): number
	local pile, grazed, at, rate = self:_state()
	local stars = Rules.graze(pile, grazed, self.ctx:Now() - at, rate)
	return if stars < 1 or rate <= 0 then 0 else math.clamp(stars / rate / 3600, 0.001, 8)
end

-- Which of the nine, and how big it is in its own size: 0.8 to 1.
function Pile.size(hours: number): (number, number)
	if hours <= 0 then
		return 0, 1
	elseif hours < 0.25 then
		return 1, 0.55 + 0.45 * hours / 0.25
	end
	local index = math.min(SIZES, 1 + math.ceil(hours - 1e-6))
	return index, 0.84 + 0.16 * (hours - (index - 2))
end

-- ─── The burst ───────────────────────────────────────────────────────────────────────

function Pile:_ask()
	local settled = false
	for try = 1, TRIES do
		task.spawn(function()
			local ok, answer = self.ctx.Net:Request("Collect")
			if not settled and (ok or not LOST[answer]) then
				settled = true
			end
		end)
		local till = os.clock() + if try == TRIES then 3 else AGAIN
		repeat
			task.wait(0.05)
		until settled or os.clock() >= till
		if settled then
			break
		end
	end
	local stand = self.stand
	if stand then
		stand.answered = os.clock()
	end
end

function Pile:Burst()
	local index = self.index
	if index == 0 or self.stand and not self.stand.answered then
		return
	end
	local amount = self:Amount()
	if amount < 1 then
		return
	end
	local ctx = self.ctx
	local Stage = ctx.Stage
	local _, grazed = self:_state()
	local save = ctx.Store:Get("profile.Ranch")
	local now = ctx:Now()
	self.stand = { at = now, grazed = grazed + math.max(0, now - save.at), old = save.at }
	local middle = (self.at * CFrame.new(0, TOP[index] * 0.45, 0)).Position
	local size = 0.8 + index * 0.35
	Stage.Fx:Burst("coin", middle, { size = size })
	Stage.Fx:Burst("stars", middle, { size = size * 1.2 })
	Stage.Fx:Wave(self.at.Position, { size = size })
	Stage.Sound:Play(if index >= 5 then "great" else "good", { at = middle })
	Stage.Sound:Play("pop", { at = middle, pitch = 1.25 - index * 0.06 })
	Stage.Buzz(if index >= 5 then "medium" else "light")
	if index >= 5 then
		Stage.Camera:Shake(0.12 + index * 0.03, middle)
		ctx.Critters.Thump(self.at.Position, 0.5)
	end
	local Pets = ctx:Get("Pets")
	if Pets then
		Pets:Expect()(middle, amount)
	end
	self:_show(0)
	self:_wake()
	ctx.Cue:Publish("PileBurst", amount)
	task.spawn(function()
		self:_ask()
	end)
end

-- Whoever slept on it rolls down and is wide awake.
function Pile:_wake()
	local bed = self.bed
	self.bed = nil
	if bed and not bed.gone then
		local body = bed.body
		local down = self.at * CFrame.new(3, 0, 4)
		body:Stop()
		body:Do("jump", { to = down.Position, height = 5, seconds = 0.8 }):Then(function()
			if not body.gone then
				body:Do("tumble"):Then(function()
					bed.Give()
				end)
			end
		end)
	end
	for _, guest in self.eaters or {} do
		if not guest.gone then
			guest.body:Stop()
			guest.body:Do("hop")
			guest.till = math.min(guest.till, self.tools.friends.time + 1.5)
		end
	end
	self.eaters = {}
end

-- ─── What is seen ────────────────────────────────────────────────────────────────────

function Pile:_show(index: number)
	if index == self.index then
		return
	end
	local more = index > self.index and self.index > 0
	if self.thing then
		self.tools.drop(self.thing)
		self.thing = nil
	end
	self.index = index
	if index > 0 then
		self.thing = self.tools.put("toon/pile_" .. index, CFrame.new(Ranch.PILE), nil)
		self.drawn = nil
		if more then
			self.grow:Kick(2)
			self.ctx.Stage.Fx:Burst(
				"stars",
				(self.at * CFrame.new(0, TOP[index] * 0.6, 0)).Position,
				{ size = 1.5 }
			)
		end
	end
end

-- A small star drops on it, and it wobbles.
function Pile:Drip()
	if self.index > 0 then
		self.grow:Kick(0.9)
		self.ctx.Stage.Fx:Burst(
			"stars",
			(self.at * CFrame.new(0, TOP[self.index] * self.scale, 0)).Position,
			{ size = 0.5, count = 4 }
		)
	end
end

-- Somebody small nibbles at it, somebody smaller sleeps on it.
function Pile:_company()
	local friends = self.tools.friends
	self.eaters = self.eaters or {}
	for at = #self.eaters, 1, -1 do
		if self.eaters[at].gone then
			table.remove(self.eaters, at)
		end
	end
	if self.index >= BED and not (self.bed and not self.bed.gone) then
		local line = friends:Near(self.at.Position, 90, 1, 4.5)[1]
		local guest = line and friends:Take(line, 70)
		if guest then
			self.bed = guest
			local body = guest.body
			local side = (body.place.Position - self.at.Position) * Vector3.new(1, 0, 1)
			local foot = self.at.Position
				+ (side + Vector3.new(0.01, 0, 0)).Unit * (RADIUS[self.index] + body.height * 0.5)
			body:WalkTo(foot, { speed = "run", face = self.at.Position }):Then(function(walk)
				if walk.Cut or guest.gone or self.index < BED then
					return
				end
				local bed = self.at * CFrame.new(1.2, TOP[self.index] * self.scale * 0.74, 1)
				body:Do("jump", { to = bed.Position, height = 5, seconds = 1 }):Then(function(jump)
					if jump.Cut or guest.gone then
						return
					end
					self:Drip()
					body:Do("sleep")
				end)
			end)
		end
	elseif self.index >= 2 and #self.eaters < 2 then
		local line = friends:Near(self.at.Position, 70, 1, 8)[1]
		local guest = line and friends:Take(line, 13)
		if guest then
			table.insert(self.eaters, guest)
			local body = guest.body
			local a = math.rad(200 + 85 * #self.eaters + 40 * math.sin(self.time))
			local far = RADIUS[self.index] + body.height * 0.55
			local spot = self.at * CFrame.new(math.sin(a) * far, 0, math.cos(a) * far)
			body:WalkTo(spot.Position, { face = self.at.Position }):Then(function(walk)
				if not walk.Cut and not guest.gone then
					body:Do("eat", { seconds = 5 }):Then(function(eaten)
						if not eaten.Cut and not guest.gone then
							self:Drip() -- she adds one, too
							body:Do("proud")
						end
					end)
				end
			end)
		end
	end
end

function Pile:Step(dt: number, me: Vector3?)
	self.time += dt
	local stand = self.stand
	if stand and stand.answered then
		-- The save has moved on, or it never will.
		if self.ctx.Store:Get("profile.Ranch").at ~= stand.old or os.clock() - stand.answered > 3 then
			self.stand = nil
		end
	end
	self.look -= dt
	if self.look <= 0 then
		self.look = LOOK
		local index, scale = Pile.size(self:_hours())
		self:_show(index)
		self.scale = scale
	end
	if self.index == 0 then
		-- Who stands where it was does not collect every single star that grows there.
		self.away = me == nil or (me - Ranch.PILE).Magnitude > 9
		return
	end
	self.grow:Step(dt)
	local wobble = self.grow.Position
	local scale = self.scale
	if
		self.thing and (not self.drawn or math.abs(wobble) > 0.002 or math.abs(scale - self.drawn) > 0.002)
	then
		self.drawn = scale
		-- It sinks into the grass where it is not fully grown, and leans when it wobbles.
		self.thing:PivotTo(
			self.at
				* CFrame.new(0, -(1 - scale) * TOP[self.index] * 0.9 + 0.12 * wobble * self.index, 0)
				* CFrame.Angles(0.05 * wobble, 0, 0.04 * wobble)
		)
	end
	if me then
		local far = Vector3.new(me.X - Ranch.PILE.X, 0, me.Z - Ranch.PILE.Z).Magnitude
		local near = far < RADIUS[self.index] * scale + 1.6 and me.Y < 20
		if near and self.away then
			self:Burst()
			self.away = false
		elseif not near then
			self.away = true
		end
	end
	self.nibble -= dt
	if self.nibble <= 0 then
		self.nibble = 7
		self:_company()
	end
end

function Pile:Destroy()
	self.stop()
end

return Pile
