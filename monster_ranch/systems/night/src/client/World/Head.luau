--[[
	Head: one Muchling as one sees him: hat, hose, sack, and what he does. He walks to where the server says he is; between two words of it
	he goes on as he went.

		local head = Head.new(ctx, Folk, parent, kind, options)       options = { size, trick, bare = without his hat, ground = fn(x, z) -> y }
		head:Goal(x, z, state)      in the world; state = a row of shared/Crowd
		head:Do(what, seconds)      laugh wait polish suck stare cheer sulk
		head:Roll(to)               the joke has got him: head over heels to that spot, then he is gone
		head:Step(dt) -> alive      head:At() -> Vector3, tall       head:Destroy()
]]

local Head = {}
Head.__index = Head

local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, abs, exp, rad, max, min = math.sin, math.cos, math.abs, math.exp, math.rad, math.max, math.min
local TAU = math.pi * 2
local TALL = 6.1 -- as he is sewn (folk Looks)
local SIZES = { 0.46, 1, 2.3, 5.2 } -- kitten, horse, house, hill
-- Three bodies are Muchlings (systems/folk, Kit/muchling).
local BODIES = { "folk/nib", "plush/folk_tuck", "jelly/folk_drip" }
local WEARS = { pip = 2, vroom = 3, dusty = 2, drip = 3, shh = 2, plug = 3, stamp = 2, tub = 3, nephew = 2 }
local HIPS, NECK, TOP = 0.95, 1.75, 3.1
local ROLL = 2.6 -- seconds down the hill

function Head.new(ctx: any, Folk: any, parent: Instance, kind: string, options: any): any
	local body = BODIES[WEARS[kind] or 1]
	local function thing(name: string, shadow: boolean?): any
		return Folk:Thing(name, parent, { shadow = shadow })
	end
	local self: any = setmetatable({
		ctx = ctx,
		kind = kind,
		thing = thing,
		ground = options.ground,
		size = SIZES[options.size + 1],
		wide = SIZES[options.size + 1],
		trick = options.trick,
		body = thing(body, true),
		head = thing(body .. "_head"),
		arms = { thing(body .. "_arm"), thing(body .. "_arm") },
		feet = { thing(body .. "_foot"), thing(body .. "_foot") },
		hat = if options.bare then nil else thing("night/hat_" .. kind),
		vac = thing("night/vac"),
		hose = thing("night/hose"),
		sack = nil,
		extra = nil,
		full = 0,
		at = nil,
		speed = V(0, 0, 0),
		yaw = 0,
		stride = math.random() * 6,
		time = math.random() * 10,
		act = nil,
		left = 0,
		lift = 0,
	}, Head)
	local extra = ({ umbrella = "umbrella", pillow = "pillow", parcel = "parcel", sheet = "chair" } :: any)[options.trick or ""]
	if extra then
		self.extra = thing("night/" .. extra)
	end
	return self
end

function Head:Goal(x: number, z: number, state: any)
	local now = V(x, self.ground(x, z), z)
	if self.goal and self.since > 0.02 then
		local v = (now - self.goal) / max(self.since, 0.1)
		self.speed = if v.Magnitude > 40 then V(0, 0, 0) else v
	end
	if not self.at or (now - self.at).Magnitude > 40 then
		self.at = now
	end
	self.goal, self.since, self.state = now, 0, state
	self.wide = SIZES[state.size + 1]
	self.full = state.sack
end

function Head:Do(what: string, seconds: number)
	self.act, self.left, self.began = what, seconds, self.time
end

-- The umbrella has caught one joke, the sheet is off, the pillow lies.
function Head:Bare()
	if self.extra then
		self.extra:Destroy()
		self.extra = nil
	end
end

function Head:Roll(to: Vector3)
	if not self.at then
		self.gone = true
		return
	end
	self.rolls =
		{ t = 0, from = self.at, to = to, turns = max(3, (to - self.at).Magnitude / (self.size * 9)) }
	self:Do("laugh", 9)
end

function Head:At(): (Vector3, number)
	return self.at or V(0, -500, 0), TALL * self.size
end

local function legs(self: any, base: CFrame, s: number, run: number, spread: number)
	for side = 1, 2 do
		local sign = if side == 1 then -1 else 1
		local phase = self.stride + (if side == 1 then 0 else math.pi)
		self.feet[side]:At(
			base
				* CF(
					sign * 0.5 * s,
					(0.42 + max(0, sin(phase)) * 0.7 * run) * s,
					(cos(phase) * 0.7 * run + spread) * s
				)
				* A(rad(-spread * 50), 0, 0),
			s
		)
	end
end

function Head:Step(dt: number): boolean
	if self.gone then
		return false
	elseif not self.at then
		return true
	end
	self.time += dt
	self.left -= dt
	local t = self.time
	self.size += (self.wide - self.size) * (1 - exp(-dt * 8))
	local s = self.size
	local rolls = self.rolls
	local spin, curl, up = 0, 0, 0
	local go = 0
	if rolls then
		-- First he bends, then he sits down, then the hill takes him.
		rolls.t += dt
		local share = max(0, rolls.t - 0.45) / ROLL
		if share >= 1 then
			self.gone = true
			return false
		end
		curl = min(rolls.t / 0.45, 1)
		local way = share * share * (1.6 - 0.6 * share)
		local spot = rolls.from:Lerp(rolls.to, way)
		self.at = V(spot.X, self.ground(spot.X, spot.Z), spot.Z)
		local d = rolls.to - rolls.from
		self.yaw = math.atan2(d.X, d.Z)
		spin = way * rolls.turns * TAU
		up = abs(sin(way * rolls.turns * TAU * 0.5)) * 1.4 * (1 - way) * s
	else
		self.since += dt
		-- For a moment he goes on by himself: five pictures a second would look like stairs.
		local aim = self.goal + self.speed * min(self.since, 0.3)
		local step = (aim - self.at) * (1 - exp(-dt * 9))
		self.at += step
		go = min(V(step.X, 0, step.Z).Magnitude / max(dt, 0.001), 30)
		if go > 0.8 then
			local yaw = math.atan2(step.X, step.Z)
			self.yaw += ((yaw - self.yaw + math.pi) % TAU - math.pi) * (1 - exp(-dt * 8))
		end
	end
	local act = if self.left > 0 then self.act else nil
	local state = self.state
	if not act and state then
		act = if state.sucks then "suck" elseif state.held then "stare" elseif state.out then "cheer" else nil
	end
	local run = min(go / (8 * s ^ 0.5), 1.3)
	self.stride += dt * (3 + go / s ^ 0.6 * 0.7) * (if go > 0.4 then 1 else 0)

	-- How he stands: { lean, head, arms down to up, spread, hop }
	local lean, nod, arm, wide, hop, seat, shake = run * 12, 0, -12, 14, 0, 0, 0
	if act == "laugh" then
		lean, nod, arm, wide, shake = -16, -26, -52, -18, 1
		hop = abs(sin(t * 13)) * 0.22
	elseif act == "suck" then
		lean, nod, arm, wide = 18, 8, -78, -6
	elseif act == "polish" then
		lean, nod, arm, wide = 12, 6, -80 + sin(t * 14) * 26, 8
	elseif act == "stare" then
		lean, nod, arm, wide = -6, -14, 14, 34
	elseif act == "cheer" then
		lean, nod, arm, wide = -6, -10, -158, 22
		hop = abs(sin(t * 9)) * 0.45
	elseif act == "sulk" then
		lean, nod, arm = 9, 26, -4
	end
	lean += (84 - lean) * curl
	seat = curl * 0.7
	local breath = sin(t * 2.3) * 0.015
	local fat = (self.full > 0 and 0 or 0) + breath + (if act == "laugh" then sin(t * 26) * 0.03 else 0)
	local form = V(1 - fat, 1 + fat, 1 - fat)

	local base = CF(self.at + V(0, up, 0)) * A(0, self.yaw, 0)
	if rolls and spin > 0 then
		-- All of him around his middle.
		base = base * CF(0, 2.2 * s, 0) * A(spin, 0, 0) * CF(0, -2.2 * s, 0)
	end
	local hips = base
		* CF(0, (HIPS * (1 - seat * 0.6) + hop + abs(sin(self.stride)) * 0.25 * run) * s, 0)
		* A(rad(lean * 0.6), 0, rad(sin(self.stride) * 9 * run + shake * sin(t * 26) * 3))
	self.body:At(hips, s, form)
	local neck = hips
		* CF(0, NECK * s, 0)
		* A(rad(nod + lean * 0.2 + shake * sin(t * 26) * 5), shake * sin(t * 6) * 0.2, 0)
	self.head:At(neck, s)
	-- His hat has a life of its own.
	self.lift += ((if act == "laugh" then 0.5 else 0) - self.lift) * (1 - exp(-dt * 10))
	if self.hat then
		self.hat:At(
			neck
				* CF(0, (TOP + self.lift * abs(sin(t * 13))) * s, 0)
				* A(0, if self.kind == "vroom" then t * (4 + go) else 0, rad(sin(t * 3.1) * 5)),
			s * 1.25
		)
	end
	for side = 1, 2 do
		local sign = if side == 1 then -1 else 1
		local swing = if act == nil
			then sin(self.stride + (if side == 1 then 0 else math.pi)) * 46 * min(1, run)
			else 0
		local raise = if side == 2 and self.extra and self.trick == "umbrella" then -120 else arm
		self.arms[side]:At(
			hips * CF(sign * 0.72 * s, 1.45 * s, 0) * A(rad(raise + swing), 0, rad(sign * wide)),
			s
		)
	end
	legs(self, base, s, run, curl * 0.9)
	local back = hips * CF(0, 0.7 * s, -0.95 * s)
	self.vac:At(back, s)
	-- The nozzle sniffs from side to side; when it pulls, it shakes.
	local sniff = if act == "suck" then sin(t * 40) * 3 else sin(t * 2.2) * 18
	self.hose:At(
		hips * CF(0.75 * s, 1.0 * s, 0.35 * s) * A(rad(if act == "suck" then 6 else 26), rad(sniff), 0),
		s,
		if act == "suck" then V(1 + 0.12 * sin(t * 34), 1 + 0.12 * sin(t * 34), 1) else nil
	)
	if self.full > 0 then
		self.sack = self.sack or self.thing("folk/sack")
		local large = s * (0.42 + 0.05 * min(self.full, 8))
		self.sack:At(back * CF(0, 1.1 * s, -0.7 * s) * A(rad(-18), 0, rad(sin(t * 9) * 5)), large)
	elseif self.sack then
		self.sack:Destroy()
		self.sack = nil
	end
	local extra = self.extra
	if extra then
		if self.trick == "umbrella" then
			extra:At(hips * CF(1.0 * s, 1.9 * s, 0.6 * s) * A(rad(8), t * 0.6, 0), s)
		elseif self.trick == "sheet" then
			extra:At(base, s * 1.15)
		elseif self.trick == "parcel" then
			extra:At(hips * CF(0, 1.1 * s, 1.5 * s), s)
		else
			extra:At(hips * CF(-1.1 * s, 0.9 * s, 0.5 * s) * A(0, 0, rad(70)), s * 0.8)
		end
	end
	return true
end

function Head:Destroy()
	for _, name in { "body", "head", "hat", "vac", "hose", "sack", "extra" } do
		if self[name] then
			self[name]:Destroy()
			self[name] = nil
		end
	end
	for side = 1, 2 do
		self.arms[side]:Destroy()
		self.feet[side]:Destroy()
	end
	self.gone = true
end

return Head
