--[[
	Feel: what the world does when somebody of this size moves through it. Small things are flat under a paw and jump back up,
	lean away from whoever runs by, hop when something heavy comes down; there is dust, wind and noise. Only pictures: nothing
	here changes a size or a place that counts.

		local feel = Feel.new(ctx, solids)
		feel:Step(dt, me, speed)            every frame
		feel:Did(me, { name, ... })         what Motion said
		feel:Popped(me, from)               feel:PoppedOther(body, move, from)      feel:Landing(body, move, force)
		feel:Flung(me)                      feel:No(body, me)
		feel:Wave(x, y, z, size, force)     things around hop, one after the other as the wave reaches them
		feel:Through(thing) -> boolean      whether it can be seen through (its picture stands here)
		feel:See({ [thing] = true })        these are in front of the eye: seen through as long as they are said

	Whoever grows under a thing has it on her back afterwards. It rides along until she jumps, changes or a while is over, and then
	hops home: only a picture, the thing itself has never been away.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)
local Config = require(ReplicatedStorage.Systems.Mount.Config)

local V3 = Vector3.new
local abs, clamp, exp, max, min, sin, sqrt =
	math.abs, math.clamp, math.exp, math.max, math.min, math.sin, math.sqrt
local TAU = math.pi * 2

local MOST = 44 -- things in motion at once
local FALL = 110 -- studs a second, a second: small things fall like toys
local REACH = Config.STAMP
local PATTER = 2.3 -- studs between two steps of a kitten that one hears
local RIPPLE = 190 -- studs a second at which the wave runs

local Feel = {}
Feel.__index = Feel

function Feel.new(ctx: any, solids: any): any
	return setmetatable(
		{ ctx = ctx, solids = solids, toys = {}, glass = {}, count = 0, look = 0, trail = 0, lines = 0 },
		Feel
	)
end

-- ─── Things that hop, bend and are flat ──────────────────────────────────────────────

function Feel:_toy(thing: any): any
	local toy = self.toys[thing.id]
	if toy then
		return toy
	end
	if self.count >= MOST or not thing.tag or not thing.tag.key or (thing.young or 0) > os.clock() then
		return nil
	end
	local root = self.ctx:Get("Land"):Root(thing.tag.key)
	if not root or not root.Parent then
		return nil
	end
	toy = {
		thing = thing,
		root = root,
		life = self.ctx.World.Life:Add(root, { far = 900 }),
		y = 0,
		vy = 0,
		flat = 0, -- share it is pressed down
		flatV = 0,
		press = 0, -- how much it is held down now
		tx = 0, -- lean, and its speed
		tz = 0,
		vx = 0,
		vz = 0,
		px = 0, -- pushed to lean so far
		pz = 0,
		wait = 0,
		rest = 0,
	}
	toy.base = toy.life:Home()
	self.toys[thing.id] = toy
	self.count += 1
	return toy
end

-- The thing has got another size: its toy goes on from where the land has put it now.
function Feel:Same(id: string, thing: any)
	local toy = self.toys[id]
	if toy then
		toy.thing = thing
		toy.base = toy.base.Rotation + V3(thing.x, toy.base.Y, thing.z)
	end
end

-- A finger is on it: "hold" it perks up, "tap" it hops, "no" it shakes its head.
function Feel:Nod(thing: any, how: string, much: number?)
	local toy = self:_toy(thing)
	if not toy then
		return
	elseif how == "no" then
		toy.vx += 5.5
	elseif how == "hold" then
		toy.flatV -= 3.2
	elseif how == "soon" then
		toy.vx += 1.2 + 2.4 * (much or 0)
	elseif toy.y <= 0 then
		toy.flatV += 3.5
		toy.vy = 13 + 2 * sqrt(thing.tall)
	end
end

function Feel:_done(id: string, toy: any)
	self.toys[id] = nil
	self.count -= 1
	if toy.root.Parent and self.ctx:Get("Land"):Root(toy.thing.tag.key) == toy.root then
		toy.life:Stretch(Vector3.one)
		toy.life:Move(toy.base)
	end
	toy.life:Stop()
end

-- The thing she grew under sits on her back now.
function Feel:_lift(me: any, from: number)
	local before = Rules.SIZES[from + 1].studs
	local r = Config.FEEL[me.size + 1].wide * Rules.SIZES[me.size + 1].studs
	local best, near = nil, r * 0.9
	self.solids:Near(me.x, me.z, r, function(thing)
		local d = sqrt((thing.x - me.x) ^ 2 + (thing.z - me.z) ^ 2)
		if
			not thing.soft
			and thing.tall > before * 0.8
			and thing.tall < me.tall * Config.SOLID * 1.6
			and d < near
		then
			best, near = thing, d
		end
	end)
	local toy = best and self:_toy(best)
	if toy then
		self.load = { toy = toy, t = 0, up = 0 }
		toy.away = true
	end
end

function Feel:_unload(me: any)
	local load = self.load
	if load then
		self.load = nil
		local toy = load.toy
		toy.home = { from = load.at or toy.base.Position, t = 0 }
		self.ctx.Stage.Sound:Play("jump", { pitch = 1.4, volume = 0.5, at = V3(me.x, me.y + me.tall, me.z) })
	end
end

-- Its place on her, every frame after she has been posed.
function Feel:Carry(seat: CFrame?, dt: number)
	local load = self.load
	if load and seat then
		load.t += dt
		load.up = min(load.up + dt * 5, 1)
		local toy = load.toy
		local rest = seat.Position - seat.LookVector * toy.thing.wide * 0.6
		load.at = toy.base.Position:Lerp(rest, load.up) + V3(0, sin(load.up * math.pi) * toy.thing.tall, 0)
		toy.life:Move(
			CFrame.new(load.at)
				* CFrame.Angles(sin(load.t * 5) * 0.06, 0, sin(load.t * 7) * 0.09)
				* toy.base.Rotation
		)
	end
end

function Feel:_toys(dt: number)
	for id, toy in self.toys do
		if toy.away then
			local home = toy.home
			if not toy.root.Parent or self.solids:Get(id) == nil then
				self.load = if self.load and self.load.toy == toy then nil else self.load
				toy.away = nil
				self:_done(id, toy)
			elseif home then
				home.t = min(home.t + dt / 0.7, 1)
				local at = home.from:Lerp(toy.base.Position, home.t)
				local high = sin(home.t * math.pi) * (6 + (home.from - toy.base.Position).Magnitude * 0.25)
				toy.life:Move(
					CFrame.new(at + V3(0, high, 0)) * CFrame.Angles(home.t * TAU, 0, 0) * toy.base.Rotation
				)
				if home.t >= 1 then
					toy.away, toy.home = nil, nil
					toy.flatV = 6
				end
			end
			continue
		end
		if not toy.root.Parent or self.solids:Get(id) == nil then
			self:_done(id, toy)
			continue
		end
		if toy.wait > 0 then
			toy.wait -= dt
			if toy.wait <= 0 then
				toy.vy = toy.jump
				toy.flatV -= toy.jump * 0.05
				toy.vx += toy.jx
				toy.vz += toy.jz
			end
		end
		if toy.y > 0 or toy.vy > 0 then
			toy.vy -= FALL * dt
			toy.y += toy.vy * dt
			if toy.y <= 0 then
				toy.flatV += min(-toy.vy * 0.06, 5)
				toy.y = 0
				toy.vy = if toy.vy < -26 then -toy.vy * 0.32 else 0
			end
		end
		local pull = if toy.press > toy.flat then 900 else 260
		-- in small steps: these springs are stiff, on a slow phone they would tremble
		local parts = math.ceil(dt / 0.017)
		local bit = dt / parts
		for _ = 1, parts do
			toy.flatV += ((toy.press - toy.flat) * pull - toy.flatV * (if toy.press > 0 then 34 else 11)) * bit
			toy.flat = clamp(toy.flat + toy.flatV * bit, -0.45, 0.82)
			toy.vx += ((toy.px - toy.tx) * 170 - toy.vx * 8) * bit
			toy.vz += ((toy.pz - toy.tz) * 170 - toy.vz * 8) * bit
			toy.tx = clamp(toy.tx + toy.vx * bit, -1.1, 1.1)
			toy.tz = clamp(toy.tz + toy.vz * bit, -1.1, 1.1)
		end
		local moving = abs(toy.flatV)
			+ abs(toy.flat) * 6
			+ abs(toy.vx)
			+ abs(toy.vz)
			+ toy.y
			+ abs(toy.tx)
			+ abs(toy.tz)
		toy.rest = if moving < 0.06 and toy.wait <= 0 and toy.press == 0 then toy.rest + dt else 0
		if toy.rest > 0.15 then
			self:_done(id, toy)
			continue
		end
		local wide = 1 / sqrt(max(1 - toy.flat, 0.2))
		toy.life:Stretch(V3(min(wide, 1.7), 1 - toy.flat, min(wide, 1.7)))
		-- it leans in the world, whatever way it looks
		toy.life:Move(
			CFrame.new(toy.base.Position + V3(0, toy.y, 0))
				* CFrame.Angles(toy.tz, 0, -toy.tx)
				* toy.base.Rotation
		)
		toy.press, toy.px, toy.pz = 0, 0, 0
	end
end

-- Whoever walks here: what is small is flat under her, what is beside her leans away.
function Feel:_tread(
	x: number,
	y: number,
	z: number,
	tall: number,
	size: number,
	vx: number,
	vz: number,
	air: boolean
)
	local r = Config.FEEL[size + 1].wide * tall
	local reach = r + min(tall * 0.35, 9) + 1.5
	local speed = sqrt(vx * vx + vz * vz)
	self.solids:Near(x, z, reach, function(thing, far)
		local small = thing.soft or thing.tall <= tall * Config.SOLID
		local dx, dz = thing.x - x, thing.z - z
		local d = sqrt(dx * dx + dz * dz) + 1e-3
		if small and not air and d < r * 1.05 and y < thing.y + thing.tall then
			local toy = self:_toy(thing)
			if toy then
				toy.press = clamp(1 - (tall * 0.06) / max(thing.tall, 0.1), 0.35, 0.78)
			end
		elseif
			far < reach
			and thing.tall < tall * 1.6
			and speed > 4
			and (not air or y < thing.y + thing.tall)
		then
			local toy = self:_toy(thing)
			if toy then
				local lean = clamp((1 - max(far, 0) / reach) * speed / 60, 0, 1)
					* (if thing.tall < tall * 0.7 then 0.55 else 0.12)
				toy.px, toy.pz = dx / d * lean, dz / d * lean
			end
		end
	end)
end

function Feel:Wave(x: number, y: number, z: number, size: number, force: number)
	local reach = REACH[size + 1] * (0.5 + 0.5 * min(force, 1.2))
	local tall = Rules.SIZES[size + 1].studs
	self.solids:Near(x, z, reach, function(thing, far)
		if thing.tall > tall * 1.3 or abs(thing.y - y) > tall then
			return
		end
		local toy = self:_toy(thing)
		if not toy then
			return
		end
		local dx, dz = thing.x - x, thing.z - z
		local d = sqrt(dx * dx + dz * dz) + 1e-3
		local share = 1 - clamp(max(far, 0) / reach, 0, 1)
		local light = clamp(tall / max(thing.tall, 0.5) * 0.4, 0.15, 1)
		local jump = (12 + 14 * sqrt(tall)) * force * share * light
		if toy.y <= 0 then
			toy.wait = max(far, 0) / RIPPLE + 0.01
			toy.jump = min(jump, 95)
			local tip = min(jump * 0.05, 3.4)
			toy.jx, toy.jz = dx / d * tip, dz / d * tip
		end
	end)
end

-- ─── What happened ───────────────────────────────────────────────────────────────────

local function dressOf(self: any): (string?, string?)
	local rider = self.ctx.Store:Get("global.Mount.riders.u" .. self.ctx.Player.UserId)
	return rider and rider.stuff or nil, rider and rider.line or nil
end

function Feel:Popped(me: any, from: number)
	local stuff, line = dressOf(self)
	local feet = V3(me.x, me.y, me.z)
	self.ctx.Stage.Moment("size", feet, { body = me.size, was = from, stuff = stuff, line = line })
	self:_unload(me)
	if me.size > from then
		self:_lift(me, from)
	end
	if me.size > from and not me.air then
		self:Wave(me.x, me.y, me.z, me.size, 0.45)
	end
end

function Feel:PoppedOther(body: any, move: any, from: number)
	if move and body.critter then
		local at = V3(move.x, move.y, move.z)
		self.ctx.Stage.Sound:Play(
			"size",
			{ body = body.size, was = from, stuff = body.stuff, line = body.line, at = at }
		)
		self.ctx.Stage.Fx:Burst(if body.size > from then "impact" else "stars", at, { size = body.tall / 6 })
	end
end

function Feel:Landing(body: any, move: any, force: number)
	local at = V3(move.x, move.y, move.z)
	self.ctx.Stage.Sound:Play("drop", { body = body.size, stuff = body.stuff, force = force, at = at })
	self.ctx.Stage.Fx:Burst("land", at, { size = Rules.SIZES[body.size + 1].studs / 7 })
	self:Wave(move.x, move.y, move.z, body.size, force)
end

-- She hops out of the saddle of a monster of this size.
function Feel:Hops(me: any, size: number)
	local at = V3(me.x, me.y, me.z)
	self.ctx.Stage.Sound:Play("hop.off", { body = size, at = at })
	if size == 3 then -- from up there it is a leap
		self.ctx.Stage.Camera:Kick({ fov = 10 })
	end
end

-- On again: she leaps up, or it has caught her at a gallop.
function Feel:Mounts(at: Vector3, size: number, caught: boolean)
	self.ctx.Stage.Sound:Play(if caught then "hop.catch" else "hop.on", { body = size, at = at })
end

-- It was not here a moment ago, or it is not there any more.
function Feel:Puff(at: Vector3, tall: number)
	self.ctx.Stage.Fx:Burst("dust", at + V3(0, tall * 0.3, 0), { size = tall / 5 })
end

function Feel:Flung(me: any)
	local at = V3(me.x, me.y, me.z)
	self.ctx.Stage.Sound:Play("jump", { at = at })
	self.ctx.Stage.Fx:Burst("wave", at, { size = me.tall / 6 })
	self.ctx.Stage.Camera:Kick({ fov = 14 })
end

-- Film: the way back begins, or she is there.
function Feel:Rewound(me: any, begins: boolean)
	local at = V3(me.x, me.y + me.tall * 0.5, me.z)
	self.ctx.Stage.Sound:Play(
		if begins then "whoosh" else "jump",
		{ at = at, pitch = if begins then 0.6 else 1.3 }
	)
	self.ctx.Stage.Fx:Burst(if begins then "ring" else "stars", at, { size = me.tall / 6 })
	self.ctx.Stage.Camera:Kick({ fov = if begins then -10 else 8 })
end

function Feel:Kiss(at: Vector3, tall: number)
	self.ctx.Stage.Sound:Play("heart", { at = at })
	self.ctx.Stage.Fx:Burst("hearts", at, { size = max(tall, 3) / 6 })
end

function Feel:No(body: any, me: any)
	self.ctx.Stage.Sound:Play("size.no", { body = me and me.size or 0 })
	if body and body.critter then
		body.critter:Squash(0.16)
		body.critter:Do("shake", { seconds = 0.5 })
	end
	self.ctx.Stage.Camera:Kick({ roll = 2.5 })
end

function Feel:Did(me: any, what: any)
	local Stage = self.ctx.Stage
	local at = V3(me.x, me.y, me.z)
	local name = what[1]
	local critter = not me.foot and self.ctx:Get("Mount") and self.ctx:Get("Mount"):Body()
	if name == "jump" then
		self:_unload(me)
		Stage.Sound:Play("jump", { at = at, pitch = ({ 1.5, 1.05, 0.7, 0.45 })[me.size + 1] })
		if me.size > 0 then
			Stage.Fx:Burst("dust", at, { size = me.tall / 7 })
		end
		if critter then
			critter:Squash(-0.18)
		end
	elseif name == "land" then
		local force, slam = what[2], what[4]
		if force < 0.1 then
			return
		end
		local stuff = if me.foot then nil else (dressOf(self))
		if me.foot and what[5] > Config.FOOT.sails then -- she has sailed down from somewhere, and runs on
			Stage.Sound:Play("hop.down", { at = at })
			Stage.Fx:Burst("land", at, { size = 0.6 })
			return
		end
		if slam or force > 0.45 then
			Stage.Moment("drop", at, { body = me.size, stuff = stuff, force = min(force, 1) })
			self:Wave(me.x, me.y, me.z, me.size, min(force, 1.3))
		else
			Stage.Sound:Play("drop", { body = me.size, stuff = stuff, force = force, at = at })
			Stage.Fx:Burst("land", at, { size = me.tall / 8 * (0.5 + force) })
			if me.size > 0 then
				self:Wave(me.x, me.y, me.z, me.size, force * 0.6)
			end
		end
		if critter then
			critter:Squash(min(0.1 + force * 0.3, 0.42))
		end
	elseif name == "bounce" then
		local thing, force = what[2], what[3]
		Stage.Sound:Play("launch", { at = at, pitch = ({ 1.4, 1, 0.7, 0.5 })[me.size + 1] })
		Stage.Fx:Burst("wave", at, { size = me.tall / 6 })
		Stage.Camera:Kick({ fov = 8 })
		if critter then
			critter:Squash(0.3)
		end
		local toy = thing and self:_toy(thing) -- jelly bounces on bare ground too
		if toy then
			toy.flatV += 9 + 6 * force
		end
	elseif name == "bump" then
		local thing, speed = what[2], what[3]
		Stage.Sound:Play("bump", { at = at })
		Stage.Camera:Shake(min(speed / 200, 0.3))
		if critter then
			critter:Squash(-0.12)
		end
		local toy = thing.tag and self:_toy(thing)
		if toy then
			local dx, dz = thing.x - me.x, thing.z - me.z
			local d = sqrt(dx * dx + dz * dz) + 1e-3
			local hit = min(speed / 60, 1) * min(me.tall / thing.tall, 1.4)
			toy.vx += dx / d * 4 * hit
			toy.vz += dz / d * 4 * hit
		end
	elseif name == "looks" then -- she looks down, and only then she falls
		Stage.Sound:Play("nope", { at = at })
		if critter then
			critter:Squash(-0.3)
		end
	elseif name == "over" or name == "flat" or name == "glides" or name == "runs" then
		Stage.Sound:Play(
			if name == "flat" then "splat" else "whoosh",
			{ at = at, volume = 0.5, pitch = 1.3 - me.size * 0.2 }
		)
	elseif name == "skid" then
		Stage.Sound:Play(
			if me.size < 2 then "rustle" else "sweep",
			{ at = at, pitch = ({ 1.4, 0.9, 1, 0.7 })[me.size + 1] }
		)
		Stage.Fx:Burst("dust", at, { size = max(me.tall / 6, 0.5) })
		if critter then
			critter:Squash(0.14)
		end
	elseif name == "ice" then
		Stage.Sound:Play("clink", { at = at, pitch = ({ 1.3, 1, 0.7, 0.5 })[me.size + 1] })
	elseif name == "splash" then
		Stage.Fx:Burst("splash", V3(me.x, 0.2, me.z), { size = max(me.tall / 6, 0.6) })
		Stage.Sound:Play("splash", { at = at, pitch = ({ 1.4, 1, 0.75, 0.5 })[me.size + 1] })
	end
end

-- Somebody else has her now, and this system does not step: the wind on the screen ends here.
function Feel:Calm()
	self.lines = 0
	if self.told and self.told > 0 then
		self.told = 0
		self.ctx.Stage.Fx:Lines(0)
	end
end

function Feel:Step(dt: number, me: any, speed: number)
	self:_toys(dt)
	self:_glass(dt)
	if self.load and self.load.t > 25 then
		self:_unload(me)
	end
	self:_tread(me.x, me.y, me.z, me.tall, me.size, me.vx, me.vz, me.air)
	-- wind: a gallop, a rocket, a long fall
	local top = Rules.SIZES[me.size + 1].speed
	local wind = clamp((speed / top - 0.92) * 1.1 + (if me.size == 1 then 0.18 else 0), 0, 1)
		* (if speed > 24 then 1 else 0)
	wind = max(wind, clamp((-me.vy - 60) / 160, 0, 0.8))
	self.lines += (wind - self.lines) * (1 - exp(-dt * 5))
	local lines = if self.lines < 0.04 then 0 else math.floor(self.lines * 20 + 0.5) / 20
	if lines ~= self.told then
		self.told = lines
		self.ctx.Stage.Fx:Lines(lines)
	end
	-- The feet of a kitten are too small for the critters to be heard (Critters, World:Cue); hers are.
	if me.size == 0 and not me.air and me.swim < 0.3 and speed > 3 then
		self.way = (self.way or 0) + speed * dt
		if self.way > (if me.foot then PATTER * 2.2 else PATTER) then
			self.way = 0
			self.ctx.Stage.Sound:Play("step", {
				body = 0,
				stuff = if me.foot then nil else (dressOf(self)),
				volume = if me.foot then 0.5 else 0.3,
			})
			if speed > 26 then
				self.ctx.Stage.Fx:Burst("dust", V3(me.x, me.y, me.z), { size = 0.35 })
			end
		end
	end
	-- water at her legs
	if me.swim > 0.05 and speed > top * 0.3 then
		self.trail += dt
		if self.trail > 0.22 then
			self.trail = 0
			self.ctx.Stage.Fx:Burst("splash", V3(me.x, 0.2, me.z), { size = max(me.tall / 14, 0.35) })
		end
	end
end

-- ─── What stands in front of the eye ─────────────────────────────────────────────────

-- The picture of a thing: whoever put it there says so (Mount:Solid), or the land has it.
function Feel:Root(thing: any): any
	local tag = thing.tag
	if not tag then
		return nil
	elseif tag.root then
		return tag.root
	end
	local Land = self.ctx:Get("Land")
	return if tag.key then Land:Root(tag.key) elseif Land.RootOf then Land:RootOf(tag) else nil
end

function Feel:Through(thing: any): boolean
	local root = self:Root(thing)
	return root ~= nil and root.Parent ~= nil
end

function Feel:See(see: any)
	for thing in see do
		local glass = self.glass[thing.id]
		if not glass then
			glass = { at = 0 }
			self.glass[thing.id] = glass
		end
		glass.thing, glass.on = thing, true
	end
	for _, glass in self.glass do
		if glass.on and not see[glass.thing] then
			glass.on = false
		end
	end
end

local function clear(root: any, much: number)
	if root:IsA("BasePart") then
		root.LocalTransparencyModifier = much
	end
	for _, part in root:GetDescendants() do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = much
		end
	end
end

-- What stands or hangs on it (the shut eyes of a great sleeper) becomes glass with it, or a face would hang alone in the air.
function Feel:_worn(glass: any, root: any)
	local tag = glass.thing.tag
	local parts = tag and tag.parts
	if not parts then
		return
	end
	local Land, now = self.ctx:Get("Land"), {}
	for _, row in if root and Land.RootOf then parts else {} do
		local on = Land:RootOf(row)
		if on then
			now[row] = on
		end
	end
	for row, on in glass.worn or {} do
		if now[row] ~= on then
			clear(on, 0)
		end
	end
	glass.worn = now
end

function Feel:_glass(dt: number)
	for id, glass in self.glass do
		local root = self:Root(glass.thing)
		if glass.root and glass.root ~= root then -- it has gone back on the shelf: whoever gets it next wants to see it
			clear(glass.root, 0)
		end
		glass.root = root
		self:_worn(glass, root)
		local goal = if glass.on then 1 else 0
		local was = glass.at
		glass.at = clamp(was + (if glass.on then dt else -dt) / Config.SEE, 0, 1)
		glass.again = (glass.again or 0) - dt
		if root and (glass.at ~= was or glass.again <= 0) then
			glass.again = 0.4 -- near and far a thing has other parts
			clear(root, glass.at * Config.GLASS)
			for _, on in glass.worn or {} do
				clear(on, glass.at * Config.GLASS)
			end
		end
		if glass.at == goal and goal == 0 or not root then
			self.glass[id] = nil
		end
	end
end

return Feel
