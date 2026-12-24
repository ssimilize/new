--[[
	The hat thief, as one sees it: a hat with small feet runs round a small hill, a bald little man after it with his arms in the air. One comes
	near: hop, it is in the hole, and he points. Below hang all the hats; the thief sits under one that is too large, or under a
	thimble. Slide the hat or slide the thief. It looks into its spoon, makes a face, takes the next one; the third is the one. Then
	all hats fly out of the hole, and one of them lands on a bald head.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Shared = ReplicatedStorage.Systems.Tasks
local Config = require(Shared.Config)
local Plan = require(Shared.Kinds.Hat)
local Ghost = require(script.Parent.Parent.Ghost)
local Thing = require(script.Parent.Parent.Thing)
local Walls = require(script.Parent.Parent.Walls)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local L, W, T = Plan.LONG, Plan.WIDE, Plan.TALL
local THIEF = { toon = "inklet", plush = "nullkit", jelly = "brassling" }
local ROUND, PACE = 15, 1.15 -- studs of its round about the hill, and how fast it runs it (radians a second)
local SHY = 46 -- studs: so near, and it is gone
local HEAD = 0.62 -- a hat that fits a monster of one stud is made so large
local MAN = 1.9 -- and one for the little man
local STAND = { V(3.4, 6.2, 0), V(0, 11, 0) } -- arms of toon/task_hatstand that carry something

local Hat = {}
Hat.__index = Hat

local function lamp(cframe: CFrame, colour: Color3, range: number): any
	local part = Instance.new("Part")
	part.Name, part.Shape, part.Material, part.Color =
		"TaskLamp", Enum.PartType.Ball, Enum.Material.Neon, colour
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.Size, part.CFrame = V(0.7, 0.7, 0.7), cframe
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = colour, range, 1.5
	light.Parent = part
	part.Parent = workspace
	return part
end

function Hat.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local self =
		setmetatable({ shelf = shelf, place = place, frame = frame, time = 0, flying = {} }, Hat) :: any
	self.hill = shelf.Kit:Put("toon/task_hole", frame)
	self.blink = lamp(frame * CF(0, 2.6, 5.1), Color3.fromRGB(255, 206, 120), 12)
	self.man = shelf.Kit:Put("toon/task_bald", frame * CF(-8, 0, 9))
	self:Show(state)
	return self
end

function Hat:_who(): any
	local ways = self.shelf.ctx.Store:Get("session.Tasks.ways")
	local row = ways and ways.hat
	return if row
		then { line = row.line, stuff = row.stuff }
		else { line = THIEF[self.place.land], stuff = Lands.ById[self.place.land].stuff }
end

function Hat:_thief(key: string?, natural: number?): any
	local who = self:_who()
	return Thing.new(
		self.shelf,
		{ line = who.line, stuff = who.stuff, form = 1, size = 2, own = false, still = true },
		1,
		key,
		natural
	)
end

function Hat:Show(state: any)
	local before = self.now
	self.now, self.done = state.now, state.till ~= false
	if self.seed ~= state.seed then
		self.seed, self.plan = state.seed, Plan.make(state.now.seed)
		self:_sweep()
		if self.den then
			self:_leave()
		end
	elseif self.den and before and state.now.round ~= before.round then
		self:_off(self.plan.rounds[before.round])
		self:_dress()
	end
	if self.den and state.now.fit and not self.fits then
		self.fits = self.time
		self:_mirror()
	elseif not state.now.fit then
		self.fits = nil
	end
	if self.done and #self.flying == 0 then
		self:_free()
	end
end

-- ─── The den ─────────────────────────────────────────────────────────────────────────

function Hat:_enter()
	local shelf = self.shelf
	local base = CF(self.place.x, Config.UNDER, self.place.z) * TURN(0, self.place.turn or 0, 0)
	self.base, self.den, self.lamps = base, {}, {}
	local function put(name: string, at: CFrame, scale: number?)
		table.insert(self.den, shelf.Kit:Put(name, base * at, scale and { scale = scale } or nil))
	end
	put("toon/task_burrow", CF(0, 0, 0))
	put("toon/task_burrow_wall", CF(0, 0, 0))
	put("toon/task_burrow_wall", CF(0, 0, L))
	put("toon/task_spoon", CF(-7, 0, Plan.AT + 2) * TURN(0, 2.2, 0))
	for n, name in self.plan.lost do
		local side = if n <= 2 then -1 else 1
		local stand = CF(side * 8.5, 0, if side < 0 then 33 else 28) * TURN(0, math.pi - side * 0.5, 0)
		if n % 2 == 1 then
			put("toon/task_hatstand", stand)
		end
		put(name, stand * CF(STAND[n % 2 + 1] - V(0, 0.5, 0)) * TURN(0, n, 0.12), 2.6)
	end
	self.lamps[1] = lamp(base * CF(7, T * 0.66, Plan.AT - 6), Color3.fromRGB(255, 214, 140), 32)
	self.lamps[2] = lamp(base * CF(-6, T * 0.7, L - 8), Color3.fromRGB(255, 160, 200), 26)
	self.walls = Walls.new(base, {
		{ -W / 2 - 3, W / 2 + 3, -4, 0, -3, L + 3 },
		{ -W / 2 - 3, W / 2 + 3, T, T + 3, -3, L + 3 },
		{ -W / 2 - 3, -W / 2 + 1.5, 0, T, -3, L + 3 },
		{ W / 2 - 1.5, W / 2 + 3, 0, T, -3, L + 3 },
		{ -W / 2, W / 2, 0, T, -3, 0.5 },
		{ -W / 2, W / 2, 0, T, L - 0.5, L + 3 },
	})
	local middle = base * V(0, 0, L / 2)
	shelf.ctx:Get("Land"):Roof(`task_{self.place.id}`, {
		x = middle.X,
		z = middle.Z,
		r = L * 0.62,
		low = Config.UNDER - 1,
		high = Config.UNDER + T,
	})
	self.dark = shelf.Stage.Light:Push("task_hole", { exposure = -0.35, vignette = 0.35 }, 0.05)
	shelf.Stage.Sound:Play("pop", { pitch = 0.6 })
	shelf.Stage.Buzz("light")
	self:_dress()
end

function Hat:_undress()
	if self.head then
		self.head:Destroy()
		self.hat:Destroy()
		self.head, self.hat = nil, nil
	end
end

-- The thief of this round, and what it has put on.
function Hat:_dress()
	self:_undress()
	local round, now = self.plan.rounds[self.now.round], self.now
	self.head = self:_thief(now.head, round.head)
	self.hat = Thing.new(self.shelf, round.recipe, 1 / HEAD, now.hat, round.hat)
	self.began, self.fits = self.time, nil
end

function Hat:_leave()
	self.shelf.ctx:Get("Land"):Roof(`task_{self.place.id}`, nil)
	self:_undress()
	for _, thing in self.den do
		self.shelf.Kit:Drop(thing)
	end
	for _, one in self.lamps do
		one:Destroy()
	end
	if self.thrown then
		self.shelf.Kit:Drop(self.thrown.model)
		self.thrown = nil
	end
	self.walls:Destroy()
	self.dark:Release(0.8)
	self.den, self.lamps, self.fits = nil, nil, nil
	if self.ghost then
		self.ghost:Hide()
	end
end

-- The hat fits: a look into the spoon.
function Hat:_mirror()
	local at = (self.base * CF(0, 4, Plan.AT)).Position
	local stage, last = self.shelf.Stage, self.now.round == Plan.ROUNDS
	stage.Sound:Play("pick", { at = at, pitch = 0.9 + self.now.round * 0.2 })
	stage.Fx:Burst("sparkle", at, { size = 1.2 })
	stage.Buzz("light")
	self.verdict = self.time + 1.1
	self.likes = last
end

function Hat:_judge()
	self.verdict = nil
	if not self.head then
		return
	end
	local body, at = self.head.model, self.head.cframe.Position + V(0, self.head.studs, 0)
	local stage = self.shelf.Stage
	if self.likes then
		body:Do("cheer", { seconds = 1.6 })
		stage.Sound:Play("cheer", { at = at })
		stage.Fx:Burst("hearts", at, { size = 1.2 })
	else
		body:Squash(0.3)
		stage.Sound:Play("giggle", { at = at, pitch = 0.7 })
		stage.Fx:Burst("poof", at, { size = 0.6 })
	end
end

-- The one it did not like goes into the corner.
function Hat:_off(round: any)
	if self.thrown then
		self.shelf.Kit:Drop(self.thrown.model)
	end
	local from = self.hat and self.hat.cframe or self.base * CF(0, 3, Plan.AT)
	self.thrown = {
		model = self.shelf.Kit:Put(round.recipe, from, { scale = 2 * HEAD }),
		from = from.Position,
		to = self.base * V(8, 0.6, Plan.AT + 6),
		born = self.time,
	}
	self.shelf.Stage.Sound:Play("whoosh", { at = from.Position, pitch = 1.5 })
end

function Hat:_below(dt: number)
	local time, Big = self.time, self.shelf.ctx:Get("Big")
	local round, now = self.plan.rounds[self.now.round], self.now
	local big, small = Big:Size(now.hat, round.hat), Big:Size(now.head, round.head)
	local at = self.base * CF(0, 0, Plan.AT) -- a monster looks to -z: to whoever comes in
	local since = time - self.began
	if self.fits then
		-- it turns to the spoon, and from side to side
		at *= TURN(0, 1.84 + math.sin((time - self.fits) * 5) * 0.35, 0)
	elseif big > small then
		-- in the dark: it feels its way, and bumps into the stand
		at *= CF(math.sin(since * 1.4) * 3.2, 0, math.sin(since * 0.9)) * TURN(
			0,
			math.cos(since * 1.4) * 1.1,
			0
		)
	else
		at *= TURN(0, math.sin(since * 1.2) * 0.3, 0)
	end
	self.head:Place(at, self.head:Grow(small))
	local body = self.head.model
	body:Drive(if self.fits or big <= small then nil else 2, 0)
	if self.verdict and time >= self.verdict then
		self:_judge()
	end
	-- on the head; one that is too large falls over the eyes, down to the ground
	local high = self.hat:Grow(big)
	local top = body:Anchor("head").WorldCFrame.Position
	local sinks = if big > small then math.max(0, top.Y - at.Position.Y - 0.9) else 0
	local wobble = if big == small then 0 else math.sin(time * 7) * (if big > small then 0.07 else 0.2)
	self.hat:Place(CF(top - V(0, sinks, 0)) * at.Rotation * TURN(0, math.pi, wobble), high)

	if self.thrown then
		local t = math.min(1, (time - self.thrown.born) / 0.6)
		self.thrown.model:PivotTo(
			CF(self.thrown.from:Lerp(self.thrown.to, t) + V(0, math.sin(t * math.pi) * 5, 0))
				* TURN(t * 6, 0, t * 0.5)
		)
	end
	self:_show(dt, big > small)
end

-- The white hand: on whichever is too large.
function Hat:_show(dt: number, large: boolean)
	if self.fits or self.now.round > 2 then
		if self.ghost then
			self.ghost:Hide()
		end
	elseif self.time - self.began > 1.2 then
		self.ghost = self.ghost or Ghost.new(self.shelf.ctx)
		local thing = if large then self.hat else self.head
		thing:Show(self.ghost, -1)
	end
	if self.ghost then
		self.ghost:Step(dt)
	end
end

-- ─── Above ───────────────────────────────────────────────────────────────────────────

function Hat:_free()
	local mouth = self.frame * V(0, 3, 7)
	for n, name in self.plan.lost do
		local a = (n - 2.5) * 0.5
		local x, z = math.sin(a) * 60, 10 + math.cos(a) * 60
		local to = if n == 1 then self.frame * V(-8, 6.2, 9) else self.frame * V(x, 26, z)
		self.flying[n] = {
			model = self.shelf.Kit:Put(name, CF(mouth), { scale = MAN }),
			from = mouth,
			to = to,
			stays = n == 1,
			born = self.time + n * 0.14,
		}
	end
	self.shelf.Stage.Sound:Play("whoosh", { at = mouth, pitch = 0.8 })
	self.shelf.Stage.Fx:Burst("impact", mouth, { size = 2.4 })
end

function Hat:_sweep()
	for _, one in self.flying do
		if one.model then
			self.shelf.Kit:Drop(one.model)
		end
	end
	self.flying = {}
end

function Hat:_away()
	if self.runner then
		self.runner:Destroy()
		self.shelf.Kit:Drop(self.worn)
		self.runner, self.worn = nil, nil
	end
end

function Hat:_above()
	local shelf, time, frame = self.shelf, self.time, self.frame
	local me = shelf.Mount:Place().Position
	local far = ((me - frame.Position) * V(1, 0, 1)).Magnitude
	local function on(a: number, r: number, turn: number): CFrame
		local spot = frame * V(math.sin(a) * r, 0, math.cos(a) * r)
		return CF(spot.X, shelf.Ground(spot.X, spot.Z), spot.Z) * frame.Rotation * TURN(0, a + turn, 0)
	end
	local a = time * PACE
	if not self.done and far > (if self.runner then SHY else SHY + 14) then
		if not self.runner then
			self.runner = self:_thief()
			self.worn = shelf.Kit:Put(self.plan.rounds[1].recipe, frame, { scale = 3 })
		end
		local at = on(a, ROUND, -math.pi / 2)
		self.runner:Place(at, 2.6)
		self.runner.model:Drive(ROUND * PACE, 0)
		self.worn:PivotTo(
			at
				* CF(0, 1.1 + math.abs(math.sin(time * 11)) * 0.5, 0)
				* TURN(0, math.pi, math.sin(time * 11) * 0.12)
		)
		self.man:PivotTo(
			on(a - 0.75, ROUND, math.pi / 2)
				* CF(0, math.abs(math.sin(time * 9)) * 0.8, 0)
				* TURN(0.18, 0, math.sin(time * 9) * 0.14)
		)
		return
	end
	if self.runner then
		local mouth = frame * V(0, 2, 7)
		shelf.Stage.Fx:Burst("poof", mouth, { size = 1.4 })
		shelf.Stage.Sound:Play("giggle", { at = mouth, pitch = 1.4 })
		self:_away()
	end
	-- he looks at me, hops, and bows to the hole
	local spot = frame * V(-8, 0, 9)
	local x, z = spot.X, spot.Z
	local at = CF(x, shelf.Ground(x, z), z)
	local toMe, toHole = math.atan2(me.X - x, me.Z - z), math.atan2(frame.X - x, frame.Z - z)
	local glad = self.done
	local points = not glad and math.sin(time * 1.5) > 0
	at *= TURN(0, if points then toHole else toMe, 0)
	at *= CF(0, math.abs(math.sin(time * (if glad then 8 else 5))) * (if glad then 1.6 else 0.6), 0)
	self.man:PivotTo(at * TURN(if points then 0.35 + math.sin(time * 10) * 0.1 else 0, 0, 0))
	self.crown = at * CF(0, 5.7, 0)
end

function Hat:_flight()
	for _, one in self.flying do
		local t = math.clamp((self.time - one.born) / (if one.stays then 1.1 else 2.2), 0, 1)
		if one.stays and t == 1 then
			if not one.sits then
				one.sits = true
				self.shelf.Stage.Sound:Play("land", { at = one.to, pitch = 1.6 })
				self.shelf.Stage.Fx:Burst("hearts", one.to, { size = 1.4 })
			end
			one.model:PivotTo(self.crown)
		elseif one.model then
			local up = math.sin(t * math.pi) * (if one.stays then 14 else 10)
			one.model:PivotTo(
				CF(one.from:Lerp(one.to, t) + V(0, up, 0)) * TURN(math.sin(t * 9) * 0.4, t * 9, 0)
			)
			if t == 1 then
				self.shelf.Stage.Fx:Burst("poof", one.to, { size = 0.8 })
				self.shelf.Kit:Drop(one.model)
				one.model = nil
			end
		end
	end
end

-- ─── The shelf asks ──────────────────────────────────────────────────────────────────

function Hat:Step(dt: number)
	self.time += dt
	local this = self.shelf.ctx.Store:Get("session.Tasks.now")
	local mine = this and this.task == self.place.id
	if mine and not self.den then
		self:_away()
		self:_enter()
	elseif self.den and not mine then
		self:_leave()
	end
	if self.den then
		self:_below(dt)
	else
		self:_above()
		self:_flight()
	end
	local pulse = math.max(0, math.sin(self.time * 2.6)) ^ 3
	local size = 0.35 + 0.75 * pulse
	self.blink.Size = V(size, size, size)
	self.blink.PointLight.Brightness = 0.3 + 2 * pulse
end

function Hat:Prompt(): string?
	return if self.den or self.done then nil else "paw"
end

function Hat:Oops(_what: string)
	local body = self.shelf.Mount:Body()
	if body then
		body:Squash(0.35)
	end
	self.shelf.Stage.Sound:Play("bounce", { at = self.frame.Position, pitch = 0.8 })
	self.shelf.Stage.Fx:Burst("poof", self.frame * V(0, 2, 7), { size = 1.5 })
end

function Hat:Feast(stars: number)
	local at = self.frame * V(0, 8, 10)
	self.shelf.Stage.Moment("bullseye", at)
	if stars > 0 then
		self.shelf.Stage.Fx:Confetti()
	end
	self.shelf.Stage.Buzz("medium")
end

function Hat:Destroy()
	if self.den then
		self:_leave()
	end
	self:_away()
	self:_sweep()
	self.shelf.Kit:Drop(self.hill)
	self.shelf.Kit:Drop(self.man)
	self.blink:Destroy()
end

return Hat
