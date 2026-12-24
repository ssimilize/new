--[[
	Show: the stage on the plaza and everybody on it. A pet bounces with every note of hers, her instrument with her, the
	sunflower behind them sways on the beat and sings.

		local show = Show.new(world, notes)
		show:Seats(seats)            who is there now: new ones hop up, others go
		show:Note(part, gain)        a note of hers sounds now
		show:Hit(quality)            the conductor struck: 3 = everybody hops
		show:Stick(on, energy)       the stick over the podium
		show:Step(dt)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Spring = require(ReplicatedStorage.Packages.Spring)
local shared = ReplicatedStorage.Systems.Band
local Config = require(shared.Config)
local Spots = require(shared.Spots)

local AWAY = CFrame.new(0, -5000, 0)
local EMPTY = 6 -- as if somebody that tall came
local SEEN = 300 -- farther away nobody has to dance
local FLOWER = CFrame.new(0, 1.2, -12.5)
-- Beside the player when it is tall, so that nobody hides behind it: shares of her height.
local ASIDE =
	{ drum = 0, bass = 0.45, tune = 0.36, second = -0.42, chop = 0.4, arp = 0, shake = -0.42, choir = 0.4 }
local SING = { tune = true, second = true, arp = true, choir = true }

local Show = {}
Show.__index = Show

function Show.new(world: any, notes: any)
	local Kit = world.ctx.World.Kit
	local self = setmetatable({
		world = world,
		notes = notes,
		things = {}, -- [part] = { thing, scale, home, hop }
		players = {}, -- [part] = { critter, line, user, kg, wait }
		seats = {},
		near = false,
		energy = Config.CALM,
		sway = Spring.new(0, 2.4, 0.3),
		swing = Spring.new(0, 5, 0.35),
		stickOn = false,
	}, Show)
	local options = { parent = world.folder, shadow = true }
	self.stage = Kit:Put("toon/band_stage", Spots.STAGE, options)
	self.flower = Kit:Put("toon/band_flower", Spots.STAGE * FLOWER, options)
	for _, part in Config.PARTS do
		self:_thing(part, EMPTY)
	end
	return self
end

-- What she plays stands in front of her, as big as she needs it.
function Show:_thing(part: string, tall: number)
	local Kit = self.world.ctx.World.Kit
	local old = self.things[part]
	if old then
		if old.tall == tall then
			return
		end
		Kit:Drop(old.thing)
	end
	local scale = tall / (if part == "tune" then 7.6 else 6)
	local home = Spots.seat(part) * CFrame.new(ASIDE[part] * tall, 0, -(tall * 0.42 + 0.8))
	-- A thing's front is +z, a seat looks along -z.
	home *= CFrame.Angles(0, math.pi, 0)
	self.things[part] = {
		thing = Kit:Put(
			"toon/band_" .. part,
			home,
			{ parent = self.world.folder, scale = scale, shadow = true }
		),
		tall = tall,
		home = home,
		hop = Spring.new(0, 6, 0.3),
	}
end

function Show:Thing(part: string): any
	return self.things[part].thing
end

function Show:Critter(part: string): any
	local row = self.players[part]
	return row and row.critter
end

function Show:_leave(part: string)
	local row = self.players[part]
	if row then
		self.players[part] = nil
		self.world.ctx.Stage.Fx:Burst("land", row.critter:Bounds().Position, { size = 1 })
		row.critter:Destroy()
		self:_thing(part, EMPTY)
	end
end

function Show:_come(part: string, seat: any)
	local ctx = self.world.ctx
	local tall, home = Spots.tall(seat.kg), Spots.seat(part)
	local critter = ctx.Critters.New({
		line = seat.line,
		kg = seat.kg,
		size = tall,
		own = seat.user == ctx.Player.UserId,
		still = true,
		quiet = true,
		parent = self.world.folder,
	})
	local from = Spots.STAGE * Vector3.new(home.X * 0, 0.2, 19) -- in front of the stage
	local podium = Spots.STAGE * Spots.PODIUM
	critter:Place(CFrame.lookAt(from, Vector3.new(home.X, from.Y, home.Z)))
	critter:Do(
		"jump",
		{ seconds = 0.9, to = home.Position, height = 7, face = Vector3.new(podium.X, home.Y, podium.Z) }
	)
	self.players[part] =
		{ critter = critter, line = seat.line, user = seat.user, kg = seat.kg, wait = 1.1, landed = false }
	self:_thing(part, tall)
	ctx.Stage.Sound:Play("jump", { at = from, line = seat.line, kg = seat.kg, volume = 0.6 })
end

function Show:Seats(seats: any)
	self.seats = seats
	self:_settle()
end

function Show:_settle()
	for _, part in Config.PARTS do
		local seat, row = self.seats[part], self.players[part]
		if row and (not self.near or not seat or seat.line ~= row.line or seat.user ~= row.user) then
			self:_leave(part)
			row = nil
		end
		if seat and self.near and not row then
			self:_come(part, seat)
		end
	end
end

function Show:Note(part: string, gain: number)
	local row, thing = self.players[part], self.things[part]
	if not row or row.wait > 0 then
		return
	end
	row.critter:Squash(0.1 + 0.12 * math.min(1, gain))
	thing.hop:Kick(3 + 5 * math.min(1, gain))
	local now = os.clock()
	if (SING[part] or part == "bass") and now > (row.sang or 0) then
		row.sang = now + 0.45
		self.notes:Pop(thing.home.Position + Vector3.new(0, thing.tall * 0.95, 0))
	end
end

function Show:Hit(quality: number)
	local Stage = self.world.ctx.Stage
	self.swing:Kick(if quality == 3 then 26 else 12)
	self.sway:Kick(if quality == 3 then 1.6 else 0.7)
	for part, row in self.players do
		if row.wait <= 0 then
			row.critter:Squash(if quality == 3 then -0.35 else 0.2)
			self.things[part].hop:Kick(if quality == 3 then 16 else 7)
		end
	end
	if quality == 3 then
		Stage.Fx:Burst(
			"stars",
			(Spots.STAGE * CFrame.new(Spots.PODIUM + Vector3.new(0, 9, 0))).Position,
			{ size = 1.4 }
		)
	end
end

-- After many good beats in a row.
function Show:Bloom()
	local Stage = self.world.ctx.Stage
	Stage.Fx:Burst("petals", (Spots.STAGE * CFrame.new(0, 16, -8)).Position, { size = 6 })
	Stage.Fx:Burst("confetti", (Spots.STAGE * CFrame.new(-14, 8, 6)).Position, { size = 3 })
	Stage.Fx:Burst("confetti", (Spots.STAGE * CFrame.new(14, 8, 6)).Position, { size = 3 })
end

function Show:Stick(on: boolean, energy: number)
	self.energy = energy
	if on ~= self.stickOn then
		self.stickOn = on
		local Kit = self.world.ctx.World.Kit
		if on then
			self.stick =
				Kit:Put("toon/band_stick", AWAY, { parent = self.world.folder, shadow = false, scale = 0.62 })
		else
			Kit:Drop(self.stick)
			self.stick = nil
		end
	end
end

function Show:Step(dt: number)
	local ctx = self.world.ctx
	local near = (workspace.CurrentCamera.CFrame.Position - Spots.STAGE.Position).Magnitude < SEEN
	if near ~= self.near then
		self.near = near
		self:_settle()
	end
	if not near then
		return
	end
	local beat, playing = ctx.Stage.Beat(), next(self.players) ~= nil
	local wild = if playing then 0.3 + self.energy / Config.WILD else 0.15
	self.sway:Step(dt)
	local lean = 0.07 * wild * math.sin(beat * math.pi / 2) + self.sway.Position * 0.12
	local puff = 0.35 * wild * math.abs(math.cos(beat * math.pi))
	self.flower:PivotTo(Spots.STAGE * FLOWER * CFrame.new(0, puff, 0) * CFrame.Angles(0, 0, lean))
	for part, row in self.players do
		row.wait -= dt
		if row.wait <= 0 then
			if not row.landed then
				row.landed = true
				row.critter:Place(Spots.seat(part))
			end
			if self.energy >= 3 and not row.critter:Doing() then
				row.critter:Do("dance", { seconds = 8 })
			end
		end
	end
	for _, thing in self.things do
		if not thing.hop:Asleep() then
			thing.hop:Step(dt)
			local up = thing.hop.Position
			thing.thing:PivotTo(
				thing.home
					* CFrame.new(0, math.max(0, up), 0)
					* CFrame.Angles(0, 0, 0.09 * math.clamp(up, -1.5, 1.5))
			)
		end
	end
	if self.stickOn then
		self.swing:Step(dt)
		-- Down on the beat, up in between; the wilder, the wider.
		local arc = (0.25 + 0.75 * self.energy / Config.WILD) * math.cos(beat * math.pi * 2)
		self.stick:PivotTo(
			Spots.STAGE
				* CFrame.new(Spots.PODIUM + Vector3.new(4.6, 3.4 + 0.5 * self.energy / Config.WILD, -1.5))
				* CFrame.Angles(
					-0.5 - 0.6 * arc - 0.05 * self.swing.Position,
					0,
					-0.35 * math.sin(beat * math.pi)
				)
		)
	end
end

function Show:Destroy()
	local Kit = self.world.ctx.World.Kit
	for part in table.clone(self.players) do
		self.players[part].critter:Destroy()
		self.players[part] = nil
	end
	for _, row in self.things do
		Kit:Drop(row.thing)
	end
	for _, thing in { self.stage, self.flower, self.stick } do
		Kit:Drop(thing)
	end
end

return Show
