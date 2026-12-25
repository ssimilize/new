--[[
	Pranks: the first thing one sees in the morning: what the friends who stayed at home have been up to over night (shared/Pranks). Two scenes
	near the gate: one has something for her, in the other somebody is stuck and needs her. The bodies are those of Folk (Folk:Hold), a
	little larger as long as they play, so that they are seen from the gate. A touch, and the scene goes to its end; then they are free.

		local pranks = Pranks.new(ctx, yard)      an Extra of my own yard; reads session.Home.pranks
		pranks.all[n] = { row, at, cast, state = "on" | "ends", t }        pranks:Touch(n)      pranks:Let(id): they run off
	While Wake tells of them (cue Tells, act = the id) each does its joke once more.
]]

local replicated = game:GetService("ReplicatedStorage")
local Rows = require(replicated.Systems.Home.Pranks)

local Pranks = {}
Pranks.__index = Pranks

local STUDS = 4 -- of who plays
local LOOK = 0.4
local SEEN = 150
local ENDS = 5 -- seconds from her touch till the lawn is empty again
local CUSHION = 2.3
local V = Vector3.new
local COLOURS = {
	Color3.fromRGB(255, 122, 150),
	Color3.fromRGB(255, 211, 90),
	Color3.fromRGB(110, 200, 255),
	Color3.fromRGB(150, 224, 130),
	Color3.fromRGB(190, 150, 255),
	Color3.fromRGB(255, 160, 90),
}
local PAINT = Color3.fromRGB(79, 180, 255)

function Pranks.new(ctx: any, yard: any): any
	local self = setmetatable({ ctx = ctx, yard = yard, all = {}, asked = {}, clock = 0, look = 0 }, Pranks)
	self.told = ctx.Cue:Subscribe("Home.Tells", function(tell)
		for _, one in self.all do
			if one.row.id == tell.act and one.state == "on" then
				one.told = true
			end
		end
	end)
	return self
end

-- ─── Small helps ─────────────────────────────────────────────────────────────────────

-- 0 to 1 and back in `long` seconds, counted from `from`; 0 outside.
local function hop(t: number, from: number, long: number): number
	local u = (t - from) / long
	return if u > 0 and u < 1 then 4 * u * (1 - u) else 0
end

local function share(t: number, from: number, long: number): number
	return math.clamp((t - from) / long, 0, 1)
end

local function turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(x, y, z)
end

local Scene = {}
Scene.__index = Scene

function Scene:Put(name: string, own: CFrame, scale: number?, colour: Color3?): any
	local thing = self.ctx.World.Kit:Put(
		name,
		self.at * own,
		{ parent = self.yard.folder, scale = scale or 1, colour = colour }
	)
	local one = { thing = thing, own = own }
	table.insert(self.things, one)
	return one
end

function Scene:Prop(name: string, own: CFrame, scale: number?, colour: Color3?): any
	return self:Put("toon/home_prank_" .. name, own, scale, colour)
end

function Scene:Set(one: any, own: CFrame)
	one.own = own
	one.thing:PivotTo(self.at * own)
end

function Scene:Body(index: number): any
	local one = self.cast[index]
	return if one and self.folk.all[one.name] == one then one.critter else nil
end

function Scene:Stand(index: number, own: CFrame)
	local critter = self:Body(index)
	if critter then
		critter:Place(self.at * own)
	end
end

function Scene:Do(index: number, act: string, options: any?)
	local critter = self:Body(index)
	if critter then
		critter:Do(act, options)
	end
end

function Scene:Mood(index: number, mood: string)
	local critter = self:Body(index)
	if critter then
		critter:Mood(mood)
	end
end

function Scene:Burst(name: string, own: Vector3, options: any?)
	self.ctx.Stage.Fx:Burst(name, self.at * own, options)
end

function Scene:Sound(name: string, options: any?)
	local o = options or {}
	o.at = self.at.Position
	self.ctx.Stage.Sound:Play(name, o)
end

-- True once, when the clock of the scene goes past `at`.
function Scene:Past(at: number): boolean
	return self.t >= at and self.was < at
end

-- True every `long` seconds, and when Wake tells of it.
function Scene:Every(long: number, off: number?): boolean
	return self.now or (self.t - (off or 0)) // long ~= (self.was - (off or 0)) // long
end

-- To where she stands, in the frame of the scene, on the lawn.
function Scene:Her(): Vector3
	local me = self.yard.me()
	local own = if me then self.at:PointToObjectSpace(me) else V(0, 0, 8)
	local flat = V(own.X, 0, own.Z)
	return if flat.Magnitude > 9 then flat.Unit * 9 else flat
end

local function toward(from: Vector3, to: Vector3): CFrame
	local way = (to - from) * V(1, 0, 1)
	return if way.Magnitude > 0.1 then CFrame.lookAt(from, from + way) else CFrame.new(from)
end

-- ─── The eight ───────────────────────────────────────────────────────────────────────
-- on(s, dt) as long as nobody has come; ends(s, dt): s.t is 0 at her touch. Everything stands in the frame of the scene, +z is towards the gate.

local ACTS: { [string]: any } = {}

-- Head down in the hole, only the behind looks out, and earth flies.
ACTS.dug = {
	set = function(s)
		s:Prop("mound", CFrame.identity, 1.15)
	end,
	on = function(s)
		local shake = math.sin(s.t * 16) * 0.12 * (0.4 + hop(s.t % 1.4, 0, 1))
		s:Stand(1, CFrame.new(0, 2.9, 0.2) * turn(math.rad(-125), shake, shake))
		if s:Every(1.4) then
			s:Burst("dust", V(0, 1.6, 1.4), { size = 1.4 })
			s:Sound("sweep", { volume = 0.35, pitch = 1.2 })
		end
	end,
	ends = function(s)
		local her = s:Her()
		local to = her.Unit * math.max(3.6, her.Magnitude - 3)
		local u = share(s.t, 0, 0.7)
		if u < 1 then
			local at = V(0, 0.4, 0):Lerp(to, u) + V(0, 7 * u * (1 - u) * 4 * 0.6, 0)
			s:Stand(1, toward(at, at + her) * turn(-2 * math.pi * u, 0, 0))
		elseif s:Past(0.7) then
			s:Stand(1, toward(to, her))
			s:Do(1, "proud")
			s:Burst("sparkle", to + V(0, 4, 0), { size = 1.6 })
			s.give(to + V(0, 4, 0))
		end
		if s:Past(0.02) then
			s:Burst("dust", V(0, 1.5, 0), { size = 3 })
			s:Sound("pop", { pitch = 0.8 })
		end
	end,
}

-- Every cushion of the house on one pile, somebody asleep on top, and somebody below who thinks about it.
local function pile(s: any, count: number)
	s.pile = {}
	for index = 1, count do
		s.pile[index] = s:Prop(
			"cushion",
			CFrame.new(0, (index - 0.5) * CUSHION, 0),
			1 - 0.04 * index,
			COLOURS[(index - 1) % #COLOURS + 1]
		)
	end
end

local function sway(s: any, much: number): CFrame
	local top = CFrame.identity
	for index, one in s.pile do
		local lean = math.sin(s.t * 1.7 - index * 0.35) * much * index
		local own = CFrame.new(lean, (index - 0.5) * CUSHION, math.sin(index * 2.1) * 0.25)
			* turn(0, index * 0.5, -lean * 0.09)
		s:Set(one, own)
		top = CFrame.new(own.X, index * CUSHION, own.Z)
	end
	return top
end

ACTS.tower = {
	set = function(s)
		pile(s, 5)
	end,
	on = function(s)
		if not s.slept then
			s.slept = true
			s:Do(1, "sleep")
		end
		s:Stand(1, sway(s, if s.t - (s.joke or -9) < 1.4 then 0.3 else 0.11) * turn(0, 0.6, 0))
		s:Stand(2, toward(V(4.6, 0, 2.2), V(0, 0, 0)))
		if s:Every(4.5) then
			s:Do(2, "peek")
			s:Sound("creak", { volume = 0.4 })
		end
	end,
	ends = function(s)
		if s:Past(0.02) then
			s:Sound("creak")
			s:Do(2, "hop")
		end
		for index, one in s.pile do
			local from = 0.1 * (#s.pile - index)
			local way = index * 2.4
			local out = V(math.cos(way), 0, math.sin(way)) * (4 + index * 0.9)
			local start = V(0, (index - 0.5) * CUSHION, 0)
			local long = 0.5 + 0.08 * index
			local u = share(s.t, from, long)
			local at = start:Lerp(out + V(0, 1.2, 0), u) + V(0, 3 * u * (1 - u) * 4 * 0.5, 0)
			s:Set(one, CFrame.new(at) * turn(0, u * 5, (1 - u) * u * 4))
			if s:Past(from + long) then
				s:Burst("dust", out, { size = 1 })
				s:Sound("bump", { pitch = 0.8 + index * 0.1 })
			end
		end
		local u = share(s.t, 0.1, 0.9)
		local high = #s.pile * CUSHION
		local to = V(0, 0, 3)
		if u < 1 then
			local at = V(0, high, 0):Lerp(to, u) + V(0, 4 * u * (1 - u) * 2, 0)
			s:Stand(1, CFrame.new(at) * turn(u * 4 * math.pi, 0.6, 0))
		elseif s:Past(1) then
			s:Stand(1, toward(to, s:Her()))
			s:Do(1, "stretch")
			s:Do(2, "cheer")
			s:Burst("feathers", to + V(0, 3, 0), { size = 2.5 })
			s.give(to + V(0, 4, 0))
		end
	end,
}

ACTS.pies = {
	set = function(s)
		s:Prop("table", CFrame.new(0, 0, 1.2))
		s.pies = {}
		for index = 1, 3 do
			s.pies[index] = s:Put("clay/food_mudpie", CFrame.new((index - 2) * 2.4, 2.15, 1.2), 1.5)
		end
	end,
	on = function(s)
		s:Stand(1, CFrame.new(math.sin(s.t * 0.7) * 2.6, 0, -2.6) * turn(0, math.pi, 0))
		if s:Every(3.6) then
			s:Do(1, if (s.t // 3.6) % 2 == 0 then "wave" else "proud")
		end
		for index, one in s.pies do
			s:Set(one, CFrame.new((index - 2) * 2.4, 2.15 + 0.5 * hop(s.t % 1.8, 0.3 * index, 0.3), 1.2))
		end
	end,
	ends = function(s)
		local u = share(s.t, 0, 0.6)
		local from, her = V(0, 2.15, 1.2), s:Her()
		if u < 1 then
			s:Set(s.pies[2], CFrame.new(from:Lerp(her + V(0, 3, 0), u) + V(0, 6 * u * (1 - u), 0)))
		elseif s:Past(0.6) then
			s:Set(s.pies[2], CFrame.new(0, -30, 0))
			s:Sound("gulp")
			s:Do(1, "cheer")
			s.give(her + V(0, 3, 0))
		end
		if s:Past(2) then -- and one for the cook, face first
			s:Set(s.pies[1], CFrame.new(0, -30, 0))
			s:Do(1, "eat")
			s:Burst("splat", V(-2.4, 3, 0.4), { size = 1.4 })
			s:Sound("splat")
		end
	end,
}

ACTS.doll = {
	set = function(s)
		s.doll = s:Prop("doll", CFrame.identity, 1.15)
	end,
	on = function(s)
		s:Set(s.doll, turn(0, 0, math.sin(s.t * 3) * 0.05))
		for index = 1, 2 do
			local a = s.t * 1.1 + index * math.pi
			local own = V(math.cos(a), 0, math.sin(a)) * 4.4
			local up = 1.1 * math.abs(math.sin(s.t * 4.4 + index))
			s:Stand(index, toward(own, own + V(-math.sin(a), 0, math.cos(a))) + V(0, up, 0))
		end
		if s:Every(3.2) then
			s:Burst("hearts", V(0, 9, 0), { size = 1 })
			s:Sound("giggle", { volume = 0.5 })
		end
	end,
	ends = function(s)
		-- They look at the doll, at her, at the doll; and it bows to her.
		local her = s:Her()
		local bow = math.sin(share(s.t, 0.9, 1) * math.pi)
		local way = if her.Magnitude > 0.5 then her.Unit else V(0, 0, 1)
		s:Set(s.doll, CFrame.fromAxisAngle(V(0, 1, 0):Cross(way), 0.9 * bow))
		if s:Past(0.02) then
			for index = 1, 2 do
				local a = 2.4 + index * 1.6
				s:Stand(index, toward(V(math.cos(a), 0, math.sin(a)) * 4.4, her))
				s:Do(index, "peek")
			end
		elseif s:Past(1.4) then
			s:Burst("hearts", V(0, 7, 0), { size = 2.6 })
			s:Do(1, "cheer")
			s:Do(2, "hop")
			s.give(V(0, 7, 0))
		end
	end,
}

ACTS.pot = {
	set = function(s)
		s.pot = s:Prop("pot", CFrame.identity, 1.1)
	end,
	on = function(s, dt)
		-- Round and round, against something, and round again.
		s.way = (s.way or 0) + dt * (if s.t % 4 < 0.7 then 0 else 1.9)
		local a = s.way
		local own = V(math.cos(a), 0, math.sin(a)) * 3.8
		local critter = s:Body(1)
		local high = if critter then critter.height else STUDS
		local at = toward(own, own + V(-math.sin(a), 0, math.cos(a)))
		s:Stand(1, at)
		if critter then
			critter:Drive(if s.t % 4 < 0.7 then 0 else 7)
		end
		s:Set(s.pot, at * CFrame.new(0, high * 0.42, 0) * turn(0, 0, math.sin(s.t * 13) * 0.08))
		if s:Every(4) then
			s:Sound("clank", { volume = 0.6 })
			s:Burst("dizzy", own + V(0, high * 1.4, 0), { size = 1 })
		end
	end,
	ends = function(s)
		local her = s:Her()
		local from = V(0, 0, 1)
		if s:Past(0.02) then
			local critter = s:Body(1)
			if critter then
				critter:Drive(nil)
			end
			s:Stand(1, toward(from, her))
			s:Do(1, "shake")
			s:Sound("creak")
		end
		local u = share(s.t, 0.8, 1.1)
		if s.t < 0.8 then
			s:Set(
				s.pot,
				toward(from, her)
					* CFrame.new(0, 1.7 + 1.1 * share(s.t, 0.2, 0.6) + 0.1 * math.sin(s.t * 40), 0)
			)
		else
			local at = from + V(-5 * u, 2.8 + 16 * u * (1 - u) - 2.8 * u, -3 * u)
			s:Set(s.pot, CFrame.new(at) * turn(u * 2 * math.pi, 0, 0))
		end
		if s:Past(0.8) then
			s:Sound("pop", { pitch = 0.7 })
			s:Burst("poof", from + V(0, 3, 0), { size = 1.6 })
			s:Do(1, "shake")
		elseif s:Past(1.9) then
			s:Sound("clank", { pitch = 1.3 })
			s:Do(1, "cheer")
			s:Burst("hearts", from + V(0, 5, 0), { size = 1.8 })
			s.give(from + V(0, 4, 0))
		end
	end,
}

ACTS.wool = {
	set = function(s)
		s.ball = s:Prop("wool", CFrame.identity, 1.2)
	end,
	on = function(s)
		local roll = math.sin(s.t * 1.6)
		local up = 1.6 * hop(s.t, s.joke or -9, 0.5) + 0.7 * hop(s.t % 2.6, 0.4, 0.4)
		local at = CFrame.new(roll * 1.3, up, 0) * turn(0, 0, -roll * 0.3)
		s:Set(s.ball, at)
		s:Stand(1, at * CFrame.new(0, 2.7, 0.2))
		if s:Every(2.6) then
			s:Do(1, "shake")
			s:Sound("rustle", { volume = 0.5 })
		end
	end,
	ends = function(s)
		local u = share(s.t, 0.1, 1.2)
		local far = -12 * u
		s:Set(
			s.ball,
			CFrame.new(far, 0, -2 * u) * CFrame.new(0, 2.4, 0) * turn(0, 0, 9 * u) * CFrame.new(0, -2.4, 0)
		)
		if u < 1 then
			s:Stand(1, CFrame.new(0, 2.7 * (1 - u), 0) * turn(0, 14 * u, 0))
		end
		if s:Past(0.02) then
			s:Sound("whoosh", { pitch = 1.3 })
		elseif s:Past(1.3) then
			s:Stand(1, toward(V(0, 0, 0), s:Her()))
			s:Do(1, "tumble")
			s:Burst("dizzy", V(0, 5, 0), { size = 1.4 })
		elseif s:Past(2.4) then
			s:Do(1, "cheer")
			s:Burst("hearts", V(0, 5, 0), { size = 1.8 })
			s.give(V(0, 4, 0))
		end
	end,
}

ACTS.high = {
	set = function(s)
		pile(s, 6)
	end,
	on = function(s)
		local top = sway(s, 0.08)
		s:Stand(1, top * toward(V(0, 0, 0), s:Her()))
		if not s.scared then
			s.scared = true
			s:Mood(1, "scared")
		end
		if s:Every(3) then
			s:Do(1, if (s.t // 3) % 2 == 0 then "shiver" else "peek")
			s:Sound("asks", { volume = 0.6 })
		end
	end,
	ends = function(s)
		sway(s, 0.08)
		local her = s:Her()
		local to = if her.Magnitude > 3 then her - her.Unit * 2 else V(0, 0, 4)
		s.to = s.to or to
		local high = #s.pile * CUSHION
		local u = share(s.t, 0.4, 0.9)
		if u < 1 then
			local at = V(0, high, 0):Lerp(s.to, u) + V(0, 12 * u * (1 - u), 0)
			s:Stand(1, toward(at, at + (if her.Magnitude > 0.5 then her else V(0, 0, 1))))
		end
		if s:Past(0.02) then
			s:Do(1, "shiver")
		elseif s:Past(0.4) then
			s:Sound("whoosh", { pitch = 1.2 })
			s:Do(1, "fly", { seconds = 0.9 })
		elseif s:Past(1.3) then
			s:Stand(1, toward(s.to, her))
			s:Mood(1, "happy")
			s:Do(1, "pet")
			s:Burst("hearts", s.to + V(0, 4, 0), { size = 2.6 })
			s:Sound("purr")
			s.give(s.to + V(0, 4, 0))
		end
	end,
}

ACTS.paint = {
	set = function(s)
		s:Prop("paint", CFrame.identity, 1.2)
		s.prints = {}
		for index = 1, 12 do -- out of the pool, in a bow, twice round and to the gate
			local a = -0.4 + index * 0.34
			local far = 3.6 + index * 0.55
			local side = if index % 2 == 0 then 0.45 else -0.45
			local own = V(math.cos(a), 0, math.sin(a)) * (far + side)
			s.prints[index] =
				s:Prop("print", toward(own, own + V(-math.sin(a), 0, math.cos(a))) + V(0, 0.05, 0), 1, PAINT)
		end
		s.on = V(math.cos(3.9), 0, math.sin(3.9)) * 5.2
	end,
	on = function(s)
		s:Stand(1, toward(s.on, s:Her()))
		if s:Every(3.4) then
			s:Do(1, if (s.t // 3.4) % 2 == 0 then "sneeze" else "shy")
			s:Burst("paint", s.on + V(0, 3, 0), { size = 1.2, colour = PAINT })
			s:Sound("splat", { volume = 0.4, pitch = 1.3 })
		end
	end,
	ends = function(s)
		if s:Past(0.02) then
			s:Do(1, "shake")
			s:Sound("splash")
		elseif s:Past(0.5) then
			for index = 1, 4 do
				s:Burst("paint", s.on + V(0, 2 + index * 0.6, 0), { size = 2.2, colour = COLOURS[index] })
			end
		end
		for index, one in s.prints do
			if s:Past(0.6 + index * 0.09) then -- they go, one after the other, each a tone higher
				s:Burst("sparkle", one.own.Position, { size = 0.8 })
				s:Sound("plink", { pitch = 0.8 + index * 0.06, volume = 0.5 })
				s:Set(one, CFrame.new(0, -30, 0))
			end
		end
		if s:Past(1.9) then
			s:Do(1, "cheer")
			s.give(s.on + V(0, 4, 0))
		end
	end,
}

-- ─── The scenes of this morning ──────────────────────────────────────────────────────

function Pranks:_begin(n: number, tell: any)
	local ctx, yard = self.ctx, self.yard
	local folk, cast = yard.extras.folk, {}
	for _, name in tell.who do
		folk.cast[name] = true
	end
	self.asked[n] = tell.who
	for _, name in tell.who do
		if not folk.all[name] or folk.all[name].size >= 2 then
			return -- they come one after the other
		end
	end
	for index, name in tell.who do
		cast[index] = folk:Hold(name)
		if not cast[index] then
			for _, one in cast do
				folk:Free(one)
			end
			return
		end
	end
	for _, one in cast do
		one.critter:Resize(math.max(one.studs, STUDS), 0)
	end
	local frame = yard:Frame({ x = tell.x, z = tell.z, turn = 0 })
	local scene = setmetatable({
		ctx = ctx,
		yard = yard,
		folk = folk,
		day = tell.day,
		row = Rows.ById[tell.id],
		at = frame,
		cast = cast,
		things = {},
		state = "on",
		t = 0,
		was = 0,
	}, Scene)
	self.all[n] = scene
	ACTS[tell.id].set(scene)
	local Hud = ctx:Get("Hud")
	if Hud then
		scene.offer = Hud:Offer("home.prank" .. n, {
			icon = scene.row.icon,
			at = function()
				return scene.at.Position + V(0, if scene.pile then #scene.pile * CUSHION + 6 else 9, 0)
			end,
			x = frame.X,
			z = frame.Z,
			reach = 11,
			order = 3,
			new = true,
			fn = function()
				task.spawn(function()
					self:Touch(n)
				end)
			end,
		})
	end
end

function Pranks:_drop(n: number)
	local scene = self.all[n]
	self.all[n], self.asked[n] = nil, nil
	if scene.offer then
		scene.offer()
	end
	for _, one in scene.things do
		self.ctx.World.Kit:Drop(one.thing)
	end
	self:_free(scene)
end

function Pranks:_free(scene: any)
	for _, one in scene.cast do
		scene.folk.cast[one.name] = nil
		if scene.folk.all[one.name] == one and not one.deck then
			local at = one.critter.place.Position
			local own = self.yard.plot:PointToObjectSpace(at)
			one.critter:Place(self.yard.plot.Rotation + scene.folk:_at(own.X, own.Z)) -- on its feet again
		end
		scene.folk:Free(one)
	end
	scene.cast = {}
end

function Pranks:Touch(n: number)
	local ctx, scene = self.ctx, self.all[n]
	if not scene or scene.state ~= "on" or scene.busy then
		return
	end
	scene.busy = true
	local ok, news = ctx.Net:Request("Prank", { n = n })
	scene.busy = false
	if self.all[n] ~= scene then
		return
	elseif not ok then
		ctx.UI.Toast({ Text = tostring(news), Icon = "paw", Kind = "bad" })
		return
	end
	if scene.offer then
		scene.offer()
		scene.offer = nil
	end
	ctx.Stage.Buzz("medium")
	scene.give = function(own: Vector3)
		local from, me = scene.at * own, self.yard.me()
		ctx.Stage.Sound:Play("unwrap", { at = from })
		if me and news.gift.n > 0 then
			ctx.Stage.Fx:Fly({ from = from, to = me, count = 3, kind = "crumb", seconds = 0.6 })
		end
	end
	scene.state, scene.t, scene.was, scene.joke = "ends", 0, 0, nil
end

-- Whoever plays in this scene drops it and is free; what they have built stands there still and is touched as before.
function Pranks:Let(id: string)
	for _, scene in self.all do
		if scene.row.id == id and scene.state == "on" then
			self:_free(scene)
		end
	end
end

-- They were called, but it is over before it could begin: they live on as usual.
function Pranks:_dismiss(n: number)
	local folk, who = self.yard.extras.folk, self.asked[n]
	self.asked[n] = nil
	for _, name in folk and who or {} do
		folk.cast[name] = nil
	end
end

function Pranks:_sync()
	local list = self.ctx.Store:Get("session.Home.pranks")
	local yard = self.yard
	local here = type(list) == "table"
		and yard.extras.folk
		and yard.settled
		and yard.at
		and yard:Far(yard.at) < SEEN
		and not yard.walks
	for n, scene in table.clone(self.all) do
		if not here or not list[n] or list[n].day ~= scene.day then -- a new day has other scenes under the same numbers
			self:_drop(n)
		end
	end
	for n in table.clone(self.asked) do
		if not self.all[n] and (not here or not list[n] or list[n].done) then
			self:_dismiss(n)
		end
	end
	if here then
		for n, tell in list do
			if not self.all[n] and not tell.done then
				self:_begin(n, tell)
			end
		end
	end
end

function Pranks:Step(dt: number)
	self.clock += dt
	self.look -= dt
	if self.look <= 0 then
		self.look = LOOK
		self:_sync()
	end
	for n, scene in table.clone(self.all) do
		for _, one in scene.cast do
			if scene.folk.all[one.name] ~= one or one.deck then
				self:_drop(n) -- somebody has called it away
				break
			end
		end
		if self.all[n] == scene then
			scene.was, scene.t = scene.t, scene.t + dt
			scene.now, scene.told = scene.told, nil
			if scene.now then
				scene.joke = scene.t
			end
			ACTS[scene.row.id][scene.state](scene, dt)
			if scene.state == "ends" and scene.t > ENDS then
				for _, one in scene.things do
					local at = one.thing:GetPivot().Position
					if at.Y > scene.at.Y - 10 then
						self.ctx.Stage.Fx:Burst("poof", at, { size = 1.2 })
					end
				end
				self:_drop(n)
			end
		end
	end
end

function Pranks:Moved(begins: boolean)
	if begins then
		for n in table.clone(self.all) do
			self:_drop(n)
		end
	end
end

function Pranks:Destroy()
	for n in table.clone(self.all) do
		self:_drop(n)
	end
	self.told:Disconnect()
end

return Pranks
