--[[
	Gather: the Great Launch on the plaza. Whoever comes brings the heaviest pet: she leaps in over the roofs and waits
	around the seesaw. On the quarter hour they jump, the lightest first.

		local gather = Gather.new(world, plaza, mates)
		gather:Go({ launch, riders, at })     I am one of them: the seesaw's own show, on the plaza
		gather:Step(dt)                       everybody else sees the same from the grass

	The bodies belong to nobody's herd here, except mine: she is lent by the pets and goes home afterwards.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Lines = require(ReplicatedStorage.Content.Lines)
local shared = ReplicatedStorage.Systems.Together
local Config = require(shared.Config)
local Spots = require(shared.Spots)

local Ask = require(script.Parent.Ask)
local Near = require(script.Parent.Near)
local Tag = require(script.Parent.Tag)

local COME = 1.5 -- seconds of the leap onto the plaza
local MANY = 3 -- from so many on the launch is one show for the whole square (Stage.Moment "together")
local EARLY = 0.35 -- the server wants the taps no earlier than this before its own last landing

local Gather = {}
Gather.__index = Gather

function Gather.new(world: any, plaza: any, mates: any)
	return setmetatable({
		world = world,
		plaza = plaza,
		mates = mates,
		bodies = {}, -- [key] = { critter, line, spot, place, tag, mine?, from?, land? }
		taken = {}, -- [place] = key
		dolls = {}, -- the other riders beside me on the plank
		show = nil :: any,
		puppet = nil :: any,
		golden = nil :: any,
		look = 0,
	}, Gather)
end

-- ─── They come ───────────────────────────────────────────────────────────────────────

function Gather:_come(key: string, row: any)
	local world = self.world
	local ctx = world.ctx
	local place = 1
	while self.taken[place] do
		place += 1
	end
	local spot = Spots.giant(place)
	local mine = key == world.key
	local Pets = ctx:Get("Pets")
	local critter = if mine and Pets then Pets:Borrow(row.line, "Together") else nil
	local entry: any = { line = row.line, spot = spot, place = place, name = row.name }
	if critter then
		entry.mine, entry.from = true, critter.place
	else
		critter = ctx.Critters.New({ line = row.line, kg = math.max(20, row.kg), own = mine })
		critter:Place(spot * CFrame.new(0, 0, 80))
	end
	entry.critter = critter
	entry.quiet = critter.quiet
	critter.quiet = true
	critter:Stop()
	critter:Do("jump", {
		seconds = COME,
		to = spot.Position,
		face = Spots.PLAZA.Position * 0.72,
		height = 26 + critter.height,
		crouch = 0.3,
	})
	entry.land = COME
	entry.tag = Tag.new(world, row.name, { up = critter.height + 3, far = 260 })
	entry.tag:Place(spot.Position)
	self.bodies[key], self.taken[place] = entry, key
end

function Gather:_leave(key: string, softly: boolean?)
	local entry = self.bodies[key]
	if not entry then
		return
	end
	self.bodies[key], self.taken[entry.place] = nil, nil
	entry.tag:Destroy()
	local critter = entry.critter
	if critter.gone then
		return
	end
	critter.quiet = entry.quiet
	critter:LookAt(nil)
	if softly then
		self.world.ctx.Stage.Sound:Play("poof", { at = critter.place.Position })
		self.world.ctx.Stage.Fx:Burst("smoke", critter.place.Position, { size = critter.height / 5 })
	end
	if entry.mine then
		critter:Stop()
		critter:Place(entry.from)
		self.world.ctx:Get("Pets"):GiveBack(entry.line)
	else
		critter:Destroy()
	end
end

function Gather:_sync()
	local great = self.world.ctx.Store:Get("global.Together.great")
	local riders = great and great.riders or {}
	for key, entry in table.clone(self.bodies) do
		local row = riders[key]
		if not row or row.line ~= entry.line then
			self:_leave(key, true)
		end
	end
	for key, row in riders do
		if row.state == "in" and not self.bodies[key] then
			self:_come(key, row)
		end
	end
	return great
end

-- They land, look at the plank, and cannot stand still.
function Gather:_wait(dt: number)
	local ctx = self.world.ctx
	local plank = self.plaza.plank
	for _, entry in self.bodies do
		local critter = entry.critter
		if entry.land then
			entry.land -= dt
			if entry.land <= 0 then
				entry.land = nil
				entry.next = 1 + 0.4 * entry.place
				if critter:Doing() == "jump" then
					critter:Place(entry.spot)
				end
				local weight = if critter.height > 14
					then "giant"
					elseif critter.height > 5 then "heavy"
					else "light"
				ctx.Stage.Moment(
					"land." .. weight,
					entry.spot.Position,
					{ size = math.clamp(critter.height / 12, 0.5, 2.4) }
				)
				if weight == "giant" then
					ctx.Stage.Ground:Print(entry.spot, critter.height * 0.2, { craft = "toon" })
				end
				ctx.Critters.Thump(entry.spot.Position, math.clamp(critter.height / 30, 0.2, 1))
				if plank then
					plank:Jolt(math.clamp(critter.height / 40, 0.1, 0.6))
				end
			end
		else
			entry.next -= dt
			if entry.next <= 0 then
				entry.next = 2.6 + (entry.place * 1.7) % 2
				entry.turn = (entry.turn or entry.place) % 4 + 1
				critter:Do(({ "cheer", "stretch", "wave", "hop" })[entry.turn])
				if plank then
					critter:LookAt(plank:High().Position)
				end
			end
		end
	end
end

-- ─── I fly with them ─────────────────────────────────────────────────────────────────

function Gather:_send(show: any)
	local ctx, launch = self.world.ctx, show.launch
	task.spawn(function()
		local early = launch.last - EARLY + 0.1 - show:Time()
		if early > 0 then
			task.wait(early)
		end
		local ok, answer = Ask(ctx, "Seesaw.Taps", { id = launch.id, taps = show:Taps() }, 14)
		local Flight = ctx:Get("Flight")
		if Flight then
			Flight:Answer(launch.id, ok == true, answer)
		end
	end)
end

-- The others hop onto the low end beside me.
function Gather:_board(riders: { any })
	local world = self.world
	local place = 0
	for _, row in riders do
		if row.user ~= world.ctx.Player.UserId then
			place += 1
			local player = Players:GetPlayerByUserId(row.user)
			local character = player and player.Character
			local flyer =
				Near.flyer({ character = character, parent = world.folder, reduced = true, critters = nil })
			if flyer then
				flyer:Pose("hop")
				local spot = self.plaza.plank:Low() * CFrame.new(6 + place, 0, Spots.beside(place) * 1.6)
				self.dolls["u" .. row.user] = {
					flyer = flyer,
					hidden = Near.hide(character),
					name = row.name,
					start = spot.Position * Vector3.new(1, 0, 1),
					place = place,
				}
			end
		end
	end
end

function Gather:_carry(dt: number)
	local show = self.show
	local t = show:Time()
	local low = self.plaza.plank:Low()
	local face = CFrame.lookAlong(Vector3.zero, Spots.PLAZA:VectorToWorldSpace(Vector3.new(-1, 0, 0.6)))
	local up = math.max(0, show.stomp.Position)
	for _, doll in self.dolls do
		local spot = (low * CFrame.new(0, 0, Spots.beside(doll.place))).Position
		local late = 0.15 + 0.11 * doll.place
		local u = math.clamp((t - late) / 0.45, 0, 1)
		local flyer = doll.flyer
		if u >= 1 and not doll.aboard then
			doll.aboard = true
			flyer:Pose("ready")
			self.plaza.plank:Jolt(0.2)
		end
		-- Everybody bounces a little beside the beat of the others.
		local bounce = up * (0.8 + 0.25 * math.sin(doll.place * 2.4))
		local at = doll.start:Lerp(spot, u) + Vector3.yAxis * (4.5 * math.sin(math.pi * u) + bounce)
		doll.at = at
		flyer:Pass(dt)
		flyer:Place(face.Rotation + at)
	end
end

function Gather:_dismiss()
	for _, doll in self.dolls do
		if doll.hidden then
			doll.hidden:Destroy()
		end
		if not doll.away then
			doll.flyer:Destroy()
		end
	end
	table.clear(self.dolls)
end

function Gather:Go(go: any)
	local world = self.world
	local ctx, Show, plank = world.ctx, Near.show(), self.plaza.plank
	if self.show or not Show or not plank then
		return
	end
	self.puppet = nil
	self:_sync()
	local bodies, keys = {}, {}
	for index, row in go.riders do
		local key = "u" .. row.user
		local entry = self.bodies[key]
		keys[index] = key
		if entry then
			entry.tag:Place(Vector3.new(0, -5000, 0))
			if entry.land then -- still in the air: she is there now
				entry.critter:Stop()
				entry.critter:Place(entry.spot)
			end
			bodies[index] = entry.critter
		end
	end
	ctx.Cue:Publish("GreatGone", #go.riders)
	-- The show speaks with the cues of the seesaw; here they are nobody's business.
	local mute = setmetatable({ Cue = { Publish = function() end } }, { __index = ctx })
	self.show = Show.new(
		mute,
		{
			plank = plank,
			plot = Spots.PLAZA,
			taps = function(show)
				self:_send(show)
			end,
			horizon = function()
				local Horizon = Near.horizon()
				self.golden = self.golden or Horizon and Horizon.play(Spots.PLAZA.Position)
			end,
		},
		go.launch,
		{
			bodies = bodies,
			done = function(index)
				self:_leave(keys[index])
			end,
			many = if #go.riders >= MANY then Spots.PLAZA.Position else nil,
			more = { opens = false, seconds = { climb = Config.GREAT_CLIMB } },
		}
	)
	self.show:Answer(true, go.launch)
	self:_board(go.riders)
end

function Gather:_play(dt: number)
	local show = self.show
	show:Step(dt)
	if show.bang and not self.flown then
		self.flown = true
		for key, doll in self.dolls do
			doll.away = true
			self.mates:Add({ key = key, flyer = doll.flyer, name = doll.name, at = doll.at })
		end
	elseif not show.bang then
		self:_carry(dt)
	end
	if show.over then
		self.show, self.flown = nil, false
		self:_dismiss()
		for key in table.clone(self.bodies) do
			self:_leave(key)
		end
		self.plaza.plank:Size(Spots.STUDS)
	end
end

-- ─── I look on ───────────────────────────────────────────────────────────────────────

-- From the state alone: who was there when the bell rang, by weight, on the seesaw's time table.
function Gather:_watch(at: number)
	local seesaw = ReplicatedStorage.Systems:FindFirstChild("Seesaw")
	local rows = {}
	for key, entry in self.bodies do
		table.insert(
			rows,
			{ key = key, entry = entry, kg = entry.critter.kg or 0, fall = Lines.ById[entry.line].fall }
		)
	end
	if #rows == 0 or not seesaw or not self.plaza.plank then
		return
	end
	table.sort(rows, function(a, b)
		return if a.kg ~= b.kg then a.kg < b.kg else a.key < b.key
	end)
	local falls = {}
	for index, row in rows do
		falls[index] = row.fall
	end
	local times = (require(seesaw.Rules) :: any).timetable(falls)
	self.puppet = { at = at, rows = rows, times = times, pile = 0 }
end

function Gather:_puppets()
	local ctx, plank = self.world.ctx, self.plaza.plank
	local puppet = self.puppet
	local t = ctx:Now() - puppet.at
	local near = self.world.near(Spots.PLAZA.Position, 330)
	for index, row in puppet.rows do
		local critter = row.entry.critter
		local leap, land = puppet.times.leaps[index], puppet.times.landings[index]
		if critter.gone then
			continue
		end
		if not row.gone and t >= leap - 0.3 then
			row.gone = true
			row.entry.tag:Place(Vector3.new(0, -5000, 0))
			row.to = plank:HighAt(0.2 + 0.5 * index / #puppet.rows) + Vector3.yAxis * puppet.pile
			puppet.pile += critter.height * 0.45
			critter:Do("jump", {
				seconds = math.max(0.4, land - t),
				to = row.to,
				height = 5 + 0.3 * critter.height,
				crouch = 0.3,
			})
		elseif not row.down and t >= land then
			row.down = true
			plank:Hit(0.2 + 0.5 * index / #puppet.rows, 0.4)
			plank:Glow(index / #puppet.rows)
			if near then
				ctx.Stage.Moment("land.heavy", row.to, { size = math.clamp(critter.height / 12, 0.5, 2.4) })
			end
		end
	end
	if not puppet.bang and t >= puppet.times.last then
		puppet.bang = t
		plank:Snap()
		plank:Glow(0)
		if near then
			-- Only sound and dust: the band goes on playing for those who stay.
			if #puppet.rows >= MANY then
				ctx.Stage.Fx:Burst("together", Spots.PLAZA.Position, { size = 1.6 })
				ctx.Stage.Sound:Play("cheer", { at = Spots.PLAZA.Position, delay = 0.1 })
			else
				ctx.Stage.Fx:Burst("impact", plank:High().Position, { size = 3 })
				ctx.Stage.Fx:Burst("rocket", plank:Low().Position, { size = 3 })
			end
			ctx.Stage.Sound:Play("bang", { at = plank:High().Position })
			ctx.Stage.Ground:Jolt(plank:High(), 0.6)
			ctx.Stage.Camera:Shake(0.4, plank:High().Position)
		end
		for _, row in puppet.rows do
			if not row.entry.critter.gone then
				row.entry.critter:Do("cheer", { seconds = 2 })
			end
		end
	elseif puppet.bang and t > puppet.bang + 2.4 then
		self.puppet = nil
		plank:Rest()
		for key in table.clone(self.bodies) do
			self:_leave(key, near)
		end
		self.quiet = puppet.at
	end
end

function Gather:Busy(): boolean
	return self.show ~= nil
end

function Gather:Step(dt: number)
	if self.golden and self.golden(dt) then
		self.golden = nil
	end
	if self.show then
		self:_play(dt)
		return
	elseif self.puppet then
		self:_puppets()
		return
	end
	self.look -= dt
	if self.look <= 0 then
		self.look = 0.2
		local great = self.world.ctx.Store:Get("global.Together.great")
		local at = great and great.at or 0
		if at > 0 and self.world.ctx:Now() >= at + 0.05 then
			-- It went. Go comes to those who ride; the others see it from here.
			local mine = great.riders[self.world.key]
			if self.quiet ~= at and not mine and next(self.bodies) then
				self:_watch(at)
			elseif self.world.ctx:Now() > at + 3 then
				for key in table.clone(self.bodies) do
					self:_leave(key, true)
				end
			end
			return
		end
		self:_sync()
	end
	self:_wait(dt)
end

function Gather:Destroy()
	if self.show then
		self.show:Destroy()
		self.show = nil
	end
	self:_dismiss()
	for key in table.clone(self.bodies) do
		self:_leave(key)
	end
end

return Gather
