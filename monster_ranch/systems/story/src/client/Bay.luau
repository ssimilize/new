--[[
	Bay: Whale Bay as one meets it (server/Jelly, lands/jelly.md 6). There is a sea in a bathtub, so small that it fits on a back; a whale
	lies on dry sugar and sighs; and a bath duck as tall as a hill sits in the strait and is very pleased. The cherry rolls into the hole
	and is spat out again; three cushions laugh up at whoever comes, and throw her onto the hat. When the sea is back, it unfolds, the
	whale jumps out of it once, and from then on she swims round the bay with her mouth open, her calves behind her. What stays for ever:
	one rides through her (client/Whale), the bay throws one up like the lagoon (jelly/Place.bay), foam goes round its rim, and the
	bathtub is a boat on it, with the smallest calf at the tap.

		local bay = Bay.new(ctx, parent, Story, spark)
		bay:Sea({ what, n })                 event Sea
		bay:Step(dt, feet)                   feet = where she stands
		bay:Destroy()

	Only this player sees it: the land itself keeps its water, the bed lies over it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lands = require(ReplicatedStorage.Content.Lands)
local Belly = require(ReplicatedStorage.Systems.Story.Belly) :: any
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Hops = require(ReplicatedStorage.Systems.Story.Hops)
local Sand = require(ReplicatedStorage.Systems.Story.Sand)
local Bits = require(script.Parent.Bits)
local Gust = require(script.Parent.Gust)
local Hands = require(script.Parent.Hands)
local Whale = require(script.Parent.Whale)

local C = Config.JELLY
local V, A = Vector3.new, CFrame.Angles
local LAND, SEEN = "jelly", 1000
local SEA = Color3.fromRGB(47, 221, 224)
local DUCKS = { 0.1, 0.32, 0.95, 2.4 } -- how large each thing is, by its size
local CHERRIES = { 0.4, 1, 2.5, 5.4 }
local WATERS = { 0, 0.6, 2.6, 7 } -- of the disc that a tub becomes; 7 = the whole bay
local BACK = 0.045 -- how large the tub is on her back: of a body so many studs tall
local FOAMS = 18 -- heaps of foam round the whole bay
local RISES, LEAPS = 5.2, 1.4 -- seconds in which the sea comes back, and when the whale jumps
local SPIT = 5.5 -- every so many seconds the small cherry tries the hole

local Bay = {}
Bay.__index = Bay

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Bay.new(ctx: any, parent: Instance, Story: any, spark: any): any
	return setmetatable({
		ctx = ctx,
		parent = parent,
		Story = Story,
		spark = spark,
		land = Lands.ById[LAND],
		hands = Hands.new(ctx),
		things = Bits.things(ctx.World.Kit, parent),
		hops = Hops.new(),
		whale = Whale.new(ctx, parent, V(C.BAY.x, 0, C.BAY.z)),
		sizes = {},
		time = 0,
		next = 0,
	}, Bay)
end

local function at(place: any, up: number): Vector3
	return V(place.x, up, place.z)
end

function Bay:_sound(name: string, where: Vector3?, pitch: number?)
	self.ctx.Stage.Sound:Play(name, { at = where, pitch = pitch })
end

-- Small drops in a ring instead of one splash as large as a house: nothing of it ever fills the screen.
function Bay:_spray(middle: Vector3, wide: number, count: number, name: string?)
	for i = 1, count do
		local a = i / count * 2 * math.pi + self.time
		self.ctx.Stage.Fx:Burst(
			name or "splash",
			middle + V(math.cos(a) * wide, 0, math.sin(a) * wide),
			{ size = 4, colour = SEA }
		)
	end
end

-- ─── What the server says ────────────────────────────────────────────────────────────

function Bay:Sea(what: any)
	local Fx = self.ctx.Stage.Fx
	local here = self.at or at(C.TUB, 16)
	if what.what == "held" then
		self.held, self.tilt = true, 0
		self:_sound("bubble", here, 1.2)
		self:_sound("splash", here, 1.6)
	elseif what.what == "slop" then
		self.slops, self.wave = what.n, 1
		self.fish = { from = here + V(0, 6, 0), t = 0 }
		Fx:Burst("splash", here + V(0, 3, 0), { size = 3, colour = SEA })
		self:_sound("splash", here)
		self:_sound("surprised", here, 1.7)
	elseif what.what == "spilt" then
		self.held, self.slops = false, nil
		self:_spray(here, 6, 4)
		self:_sound("splat", here, 0.8)
		self:_sound("deflate", here)
	elseif what.what == "down" then
		self.held, self.slops = false, nil
		self:_sound("thud", at(C.HOLE, 4))
		self:_sound("bubble", at(C.HOLE, 4))
	elseif what.what == "drain" then
		self.drain = 0
		self:_sound("gulp", at(C.HOLE, 2), 0.4)
	end
end

-- ─── Mother, and three calves ────────────────────────────────────────────────────────

-- All of her at this place; flap = the fins, stroke 0..1 = her tail strikes down; lid 0..1 = it is up, and her back door open.
function Bay:_whale(where: CFrame, breath: number, flap: number, stroke: number, lid: number?)
	local form = V(1 + breath, 1 - breath, 1)
	local things = self.things
	things:Put("whale", "jelly/whale"):At(where, 1, form)
	things
		:Put("whale_lid", "jelly/whale_lid")
		:At(
			where * CFrame.new(0, 36, -96) * A(-0.26 * stroke * (1 - (lid or 0)) + 1.45 * (lid or 0), 0, 0),
			1
		)
	things:Put("whale_finL", "jelly/whale_fin"):At(where * CFrame.new(62, -22, 18) * A(0, 0, flap), 1)
	things
		:Put("whale_finR", "jelly/whale_fin")
		:At(where * CFrame.new(-62, -22, 18) * A(0, math.pi, 0) * A(0, 0, flap), 1)
	local beat = 1 + 0.1 * math.max(0, math.sin(self.time * 4)) ^ 6
	things:Put("whale_heart", "jelly/whale_heart"):At(where * CFrame.new(0, 42, -28), beat)
end

function Bay:_lies(): CFrame
	-- On her side, belly in the sugar, her mouth towards the tub.
	return CFrame.new(at(C.WHALE, C.BAY.up + 50)) * A(0, math.rad(-105), 0) * A(0, 0, math.rad(12))
end

function Bay:_family(dt: number, step: number, eye: Vector3)
	local rise = self.rise
	if step == 0 then
		local sigh = self.time % 7 / 7 -- in for a long time, out with a puff
		local breath = if sigh < 0.75
			then -0.03 * smooth(sigh / 0.75)
			else -0.03 + 0.05 * smooth((sigh - 0.75) / 0.08)
		self:_whale(
			self:_lies(),
			breath * (if sigh > 0.9 then 1 - smooth((sigh - 0.9) / 0.1) else 1),
			-0.35,
			0
		)
		if sigh > 0.75 and (self.sighed or 0) < 0.75 then
			local nose = (self:_lies() * CFrame.new(0, 0, 104)).Position
			self:_sound("yawn", nose, 0.45)
			self:_spray(nose - V(0, 20, 0), 14, 3, "dust")
		end
		self.sighed = sigh
	else
		local where, stroke, lid = nil, 0.5 + 0.5 * math.sin(self.time * 1.4), 0
		self.round = Belly.round(self.ctx:Now())
		if not (rise and rise < RISES) then
			where, lid = self.whale:Step(dt, eye)
		else
			where = Belly.at(self.ctx:Now(), at(C.BAY, 0))
			-- One jump, out of the water that has just come.
			local k = smooth((rise - LEAPS) / (RISES - LEAPS))
			where = self:_lies():Lerp(where, k) + V(0, 95 * math.sin(k * math.pi), 0)
			where *= A(-0.5 * math.sin(k * 2 * math.pi), 0, 0)
			stroke = 0.5 + 0.5 * math.sin(self.time * 6)
		end
		self:_whale(where, 0, 0.3 * math.sin(self.time * 1.4), stroke, lid)
	end
	for i = 1, 3 do
		local scale = 0.26 + 0.05 * i
		local where
		if step == 0 then
			-- They sit beside her head and look over to the tub.
			local a = 2.5 + i * 0.36
			local spot =
				V(C.WHALE.x + math.cos(a) * (118 - 9 * i), C.BAY.up + 4 * scale, C.WHALE.z - 34 - 16 * i)
			local to = at(C.TUB, spot.Y)
			where = CFrame.lookAt(spot, to) * A(0, math.pi, 0) * A(0, 0, 0.12 * math.sin(self.time * 1.1 + i))
		else
			local a = (self.round or 0) - 0.9 - 0.42 * i
			local hop = math.max(0, math.sin(self.time * 1.3 + i * 1.9))
			local r = C.BAY.r - 38 - 7 * (i % 2)
			where = CFrame.new(C.BAY.x + math.cos(a) * r, 1 + hop ^ 3 * 9, C.BAY.z + math.sin(a) * r)
				* A(0, -a, 0)
				* A(-0.7 * math.cos(self.time * 1.3 + i * 1.9), 0, 0)
			if rise and rise < LEAPS + 0.4 * i then
				where = nil
			end
		end
		if where then
			self.things:Put("calf" .. i, "jelly/calf"):At(where, scale)
		else
			self.things:Drop("calf" .. i)
		end
	end
end

-- ─── The bed, the hole, the sea ──────────────────────────────────────────────────────

-- Foam round a water: heaps of one size, so many as there is room for; they bob, and wander with it.
function Bay:_foam(middle: Vector3, radius: number, turn: number)
	local count = math.clamp(math.floor(radius * 0.4), 0, FOAMS)
	for i = 1, FOAMS do
		local name = "foam" .. i
		if i > count then
			self.things:Drop(name)
			continue
		end
		local a = (i / count) * 2 * math.pi + turn
		local far = radius * (1 + 0.025 * math.sin(i * 2.4))
		local size = (0.75 + 0.35 * math.sin(i * 1.7)) * math.clamp(radius / 40, 0.45, 1.5)
		local up = 0.35 * math.sin(self.time * 1.6 + i * 1.3) * size
		self.things
			:Put(name, "jelly/foam_puff")
			:At(CFrame.new(middle + V(math.cos(a) * far, up, math.sin(a) * far)) * A(0, i * 1.9, 0), size)
	end
end

function Bay:_water(name: string, middle: Vector3, scale: number, turn: number)
	if scale < 0.05 then
		self.things:Drop(name)
		self:_foam(middle, 0, 0)
		return
	end
	self.things:Put(name, "jelly/bay_water"):At(CFrame.new(middle) * A(0, turn, 0), scale, V(1, 1 / scale, 1))
	self:_foam(middle, 20 * scale, turn * 0.4)
end

function Bay:_bed(dt: number, step: number, tub: number)
	local hole = at(C.HOLE, C.BAY.up)
	if step > 0 and self.stepped == 0 then
		self.rise = 0
		self:_sound("evolve", hole, 0.6)
		self:_sound("splash", hole, 0.5)
		self.ctx.Stage.Camera:Shake(0.5, hole)
	end
	local rise = self.rise
	if rise and rise < RISES then
		local was = rise
		rise += dt
		self.rise = rise
		-- It spreads from the hole over the whole bay; then the bed goes down in it.
		local k = smooth(rise / LEAPS)
		local middle = at(C.HOLE, 0):Lerp(at(C.BAY, 0), k) + V(0, C.BAY.up + 0.8 + 3 * k, 0)
		local down = smooth((rise - LEAPS) / 1.6)
		if down < 1 then
			self.things:Put("bed", "jelly/bay_bed"):At(CFrame.new(at(C.BAY, C.BAY.up - 9 * down)), 1)
			self:_water("sea", middle - V(0, 5.4 * down, 0), 0.4 + 6.6 * k, rise * 0.5)
			self.things:Put("finds", "jelly/bay_finds"):At(CFrame.new(at(C.BAY, C.BAY.up - 24 * down)), 1)
		end
		if was < LEAPS and rise >= LEAPS then
			self:_sound("whoosh", at(C.WHALE, 40), 0.5)
			self:_sound("cheer", at(C.WHALE, 40), 0.5)
			self:_spray(at(C.WHALE, 6), 70, 8)
		elseif was < RISES - 0.5 and rise >= RISES - 0.5 then
			local Stage = self.ctx.Stage
			self:_spray(at(C.BAY, 4), 90, 10)
			Stage.Fx:Burst("evolve", at(C.BAY, 60), { size = 8 })
			Stage.Camera:Shake(0.6, at(C.BAY, 0))
			self:_sound("splash", at(C.BAY, 0), 0.4)
			Stage.Sound:Play("fanfare", {})
			self.gust = Gust.new(self.ctx, at(C.BAY, 0), LAND)
			self.spark:Glow()
		end
		return
	elseif step > 0 then
		for _, name in { "bed", "finds", "hole", "sea" } do
			self.things:Drop(name)
		end
		self:_foam(at(C.BAY, 0.2), C.BAY.r - 1, self.time * 0.02) -- the edge of a sea that is alive
		return
	end

	self.things:Put("bed", "jelly/bay_bed"):At(CFrame.new(at(C.BAY, C.BAY.up)), 1)
	self.things:Put("finds", "jelly/bay_finds"):At(CFrame.new(at(C.BAY, C.BAY.up)), 1)
	self.things:Put("hole", "jelly/bay_hole"):At(CFrame.new(hole + V(0, 0.15, 0)), 1)
	-- The sea that was poured out: a puddle, a pool; or, with an open hole, round and round, and gone.
	local want = WATERS[tub + 1]
	if self.drain then
		self.drain += dt
		local k = self.drain / C.DRAINS
		want = 7 * (1 - smooth(k))
		if k >= 1 then
			self.drain = nil
			self:_sound("burp", hole, 0.5)
			self.ctx.Stage.Fx:Burst("bubbles", hole, { size = 4, colour = SEA })
		end
		self.wet = want
	end
	self.wet = (self.wet or want) + (want - (self.wet or want)) * math.min(1, dt * 6)
	local spin = if self.drain then self.drain * self.drain * 3 else self.time * 0.1
	local middle = at(C.HOLE, 0):Lerp(at(C.BAY, 0), smooth((self.wet - 2.6) / 4.4))
	self:_water("sea", middle + V(0, C.BAY.up + 0.8, 0), self.wet, spin)
end

-- ─── The cherry ──────────────────────────────────────────────────────────────────────

function Bay:_plug(size: number, step: number, done: any)
	local hole = at(C.HOLE, C.BAY.up)
	if step > 0 then
		self.things:Drop("plug")
		return
	end
	local scale = self:_grown("plug", CHERRIES[size + 1])
	local radius = 4 * scale
	local where: CFrame
	if size == 0 then
		-- It lies beside the hole; from time to time it rolls in, and out it comes again.
		local rests = hole + V(17, radius, 5)
		local k = self.time % SPIT
		if k < 3.4 then
			where = CFrame.new(rests)
		elseif k < 4 then
			local u = (k - 3.4) / 0.6
			where = CFrame.new(rests:Lerp(hole + V(0, radius, 0), u)) * A(0, 0, u * 9)
		elseif k < 4.5 then
			where = CFrame.new(hole - V(0, 6 + (k - 4) * 20, 0))
		else
			local u = k - 4.5
			where = CFrame.new(hole:Lerp(rests, u) + V(0, 90 * u * (1 - u), 0)) * A(u * 9, 0, u * 4)
			if (self.spat or 0) < 4.5 then
				self:_sound("pop", hole, 0.7)
				self.ctx.Stage.Fx:Burst("bubbles", hole, { size = 4, colour = SEA })
			end
		end
		self.spat = k
	elseif size == 1 then
		-- Too small: it rattles in there, and leaks.
		local shake = math.sin(self.time * 31) * 0.8
		where = CFrame.new(hole + V(shake, radius * 0.4, math.cos(self.time * 27) * 0.8))
			* A(0, 0, shake * 0.2)
	elseif size == 2 then
		where = CFrame.new(hole + V(0, radius * 0.42, 0))
	else
		-- Too large: a hat for a hole.
		where = CFrame.new(hole + V(0, radius * 0.96, 0))
			* A(0.05 * math.sin(self.time * 1.7), 0, 0.05 * math.sin(self.time * 1.3))
	end
	if self.sizes.plugged ~= size then
		if self.sizes.plugged and size > 0 then
			self:_sound(if size == 2 then "clunk" else "bump", hole, if size == 1 then 1.5 else 0.8)
			if size == 2 and done.plug then
				self.ctx.Stage.Fx:Burst("stars", hole + V(0, 8, 0), { size = 7 })
				self:_sound("light", hole)
			end
		end
		self.sizes.plugged = size
	end
	self.things:Put("plug", "jelly/cherry"):At(where, scale)
	if not self.fingerPlug then
		self.fingerPlug = Bits.finger(self.parent, "s_plug", 0)
	end
	self.fingerPlug.Size = Vector3.one * math.max(6, radius * 2)
	self.fingerPlug.CFrame = where
end

-- Every size is reached in a moment, a little too far, and back.
function Bay:_grown(name: string, want: number): number
	local row = self.sizes[name]
	if not row then
		row = { now = want, speed = 0 }
		self.sizes[name] = row
	end
	local dt = math.min(self.dt, 1 / 30)
	row.speed += ((want - row.now) * 180 - row.speed * 17) * dt
	row.now += row.speed * dt
	return math.max(0.02, row.now)
end

-- ─── The duck, and the way up to her ─────────────────────────────────────────────────

function Bay:_duck(size: number, step: number, done: any)
	local things = self.things
	local scale = self:_grown("duck", DUCKS[size + 1])
	if step > 0 then
		-- Where she belongs: in the belly of the puffer.
		local belly = CFrame.new(self.land.x - 345, 30 + 2 * math.sin(self.time), self.land.z + 335)
		things:Put("duck", "jelly/duck"):At(belly * A(0, self.time * 0.2, 0), 1.2)
		if self.fingerDuck then
			self.fingerDuck:Destroy()
			self.fingerDuck = nil
		end
		return
	end
	local where = CFrame.new(C.DUCK.x, scale * (3 + 0.25 * math.sin(self.time * 1.1)), C.DUCK.z)
		* A(0, math.pi + 0.05 * math.sin(self.time * 0.6), 0)
		* A(0, 0, 0.03 * math.sin(self.time * 0.9))
	things:Put("duck", "jelly/duck"):At(where, scale)
	if done.hat and not self.fingerDuck then
		self.fingerDuck = Bits.finger(self.parent, "s_duck", 3)
	end
	if self.fingerDuck then
		self.fingerDuck.Size = V(24, 32, 30) * math.max(0.3, scale)
		self.fingerDuck.CFrame = where * CFrame.new(0, 9 * scale, 0)
	end
	local ready = size == 3 and not done.hat
	for n, row in C.CUSHIONS do
		local press = math.max(0, 1 - (self.time - (self.pressed and self.pressed[n] or -9)) / 0.5)
		local squash = press * math.cos(press * 9) * 0.45
		local bob = 0.5 * math.sin(self.time * 1.5 + n)
		things:Put("cushion" .. n, "jelly/wall"):At(
			CFrame.new(row.x, bob - 1.4 - 2 * press, row.z) * A(math.rad(-90), 0, math.pi),
			row.r / 3,
			V(1 + squash * 0.4, 1 + squash * 0.4, 1 - squash)
		)
	end
	-- The tip of the hat glimmers until somebody has been there.
	if ready and self.next <= 0 then
		self.next = 1.4
		self.ctx.Stage.Fx:Wave(Hops.at(4) + V(0, 1, 0), { size = 14 })
		self.ctx.Stage.Fx:Burst("sparkle", Hops.at(4) + V(0, 4, 0), { size = 5 })
		self.ctx.Stage.Fx:Wave(Hops.at(1) + V(0, 1, 0), { size = 8 })
	end
	self.hands:Offer("hat", ready, function()
		return {
			icon = "paw",
			x = C.HAT.x,
			z = C.HAT.z,
			up = C.HAT.up,
			reach = C.HAT.r - 4,
			order = 5,
			fn = function()
				self:_hat()
			end,
		}
	end)
end

function Bay:_hat()
	self.hands:Do("hat", nil, function(ok)
		if ok then
			local hat = Hops.at(4)
			self:_sound("honk", hat, 0.5)
			self.ctx.Stage.Fx:Burst("stars", hat, { size = 9 })
		end
	end)
end

function Bay:_throws(dt: number, size: number, done: any)
	local Mount = self.ctx:Get("Mount")
	local seen = Mount and Mount:Seen(self.ctx.Player.UserId)
	if not seen or size ~= 3 or self.size > 2 or self.held or Mount:Busy() then
		if self.hops.n then
			self.hops = Hops.new()
		end
		return
	end
	local what, n, push = self.hops:Step(dt, seen.at, seen.velocity.X, seen.velocity.Z)
	if push then
		Mount:Fling(push.up, push.x, push.z)
	end
	if what == "throw" and n then
		self.pressed = self.pressed or {}
		self.pressed[n] = self.time
		self:_sound("bounce", seen.at, 0.8 + 0.2 * n)
		self:_sound("giggle", seen.at, 0.7 + 0.1 * n)
		self.ctx.Stage.Fx:Burst("splash", Hops.at(n), { size = 3, colour = SEA })
	elseif what == "hat" then
		self:_sound("squeak", seen.at, 0.5)
		if not done.hat then
			self:_hat()
		end
	end
end

-- ─── The sea on her back ─────────────────────────────────────────────────────────────

function Bay:_tub(dt: number, step: number, done: any, tub: number)
	local things = self.things
	local where: CFrame?
	local Mount = self.ctx:Get("Mount")
	local seen = if self.held and Mount then Mount:Seen(self.ctx.Player.UserId) else nil
	local scale = 1
	if step > 0 then
		-- A boat now, in the quiet corner of the bay where the thief has walked.
		local bob = math.sin(self.time * 1.2)
		where = CFrame.new(C.BAY.x - 100, -3 + 0.6 * bob, C.BAY.z - 62)
			* A(0.05 * bob, 0.9 + 0.3 * math.sin(self.time * 0.13), 0.06 * math.sin(self.time * 0.9))
	elseif tub > 0 or self.drain then
		where = nil
	elseif done.tub then
		where = CFrame.new(at(C.HOLE, C.BAY.up) + V(-26, 0, 4)) * A(0, 0.6, 0)
	elseif self.held and seen then
		-- It leans against every change of speed; what slops out has a reason one can see.
		local speed = seen.velocity
		local push = (speed - (self.speed or speed)) / math.max(dt, 1 / 120)
		self.speed = speed
		self.lean = (self.lean or Vector3.zero):Lerp(push * 0.006, math.min(1, dt * 5))
		local fast = math.clamp(seen.speed / C.SPILL, 0, 1.4)
		local wobble = 0.03 + 0.16 * fast * fast
		local lean = self.lean + V(math.sin(self.time * 7), 0, math.cos(self.time * 5.3)) * wobble
		scale = math.clamp(seen.tall * BACK, 0.1, 1.3)
		where = CFrame.new(seen.at + V(0, seen.tall * 0.92, 0))
			* A(math.clamp(lean.Z, -0.5, 0.5), 0, math.clamp(-lean.X, -0.5, 0.5))
		self.drip = (self.drip or 0) - dt
		if self.drip <= 0 and seen.speed > 6 then
			self.drip = 0.5 - 0.35 * math.min(1, fast)
			self.ctx.Stage.Fx:Burst(
				"splash",
				seen.at + V(0, seen.tall, 0),
				{ size = 0.4 + 2 * fast, colour = SEA }
			)
			if fast > 0.75 then
				self:_sound("splash", seen.at, 1.5)
			end
		end
	else
		where = CFrame.new(at(C.TUB, self.bank)) * A(0, 0.9 + 0.08 * math.sin(self.time * 2), 0)
	end
	if where then
		scale = self:_grown("tub", scale)
		things:Put("tub", "jelly/sea_tub"):At(where, scale)
		-- The smallest one swims in it, and looks over the rim at who comes.
		local bob = 0.5 * math.sin(self.time * 2.3)
		things:Put("tub_calf", "jelly/calf"):At(
			where
				* CFrame.new(-2.5 * scale, (10.8 + bob) * scale, 0)
				* A(-0.3, 0.9 * math.sin(self.time * 0.6), 0),
			0.13 * scale
		)
	else
		things:Drop("tub")
		things:Drop("tub_calf")
	end

	-- What slopped out hops back by itself.
	if self.fish then
		self.fish.t += dt
		local u = self.fish.t / 1.1
		if u >= 1 or not seen then
			things:Drop("fish")
			self.fish = nil
		else
			local to = seen.at + V(0, seen.tall, 0)
			local side = self.fish.from + V(9, -5, 0)
			local spot = side:Lerp(to, smooth(u)) + V(0, 26 * u * (1 - u), 0)
			things:Put("fish", "jelly/fish"):At(CFrame.new(spot) * A(0, u * 12, u * 5), 0.09)
		end
	end

	self.hands:Offer("tub", step == 0 and not self.held and not done.tub, function()
		return {
			icon = "hand",
			x = C.TUB.x,
			z = C.TUB.z,
			up = 8,
			reach = C.TUB.r - 5,
			order = 5,
			fn = function()
				self.hands:Do("tub")
			end,
		}
	end)
	if self.held and self.next <= 0 then
		self.next = 1.4 -- there it wants to go
		self.ctx.Stage.Fx:Wave(at(C.HOLE, C.BAY.up + 1), { size = 18 })
	end
end

function Bay:_pours(step: number, done: any, tub: number, duck: number)
	self.hands:Offer("sea", step == 0 and done.tub and tub < 3 and duck < 3 and not self.drain, function()
		return {
			icon = "drop",
			x = C.HOLE.x,
			z = C.HOLE.z,
			up = 9,
			reach = C.HOLE.r - 6,
			order = 5,
			fn = function()
				self.hands:Do("pour")
			end,
		}
	end)
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Bay:Step(dt: number, feet: Vector3?)
	self.time += dt
	self.dt = dt
	local eye = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position or Vector3.zero
	local near = self.Story:Did("mama") and V(eye.X - self.land.x, 0, eye.Z - self.land.z).Magnitude < SEEN
	if not near then
		if self.near then
			self:_clear()
		end
		self.near = false
		return
	end
	self.near = true
	self.next -= dt
	local row = self.Story:Land(LAND)
	local step, done = row.step, row.done or {}
	local Big, Mount, Land = self.ctx:Get("Big"), self.ctx:Get("Mount"), self.ctx:Get("Land")
	local function size(key: string, natural: number): number
		return if Big then Big:Size(key, natural) else natural
	end
	self.size = if Mount then Mount:Size() else 0
	self.at = feet
	self.bank = self.bank or Land:Height(C.TUB.x, C.TUB.z)
	local duck, plug, tub = size("s_duck", 3), size("s_plug", 0), size("s_tub", 0)
	-- For her alone the bay is dry ground.
	if Mount and Mount.Floor and (step == 0) ~= (self.floor == true) then
		self.floor = step == 0
		Mount:Floor(
			"story_bay",
			if step == 0
				then function(x: number, z: number): number?
					local far = (x - C.BAY.x) ^ 2 + (z - C.BAY.z) ^ 2
					return if far < (C.BAY.r - 8) ^ 2
						then C.BAY.up + Sand.height(x - C.BAY.x, z - C.BAY.z)
						else nil
				end
				else nil
		)
	end
	self:_bed(dt, step, tub)
	self:_family(dt, step, eye)
	self:_plug(plug, step, done)
	self:_duck(duck, step, done)
	if step == 0 then
		self:_throws(dt, duck, done)
	else
		self.things:Only("cushion")
		self.hands:Offer("hat", false, function() end)
	end
	self:_tub(dt, step, done, tub)
	self:_pours(step, done, tub, duck)
	if self.gust and feet and not self.gust:Step(dt, feet) then
		self.gust = nil
	end
	self.stepped = step
end

function Bay:_clear()
	self.things:Clear()
	self.hands:Clear()
	for _, name in { "fingerPlug", "fingerDuck" } do
		if self[name] then
			self[name]:Destroy()
			self[name] = nil
		end
	end
	local Mount = self.ctx:Get("Mount")
	if self.floor and Mount and Mount.Floor then
		Mount:Floor("story_bay", nil)
	end
	table.clear(self.sizes)
	self.floor, self.held, self.slops, self.fish, self.drain, self.rise, self.wet, self.gust, self.stepped =
		nil, false, nil, nil, nil, nil, nil, nil, nil
	self.hops = Hops.new()
	self.whale:Clear()
end

function Bay:Destroy()
	self:_clear()
end

return Bay
