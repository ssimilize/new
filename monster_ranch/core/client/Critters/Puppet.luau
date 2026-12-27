--!native
--[[
	Puppet: the body of a pet that comes from the workshop (tools/pets.py). A Critter whose form has such a body gives
	it the word for what she does; the workshop's own Player and Solver (Kit) move it, so she moves in the game exactly
	as in the workshop's films. Where she is, how she leaps, grows, thinks and is heard stays with Critter.

		Puppet.rig(line, form) -> rig?          the numbers other files ask a rig for (see Rig), with `kit`
		Puppet.new(critter) -> puppet
		puppet:Wear(template, next?)            puts the parts on (Shapes)       puppet:Strip()   takes them off
		puppet:Cut(level)                       two bodies in slices at once (Stuffs/Bath): `next` up to there, the other above
		puppet:Paint(from, frames?, ramp?)      the pictures of a coat on every part of that template (Skins); without: her own
		puppet:Look(point?)                     world space; nil = straight ahead
		puppet:Step(dt)                         after Critter has set b.sq; moves the bones and fills b.at for the anchors
		puppet:Put()                            hands every part to critter:_put
		puppet:Hide(hidden)                     a ball of light has no cat in it
		puppet:Own(name) -> seconds?            one of the line's own moves (Kit/lines/<line>/Line.luau, `tricks`)
		puppet:Spark(mark)                      a drawn effect at her (Sparks)
		puppet.tale = fn(dt) -> done?           goes on every frame until it says it is done (Stories)

	Lengths: 1 = body height. Time inside runs with critter.pace, so a big one is slow in everything at once.
	The pet's own space has no place in the world, only a way: `home` is how far she has come since the last jump cut.
	That is what tail, ears and cloud swing after.
]]

local Kit = script.Parent.Kit
local Forms = require(Kit.Forms)

local Player = require(Kit.Player)
local Kept = require(script.Parent.Kept)
local Pose = require(script.Parent.Pose)
local Glow = require(game:GetService("ReplicatedStorage").Packages.Craft.Glow)
local Shapes = require(script.Parent.Shapes)
local Stunts = require(script.Parent.Stunts)

local Solver = require(Kit.Solver)(CFrame, Vector3)

local Puppet = {}
Puppet.__index = Puppet

local v3, cf3 = Vector3.new, CFrame.new
local ZERO = Vector3.zero
local abs, clamp, exp, max, min, sin, sqrt =
	math.abs, math.clamp, math.exp, math.max, math.min, math.sin, math.sqrt
local AWAY = CFrame.new(0, -500, 0)
local FAR = 60 -- so many body heights from the start the count begins again
local WALK, RUN = 2.3, 7.6 -- leg lengths a second in her own time: in the middle of the workshop's walk and run
local TAKEOFF, TOP, TOUCH = 0.24, 0.5, 0.76 -- where these moments lie in the workshop's jump
local LONG = 0.12 -- a step longer than this is no movement but another moment: nothing swings (and no spring bursts)
local AIR = 4 -- so many body heights the ground is away from one who flies or falls
local UP = 1 -- seconds after which she has got up from whatever she did
local DRAGS = 0.16 -- a tail that ends lower than this when she stands is on the ground at every step
local GULP = 0.62 -- seconds a mouthful travels
local WIDEST = 2.1 -- so many times her own width as a pancake, however flat she is
local TRAIL = 36 -- degrees a tail goes down when she trails it
local CLOUD = 0.9 -- lengths of her leg that a cloud on it sinks and stays behind then
-- The workshop has made her run for 7.6 leg lengths a second. Ridden she covers up to 45, and hop, lurch and steps grow with it without end:
-- from SWIFT on her legs come nearer and nearer to SWIFT + MORE, and the ground goes by a little faster than they do.
local SWIFT, MORE, SOON = 8.5, 4, 14
-- Whoever is ridden runs under her rider: so much is taken from what these channels swing about their own middle.
local EVEN = {
	gx = 0.9,
	gz = 0.9,
	ry = 0.75,
	y = 0.5,
	pitch = 0.6,
	arch = 0.4,
	roll = 0.6,
	yaw = 0.6,
	rpitch = 0.7,
	rroll = 0.7,
	ryaw = 0.8,
	side = 0.5,
	nod = 0.5,
	hy = 0.5,
	squash = 0.5,
}
local MIDDLE = 1.6 -- a second of her own time: how fast that middle moves
-- And whatever her line does besides: the seat swings about its middle by no more than this. Shares of her height by form: up, along, aside.
local SWING = {
	{ 0.05, 0.03, 0.03 },
	{ 0.05, 0.025, 0.025 },
	{ 0.022, 0.014, 0.014 },
	{ 0.012, 0.008, 0.008 },
}
local SEAT = 2 -- a second of her own time: how fast the middle of the seat moves

local function vector(list: { number }): Vector3
	return v3(list[1], list[2], list[3])
end

local function window(t: number, a: number, b: number, c: number, d: number): number
	return clamp((t - a) / (b - a), 0, 1) * clamp((d - t) / (d - c), 0, 1)
end

-- As it is while it is small, and never more than `most`.
local function within(x: number, most: number): number
	return x / sqrt(1 + (x / most) ^ 2)
end

-- ─── What other files ask a rig for ──────────────────────────────────────────────────

local EGG = 5

function Puppet.stage(form: number): string
	return if form == EGG then "egg" else tostring(form)
end

local HOLDS = { back = "spine", head = "head", mouth = "head", neck = "neck", eyes = "head" }

function Puppet.rig(line: string, form: number): any
	local stage = Puppet.stage(form)
	local data = Shapes.rig(line, stage)
	if not data or not data.marks then
		return nil
	end
	local low, high = vector(data.bodyLow), vector(data.bodyHigh)
	local n = #data.bones
	local index, names, parent, p = {}, table.create(n), table.create(n), table.create(n)
	for i, bone in data.bones do
		index[bone.name], names[i], p[i] = i, bone.name, vector(bone.at)
		parent[i] = if bone.parent then index[bone.parent] else 0
	end
	local solver = Forms.tune(Solver.new(data), data.form)
	local marks = data.marks
	local rig: any = {
		form = line .. "/" .. stage,
		kind = "fox", -- for the scarf: her back is long, its ends lie on it
		body = { outline = data.outline },
		n = n,
		names = names,
		parent = parent,
		index = index,
		p = p,
		low = low,
		high = high,
		size = high - low,
		centre = (low + high) / 2,
		tall = 1,
		scale = 1,
		hover = 0,
		headRoom = 1,
		lean = 0,
		head = index.head,
		hips = index.hips,
		chest = index.chest,
		neck = index.neck,
		stiff = {},
		legs = {},
		legLong = solver.leg,
		arms = {},
		wings = {},
		ears = {},
		tail = {},
		soft = {},
		core = {},
		marks = { feet = { bones = { 0 }, shares = { 1 }, at = ZERO, dir = Vector3.yAxis } },
		neckHalf = Vector2.new(marks.neckHalf[1], marks.neckHalf[2]),
		lid = Color3.new(1, 1, 1),
		-- Walking and running speed in body heights a second at 3 studs of height.
		speeds = { WALK * solver.leg, RUN * solver.leg },
		kit = { line = line, stage = stage, form = data.form, data = data, leg = solver.leg },
	}
	local function mark(name: string, at: { number }, dir: Vector3)
		local bone = index[HOLDS[name]]
		rig.marks[name] = { bones = { bone }, shares = { 1 }, at = vector(at), dir = dir.Unit }
		if not table.find(rig.core, bone) then
			table.insert(rig.core, bone)
		end
	end
	mark("head", marks.crown, Vector3.yAxis)
	mark("mouth", marks.mouth, -Vector3.zAxis)
	mark("neck", marks.neck, vector(marks.neckDir))
	mark("back", marks.back, Vector3.yAxis)
	if marks.eyes then
		rig.eyes = {}
		for i, eye in marks.eyes do
			rig.eyes[i] = {
				at = vector(eye),
				out = v3(eye[1] * 0.6, 0, -0.4).Unit,
				half = Vector2.new(eye[4], eye[5]),
			}
		end
		local middle = (rig.eyes[1].at + rig.eyes[2].at) / 2
		mark("eyes", { middle.X, middle.Y, middle.Z }, -Vector3.zAxis)
	end
	return rig
end

-- ─── One body ────────────────────────────────────────────────────────────────────────

local libraries: { [string]: any } = {}

function Puppet.new(critter)
	local kit = critter.rig.kit
	local form = kit.form
	local solver: any = Forms.tune(Solver.new(kit.data), form)
	solver.back = Forms.back(form) or critter.rig.marks.back.at.Y
	local library = libraries[form]
	if not library then
		library = Stunts.clips(Forms.clips(form, kit.data), solver, kit.data.outline)
		libraries[form] = library
	end
	local self: any = setmetatable({
		critter = critter,
		solver = solver,
		tricks = Forms.tricks(form) or {},
		home = ZERO,
		entries = {},
		tone = {},
		parts = {},
		mine = {},
		rigid = {},
		bones = {},
		drawn = {},
		has = {},
		wag = 0,
		size = 1,
		rested = 0,
		drags = false,
	}, Puppet)
	self.player = Player.new(solver, library, {
		seed = critter.id * 7919 % 99991 + 1,
		onMark = function(name, clip)
			self:_mark(name, clip)
		end,
	})
	self.player.life, self.player.calm = Forms.life(form), Forms.calm(form)
	for name, tip in solver.tip do
		self.drags = self.drags or string.find(name, "^tail") ~= nil and tip.Y < DRAGS
	end
	-- The last word before the bones: moods, mouthfuls, the spring of the whole body.
	solver.Solve = function(this, pose, world, dt, face)
		self:_over(pose, face, dt)
		return Solver.Solve(this, pose, world, dt, face)
	end
	return self
end

-- Moments of the workshop's moves that are heard or felt.
function Puppet:_mark(name: string, clip: string)
	local critter = self.critter
	if name == "step" and clip == "gait" then
		if (critter.gait or 0) < 0.5 or critter.speed < 0.05 then
			return -- she only turns on the spot
		end
		critter.world:Cue("step", critter, 0.35 + 0.4 * critter.body.run)
		if critter.manner then
			critter.manner:Step(0.6 + 0.6 * critter.body.run)
		end
	elseif self.own and self.own.name == clip then
		if name == "land" then
			critter.world:Cue("land", critter, 0.4)
		elseif name == "jump" then
			critter.world:Cue("jump", critter, 0.4)
		end
	end
	if self.own and self.own.name == clip then
		self:Spark(name, self.player.speedNow)
	end
end

function Puppet:Spark(name: string, ...)
	local critter = self.critter
	if critter and critter.level == "full" and not critter.portrait and not critter.quiet then
		self.sparks = self.sparks or critter.world.sparks:Pet(self)
		self.sparks.size = critter.body.k
		critter.world.sparks:Mark(self.sparks, name, ...)
	end
end

function Puppet:Own(name: string): (number?, boolean?)
	local clip = self.player.clips[name]
	if not clip then
		return nil
	end
	return clip.len, clip.loop == true
end

-- ─── What she does ───────────────────────────────────────────────────────────────────

function Puppet:_begin(act)
	local player = self.player
	local stunt = Stunts.list[act.name]
	local quick = self.critter.pace * self.critter.mood.quick
	if act.own then
		stunt = { clip = act.own }
	end
	if not stunt then
		return
	end
	self.eyes = stunt.eyes
	if stunt.posture then
		player:Stop()
		player:Posture(stunt.posture)
		return
	end
	if player.posture ~= "stand" then
		player:Posture("stand")
	end
	if stunt.clip == "leap" and self.entry and self.entry.name == "leap" and not self.entry.ending then
		return -- she lands out of the same leap
	end
	local entry = player:Play(stunt.clip, { side = act.side })
	self.entry = entry
	if stunt.clip == "leap" or act.name == "dance" then
		entry.speed = 0
	elseif act.seconds and not entry.clip.loop then
		entry.speed = entry.clip.len / (act.seconds * quick)
	end
	if act.own then
		self.own = { name = act.own }
		self.sparks = self.sparks or self.critter.world.sparks:Pet(self)
	end
end

function Puppet:_finish(act, next)
	self.eyes, self.own = nil, nil
	local stunt = Stunts.list[act.name]
	if stunt and stunt.posture then
		if not (next and Stunts.list[next.name] and Stunts.list[next.name].posture) then
			self.player:Posture("stand")
		end
		return
	end
	local entry = self.entry
	if entry and not (entry.name == "leap" and next and next.name == "land") then
		entry.ending = entry.ending or entry.away
		self.entry = nil
	end
end

function Puppet:_acts()
	local acts = self.critter.acts
	local now = nil
	for i = #acts, 1, -1 do
		if not acts[i].stopping then
			now = acts[i]
			break
		end
	end
	local was = self.act
	if now ~= was then
		if was then
			self:_finish(was, now)
		end
		self.act = now
		if now then
			self:_begin(now)
		end
	end
	local entry = self.entry
	if now and entry then
		if now.jump then
			entry.t = if now.fall > 0
				then TOP + (TOUCH - TOP) * now.fall
				elseif now.rise > 0 then TAKEOFF + (TOP - TAKEOFF) * now.rise
				else TAKEOFF * now.wait
		elseif now.name == "land" and entry.name == "leap" then
			entry.t = TOUCH + (entry.clip.len - TOUCH) * min(1, now.t / now.seconds)
			entry.w = 1
		elseif now.name == "dance" then
			entry.t = (self.critter.body.beat * 0.48) % entry.clip.len
		end
	end
end

local FIXED = { eyes = true, mouth = true }

-- Belly, chin and tail lie on the ground under her (Kit/Solver, keel). In the air there is none: this is how high the real
-- one is, in her own units, and what hangs may hang. nil = the solver keeps her on it, be it a meadow, a plank or a head.
-- That is a third of its work, so who only stands or walks does without: nothing of her comes down that far.
function Puppet:_floor(dt: number): number?
	local act, player = self.act, self.player
	if player.posture ~= "stand" or #player.acts > 0 or (self.tone.y or 0) < -0.1 then
		self.rested = 0
	else
		self.rested += dt
	end
	if not act then
		return if self.rested > UP and not self.drags then self.home.Y else nil
	elseif act.name == "fly" or act.name == "fall" then
		return self.home.Y - AIR
	elseif act.jump and (act.wait or 0) >= 1 then
		local critter, jump = self.critter, act.jump
		return self.home.Y - max(0, critter.place.Y - max(jump.from.Y, jump.to.Y)) / critter.body.k
	end
	return nil
end

function Puppet:_over(pose, face, dt: number)
	local critter = self.critter
	local b, player = critter.body, self.player
	local function add(name: string, amount: number)
		pose[name] = (pose[name] or 0) + amount
	end
	-- How she feels, softly from one to the next.
	local mood = Stunts.moods[critter.moodName]
	local tone, ease = self.tone, 1 - exp(-dt * 4)
	for name in mood do
		if not FIXED[name] and not tone[name] then
			tone[name] = 0
		end
	end
	local calm = if player.posture == "sleep" then 0 else 1
	for name, amount in tone do
		local now = amount + ((mood[name] or 0) - amount) * ease
		tone[name] = if mood[name] == nil and abs(now) < 0.002 then nil else now
		add(name, now * calm)
	end
	self.wag += dt * (7 + 5 * b.joy)
	add("tailWag", 24 * b.joy * calm * sin(self.wag))
	if critter.moodName == "excited" and critter.gait == 0 and #critter.acts == 0 then
		add("y", 0.10 * abs(sin(self.wag * 0.8)))
	end
	-- She runs with it behind her: the tail stays under the line of her back and swings with her steps.
	local goal = critter.trail or 0
	local trail = (self.trail or 0) + clamp(goal - (self.trail or 0), -2 * dt, 2 * dt)
	self.trail = trail
	if trail > 0 then
		add("tailUp", -TRAIL * trail)
		add("tailWag", 9 * trail * sin((player.phase or 0) * 2 * math.pi))
		-- what floats at its end floats low and far behind, or it swings before the eye and hides who rides her
		add("cy", -CLOUD * trail)
		add("cz", -CLOUD * trail)
	end
	-- The one spring of the whole body; the parts are stretched a little as well (Step).
	add("squash", clamp(critter.squashX * 1.6, -1, 1))

	local eyes, mouth = self.eyes or (calm == 1 and mood.eyes) or nil, mood.mouth
	if #player.acts > 0 or calm == 0 then
		mouth = nil
		eyes = self.eyes
	end
	if eyes then
		for _, side in { "eyeL", "eyeR" } do
			if face[side] == "open" then
				face[side] = eyes
			end
		end
	end
	face.mouth = mouth or face.mouth

	-- A mouthful: snap, chew, and a bump that goes down to the belly.
	local wide = 0
	for slot = 1, 3 do
		local u = (b.t - b.gulp[slot]) / GULP
		if u >= 0 and u < 1.5 then
			local much = b.mouthful
			add("nod", 14 * window(u, 0, 0.08, 0.10, 0.30) - 11 * window(u, 0.16, 0.32, 0.36, 0.60))
			add("cheeks", 1.6 * much * window(u, 0.04, 0.16, 0.40, 0.62))
			add("chest", 5 * window(u, 0.30, 0.46, 0.50, 0.72))
			wide = max(wide, 0.07 * much * window(u, 0.46, 0.66, 0.70, 1.3))
			add("squash", -0.35 * window(u, 0.02, 0.10, 0.12, 0.3))
			if u < 0.10 then
				face.mouth = "mShout"
			elseif u < 0.62 then
				face.mouth = if u % 0.26 < 0.13 then "mChew" else "mSmile"
				if u > 0.16 then
					face.eyeL, face.eyeR = "happy", "happy"
				end
			end
		end
	end
	self.wide = wide
	self:_evens(pose, dt)
end

-- She carries somebody: her legs run, her back goes quietly.
function Puppet:_evens(pose, dt: number)
	local goal = if self.critter.ridden then 1 else 0
	local share = (self.share or 0) + clamp(goal - (self.share or 0), -3 * dt, 3 * dt)
	self.share = share
	local middle = self.middle
	if share <= 0 then
		self.middle = nil
		return
	elseif not middle then
		middle = {}
		self.middle = middle
	end
	local ease = 1 - exp(-dt * MIDDLE)
	for name, much in EVEN do
		local now = pose[name] or 0
		local mid = middle[name] or now
		mid += (now - mid) * ease
		middle[name] = mid
		pose[name] = now + (mid - now) * much * share
	end
end

-- Where her rider sits, after the bones: what is still too much for him the whole of her gives way to. -> how far, in her own units.
function Puppet:_rides(back: CFrame, dt: number): Vector3
	local critter = self.critter
	local share = self.share or 0
	local mark = critter.rig.marks[critter.ridden or self.seatOn or "back"]
	if share <= 0 or not mark then
		self.seat = nil
		return ZERO
	end
	self.seatOn = critter.ridden or self.seatOn
	local bone = mark.bones[1]
	local at = back * self.solver.M[critter.rig.names[bone]] * (mark.at - critter.rig.p[bone])
	local mid = self.seat
	if not mid or self.seatAt ~= mark or (at - mid).Magnitude > 0.6 then
		mid = at
	end
	mid += (at - mid) * (1 - exp(-dt * SEAT))
	self.seat, self.seatAt = mid, mark
	local most = SWING[critter.form] or SWING[4]
	local off = at - mid
	return (v3(within(off.X, most[3]), within(off.Y, most[1]), within(off.Z, most[2])) - off) * share
end

function Puppet:Look(point: Vector3?)
	local critter = self.critter
	if point then
		self.player:Look(self.home + (point - critter.place.Position) / critter.body.k)
	else
		self.player:Look(nil)
	end
end

-- She stands somewhere else at once: nothing swings after that.
function Puppet:_cut()
	table.clear(self.solver.state)
	self.home = ZERO
end

function Puppet:Step(dt: number)
	local critter = self.critter
	local b, solver, player = critter.body, self.solver, self.player
	local k = b.k
	local quick = critter.pace * critter.mood.quick
	local place = critter.place
	local at = place.Position
	if critter.settle or not self.was or dt * quick > LONG then
		self:_cut()
	else
		self.home += (at - self.was) / k
		if self.home.Magnitude > FAR then
			local off = self.home
			for _, state in solver.state do
				if type(state) == "table" and typeof(state.p) == "Vector3" then
					state.p -= off
				end
			end
			if player.target then
				player.target -= off
			end
			self.home = ZERO
		end
	end
	self.was = at

	-- How fast the legs go: the ground's speed in leg lengths and in her own time, so no foot slides.
	local going = (critter.gait or 0) > 0.01
	local speed = if going then critter.speed / (solver.leg * k * quick) else 0
	if speed > SWIFT then
		speed = SWIFT + MORE * (1 - exp((SWIFT - speed) / SOON))
	end
	local turn = if going then math.deg(critter.turn) / quick else 0
	if speed > 0.05 or abs(turn) > 4 then
		player:Move(speed, turn)
		player.speedNow, player.turnNow = speed, turn
	elseif player.speed ~= 0 or player.turn ~= 0 then
		player:Move(0, 0)
	end
	self:_acts()
	if self.tale and self.tale(dt) then
		self.tale = nil
	end

	solver.floor = self:_floor(dt * quick)
	local eye = critter.world.eye -- some parts turn to whoever looks at them (Nullkit's window, a wind-up key)
	solver.eye = if eye then self.home + (eye - at) / k else nil
	local home = place.Rotation + self.home
	local _, face = player:Step(dt * quick, home)
	self.face = face
	b.phase = player.phase
	local sparks = self.sparks
	if sparks and (self.own or self.tale or player.extra) and critter.level == "full" then
		sparks.size, sparks.speed = k, abs(player.speedNow)
		critter.world.sparks:Alive(sparks, player.pose, face, dt)
	end

	-- Bones cannot be scaled: a squash is the parts' size, with every joint moved to where it is then.
	-- critter.press (whoever stages her sets it, every frame): 0.1 = a pancake, 1 = as she is, 2 = pulled long and thin.
	local tall = clamp(1 + critter.squashX * 0.5, 0.7, 1.35) * clamp(critter.press or 1, 0.08, 2.4)
	local width = min(1 / sqrt(tall), WIDEST) + (self.wide or 0)
	local scale = v3(width, tall, width)
	local old = b.scale
	if abs(scale.X - old.X) + abs(scale.Y - old.Y) < b.coarse and k == b.kWritten then
		scale = old
	else
		b.scale, b.kWritten, b.resized = scale, k, true
	end

	-- What she is made of has a say (Stuffs/Manner): her upper half comes after her, she hangs over the ground.
	local manner = critter.manner
	local back = home:Inverse()
	if manner and manner.lift ~= 0 then
		back = cf3(0, manner.lift, 0) * back
	end
	local gives = self:_rides(back, dt * quick)
	if gives ~= ZERO then
		back = cf3(gives) * back
	end
	self.back = back
	local sway = manner and manner.sway or ZERO
	self.sway = if sway:Dot(sway) > 1e-7 then sway else nil
	local M = solver.M
	local core, names, all = b.rig.core, b.rig.names, b.at
	for i = 1, #core do
		local cf = back * M[names[core[i]]]
		if self.sway then
			cf = self:_bend(cf)
		end
		all[core[i]] = cf.Rotation + cf.Position * scale
	end
	self:_write(back, scale, k, face)
end

-- ─── Parts and bones ─────────────────────────────────────────────────────────────────

-- Stiff parts: the bone they hang on and how large they are now.
local STIFF: { [string]: any } = {
	cloud = {
		bone = "cloud",
		size = function(pose)
			return 1 + (pose.puff or 0)
		end,
	},
	burr = { -- all fur on end
		bone = "head",
		size = function(pose)
			local spiky = pose.spiky or 0
			return if spiky > 0.05 then spiky else 0
		end,
	},
	swirl = {
		bone = "hole",
		size = function(pose)
			return 1 + (pose.swell or 0)
		end,
	},
	halo = {
		bone = "halo",
		size = function(pose)
			return if (pose.bare or 0) > 0.5 then 0 else 1 + (pose.haloGrow or 0)
		end,
	},
	sac = {
		bone = "bib",
		size = function(pose)
			local sac = pose.sac or 0
			return if sac > 0.03 then sac else 0
		end,
	},
}

-- A stiff part of the line itself: rig.rigid = { part = bone }, how large it is says the channel size_<part> (0: as it was
-- built, -1: gone). Mossbun's garden is sheared off and grows back, Twinklet's moon comes off his tail.
local function own(rig: any, name: string): any
	local bone = rig.rigid and rig.rigid[name]
	if not bone then
		return nil
	end
	local channel = "size_" .. name
	return {
		bone = bone,
		size = function(pose)
			local size = 1 + (pose[channel] or 0)
			return if size > 0.03 then size else 0
		end,
	}
end

function Puppet:Wear(template: any, next: any?)
	self:Strip()
	self:_wear(template, false)
	if next then
		self:_wear(next, true)
	end
	self.main = self.parts[1].part
	self.critter.body.resized = true
	if self.critter.hidden then
		self:Hide(true)
	end
	return self.main
end

function Puppet:Cut(level: number)
	for _, one in self.parts do
		one.out = (one.band <= level) ~= one.next
		self:_show(one)
	end
end

function Puppet:_show(one: any)
	one.part.Transparency = if self.hidden or one.hidden or one.out then 1 else one.clear
end

function Puppet:_wear(template: any, next: boolean)
	local critter = self.critter
	local rig = critter.rig
	local bones, k = rig.kit.data.bones, critter.body.k
	local hide, hold = self.solver.hide, self.solver.hold
	self.kB = k
	for _, one in template.parts do
		local part = one.part:Clone()
		part.Size = one.size * k
		local mine = {
			part = part,
			mid = one.mid,
			size = one.size,
			name = one.name,
			hidden = false,
			clear = one.clear or 0, -- glass stays glass, also after she was hidden
			band = one.band or 1,
			next = next,
			from = template,
			pictured = one.pictured,
			frames = template.frames,
			colour = one.part.Color,
		}
		if one.rigid then
			mine.stiff = STIFF[one.name] or own(rig.kit.data, one.name) or { bone = "root" }
			mine.at = self.solver.at[mine.stiff.bone] or ZERO
			mine.scaled = 1
			table.insert(self.rigid, mine)
		else
			local made = {}
			for _, i in one.bones do
				local name = bones[i].name
				local bone = part:FindFirstChild(name, true) or Instance.new("Bone")
				bone.Name = name
				made[name] = bone
			end
			for _, i in one.bones do
				local name = bones[i].name
				local bone = made[name]
				local above = hide[name] and made[bones[i].parent]
				local keeper = above and hold and made[hold]
				if keeper then
					-- A rig may name the bone in which the others wait: the toad has them in its belly, its head is too flat.
					-- They hang there for good, and only what is drawn follows the head, in every picture.
					local at = self.solver.at
					local off = at[name] - at[hold]
					bone.CFrame, bone.Parent = cf3(off * k), keeper
					self.has[name] = true
					table.insert(self.drawn, {
						bone = bone,
						name = name,
						off = off,
						waits = hide[name],
						keeper = hold,
						on = bones[i].parent,
						lies = cf3(self.solver.offset[name]),
					})
				elseif above then
					-- A drawing (open eye, shut eye, every mouth) goes with the head by itself.
					local off = self.solver.offset[name]
					bone.CFrame, bone.Parent = cf3(off * k), above
					self.has[name] = true
					table.insert(self.drawn, { bone = bone, name = name, off = off, away = hide[name] })
				else
					local rest = (vector(bones[i].at) - one.mid) * k
					bone.CFrame, bone.Parent = cf3(rest), part
					table.insert(self.bones, {
						bone = bone,
						name = name,
						rest = rest,
						mid = one.mid,
						p = v3(math.huge, 0, 0),
						m = CFrame.identity,
					})
				end
			end
			if one.name == "volt" then
				self.volt, self.tint, self.charge = part, one.tint or critter.row.glow, nil
				part.CastShadow = false
			end
		end
		part.Parent = critter.model
		self.mine[part] = true
		self.parts[#self.parts + 1] = mine
	end
end

function Puppet:Paint(from: any, frames: { any }?, ramp: { number }?)
	for _, one in self.parts do
		if one.from ~= from then
			continue
		elseif one.pictured then
			one.frames = frames or from.frames
			one.part.TextureContent = one.frames[1]
		elseif one.name ~= "volt" then -- glass, a rim of light: one colour and no picture
			one.part.Color = if ramp then Kept.toned(ramp, one.colour) else one.colour
		end
	end
end

function Puppet:Strip()
	for _, one in self.parts do
		one.part:Destroy()
	end
	table.clear(self.parts)
	table.clear(self.mine)
	table.clear(self.rigid)
	table.clear(self.bones)
	table.clear(self.drawn)
	table.clear(self.has)
	self.main, self.volt, self.kB = nil, nil, nil
end

function Puppet:Shadow(on: boolean)
	for _, one in self.parts do
		one.part.CastShadow = on and one.name ~= "volt" and one.clear == 0
	end
end

function Puppet:Hide(hidden: boolean, clear: number?)
	self.hidden = hidden
	for _, one in self.parts do
		one.part.Transparency = if hidden
				or one.hidden
				or one.out
			then 1
			elseif one.name == "skin" then clear or 0
			else one.clear
	end
end

-- The far copy has only a few drawings: the nearest one it has.
local INSTEAD = {
	happy = "shut",
	mOh = "mOpen",
	mShout = "mOpen",
	mChew = "mSmile",
	mSad = "mSmile",
}

function Puppet:_drawing(name: string, side: string): string
	if self.has[name .. side] then
		return name .. side
	end
	return (INSTEAD[name] or "open") .. side
end

-- Leans further the higher up it is, and turns with that.
function Puppet:_bend(cf: CFrame): CFrame
	local sway, p = self.sway, cf.Position
	local up = clamp(p.Y, 0, 1.3)
	return CFrame.Angles(2 * up * sway.Z, 0, -2 * up * sway.X) * cf.Rotation + (p + sway * (up * up))
end

function Puppet:_write(back: CFrame, scale: Vector3, k: number, face)
	local kB = self.kB
	if not kB then
		return
	end
	local M = self.solver.M
	local studs = scale * k
	local near = (k * 0.0008) ^ 2
	local written = 0
	local sway = self.sway
	for _, one in self.bones do
		local m = back * M[one.name]
		if sway then
			m = self:_bend(m)
		end
		local p = (m.Position - one.mid) * studs - one.rest
		local dp = p - one.p
		local moved = dp:Dot(dp) > near
		if not moved then
			local old = one.m
			local dl = m.LookVector - old.LookVector
			moved = dl:Dot(dl) > 1e-6
			if not moved then
				local du = m.UpVector - old.UpVector
				moved = du:Dot(du) > 1e-6
			end
		end
		if moved then
			one.p, one.m = p, m
			one.bone.Transform = m.Rotation + p
			written += 1
		end
	end
	local resized = self.critter.body.resized
	local left, right, mouth =
		self:_drawing(face.eyeL, "L"), self:_drawing(face.eyeR, "R"), self:_drawing(face.mouth, "")
	for _, one in self.drawn do
		local seen = one.name == left or one.name == right or one.name == mouth
		if one.keeper then
			if seen then
				local from, to = back * M[one.keeper], back * M[one.on]
				if sway then
					from, to = self:_bend(from), self:_bend(to)
				end
				to *= one.lies
				local turned = from.Rotation:Inverse()
				one.bone.Transform = turned * to.Rotation
					+ (turned * ((to.Position - from.Position) * studs) - one.off * kB)
				written += 1
			elseif resized or one.seen ~= false then
				one.bone.Transform = cf3(one.waits * studs - one.off * kB)
				written += 1
			end
			one.seen = seen
		elseif resized or seen ~= one.seen then
			one.seen = seen
			one.bone.Transform = cf3((if seen then one.off else one.off + one.away) * studs - one.off * kB)
			written += 1
		end
	end
	Pose.Writes += written
	Pose.Bones += #self.bones
	if resized then
		for _, one in self.parts do
			if not one.stiff then
				one.part.Size = one.size * studs
				Pose.Sizes += 1
			end
		end
	end
end

-- Every part's place, in studs from where she stands.
function Puppet:Put()
	local critter, pose = self.critter, self.player.pose
	local b, back = critter.body, self.back
	if not back or not pose then
		return
	end
	local studs, k = b.scale * b.k, b.k
	local gone = (pose.gone or 0) > 0.5 or (pose.void or 0) > 0.5
	local M = self.solver.M
	for _, one in self.parts do
		if not one.stiff then
			critter:_put(one.part, if gone then AWAY else cf3(one.mid * studs))
		end
	end
	for _, one in self.rigid do
		local size = if one.stiff.size then one.stiff.size(pose) else 1
		local hidden = size <= 0
		if hidden ~= one.hidden then
			one.hidden = hidden
			self:_show(one)
		end
		if not hidden then
			if abs(size - one.scaled) > 0.012 or b.resized then
				one.scaled = size
				one.part.Size = one.size * k * size
				Pose.Sizes += 1
			end
			local m = back * (M[one.stiff.bone] or M.root)
			if self.sway then
				m = self:_bend(m)
			end
			critter:_put(
				one.part,
				if gone
					then AWAY
					else (m.Rotation + m.Position * studs) * cf3((one.mid - one.at) * (k * size))
			)
		else
			critter:_put(one.part, cf3(one.mid * studs))
		end
	end
	local volt = self.volt
	if volt then -- the lines light up with every beat
		local charge = math.floor(clamp(pose.charge or 0, 0, 1) * 8 + 0.5) / 8
		if charge ~= self.charge then
			self.charge = charge
			-- As painted at rest, almost white on the beat. Stronger than a lamp it would lose its shape.
			volt.Color = Glow.colour(self.tint:Lerp(Color3.new(1, 1, 1), 0.1 + 0.7 * charge), true)
		end
	end
end

function Puppet:Owns(part: Instance): boolean
	return self.volt == part or self.main == part or self.mine[part] == true
end

local outlines: { [any]: { any } } = {}

-- The outermost points of her as she is now, in studs from where she stands. For pictures, not for every frame.
function Puppet:Outline(): { Vector3 }
	local rig = self.critter.rig
	local list = outlines[rig]
	if not list then
		list = {}
		local numbers = string.split(rig.body.outline, " ")
		for i = 1, #numbers, 4 do
			local bone = tonumber(numbers[i]) :: number
			local at = v3(tonumber(numbers[i + 1]), tonumber(numbers[i + 2]), tonumber(numbers[i + 3])) / 1000
			table.insert(list, { name = rig.names[bone], at = at - rig.p[bone] })
		end
		outlines[rig] = list
	end
	local out, back, M = table.create(#list), self.back or CFrame.identity, self.solver.M
	local studs = self.critter.body.scale * self.critter.body.k
	for i, one in list do
		out[i] = (back * M[one.name] * one.at) * studs
	end
	return out
end

function Puppet:Destroy()
	self:Strip()
	self.tale, self.own, self.player.extra = nil, nil, nil
	if self.sparks then
		self.sparks.dizzy, self.sparks.ball = false, false -- what turns round her head ends
		if self.critter then
			self.critter.world.sparks:Gone(self.sparks)
		end
	end
	self.critter = nil
end

return Puppet
