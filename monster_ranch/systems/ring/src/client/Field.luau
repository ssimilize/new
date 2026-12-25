--[[
	Field: the ring itself. When a fight begins the ground lies down in circles round the two, from the middle outwards; flowers
	stand at its edge, and somebody small comes to look: he ducks when it crashes and hops when it was good. Everything lies on the
	ground as it is there (a hill has no flat circle), in the picture's space, and grows when a larger body comes into the fight.

		local field = Field.new(ctx, stand, land, folder)      land = an id of content/Lands; one without a row here has no field
		field:Lay(size)              for bodies up to this size: only ever larger
		field:Duck()                 it has crashed             field:Cheer(much?)      1 = a star, 2 = it is won
		field:Look(at)               there it happens, a place in the picture
		field:Sign(way)              it is over: somebody holds up an arrow. -1 = mine has won, 1 = the other one, 0 = it cannot decide
		field:Rim(lens, dt)          every frame: a few flowers and blades close before the lens, their tips over the lower edge of the
		                             picture, wherever the lens goes; never as high as a face
		field:Step(dt) -> busy       field:Back()  it rises again      field:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Places = require(ReplicatedStorage.Systems.Ring.Places)

local V = Vector3.new
local sin, cos, pi, min, max, clamp = math.sin, math.cos, math.pi, math.min, math.max, math.clamp

local FIRST, WAVE, LAY = 0.05, 0.55, 0.28 -- seconds: before it begins, until the edge is reached, that one sheaf takes
local CIRCLES = { { 0.34, 8 }, { 0.66, 12 }, { 0.98, 15 } } -- share of the radius, how many sheaves
local FLOWERS = 12
local BLOOM = 0.075 -- of the picture: so high a flower is at the edge
local GUEST = 0.105 -- and somebody who looks on
local WEDGE = 2 * Places.WEDGE

-- Where the guests stand in the picture, -1 to 1, and how far, in rows of the largest: two between the fighters, one at the left, one
-- beside the other one. Never where the ladder is.
local SEATS = { { -0.29, 1.36 }, { -0.07, 1.5 }, { -0.8, 1.42 }, { 0.39, 1.42 } }

-- Close before the lens, at the lower edge: { across the picture -1 to 1, how high over the edge (1 = the picture), which one }. The
-- feet of mine stand at 0.13, and from 0.3 on the ladder begins.
local RIM = {
	{ -0.98, 0.15, 1 },
	{ -0.83, 0.09, 2 },
	{ -0.34, 0.07, 3 },
	{ -0.06, 0.1, 4 },
	{ 0.14, 0.06, 5 },
	{ 0.99, 0.13, 1 },
}
local CLOSE, STUB = 2.4, 0.12 -- studs before the lens; so much of a tuft is under the edge, of the picture
local RISE = 0.5 -- seconds

-- rim = what stands close before the lens: { name, how high at scale 1 }. guests: { name, feet, top } in the measures of the recipe; hole = it comes out of the ground
local LANDS = {
	toon = {
		lay = "toon/ring_lay",
		edge = "toon/ring_edge", -- the outermost circle, where it is another one
		flowers = {
			"toon/tuft_pink",
			"toon/tuft_sun",
			"toon/tuft_lilac",
			"toon/tuft_bud",
		},
		rim = {
			{ "toon/tuft", 3.4 },
			{ "toon/tuft_sun", 3.4 },
			{ "toon/tuft_bud", 3.4 },
			{ "toon/tuft_pink", 3.4 },
			{ "toon/tuft", 3.4 },
		},
		guests = {
			{ name = "toon/mole", feet = 0, top = 7.9, hole = "toon/molehill" },
			{ name = "toon/bird", feet = 0, top = 2.1 },
			{ name = "toon/snail", feet = -9.5, top = 13.7 },
			{ name = "toon/mole", feet = 0, top = 7.9, hole = "toon/molehill" },
		},
	},
	jelly = {
		lay = "jelly/ring_lay",
		flowers = { "jelly/tuft_pink", "jelly/tuft", "jelly/tuft_lilac" },
		rim = {
			{ "jelly/tuft", 2.7 },
			{ "jelly/tuft_pink", 2.7 },
			{ "jelly/tuft", 2.7 },
			{ "jelly/tuft_lilac", 2.7 },
			{ "jelly/tuft", 2.7 },
		},
		guests = {
			{ name = "jelly/ant", feet = 0, top = 1.4 },
			{ name = "jelly/duck", feet = -8.4, top = 26.2 },
			{ name = "jelly/ant", feet = 0, top = 1.4 },
			{ name = "jelly/ant", feet = 0, top = 1.4 },
		},
	},
	plush = {
		lay = "plush/ring_lay",
		flowers = { "plush/tuft", "plush/tuft_blue", "plush/tuft_lilac" },
		rim = {
			{ "plush/tuft", 2.7 },
			{ "plush/tuft_blue", 2.7 },
			{ "plush/tuft", 2.7 },
			{ "plush/tuft_lilac", 2.7 },
			{ "plush/tuft", 2.7 },
		},
		guests = {
			{ name = "plush/mouse", feet = 0, top = 12.6 },
			{ name = "plush/duck", feet = 0, top = 12.3 },
			{ name = "plush/mouse", feet = 0, top = 12.6 },
			{ name = "plush/mouse", feet = 0, top = 12.6 },
		},
	},
}

local Field = {}
Field.__index = Field

function Field.names(land: string): { string }
	local row = LANDS[land]
	local names = if row then table.clone(row.flowers) else {}
	if row then
		table.insert(names, 1, row.lay)
		table.insert(names, row.edge)
		for _, what in row.rim do
			if not table.find(names, what[1]) then
				table.insert(names, what[1])
			end
		end
		for _, guest in row.guests do
			table.insert(names, guest.name)
			table.insert(names, guest.hole)
		end
		table.insert(names, "toon/ring_sign")
	end
	return names
end

function Field.new(ctx, stand, land: string, folder: Instance): any
	local row = LANDS[land]
	local self = setmetatable({
		kit = ctx.World.Kit,
		stand = stand,
		row = row,
		folder = folder,
		size = -1,
		things = {}, -- { thing, full, scale, at, frame, wait, t, kind }
		guests = {},
		rim = {}, -- { thing, row, up }
		wind = 0, -- 1 = it has just crashed: they bend
		t = 0,
		back = false,
	}, Field) :: any
	if row then
		self.kit:Expect(Field.names(land), 30)
	end
	return self
end

-- A thing of the kit may still be an empty model that is filled later: it is moved into place, never scaled. Grass that stood
-- upright tips over and lies; a flower comes up out of the ground, a little too far, and settles.
local function show(one: any)
	local u = clamp(one.t / LAY, 0, 1)
	if one.flat then
		local fall = (1 - u * u) * 0.45 - 0.05 * sin(u * pi)
		local half = one.scale / 2
		one.thing:PivotTo(
			one.frame
				* CFrame.new(-half, -0.3 * one.scale * (1 - u), 0)
				* CFrame.Angles(0, 0, fall)
				* CFrame.new(half, 0, 0)
		)
	elseif not one.guest then
		local up = u * (1 + 0.9 * (1 - u))
		one.thing:PivotTo(one.frame * CFrame.new(0, -one.tall * (1 - up), 0))
	end
end

function Field:_put(
	name: string,
	at: Vector3,
	turn: number,
	scale: number,
	wait: number,
	tall: number,
	flat: boolean?
): any
	local stand = self.stand
	local here = stand:World(at)
	local frame = CFrame.new(here) * stand.base.Rotation * CFrame.Angles(0, turn, 0)
	if flat then -- on the slope as it is there
		local long = scale * 0.45
		local a = stand:World(at + V(cos(turn), 0, -sin(turn)) * long)
		local b = stand:World(at + V(-sin(turn), 0, -cos(turn)) * long)
		local x, z = (a - here).Unit, (here - b).Unit
		local up = z:Cross(x)
		if up.Y > 0.5 then
			frame = CFrame.fromMatrix(here, x, up.Unit)
		end
	end
	-- It waits under its own place: the kit fetches first what is nearest to the lens, and what waits at the end of the world comes last.
	local under = frame * CFrame.new(0, -1.5 * scale - tall, 0)
	local thing = self.kit:Put(name, under, { scale = scale, parent = self.folder, shadow = false })
	local one =
		{ thing = thing, scale = scale, frame = frame, wait = wait, tall = tall, flat = flat == true, t = 0 }
	table.insert(self.things, one)
	return one
end

function Field:Lay(size: number)
	local row = self.row
	if not row or size <= self.size or self.back then
		return
	end
	self:_clear() -- the larger one is laid over the smaller one, from its middle again
	self.size = size
	self.t = 0
	local deep = Places.deep(size)
	local far = 0.6 * deep
	local middle = V(-0.06 * deep, 0, -0.78 * deep)
	for ring, circle in CIRCLES do
		local r, n = circle[1] * far, circle[2]
		local long = 2 * pi * r / n * 1.12
		for i = 1, n do
			local a = (i + ring * 0.37) / n * 2 * pi
			local at = middle + V(cos(a), 0, sin(a)) * r
			if at.Z < -0.12 * deep then
				-- The line at its edge only on the far side: close to the lens it would be a bar before a kitten's feet.
				local edge = ring == #CIRCLES and at.Z < middle.Z + 0.3 * far
				self:_put(
					edge and row.edge or row.lay,
					at,
					-a - pi / 2 + 0.14,
					long,
					circle[1] * WAVE,
					0,
					true
				)
			end
		end
	end
	for i = 1, FLOWERS do
		local a = -pi * (0.04 + 0.92 * (i - 0.5) / FLOWERS) + 0.12 * sin(i * 7.7)
		local r = far * (1.06 + 0.05 * sin(i * 4.1))
		local at = middle + V(cos(a), 0, sin(a)) * r
		local scale = clamp(BLOOM * -at.Z * WEDGE / 3, 0.35, 5) * (0.85 + 0.3 * ((i * 5) % 3) / 2)
		self:_put(row.flowers[(i * 3) % #row.flowers + 1], at, i * 2.4, scale, WAVE + 0.02 * i, 4 * scale)
	end
	for i, seat in SEATS do
		local guest = row.guests[i]
		local away = seat[2] * deep
		local at = V(seat[1] * Places.WEDGE * Places.PHONE * away, 0, -away)
		local scale = GUEST * away * WEDGE / (guest.top - guest.feet)
		if guest.hole then
			self:_put(guest.hole, at, i, scale, WAVE + 0.1 * i, 2.5 * scale)
		end
		local one = self:_put(guest.name, at, 0, scale, WAVE + 0.25 + 0.12 * i, guest.top * scale)
		one.guest = {
			at = at,
			tall = GUEST * away * WEDGE,
			feet = -guest.feet * scale,
			seed = i * 1.7,
			down = 1, -- 1 = it is not to be seen yet
			duck = 0,
			cheer = 0,
			look = 0,
		}
		table.insert(self.guests, one)
	end
end

function Field:Rim(lens: any, dt: number)
	local row = self.row
	if not row then
		return
	end
	local eye, aspect = self.stand:Eye(lens.y, lens.z, lens.pitch), self.stand:Aspect()
	if self.back then
		return
	elseif #self.rim == 0 then
		for i, seat in RIM do
			local what = row.rim[seat[3]]
			local scale = (seat[2] + STUB) * CLOSE * WEDGE / what[2]
			local under = eye * CFrame.new(0, -3 * CLOSE, -CLOSE)
			local thing =
				self.kit:Put(what[1], under, { scale = scale, parent = self.folder, shadow = false })
			self.rim[i] = { thing = thing, seat = seat, up = 0 }
		end
	end
	self.wind *= math.exp(-3.2 * dt)
	for i, one in self.rim do
		if self.t > WAVE + 0.06 * i then
			one.up = min(1, one.up + dt / RISE)
		end
		local up = one.up * (1 + 0.9 * (1 - one.up)) -- a little too far, and back
		local seat = one.seat
		local x = seat[1] * CLOSE * Places.WEDGE * max(Places.PHONE, aspect)
		local y = -CLOSE * Places.WEDGE - (STUB + seat[2] * (1 - up)) * CLOSE * WEDGE
		local lean = 0.05 * sin(self.t * 1.7 + i * 2) + 0.4 * self.wind * sin(self.t * 21 + i)
		one.thing:PivotTo(
			eye * CFrame.new(x, y, -CLOSE) * CFrame.Angles(0, 0, lean) * CFrame.Angles(0, i * 2.4, 0)
		)
	end
end

-- Whoever sits between the two holds it: so it is never behind one of them.
local HOLDS, SIGN = 2, 1.5
local TURNS = 2.2 -- seconds: to one side, to the other

function Field:Sign(way: number)
	local one = self.guests[HOLDS]
	if not one or self.sign then
		return
	end
	local g = one.guest
	g.cheer = 9 -- it hops as long as it holds it
	self.sign = {
		way = way,
		t = 0,
		yaw = 0,
		thing = self.kit:Put(
			"toon/ring_sign",
			CFrame.new(self.stand:World(g.at) - V(0, 4 * g.tall, 0)),
			{ scale = g.tall * SIGN, parent = self.folder, shadow = false }
		),
	}
end

function Field:_sign(dt: number)
	local sign, one = self.sign, self.guests[HOLDS]
	if not sign or not one then
		return
	end
	local g = one.guest
	sign.t += dt
	local want = if sign.way == 0
		then (if sign.t % TURNS < TURNS / 2 then 0 else pi)
		elseif sign.way < 0 then pi
		else 0
	sign.yaw += (want - sign.yaw) * (1 - math.exp(-dt * 9))
	local up = clamp(sign.t / 0.35, 0, 1)
	local down = if self.back then 3 else (1 - up * (1 + 0.9 * (1 - up))) * 3
	local hop = 0.1 * math.abs(sin(sign.t * 9))
	sign.thing:PivotTo(
		CFrame.new(self.stand:World(g.at) + V(0, g.tall * (0.35 + hop - down), 0))
			* self.stand.base.Rotation
			* CFrame.Angles(0, 0, 0.07 * sin(sign.t * 4.5))
			* CFrame.new(0, 0, 0.35 * g.tall)
			* CFrame.Angles(0, sign.yaw, 0)
	)
end

function Field:Look(at: Vector3)
	self.where = at
end

function Field:Duck()
	self.wind = 1
	for _, one in self.guests do
		one.guest.duck, one.guest.cheer = 0.62 + 0.12 * sin(one.guest.seed * 9), 0
	end
end

function Field:Cheer(much: number?)
	for _, one in self.guests do
		one.guest.cheer = if (much or 1) > 1 then 2.8 else 1.1
	end
end

function Field:_guest(one: any, dt: number)
	local g = one.guest
	g.duck = max(0, g.duck - dt)
	if g.duck <= 0 then
		g.cheer = max(0, g.cheer - dt)
	end
	-- Down in a moment, up again carefully.
	local want = if g.duck > 0 then 0.72 elseif self.back then 1.1 else 0
	g.down += (want - g.down) * (1 - math.exp(-dt * (if want > g.down then 26 else 7)))
	local t = self.t + g.seed
	local hop = if g.cheer > 0 and g.duck <= 0 then math.abs(sin(t * 9)) * min(1, g.cheer * 3) else 0
	local target = self.where or V(0, 0, -g.at.Z * -0.6)
	local way = target - g.at
	local yaw = math.atan2(way.X, way.Z)
	g.look += (clamp(yaw, -0.9, 0.9) - g.look) * (1 - math.exp(-dt * 6))
	local here = self.stand:World(g.at)
	one.thing:PivotTo(
		CFrame.new(here + V(0, g.feet + g.tall * (0.34 * hop - g.down * 0.95 + 0.012 * sin(t * 2.2)), 0))
			* self.stand.base.Rotation
			* CFrame.Angles(0, g.look, 0)
			* CFrame.Angles(0.05 * sin(t * 1.3), 0, 0.05 * sin(t * 1.9) + 0.2 * hop * sin(t * 4.5))
	)
end

function Field:Step(dt: number): boolean
	self.t += dt
	local busy = false
	for _, one in self.things do
		if self.t > FIRST + one.wait or self.back then
			local was = one.t
			one.t = if self.back then max(0, one.t - dt * 1.2) else min(LAY, one.t + dt)
			if one.t ~= was then
				show(one)
				busy = true
			end
		end
		if one.guest and one.t > 0 then
			self:_guest(one, dt)
		end
	end
	self:_sign(dt)
	return self.back and busy
end

function Field:Back()
	self.back = true
	self:_bare() -- the lens flies home, and they hung before it
end

function Field:_bare()
	for _, one in self.rim do
		self.kit:Drop(one.thing)
	end
	table.clear(self.rim)
end

function Field:Destroy()
	self:_clear()
	self:_bare()
end

function Field:_clear()
	for _, one in self.things do
		self.kit:Drop(one.thing)
	end
	if self.sign then
		self.kit:Drop(self.sign.thing)
		self.sign = nil
	end
	table.clear(self.things)
	table.clear(self.guests)
end

return Field
