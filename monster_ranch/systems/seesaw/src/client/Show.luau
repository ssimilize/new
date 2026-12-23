--[[
	Show: one launch, from the tap on Jump to the bang. Plays any launch, predicted or answered (design/CLIENTS.md 4).

		local show = Show.new(ctx, stage, launch, options)     stage = { plank, plot, taps = fn(show) }
		show:Down()         a finger, key or button came down now: the drum
		show:Step(dt)       every frame
		show:Answer(ok, launchOrWhy)
		show.over           true when everything is as before

	options.many = place: so many jump that the bang is one show for the whole square, in its middle
	options.rider = { Studs, Place = fn(_, cframe), Pose = fn(_, name) }: somebody else than the player stands on the low end
	(systems/starbirth: a giant). She is already on it; at the bang she gets the pose "fly", from then on she is not placed any
	more, and no flight begins.

	Two clocks. The launch runs on real time, counted from the tap: Rules.timetable on the phone and on the server are the
	same. What moves runs on stage time, which stands still while a picture is held. A leap that will meet a held
	picture on its way is started that much shorter, so feet and drum stay together.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Lines = require(ReplicatedStorage.Content.Lines)
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Bin = require(ReplicatedStorage.Packages.Bin)
local Ease = require(ReplicatedStorage.Packages.Ease)
local Spring = require(ReplicatedStorage.Packages.Spring)

local shared = ReplicatedStorage.Systems.Seesaw
local Rules = require(shared.Rules)

local Aim = require(script.Parent.Aim)
local Beads = require(script.Parent.Beads)
local Doll = require(script.Parent.Doll)
local Word = require(script.Parent.Word)

local SEND = 0.15 -- seconds after the last landing: a late Great still counts
local HUSH = 0.09 -- the frames of silence before the bang
local HOP = { 0.1, 0.55 } -- the player jumps onto the plank
local AFTER = 2 -- without a flight: this long after the bang everything is over
local HOLD, HOLD_GIANT = 0.05, 0.085 -- held pictures
local PEEK = 0.04 -- a giant is looked in the eye until this long before she leaps
local WORDS = { "PERFECT", "GREAT", "GOOD" }
local SOUNDS = { "perfect", "great", "good" }
local COLOURS = { Color3.fromRGB(255, 210, 63), Color3.fromRGB(120, 230, 255), Color3.fromRGB(255, 255, 255) }
-- One step hotter with every Perfect in a row.
local HEAT = {
	Color3.fromRGB(255, 214, 64),
	Color3.fromRGB(255, 184, 40),
	Color3.fromRGB(255, 146, 40),
	Color3.fromRGB(255, 104, 66),
	Color3.fromRGB(255, 78, 140),
	Color3.fromRGB(214, 96, 255),
}

local LEARNED = 4
local hits = 0 -- so many good taps, and the hand that shows how is no longer needed

local Show = {}
Show.__index = Show

local function weight(studs: number): string
	return if studs > 14 then "giant" elseif studs > 5 then "heavy" else "light"
end

function Show.new(ctx: any, stage: any, launch: any, options: any?)
	local plot = stage.plot
	local self = setmetatable({
		ctx = ctx,
		stage = stage,
		plank = stage.plank,
		plot = plot,
		launch = launch,
		options = options or {},
		bin = Bin.new(),
		began = os.clock(),
		used = {}, -- [landing] = milliseconds beside it
		row = 0, -- perfects in a row
		landed = 0,
		jumpers = {},
		pile = {}, -- who lies on the plank, the biggest below
		stomp = Spring.new(0, 4, 0.35),
		over = false,
	}, Show)
	local falls = {}
	for index, jumper in launch.jumpers do
		falls[index] = jumper.fall
	end
	self.times = Rules.timetable(falls)
	self.count = #falls
	ctx.Cue:Publish("Called", launch)

	local Stage, UI = ctx.Stage, ctx.UI
	UI.Hud:Mode("show")
	Stage.Sound:Play("whoosh")
	Stage.Band:Hush({ roll = 0.12 })
	Stage.Buzz("medium")

	self:_gather()
	self.plank:Size(self.biggest)
	self:_plan()
	self:_board()
	self.aim = self.bin:Add(Aim.new(ctx, self.count, hits < LEARNED))
	self.beads = self.bin:Add(Beads.new(ctx, self.count))
	self.word = self.bin:Add(Word.new(ctx))
	self.glass = UI.Glass({
		Keys = { "Space", "ButtonA" },
		Down = function()
			self:Down()
		end,
	})
	self:_film()
	return self
end

function Show:Time(): number
	return os.clock() - self.began
end

-- ─── Who jumps ───────────────────────────────────────────────────────────────────────

-- A body for everybody: handed in, lent by the pets, or one of our own.
function Show:_gather()
	local ctx, Pets = self.ctx, self.ctx:Get("Pets")
	local bodies = self.options.bodies or {}
	self.biggest = if self.options.rider then self.options.rider.Studs else 2
	for index, jumper in self.launch.jumpers do
		local critter, from = bodies[index], "options"
		if not critter and Pets and jumper.line and not jumper.guest then
			critter, from = Pets:Borrow(jumper.line, "Seesaw"), "pets"
		end
		if not critter then
			from = "own"
			local line = if jumper.line and Lines.ById[jumper.line] then jumper.line else Lines.List[1].id
			critter = ctx.Critters.New({ line = line, kg = math.max(20, jumper.kg), own = true })
			local studs = critter.height
			local at = if studs >= Ranch.GIANT
				then Ranch.BACK + Vector3.new((index - 1) * -14, 0, 0)
				else Vector3.new(-22 - index * 5, 0, -14 + 5 * (index % 3))
			critter:Place(self.plot * CFrame.new(at))
		end
		critter:Stop()
		local studs = critter.height
		self.biggest = math.max(self.biggest, studs)
		self.jumpers[index] = {
			index = index,
			line = jumper.line,
			critter = critter,
			from = from,
			studs = studs,
			kg = jumper.kg,
			giant = studs >= Ranch.GIANT,
			weight = weight(studs),
			crouch = if studs >= Ranch.GIANT then 0.62 elseif studs > 5 then 0.34 else 0.2,
			state = "wait",
			y = Spring.new(0, 2.4, 0.42),
			x = Spring.new(0, 2.4, 0.6),
			next = 0,
			wasQuiet = critter.quiet,
		}
	end
end

-- Where in the pile somebody lies who shares it with these: feet over the plank and a step aside.
local function heap(list: { any }): { { y: number, x: number } }
	local out, y = {}, 0
	for index, jumper in list do
		out[index] = {
			y = y,
			x = (if index % 2 == 0 then 0.16 else -0.08) * jumper.studs * (if index == 1 then 0 else 1),
		}
		y += jumper.studs * 0.6 * 0.86 ^ (index - 1)
	end
	return out
end

local function bySize(a: any, b: any): boolean
	return if a.studs ~= b.studs then a.studs > b.studs else a.index < b.index
end

-- Everything about the landings that is known before anybody runs: how far the plank hangs through, where in the pile
-- each one comes down, and which held pictures meet a leap.
function Show:_plan()
	local whole = 0
	for _, jumper in self.jumpers do
		whole += math.sqrt(jumper.studs)
	end
	local sum, bend = 0, 0
	local pile = {}
	for index, jumper in self.jumpers do
		jumper.leap, jumper.land = self.times.leaps[index], self.times.landings[index]
		local place = self.plank:HighAt(bend)
		table.insert(pile, jumper)
		table.sort(pile, bySize)
		local spot = heap(pile)[table.find(pile, jumper) :: number]
		jumper.to = place + self.plot:VectorToWorldSpace(Vector3.new(spot.x, spot.y, 0))
		jumper.spot = spot
		sum += math.sqrt(jumper.studs)
		bend = 0.25 + 0.6 * sum / whole
		jumper.bend = bend
	end
end

-- The player's own body onto the low end, the crew on the back.
function Show:_board()
	local ctx = self.ctx
	local rider = self.options.rider
	local Flight = if rider then nil else ctx:Get("Flight")
	local flyer = Flight and Flight:Flyer()
	if rider then
		flyer = rider
		self.aboard = true
	elseif flyer then
		self.flight = Flight
		flyer:Crew(self.launch.crew or {})
	else
		flyer = self.bin:Add(Doll.new())
		self.doll = flyer
	end
	self.flyer = flyer
	local low = self.plank:Low()
	local character = ctx.Player.Character
	local at = character and character:GetPivot().Position - Vector3.new(0, 3, 0)
	if not at or (at - low.Position).Magnitude > 70 then
		at = (low * CFrame.new(5, 0, 9)).Position
	end
	self.start = Vector3.new(at.X, low.Position.Y - 0.6, at.Z)
	flyer:Pose(if rider then "ready" else "hop")
	self:_carry(0, 0)
end

-- ─── The run-up ──────────────────────────────────────────────────────────────────────

local function lengthOf(path: { Vector3 }): number
	local sum = 0
	for index = 2, #path do
		sum += (path[index] - path[index - 1]).Magnitude
	end
	return sum
end

-- The point so many studs further along the path.
local function along(path: { Vector3 }, studs: number): Vector3
	for index = 2, #path do
		local way = path[index] - path[index - 1]
		if studs <= way.Magnitude and way.Magnitude > 0 then
			return path[index - 1] + way.Unit * studs
		end
		studs -= way.Magnitude
	end
	return path[#path]
end

-- Small ones run to the ramp and up, each so that it arrives when it is its turn.
function Show:_run(jumper: any, t: number)
	if t < jumper.next then
		return
	end
	jumper.next = t + 0.08
	local critter = jumper.critter
	local here = critter.place.Position
	local foot, lip = self.plank:Foot(), self.plank:Lip()
	local path
	local up = (lip - foot) * Vector3.new(1, 0, 1)
	local share = (here - foot):Dot(up.Unit) / up.Magnitude
	local side = math.abs((here - foot):Dot(self.plot.LookVector))
	if share > -0.05 and side < 2.4 * self.plank.rampScale then
		path = { here, lip }
	else
		path = { here, foot - up.Unit * 1.5, foot, lip }
	end
	local left = lengthOf(path)
	local time = jumper.leap - jumper.crouch - 0.04 - t
	local own = 11 * math.sqrt(math.max(1, jumper.studs) / 2)
	if left < 0.6 then
		return
	elseif jumper.index > 1 and jumper.state == "wait" and time > 0.3 and left / time < own then
		-- Not my turn yet: hop on the spot and look at the others.
		return
	end
	local speed = left / math.max(time, 0.12)
	if jumper.state == "wait" then
		jumper.state = "run"
		local most = math.max(own * 3.2, 46)
		if speed > most then
			-- She was at the other end of the ranch: she comes from the edge of the picture instead.
			local skip = left - most * time
			critter:Place(CFrame.lookAt(along(path, skip), along(path, skip + 1)))
			return self:_run(jumper, t + 0.08)
		end
	end
	critter:WalkTo(along(path, math.min(left, math.max(3.5, speed * 0.22))), { speed = speed * 1.12 })
end

-- How long the picture will be held while she is in the air.
function Show:_held(jumper: any): number
	local sum = 0
	for _, other in self.jumpers do
		if
			other.index < self.count
			and other.land > jumper.leap - jumper.crouch
			and other.land < jumper.land
		then
			sum += if other.giant then HOLD_GIANT else HOLD
		end
	end
	return sum
end

function Show:_leap(jumper: any, t: number)
	local critter = jumper.critter
	jumper.state = "leap"
	local from = critter.place.Position
	if not jumper.giant then
		from = self.plank:Lip()
	end
	jumper.origin = from
	jumper.wasQuiet = critter.quiet
	critter.quiet = true -- from here on the show makes the noise
	local seconds = jumper.land - t
	local side = self.plot:VectorToWorldSpace(Vector3.new(1, 0, 0.35))
	critter:Do("jump", {
		seconds = seconds - self:_held(jumper) - 0.018,
		from = from,
		to = jumper.to,
		crouch = jumper.crouch,
		height = if jumper.giant then 5 + 0.1 * jumper.studs else 2.4 + 0.75 * jumper.studs,
		face = if jumper.giant then nil else from + side,
	})
	if jumper.giant then
		self.ctx.Stage.Sound:Play("bend", { at = from, pitch = 0.5, volume = 1 })
	end
end

function Show:_away(jumper: any)
	jumper.state = "air"
	local Stage = self.ctx.Stage
	self.aim:Start(jumper.index, {
		from = jumper.origin,
		to = jumper.to,
		studs = jumper.studs,
		wait = if jumper.index == 1 then 0 else 0.15 / (jumper.land - jumper.leap),
	})
	local pitch = math.clamp(1.5 / jumper.studs ^ 0.25, 0.45, 1.5)
	Stage.Sound:Play("jump", { at = jumper.origin, pitch = pitch })
	if jumper.studs > 5 then
		Stage.Sound:Play("whoosh", { pitch = pitch })
	end
	if jumper.giant then
		Stage.Camera:Shake(0.45)
		Stage.Fx:Burst("impact", jumper.origin, { size = jumper.studs / 9 })
	else
		Stage.Fx:Burst("dust", jumper.origin, { size = jumper.studs / 4 })
	end
	self.ctx.Cue:Publish("Leapt", jumper.index, jumper.line)
end

-- ─── The landing ─────────────────────────────────────────────────────────────────────

function Show:_land(jumper: any)
	local ctx, plank = self.ctx, self.plank
	local Stage = ctx.Stage
	local critter = jumper.critter
	local last = jumper.index == self.count
	jumper.state = "down"
	self.landed = jumper.index
	-- On the frame, whatever the held pictures did to her way.
	if critter:Doing() == "jump" then
		critter:Place(CFrame.new(jumper.to) * critter.place.Rotation)
		critter:Do("land", { force = 1 })
		critter:Squash(0.5)
	end
	self.aim:Stop(jumper.index)

	-- She takes her place in the pile; whoever is smaller pops up and comes down on top of her.
	table.insert(self.pile, jumper)
	table.sort(self.pile, bySize)
	local spots = heap(self.pile)
	for index, other in self.pile do
		local spot = spots[index]
		other.x.Goal, other.y.Goal = spot.x, spot.y
		if other == jumper then
			other.x:Set(spot.x)
			other.y:Set(spot.y)
		else
			local rise = spot.y - other.y.Position
			other.y:Kick((if last then 16 else 6) + 1.2 * math.sqrt(math.max(0, rise)) * 4)
			other.critter:Squash(0.3)
			if rise > 1 and not last then
				other.critter:Do("cheer", { seconds = 0.7 })
			end
		end
	end
	ctx.Cue:Publish("Landing", jumper.index, jumper.line, jumper.kg, last)
	if last then
		return self:_bang()
	end

	local place = plank:High().Position + Vector3.yAxis * 0.2
	plank:Hit(jumper.bend, 0.35 + 0.1 * jumper.index)
	plank:Glow(jumper.index / self.count)
	Stage.Moment("land." .. jumper.weight, place, {
		size = math.clamp(jumper.studs / 12, 0.55, 2.6),
		ground = self.plot.Y,
	})
	if jumper.weight == "light" then
		Stage.Freeze(HOLD)
	end
	local step = jumper.index - 1 -- one step up the scale a landing
	local own = math.clamp(1.7 / jumper.studs ^ 0.3, 0.55, 1.4)
	Stage.Band:Hit("tom", { pitch = own * 2 ^ (step * 2 / 12) })
	Stage.Sound:Play("creak", { at = place, pitch = 1.15 - 0.09 * step, volume = 0.7 })
	Stage.Sound:Play("bend", { at = place, pitch = 0.9 + 0.1 * step, volume = 0.6 })
	Stage.Band:Hush({ roll = 0.15 + 0.85 * jumper.index / self.count })
	ctx.Critters.Thump(place, 0.45 + 0.5 * math.clamp(jumper.studs / 34, 0, 1))
	self.stomp:Kick(3 + 5 * math.clamp(jumper.studs / 20, 0, 1))
end

-- ─── The drum ────────────────────────────────────────────────────────────────────────

-- A finger came down. Judged on this very moment, not on the frame.
function Show:Down()
	if self.closed or self.over then
		return
	end
	local ctx = self.ctx
	local Stage = ctx.Stage
	local t = self:Time()
	local index = Rules.match(t, self.times.landings, self.used)
	if not index then
		-- Between the landings: a foot stamps on the wood, that is all.
		if t < self.times.last then
			Stage.Sound:Play("wood", { pitch = 1.2, volume = 0.35 })
			self.stomp:Kick(4)
		end
		return
	end
	local beside = math.round((t - self.times.landings[index]) * 1000)
	self.used[index] = beside
	local grade = Laws.grade(beside / 1000)
	hits += if grade < 3 then 1 else 0
	self.row = if grade == 1 then self.row + 1 else 0
	local colour = if grade == 1 then HEAT[math.min(self.row, #HEAT)] else COLOURS[grade]
	Stage.Sound:Play(SOUNDS[grade], { pitch = 2 ^ ((index - 1) * 2 / 12) })
	Stage.Buzz(if grade == 1 then "medium" else "light")
	self.aim:Mark(index, colour)
	self.beads:Set(index, grade, colour)
	self.stomp:Kick(8)
	self.jumpers[index].critter:Squash(0.18)
	local wide = if grade == 1 then 1.5 + 0.16 * math.min(self.row, 6) elseif grade == 2 then 1.35 else 1.1
	if index == self.count then
		self.word:Say(WORDS[grade], colour, 0.45 + 0.35 * wide)
	end
	if not self.bang then
		local jumper = self.jumpers[index]
		local at = self:_sky(jumper)
		if index < self.count then
			Stage.Fx:Pop(ctx.UI.Say(WORDS[grade]), at, {
				colour = colour,
				size = wide,
				life = math.clamp(self.times.landings[index + 1] - self.times.landings[index], 0.35, 0.6),
			})
		end
		if grade == 1 then
			Stage.Fx:Burst("stars", jumper.to + Vector3.yAxis * jumper.studs * 0.5, {
				size = 1 + 0.1 * jumper.studs,
				count = 1 + 0.3 * self.row,
			})
		end
	elseif self:_full() then
		self:_fullBeat()
	end
	ctx.Cue:Publish("Tapped", index, grade)
end

-- In the sky over the middle of the plank, inside the picture.
function Show:_sky(jumper: any): Vector3
	local view = self.view
	if not view then
		return jumper.to + Vector3.yAxis * (jumper.studs + 2)
	end
	local far = view.far
	-- One left, one right: two words close together stay two words.
	local side = if jumper.index % 2 == 0 then 0.3 else -0.06
	return (view.cframe * CFrame.new(far * side, far * 0.25, -far)).Position
end

function Show:_grades(): ({ number }, boolean)
	local taps = {}
	for index = 1, self.count do
		taps[index] = self.used[index] or 999
	end
	local beat = Rules.judge(taps, self.count)
	self.beat = beat.beat
	return beat.grades, beat.full
end

function Show:_full(): boolean
	local _, full = self:_grades()
	return full
end

-- What the server is told: milliseconds beside each landing, 999 where nobody tapped.
function Show:Taps(): { number }
	local taps = {}
	for index = 1, self.count do
		taps[index] = math.clamp(self.used[index] or 999, -999, 999)
	end
	return taps
end

-- ─── The bang ────────────────────────────────────────────────────────────────────────

function Show:_bang()
	local ctx, plank = self.ctx, self.plank
	local Stage = ctx.Stage
	local place = plank:High().Position
	self.bang = self:Time()
	plank:Glow(0)
	plank:Snap()
	local kg = 0 -- all who jumped, together: a sock drops at 20 kg, the picture shakes from 50 t on
	for _, jumper in self.launch.jumpers do
		kg += jumper.kg
	end
	if self.options.many then -- a whole square goes up: one show for all
		Stage.Moment("together", self.options.many, { ground = self.plot.Y })
	else
		Stage.Moment("bang", place, { kg = kg, ground = self.plot.Y })
	end
	ctx.Critters.Thump(place, 1)
	local grades, full = self:_grades()
	local base = Rules.base(self.launch.ruler, self.beat)
	local low = plank:Low()
	self.from = CFrame.lookAlong(low.Position, self.plot.LookVector)
	if full then
		self:_fullBeat()
	end
	if self.flight then
		local own = {}
		for _, jumper in self.launch.jumpers do
			if jumper.line and not jumper.guest then
				table.insert(own, jumper.line)
			end
		end
		self.flight:Begin({
			id = self.launch.id,
			seed = self.launch.seed,
			by = self.launch.by,
			base = base,
			jumpers = own,
			crew = self.launch.crew or {},
			grades = grades,
			full = full,
			from = self.from,
			more = self.options.more,
		})
		self.flyer = nil
		-- The newest glass takes every finger: ours has to stay on top until the last tap is judged.
		self.glass()
		self.glass = ctx.UI.Glass({
			Keys = { "Space", "ButtonA" },
			Down = function()
				self:Down()
			end,
		})
	else
		self.flyer:Pose("fly")
	end
	if self.take then
		self.take:Release(0.5)
		self.take = nil
	end
	ctx.Cue:Publish("Launched", { base = base, beat = self.beat, full = full })
end

function Show:_fullBeat()
	if self.golden then
		return
	end
	self.golden = true
	self.ctx.Stage.Moment("fullbeat", self.plank:High().Position)
	self.stage.horizon()
	self.beads:Full()
end

-- They get up, look after the flyer, climb down and go home.
function Show:_home(jumper: any, seconds: number)
	local critter = jumper.critter
	jumper.state = "home"
	critter.quiet = jumper.wasQuiet
	critter:LookAt(nil)
	if critter.gone then
		return
	end
	local function back()
		if jumper.from == "pets" then
			local Pets = self.ctx:Get("Pets")
			if Pets then
				Pets:GiveBack(jumper.line)
			end
		elseif jumper.from == "own" then
			critter:Destroy()
		end
		if self.options.done then
			self.options.done(jumper.index, critter)
		end
	end
	if seconds <= 0 then
		return back()
	end
	jumper.back = back
	jumper.homeAt = os.clock() + seconds
	local h = jumper.studs
	local step = Vector3.new(-1.5 - h * 0.3 - 1.2 * jumper.index, 0, 4 + h * 0.55 + (jumper.index % 3) * 1.6)
	local down = self.plot * CFrame.new(Ranch.SEESAW + Vector3.new(-self.plank.half, 0, 0) + step)
	critter:Do("jump", { seconds = seconds * 0.9, to = down.Position, height = 1.5 + h * 0.3 })
end

-- ─── The server's word ───────────────────────────────────────────────────────────────

function Show:Answer(ok: boolean, answer: any)
	if self.over or self.refused then
		return
	end
	if ok then
		if not self.answered then
			self.answered = self:Time()
			if type(answer) == "table" and type(answer.jumpers) == "table" then
				-- What she ate in the last second counts as the server saw it.
				self.launch.ruler = answer.ruler or self.launch.ruler
				self.told = #answer.jumpers
			end
		end
		return
	end
	self.refused = true
	if self.bang then
		if self.flight then
			self.flight:Answer(self.launch.id, false, answer)
		end
		return
	end
	-- Nobody flies: they stop where they are and trot home, the player hops down.
	local ctx = self.ctx
	if type(answer) == "string" then
		ctx.UI.Toast({ Text = answer, Icon = "paw" })
	end
	ctx.Stage.Sound:Play("nope")
	for _, jumper in self.jumpers do
		self.aim:Stop(jumper.index)
		local critter = jumper.critter
		if not critter.gone then
			critter:Stop()
			critter:Place(
				CFrame.new(critter.place.X, math.max(self.plot.Y, critter.place.Y), critter.place.Z)
					* critter.place.Rotation
			)
		end
		self:_home(jumper, if #self.pile > 0 or jumper.state == "air" then 0.7 else 0)
	end
	table.clear(self.pile)
	if self.flight then
		self.flight:Release()
		self.flyer = nil
	end
	self.ends = self:Time() + 0.8
	self.closed = true
	self:_calm(true)
end

-- Everything on the screen as before.
function Show:_calm(home: boolean)
	local Stage = self.ctx.Stage
	if self.glass then
		self.glass()
		self.glass = nil
	end
	for _, name in { "peek", "take" } do
		if self[name] then
			self[name]:Release(0.8)
			self[name] = nil
		end
	end
	self.plank:Rest()
	if home then
		self.ctx.UI.Hud:Mode("ranch")
		Stage.Band:Resume()
		Stage.Band:Energy(0.1)
	end
end

-- ─── The camera ──────────────────────────────────────────────────────────────────────

-- Low on the grass, over the plank to the tower; far enough for the biggest body that is on its way. For a mountain
-- (`giant` 0 to 1) we stand far back on her way with a longer lens: she flies over our heads into the picture.
function Show:_shot(
	big: number,
	top: number,
	side: number,
	giant: number,
	run: number
): (Vector3, Vector3, number, number)
	local half = self.plank.half
	local far = math.max(11, half * 1.25 + 3.2, top * 1.02 + 5, big * 1.35 + 5) * (1 + 0.5 * run)
	far = Ease.lerp(far, math.min(92, 62 + big), giant)
	local lens = Ease.lerp(68, 40, giant)
	local eye = Vector3.new(
		Ranch.SEESAW.X - half * 0.15 + side * 0.35,
		1.1 + far * Ease.lerp(0.085, 0.022, giant),
		Ranch.SEESAW.Z + far
	)
	local look = 1.2 + Ease.lerp(top * 0.36 + far * 0.13, big * 0.55, giant)
	local at = Vector3.new(Ranch.SEESAW.X - half * 0.1 + side, look, Ranch.SEESAW.Z)
	return eye, at, far, lens
end

function Show:_film()
	local Stage, plot = self.ctx.Stage, self.plot
	local first = self.jumpers[1]
	local rider = self.options.rider
	local alone = first ~= nil and first.giant or rider ~= nil and rider.Studs >= Ranch.GIANT
	local big = Spring.new(math.min(self.biggest, first and first.studs or 2), 0.9, 1)
	local top = Spring.new(2 * self.plank.middle + big.Position, 0.9, 1)
	local side = Spring.new(-4.5, 2, 1)
	local giant = Spring.new(if alone then 1 else 0, 1, 1)
	self.take = Stage.Camera:Take({
		name = "Launch",
		priority = 20,
		blend = 0.4,
		step = function(dt)
			local t = self:Time()
			-- The next one in the air already counts: the picture is wide enough before she comes.
			local size, high, mountain, lift = 0, 2 * self.plank.middle, 0, 0
			if rider then
				size, high = rider.Studs, math.max(high, rider.Studs + 1)
				mountain = if rider.Studs >= Ranch.GIANT then 1 else 0
			end
			for _, jumper in self.jumpers do
				if jumper.index == 1 or jumper.leap - (if jumper.giant then 0.6 else 0.25) < t then
					size = math.max(size, jumper.studs)
					high = math.max(high, 2 * self.plank.middle + jumper.spot.y + jumper.studs)
					if jumper.giant then
						mountain = 1
					end
				end
				if jumper.giant and jumper.state == "air" then
					-- Our head goes up when she is over us, and down with her.
					local u = (t - jumper.leap) / (jumper.land - jumper.leap)
					lift = math.max(lift, Ease.bell(math.clamp((u - 0.08) / 0.8, 0, 1)) * 0.17)
				end
			end
			big.Goal, top.Goal, giant.Goal = size, high, mountain
			-- While they run the camera looks towards them.
			-- Wide enough to see them come; it closes in while they climb.
			local run = if alone or not first
				then 0
				else 1 - Ease.inOutSine(math.clamp((t - 0.8) / (first.leap - 0.8), 0, 1))
			side.Goal = -4.5 * run
			big:Step(dt)
			top:Step(dt)
			side:Step(dt)
			giant:Step(dt)
			local eye, at, far, lens =
				self:_shot(big.Position, top.Position, side.Position, giant.Position, run)
			local cframe = plot * (CFrame.lookAt(eye, at) * CFrame.Angles(lift, 0, 0))
			self.view = { cframe = cframe, far = far * math.tan(math.rad(lens / 2)) / math.tan(math.rad(35)) }
			return cframe, lens
		end,
	})
	if alone and not rider then
		-- The giant first: seen from behind the player's back, over the fence, through a long lens, until she leaps.
		local half = self.plank.half
		self.peek = Stage.Camera:Take({
			name = "Giant",
			priority = 21,
			blend = 0.35,
			step = function()
				local t = self:Time()
				local eye = plot * (Ranch.SEESAW + Vector3.new(half + 9 - 0.5 * t, 3.6, -22))
				local body = first.critter.place.Position + Vector3.yAxis * first.studs * 0.45
				return CFrame.lookAt(eye, body), 31 - 4 * t
			end,
		})
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

-- The player's body rides on the low end and bounces with every landing.
function Show:_carry(t: number, dt: number)
	local flyer = self.flyer
	if not flyer then
		return
	end
	local low = self.plank:Low()
	local face = CFrame.lookAlong(Vector3.zero, self.plot:VectorToWorldSpace(Vector3.new(-1, 0, 0.6)))
	if self.bang and self.options.rider then
		return
	elseif self.bang then
		-- Without a flight the doll goes up alone and is gone.
		local u = t - self.bang
		flyer:Place(self.from * CFrame.new(0, 90 * u + 60 * u * u, 0) * CFrame.Angles(u * 5, 0, 0))
		return
	end
	self.stomp:Step(dt)
	local up = math.max(-0.1, self.stomp.Position)
	local spot = low.Position + Vector3.yAxis * math.max(0, up)
	if t < HOP[2] and not self.options.rider then
		local u = math.clamp((t - HOP[1]) / (HOP[2] - HOP[1]), 0, 1)
		local at = self.start:Lerp(spot, Ease.inOutSine(u)) + Vector3.yAxis * 4.5 * Ease.bell(u)
		flyer:Place(face.Rotation + at)
		return
	end
	if not self.aboard then
		self.aboard = true
		flyer:Pose("ready")
		self.ctx.Stage.Sound:Play("wood", { at = spot, pitch = 1 })
		self.plank:Jolt(0.35)
		self.stomp:Kick(5)
	end
	if self.landed == self.count - 1 and not self.braced and t > self.times.last - 0.35 then
		self.braced = true
		flyer:Pose("brace")
	end
	flyer:Place(face.Rotation + spot)
end

function Show:_ride(dt: number)
	if #self.pile == 0 then
		return
	end
	local high = self.plank:High()
	local face =
		CFrame.lookAlong(Vector3.zero, self.plot:VectorToWorldSpace(Vector3.new(1, 0, 0.75))).Rotation
	for _, jumper in self.pile do
		if jumper.state == "down" and not jumper.critter.gone then
			jumper.x:Step(dt)
			jumper.y:Step(dt)
			local at = high * Vector3.new(jumper.x.Position, math.max(0, jumper.y.Position), 0)
			jumper.turned = math.min(1, (jumper.turned or 0) + dt * 4)
			local turn = jumper.critter.place.Rotation:Lerp(
				face,
				if jumper.turned >= 1 then 1 else jumper.turned * 0.3
			)
			jumper.critter:Place(turn + at)
		end
	end
end

function Show:Step(dt: number)
	if self.over then
		return
	end
	local t = self:Time()
	local still = dt * self.ctx.Stage.Time()
	if not self.refused or self.bang then
		if self.peek and t >= self.times.leaps[1] - PEEK then
			self.peek:Release(0.3)
			self.peek = nil
		end
		if not self.bang and not self.silent and t >= self.times.last - HUSH then
			self.silent = true
			self.ctx.Stage.Band:Hush({})
		end
		for _, jumper in self.jumpers do
			if jumper.state == "wait" or jumper.state == "run" then
				if t >= jumper.leap - jumper.crouch then
					self:_leap(jumper, t)
				elseif jumper.giant then
					if not jumper.risen and t > 0.12 then
						jumper.risen = true
						jumper.critter:Face(self.plank:High().Position)
						jumper.critter:Do("stretch", { seconds = 1 })
					end
				else
					self:_run(jumper, t)
				end
			end
			if jumper.state == "leap" and t >= jumper.leap then
				self:_away(jumper)
			end
			if jumper.state == "air" then
				if t >= jumper.land then
					self:_land(jumper)
				else
					self.aim:Step(
						jumper.index,
						(t - jumper.leap) / (jumper.land - jumper.leap),
						self.plot.Position
					)
				end
			end
		end
	end
	self.aim:Tick(dt)
	self:_carry(t, still)
	self:_ride(still)
	for _, jumper in self.jumpers do
		if jumper.homeAt and os.clock() >= jumper.homeAt then
			jumper.homeAt = nil
			jumper.back()
		end
	end
	if self.bang then
		self:_after(t)
	end
	if self.ends and t >= self.ends then
		self:_end()
	end
end

function Show:_after(t: number)
	if not self.closed and t >= self.times.last + SEND then
		self.closed = true
		self.glass()
		self.glass = nil
		self.stage.taps(self)
	end
	if not self.watched and t >= self.bang + 0.25 then
		self.watched = true
		for index, jumper in self.pile do
			self:_home(jumper, 0.7 + 0.12 * index)
		end
		table.clear(self.pile)
	end
	if not self.rested and t >= self.bang + 1.1 then
		self.rested = true
		self.plank:Rest()
	end
	if not self.ends and self.closed then
		self.ends = self.bang + AFTER
	end
end

function Show:_end()
	self.over = true
	for _, jumper in self.jumpers do
		if jumper.homeAt then
			jumper.homeAt = nil
			jumper.back()
		end
	end
	if not self.refused or self.bang then
		self:_calm(not self.flight)
	end
	self.bin:Destroy()
end

-- The system goes away in the middle of it.
function Show:Destroy()
	if not self.over then
		if self.peek then
			self.peek:Release(0)
			self.peek = nil
		end
		self:_end()
	end
end

return Show
