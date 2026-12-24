--!native
--!optimize 2
--[[
	Deed: what her hands do while the rest of her rides, runs or stands (Packages/Wear/Deeds has the list). A second mover plays
	the deed; its arms, back and head are laid over those of the first one, and her palms go where the deed wants them.

		local deed = Deed.new(rope?)
		deed:Do(name, how?) -> boolean        how = { at = Vector3 | fn() -> Vector3, count = lights, want = 0..1, seconds?,
		                                      critter? = the one it is done to, face? = instead of the deed's own,
		                                      done = fn(name)? }
		deed:Stop(name?)                      only if it is this one
		deed.Now -> name | nil                deed.Free = { [-1] = left, [1] = right }: these hands are busy, Ride lets them go
		deed:Step(dt, place, k, ride?)        before More; ride = her Ride, for the fur under her
		deed:More(angles)                     before Figure.solve
		deed:Solve(out, about, dt)            after it, and after Ride's
		deed:Face(face) -> face               hers, when she has one
		deed:Hands(hands) -> hands            how far they are closed
		deed.Cradle -> CFrame | nil           where the kitten in her arms has its feet (Packages/Wear/Holds), in the world
		deed.Grip -> Vector3 | nil            the hand in which somebody else's rope ends (haul), in the world
]]

local Fur = require(script.Parent.Fur)
local Wear = require(game:GetService("ReplicatedStorage").Packages.Wear)
local Figure, Poses, Reach = Wear.Figure, Wear.Poses, Wear.Reach
local Deeds = Poses.Deeds

type Any = any

local Deed = {}
Deed.__index = Deed

local V3, INDEX = Vector3.new, Figure.INDEX
local clamp, exp, max, min, sin, cos = math.clamp, math.exp, math.max, math.min, math.sin, math.cos
local ZERO, UP = Vector3.zero, Vector3.yAxis

local ARMS = {
	[-1] = { "leftshoulder", "leftelbow", "leftwrist" },
	[1] = { "rightshoulder", "rightelbow", "rightwrist" },
}
local LEGS = { "lefthip", "righthip", "leftknee", "rightknee", "leftankle", "rightankle" }
local TWIST, NOD = 52, 48 -- how far her chest and her head turn to a thing beside her, degrees

function Deed.new(rope: Any?): Any
	return setmetatable({
		over = Poses.new("stand"),
		rope = rope,
		arms = { [-1] = 0, [1] = 0 },
		back = 0,
		tie = { [-1] = 0, [1] = 0 },
		goals = { [-1] = nil, [1] = nil } :: Any,
		yaw = 0,
		rise = 0,
		t = 0,
		Free = { [-1] = false, [1] = false },
		d = { count = 1, want = 0 },
		grips = { [-1] = Vector3.one * 2, [1] = Vector3.one * 2 },
		hands = {},
	}, Deed)
end

function Deed:Do(name: string, how: Any?): boolean
	local one = Deeds.Any(name)
	if not one then
		return false
	end
	how = how or {}
	local same = self.Now == name
	self.one, self.how, self.Now = one, how, name
	if same and not one.long then
		return true -- it goes on, somewhere else
	end
	self.t = 0
	self.long = how.seconds or if type(one.long) == "function" then one.long(how) else one.long
	self.over.name = "" -- the same deed twice begins again
	local body = one.body
	if type(body) == "table" and body.keys then
		local id = "deed_" .. name
		Poses.ACTS[id] = body
		body = id
	elseif type(body) == "table" then
		local id = "deed_" .. name
		Poses.ROWS[id] = body
		body = id
	end
	self.over:Set(body, 1)
	self.over.time = 0
	return true
end

function Deed:Stop(name: string?)
	if name and self.Now ~= name then
		return
	end
	local how = self.how
	self.Now, self.how = nil, {}
	if how and how.done then
		how.done()
	end
end

function Deed:Step(dt: number, place: CFrame, k: number, ride: Any?)
	local one = self.one
	if not one then
		return
	end
	self.t += dt
	self.place, self.k, self.ride = place, max(k, 0.01), ride
	local thrown = ride and ride.Flying
	if self.Now then
		if thrown and not one.air then
			self:Stop()
		elseif self.long and self.t >= self.long then
			local next, how = one.next, self.how
			if next and not thrown then
				self:Do(next, { at = how.at, count = how.count, done = how.done })
				one = self.one
			else
				self:Stop()
			end
		end
	end
	local on = self.Now ~= nil
	-- In at once, out like somebody who has time.
	local quick = 1 - exp(-dt * (if on then 26 elseif thrown then 30 else 9))
	for side = -1, 1, 2 do
		local uses = on and (one.arms == "both" or side == 1)
		self.arms[side] += ((if uses then 1 else 0) - self.arms[side]) * quick
		self.Free[side] = uses or self.arms[side] > 0.5
	end
	self.back += ((if on then 1 else 0) - self.back) * quick
	if not on and self.back < 0.01 then
		self.one = nil
		self.arms[-1], self.arms[1], self.back = 0, 0, 0
		self.tie[-1], self.tie[1] = 0, 0
		self.goals[-1], self.goals[1] = nil, nil
		self.nest, self.Cradle, self.Grip = nil, nil, nil
		return
	end
	self.over:Step(dt)

	-- Where it is, and how far she turns to it.
	local d, how = self.d, self.how
	local at = how.at
	if type(at) == "function" then
		at = at()
	end
	if on then
		self.where = at
	end
	local look = place.LookVector
	local goal, rise = 0, 0
	if self.where then
		local from = place * CFrame.new(0, 2.6 * self.k, 0)
		local way = from:VectorToObjectSpace(self.where - from.Position)
		local flat = math.sqrt(way.X * way.X + way.Z * way.Z)
		goal = math.deg(math.atan2(-way.X, -way.Z))
		rise = math.deg(math.atan2(way.Y, max(flat, 0.5 * self.k)))
		-- What is right behind her she reaches over the same shoulder all the time.
		if math.abs(goal) > 150 and self.yaw ~= 0 and (goal > 0) ~= (self.yaw > 0) then
			goal = -goal
		end
	end
	local much = one.turn or 0
	self.yaw += (goal * much - self.yaw) * (1 - exp(-dt * 16))
	self.rise += (clamp(rise, -50, 60) * much - self.rise) * (1 - exp(-dt * 16))
	d.t, d.long = self.t, self.long or math.huge
	d.u = clamp(d.t / d.long, 0, 1)
	d.how, d.count = how, how.count or d.count
	d.want = how.want or 0
	d.flat = look
end

function Deed:More(angles: Any, legs: boolean?)
	if not self.one or not self.place then
		return
	end
	local over, back = self.over.angles, self.back
	for side = -1, 1, 2 do
		local share = self.arms[side]
		if share > 0 then
			for _, joint in ARMS[side] do
				angles[joint] = (angles[joint] or ZERO):Lerp(over[joint], share)
			end
		end
	end
	if legs then
		for _, joint in LEGS do
			angles[joint] = (angles[joint] or ZERO):Lerp(over[joint], back)
		end
	end
	-- Her back leans away from the thing or towards it, wherever it is.
	local twist = clamp(self.yaw * 0.62, -TWIST, TWIST)
	local nod = clamp(self.yaw - twist, -NOD, NOD)
	local a = math.rad(clamp(self.yaw, -120, 120))
	local w, n = over.waist, over.neck
	local waist, neck = angles.waist or ZERO, angles.neck or ZERO
	angles.waist =
		waist:Lerp(V3(waist.X * 0.45 + w.X * cos(a), w.Y + twist, w.Z - w.X * sin(a) * 0.7), back * 0.92)
	angles.neck = neck:Lerp(V3(n.X + self.rise * 0.45, n.Y + nod, n.Z), back * 0.92)
end

-- A kitten in her arms: its place moves as somebody moves it who has a kitten in his arms, never in a jump.
function Deed:_nests(one: Any, d: Any, waist: CFrame, about: Vector3, dt: number)
	if not one.cradle then
		self.nest, self.Cradle = nil, nil
		return
	end
	local k = self.k
	local critter = self.how and self.how.critter
	local wide, tall = 0.6, 2
	if critter and critter.Bounds then
		local _, size = critter:Bounds()
		tall = critter.height / k
		wide = clamp(size.X / k * 0.4, 0.42, 0.8)
	end
	d.wide, d.tall = wide, tall
	local goal = one.cradle(d)
	if self.Now then
		self.nest = if self.nest then self.nest:Lerp(goal, 1 - exp(-dt * 11)) else goal
	end
	-- It goes where her chest goes and does not tip over with it.
	local look = V3(waist.LookVector.X, 0, waist.LookVector.Z)
	look = if look.Magnitude > 0.05 then look.Unit else self.place.LookVector
	local upright = CFrame.lookAlong(waist.Position, look)
	local nest = upright:Lerp(waist, 0.3) * self.nest
	d.nest, d.right, d.look = nest, upright.RightVector, look
	self.Cradle = nest.Rotation + (about + (nest.Position - about) * k)
end

function Deed:Solve(out: { CFrame }, about: Vector3, dt: number)
	local one = self.one
	if not one or not self.place then
		return
	end
	local d, k = self.d, self.k
	local waist = out[INDEX.waist]
	local function own(world: Vector3): Vector3
		return about + (world - about) / k
	end
	d.chest = waist * V3(0, 0.55, -0.36)
	d.look, d.right = waist.LookVector, waist.RightVector
	d.up = UP
	local shoulders = waist * V3(0, 0.75, 0)
	d.at = if self.where then own(self.where) else shoulders + self.place.LookVector * 5
	local way = d.at - shoulders
	local dir = if way.Magnitude > 0.2 then way.Unit else d.look
	-- Never through herself: a rope from behind comes over her shoulder.
	local ahead = dir:Dot(d.look)
	if ahead < 0.15 then
		dir = (dir + d.look * (0.15 - ahead) + UP * 0.15).Unit
	end
	d.dir = dir
	d.knot = waist * V3(0.1, 0.5, -0.1)
	local feel = out
	function d.palm(side: number): Vector3
		return (Reach.palm(feel, side))
	end
	function d.far(side: number): number
		return (Reach.palm(feel, side) - d.knot):Dot(dir)
	end
	local how = self.how
	self:_nests(one, d, waist, about, dt)
	local fur, frame, stud = nil, nil, nil
	if how and how.critter and how.critter.body then
		fur = Fur.of(how.critter.line, (how.critter.size or 0) + 1)
		if fur then
			frame, stud = Fur.frame(how.critter, fur)
		end
	elseif self.ride and self.ride.now then
		local now = self.ride.now
		fur, frame, stud = now.fur, now.frame, now.stud
	end
	function d.near(point: Vector3): (Vector3?, Vector3)
		if not fur then
			return nil, UP
		end
		local world = about + (point - about) * k
		local spot, n = Fur.near(fur, frame:PointToObjectSpace(world) / stud)
		return own(frame * (spot * stud)), frame:VectorToWorldSpace(n)
	end

	-- The same of a monster beside which she stands on the ground.
	function d.flank(point: Vector3): (Vector3?, Vector3)
		if not how or not how.critter or not how.critter.body then
			return nil, UP
		end
		local spot, n = Fur.side(how.critter, about + (point - about) * k)
		return spot and own(spot), n
	end

	local touch = one.touch
	for side = -1, 1, 2 do
		if touch then
			local spot = touch[if side > 0 then "right" else "left"]
			local on = spot and self.Now and self.t >= spot[2] and self.t < spot[3]
			local much = self.tie[side]
			much += ((if on then 1 else 0) - much) * (1 - exp(-dt * 26))
			self.tie[side] = much
			if spot and much > 0.01 then
				Reach.touch(out, side, spot[1], much)
			end
			self.grips[side] = self.over.hands[side]
			continue
		end
		local goal = if self.Now
				and self.arms[side] > 0.02
				and one.hand
				and (one.arms == "both" or side == 1)
			then one.hand(d, side)
			else nil
		local tie = self.tie[side]
		tie += ((if goal then 1 else 0) - tie) * (1 - exp(-dt * (if goal then 30 else 14)))
		self.tie[side] = tie
		local last = self.goals[side]
		if goal then
			-- kept where it was from her chest: she lets go of a place in the air, not of a place in the world
			last = goal
			last.home = waist:ToObjectSpace(CFrame.new(goal.at)).Position
			self.goals[side] = last
		elseif last then
			last.at = waist * last.home
		end
		if last and tie > 0.01 then
			last.share = tie * (last.much or 1) * (if self.Now then 1 else self.arms[side])
			Reach.arm(out, side, last)
		end
		local grip = goal and goal.grip
		if grip then
			grip = if type(grip) == "number" then V3(grip, grip, grip) else grip
		else
			grip = self.over.hands[side]
		end
		self.grips[side] = grip
	end

	self.Grip = if one.grip and self.Now then about + (d.palm(one.grip) - about) * k else nil

	-- The light between her and the thing, in the world.
	local rope = self.rope
	if rope then
		local points, strength = nil, 0
		if self.Now and one.rope then
			points, strength = one.rope(d)
		end
		local ball, size = nil, 0
		if self.Now and one.ball then
			ball, size = one.ball(d)
		end
		if points then
			for i, p in points do
				points[i] = about + (p - about) * k
			end
		end
		rope:Set(points, strength, ball and about + (ball - about) * k, (size or 0) * k, k, dt)
	end
end

function Deed:Face(face: string?): string?
	if not self.Now then
		return face
	end
	return self.how.face or self.over.face or face
end

function Deed:Hands(hands: Any): Any
	if not self.one then
		return hands
	end
	for side = -1, 1, 2 do
		self.hands[side] = hands[side]:Lerp(self.grips[side], min(1, self.arms[side] * 1.2))
	end
	return self.hands
end

return Deed
