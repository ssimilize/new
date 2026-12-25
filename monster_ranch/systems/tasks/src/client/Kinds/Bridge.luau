--[[
	Living bridge, as one sees it: two torn stumps, a queue that looks down between them, somebody who lies down across.
	Whoever lies there plays it on the spot by the rules of shared/Lie; the server plays the same and is believed when it differs.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Ease = require(ReplicatedStorage.Packages.Ease)
local Shared = ReplicatedStorage.Systems.Tasks
local Fit = require(Shared.Fit)
local Lie = require(Shared.Lie)
local Plan = require(Shared.Kinds.Bridge)
local Ghost = require(script.Parent.Parent.Ghost)

local V, CF = Vector3.new, CFrame.new

-- Who is who, in the order in which they walk: recipe, scale. gap = studs from one to the next, voice = who speaks for them
local CREW = {
	ants = { gap = 4.8, all = { { "toon/task_ant", 1 } } },
	wedding = {
		gap = 5,
		all = {
			{ "toon/task_guest", 1.1 },
			{ "toon/task_guest", 1 },
			{ "toon/task_groom", 1.25 },
			{ "toon/task_bride", 1.25 },
			{ "toon/task_guest", 0.8 },
			{ "toon/task_guest", 0.7 },
		},
	},
	snail = {
		gap = 13,
		all = { { "toon/task_snail", 1 }, { "toon/task_snail", 0.42 }, { "toon/task_snail", 0.3 } },
	},
	ducks = { gap = 5, all = { { "toon/duck", 1 }, { "toon/duck", 0.5 } } },
	sheep = {
		gap = 8,
		all = {
			{ "toon/sheep", 1 },
			{ "toon/sheep", 1.1 },
			{ "toon/sheep", 0.95 },
			{ "toon/sheep", 1.05 },
			{ "toon/sheep", 1 },
			{ "toon/sheep", 0.5 },
		},
	},
	geese = { gap = 8, all = { { "toon/task_goose", 0.9 } } },
} :: { [string]: any }

local COME = 4 -- seconds in which a new queue walks up
local STEP = 0.42 -- seconds between two notes

local Bridge = {}
Bridge.__index = Bridge

function Bridge.new(shelf: any, place: any, state: any)
	local half = place.wide / 2
	local near = CF(place.x, 0, place.z) * CFrame.Angles(0, place.turn or 0, 0)
	local a, b = near * V(0, 0, -half - 3), near * V(0, 0, half + 3)
	local bank = math.max(shelf.Ground(a.X, a.Z), shelf.Ground(b.X, b.Z))
	local self = setmetatable({
		shelf = shelf,
		place = place,
		frame = near + V(0, bank, 0),
		half = half,
		things = {},
		walkers = {},
		edge = half + 5,
		time = 0,
		born = -COME,
		note = 0,
		glad = 0,
	}, Bridge) :: any
	for _, side in { -1, 1 } do
		table.insert(
			self.things,
			shelf.Kit:Put(
				"toon/task_stump",
				self.frame * CF(0, 0, side * half) * CFrame.Angles(0, if side > 0 then math.pi else 0, 0)
			)
		)
	end
	self:Show(state)
	return self
end

function Bridge:_crew()
	for _, walker in self.walkers do
		self.shelf.Kit:Drop(walker.thing)
	end
	local crew = CREW[self.plan.who]
	self.walkers, self.spacing = {}, crew.gap
	for n = 1, self.plan.many do
		local one = crew.all[math.min(n, #crew.all)]
		self.walkers[n] = {
			thing = self.shelf.Kit:Put(one[1], self.frame, { scale = one[2] }),
			big = one[2],
			beat = (n * 0.37) % 1,
			side = math.sin(n * 2.6) * 1.1,
			down = false,
		}
	end
	self.born = self.time
end

function Bridge:Show(state: any)
	local before = self.now
	self.state, self.now = state, state.now
	if self.seed ~= state.seed then
		self.seed = state.seed
		self.plan = Plan.make(state.now.seed, self.place.wide, self.place.who)
		self.glad, self.lie, self.gone = 0, nil, false
		self:_crew()
	end
	local now = state.now
	local mine = now.by == self.shelf.Me
	if now.lie then
		-- My own hand is quicker than the news; only a burst I have not seen is taken over.
		if not self.lie or not self.mine or now.lie.bursts > self.lie.bursts then
			self.lie = table.clone(now.lie)
			self.lie.holding = if mine and self.lie then self.finger == true else now.lie.holding
		end
	elseif not state.till then
		self.lie = nil
	end
	if mine and not self.mine then
		self:_down()
	elseif self.mine and not mine then
		self:_up()
	end
	if state.till and not (before and self.done) then
		self.done, self.glad = true, self.time
	elseif not state.till then
		self.done = false
	end
	self.mine = mine
end

-- ─── I am the bridge ─────────────────────────────────────────────────────────────────

function Bridge:_hold(on: boolean)
	self.finger = on
	if self.lie then
		Lie.hold(self.lie, self.plan, self.shelf.Now(), on)
		self.shelf.Act(self.place.id, if on then "hold" else "loose")
	end
end

function Bridge:_down()
	local ctx, frame = self.shelf.ctx, self.frame
	self.shelf.Mount:Take("task")
	self.finger = false
	self.stop = ctx.UI.Glass({
		Down = function()
			self:_hold(true)
		end,
		Up = function()
			self:_hold(false)
		end,
		Keys = { "Space", "ButtonA" },
	})
	self.ghost = self.ghost or Ghost.new(ctx)
	local long = self:_long()
	local from = frame * V(-long * 1.02, long * 0.52, -long * 0.34)
	local at = frame * V(0, long * 0.17, long * 0.05)
	self.film = self.shelf.Stage.Camera:Take({
		name = "Tasks.Bridge",
		priority = 18,
		blend = 0.7,
		step = function()
			-- a little closer to whoever is walking, so that one feels them come
			local ahead = frame:VectorToWorldSpace(V(0, 0, (self.lead or 0) * 0.16))
			return CFrame.lookAt(from + ahead * 0.5, at + ahead), 56, at
		end,
	})
end

function Bridge:_up()
	if self.stop then
		self.stop()
		self.stop = nil
	end
	if self.film then
		self.film:Release(0.9)
		self.film = nil
	end
	if self.ghost then
		self.ghost:Hide()
	end
	self.shelf.Mount:Carry(nil)
	self.shelf.Mount:Give("task")
end

-- ─── What one sees ───────────────────────────────────────────────────────────────────

function Bridge:_studs(): number
	return Big.SIZES[(self.now.size or 2) + 1].studs
end

function Bridge:_long(): number
	return Fit.LONG * self:_studs()
end

-- Height of the back over the bank, z studs from the middle.
function Bridge:_back(z: number): number
	local t = math.abs(z) / (self:_long() / 2)
	return if t >= 1 then 0 else (self.top or self:_studs() * 0.5) * (1 - t ^ 2.6)
end

function Bridge:_body(): any
	return self.now.by and self.shelf.Mount:Body(self.now.by)
end

local function squeak(self: any, name: string, pitch: number?)
	self.shelf.Stage.Sound:Play(name, { at = self.frame.Position + V(0, 8, 0), pitch = pitch })
end

function Bridge:_mode(mode: string)
	local stage, body = self.shelf.Stage, self:_body()
	if mode == "tickle" then
		squeak(self, "giggle", if self:_studs() > 20 then 0.8 else 1.1)
		if self.mine then
			stage.Buzz("light")
		end
	elseif mode == "laugh" then
		squeak(self, "cheer", 1)
		if body then
			body:Squash(-0.12)
		end
		self.shelf.Stage.Fx:Burst(
			"hearts",
			self.frame.Position + V(0, self:_studs() * 0.7, 0),
			{ size = 1.5 }
		)
	elseif mode == "burst" then
		squeak(self, "giggle", 0.6)
		squeak(self, "bounce", 0.8)
		if body then
			body:Squash(0.32)
		end
		if self.mine then
			stage.Camera:Shake(0.35)
			stage.Buzz("medium")
		end
	end
end

function Bridge:_carry(dt: number)
	local body = self:_body()
	if not body then
		return
	end
	if self.carried ~= body then
		self.carried = body
		self.pose = body:Do("lie", {})
	end
	local shake = 0
	if self.lie and self.lie.mode == "tickle" then
		shake = math.sin(self.time * 46) * 0.012 * self:_studs()
	end
	local lies = self.frame * CF(shake, 0, 0) * CFrame.Angles(0, math.pi, 0)
	if self.mine then
		-- whoever rode it sits on the bank and counts sheep
		self.shelf.Mount:Carry({
			body = lies,
			hero = self.frame * CF(-9, 0, -self.half - 5) * CFrame.Angles(0, math.pi * 0.7, 0),
			studs = self:_studs(),
		})
	end
	body:Place(lies)
	local top = body:Anchor("back").WorldPosition.Y - self.frame.Position.Y
	if top > 0 then
		self.top = if self.top then self.top + (top - self.top) * math.min(1, dt * 6) else top
	end
end

function Bridge:Step(dt: number)
	self.time += dt
	local plan, lie, now = self.plan, self.lie, self.shelf.Now()
	if lie then
		if lie.mode ~= "done" then
			Lie.step(lie, plan, now)
		end
		if lie.mode ~= self.mode then
			self.mode = lie.mode
			self:_mode(lie.mode)
		end
	else
		self.mode = nil
	end
	if self.now.by then
		self:_carry(dt)
	elseif self.carried then
		if self.pose then
			self.pose:Stop()
		end
		self.carried, self.pose = nil, nil
	end
	-- They make room for whoever lies down, and come to the edge again when nobody does.
	local wish = if self.now.by then self:_long() / 2 + 3 else self.half + 5
	if self.done and not self.now.by then
		wish = self.edge
	end
	self.edge += (wish - self.edge) * math.min(1, dt * 5)
	self:_walk(if self.done then plan.total else if lie then Lie.walked(lie, now) else 0)
	if self.mine and self.ghost then
		self:_show(dt)
	end
end

function Bridge:_walk(walked: number)
	local plan, edge, time = self.plan, self.edge, self.time
	local lie = self.lie
	local walking = lie and lie.mode == "walk"
	local come = Ease.outCubic(math.clamp((time - self.born) / COME, 0, 1))
	local flung = 0
	if lie and lie.mode == "burst" then
		flung = math.clamp(1 - (lie.till - self.shelf.Now()) / Lie.BURST, 0, 1)
	end
	if walking and math.floor(walked / STEP) ~= self.note then
		self.note = math.floor(walked / STEP)
		self.shelf.Stage.Sound:Note(self.note % 8)
	end
	self.lead = -edge
	for n, walker in self.walkers do
		local share = Plan.at(plan, n, walked)
		local z, moving
		if share <= 0 then
			-- in the queue; whoever is next has come up to the edge
			local ahead = math.min(0, share * plan.step / plan.gap)
			z = -edge + math.max(ahead, -(n - 1)) * self.spacing - (1 - come) * 46
			moving = walking or come < 1
		else
			local over = edge + 3 + (plan.many - n) * self.spacing * 0.8
			z = math.min(over, -edge + share * 2 * edge)
			moving = walking and z < over
			if self.done then
				z, moving = over, false
			end
			if share < 1 then
				self.lead = math.max(self.lead, z)
			end
		end
		self:_pose(walker, n, z, moving, flung, share)
	end
end

function Bridge:_pose(walker: any, n: number, z: number, moving: boolean, flung: number, share: number)
	local time, lie = self.time, self.lie
	local up = self:_ground(z)
	local slope = math.atan2(self:_ground(z + 1) - self:_ground(z - 1), 2)
	local hop, pitch, turn, roll = 0, -slope * 0.8, 0, 0
	local phase = (time * 2.4 + walker.beat) % 1
	if moving then
		hop = math.sin(phase * math.pi) * 0.9 * walker.big
		roll = math.sin((time * 1.2 + walker.beat) * 2 * math.pi) * 0.1
	elseif self.done then
		-- glad: they turn round to the one who lay there and jump
		turn = math.pi
		hop = math.abs(math.sin((time * 1.6 + walker.beat) * math.pi)) * 2.6 * walker.big
	elseif share <= 0 then
		-- the first ones lean over the edge, look down, and lean back again
		local lean = math.max(0, math.sin(time * 0.9 + n * 0.8))
		pitch = if n <= 2 and not self.now.by then lean * 0.42 else lean * 0.08
		turn = math.sin(time * 0.6 + n * 2) * 0.22
	elseif lie and lie.mode == "tickle" then
		roll = math.sin(time * 30 + n) * 0.07
	end
	if flung > 0 and flung < 1 then
		-- everybody flies up and lands where he was, only once turned around
		hop += 4 * flung * (1 - flung) * (12 + 5 * math.sin(n * 1.7))
		pitch = flung * 2 * math.pi
	end
	local cframe = self.frame
		* CF(walker.side * (if share > 0 and share < 1 then 0.4 else 1), up + hop, z)
		* CFrame.Angles(0, turn, 0)
		* CFrame.Angles(pitch, 0, roll)
	walker.thing:PivotTo(cframe)
end

function Bridge:_ground(z: number): number
	if self.now.by or (self.done and math.abs(z) < self.half) then
		return self:_back(z)
	end
	return 0
end

function Bridge:_show(dt: number)
	local lie, ghost = self.lie, self.ghost
	local mode = lie and lie.mode
	local view = workspace.CurrentCamera.ViewportSize
	local function where()
		return Vector2.new(view.X * 0.78, view.Y * 0.7)
	end
	if mode == "rest" then
		ghost:Show("hold", where)
	elseif mode == "tickle" and lie.holding then
		ghost:Show("lift", where)
	else
		ghost:Hide()
	end
	ghost:Step(dt)
end

-- ─── The shelf asks ──────────────────────────────────────────────────────────────────

function Bridge:Prompt(): string?
	return if self.done or self.now.by then nil else "paw"
end

function Bridge:Ask()
	if Fit.across(self.shelf.Size(), self.place.wide) == "short" then
		self:Oops("splash") -- at once; the server says the same a moment later
	end
	self.shelf.Begin(self.place.id)
end

function Bridge:Oops(_what: string)
	if self.wet and self.time - self.wet < 2 then
		return
	end
	self.wet = self.time
	local stage, at = self.shelf.Stage, self.frame.Position
	local water = V(at.X, math.max(0, at.Y - 8), at.Z)
	local size = 1 + self.shelf.Size() * 1.4
	stage.Fx:Burst("splash", water, { size = size * 2 })
	stage.Fx:Wave(water, { size = size })
	stage.Sound:Play("splash", { at = water, pitch = 1.3 - self.shelf.Size() * 0.25 })
	stage.Buzz("light")
	local body = self.shelf.Mount:Body()
	if body then
		body:Squash(0.4)
	end
	-- the queue gets wet too, and shakes itself
	for _, walker in self.walkers do
		walker.beat = (walker.beat + 0.31) % 1
	end
	self.born = self.time - COME * 0.72
end

function Bridge:Feast(stars: number)
	local stage, top = self.shelf.Stage, self.frame.Position + V(0, self:_studs() * 0.8, 0)
	stage.Moment("bullseye", top)
	stage.Fx:Burst("hearts", self.frame * V(0, 6, self.edge + 8), { size = 2.4 })
	if stars > 0 then
		stage.Fx:Confetti()
	end
	stage.Buzz("medium")
end

function Bridge:Destroy()
	if self.mine then
		self:_up()
	end
	for _, walker in self.walkers do
		self.shelf.Kit:Drop(walker.thing)
	end
	for _, thing in self.things do
		self.shelf.Kit:Drop(thing)
	end
	table.clear(self.walkers)
	table.clear(self.things)
	if self.pose then
		self.pose:Stop() -- else a friend who has lain here lies wherever I meet her
	end
	if self.ghost then
		self.ghost:Destroy()
	end
end

return Bridge
