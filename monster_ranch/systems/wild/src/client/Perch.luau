--[[
	Perch: those who are not on the ground, as one sees them. The wire says what a monster does and where (x, z); how high that is and
	what hangs, drips or is tied to it is found here (shared/Perches).

		local perch = Perch.new(ctx, Land)
		perch:Pose(row, x, y, z, r, act, speed, now, dt) -> CFrame?     where its feet are and how it is turned; nil = on the ground
		perch:Hide(row)       it is gone or not shown: its string, its flowers and its tail too
		perch:Step(list, now)      after everybody: drops, pictures, scarves, pockets, the hill that is none
		perch:Under(row) -> boolean     it lies under that hill's grass
		perch:Sneezed(now) -> boolean   it has just sneezed (true once)
		perch:Stats() -> { aloft, pictures, drops, scarves }
]]

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Herd = require(ReplicatedStorage.Systems.Wild.Herd)
local Perches = require(ReplicatedStorage.Systems.Wild.Perches)
local Thing = require(script.Parent.Thing)

local Perch = {}
Perch.__index = Perch

local ACTS, CODE = Herd.ACTS, Herd.CODE
local sin, cos, abs, min, max, clamp, pi, floor =
	math.sin, math.cos, math.abs, math.min, math.max, math.clamp, math.pi, math.floor

local RISE = 0.5 -- seconds from the ground to its place and down again
local NEAR = 14 -- pixels: whoever is smaller has no string and drips nothing
local PICTURES = { "wild/ink_fish", "wild/ink_star", "wild/ink_heart", "wild/ink_sock", "wild/ink_smile" }
local MOST, LASTS, FALL = 18, 14, 0.55 -- pictures at once, seconds of one, seconds of a drop
local INK = Color3.fromRGB(27, 27, 47)
local WATER = Color3.fromRGB(120, 200, 255)
local PETALS = {
	Color3.fromRGB(255, 127, 170),
	Color3.fromRGB(255, 201, 60),
	Color3.fromRGB(176, 140, 255),
	Color3.fromRGB(255, 255, 255),
	Color3.fromRGB(255, 138, 101),
}
local KNIT = {
	Color3.fromRGB(255, 90, 95),
	Color3.fromRGB(255, 201, 60),
	Color3.fromRGB(63, 200, 176),
	Color3.fromRGB(150, 120, 255),
}
local TAIL = 7 -- stars behind a comet

function Perch.new(ctx: any, Land: any): any
	local self = setmetatable({
		ctx = ctx,
		Land = Land,
		drops = {},
		pictures = {},
		scarves = {} :: { any },
		pockets = {} :: { [any]: any },
		on = {} :: { [any]: boolean },
		looked = 0,
	}, Perch)
	ctx.World.Kit:Expect({
		"wild/drop",
		"wild/star",
		"wild/button",
		"wild/string",
		"wild/bloom",
		"wild/pocket",
		"wild/scarf",
		"wild/mound",
		table.unpack(PICTURES),
	}, 600)
	ctx.Bin:Add(function()
		for row in self.on do
			self:Hide(row)
		end
		for _, list in { self.drops, self.pictures, self.scarves } do
			for _, one in list do
				one.thing:Destroy()
			end
			table.clear(list)
		end
		for _, thing in self.pockets do
			self.ctx.World.Kit:Drop(thing)
		end
		table.clear(self.pockets)
		if self.meadow then
			self.meadow:Destroy()
			self.meadow = nil
		end
	end)
	return self
end

function Perch:_thing(name: string, colour: Color3?, shadow: boolean?): any
	return Thing.new(self.ctx.World.Kit, name, Workspace, { colour = colour, shadow = shadow or false })
end

-- ─── What belongs to one ─────────────────────────────────────────────────────────────

local function clear(a)
	for _, name in { "string", "button" } do
		if a[name] then
			a[name]:Destroy()
			a[name] = nil
		end
	end
	for _, name in { "blooms", "tail" } do
		for _, thing in a[name] or {} do
			thing:Destroy()
		end
		a[name] = nil
	end
end

function Perch:Hide(row)
	if row.aloft then
		clear(row.aloft)
		row.aloft, self.on[row] = nil, nil
	end
end

local function ease(k: number): number
	return k * k * (3 - 2 * k)
end

function Perch:_drip(
	x: number,
	y: number,
	z: number,
	size: number,
	colour: Color3,
	paints: boolean,
	now: number
)
	if #self.drops < 14 then
		table.insert(self.drops, {
			thing = self:_thing("wild/drop", colour),
			x = x,
			y = y,
			z = z,
			floor = self.Land:Height(x, z),
			size = size,
			from = now,
			paints = paints,
		})
	end
end

-- Head down from an eave, swinging a little like a wet sock; from its head it drips.
function Perch:_hang(row, a, x, y, z, r, k, now): CFrame
	local s = row.studs
	if not a.eave then
		a.eave, a.roof = Perches.eave(self.Land, x, z)
		a.eave, a.roof = a.eave or y + 1.2 * s, a.roof or y + 0.5 * s
	end
	local swing = sin(now * 1.3 + row.id) * k
	if row.size >= 2 then
		-- A house lies over the whole roof and lets everything hang.
		local at = CFrame.new(x, y + (a.roof - y) * k + 0.3 * s * sin(k * pi) * (1 - k), z)
		if k >= 1 and now > (a.drips or now) then
			local side = (row.id + floor(now)) % 2 * 2 - 1
			local out, wide = 0.62 * s, side * 0.34 * s
			self:_drip(
				x - sin(r) * out - cos(r) * wide,
				a.roof + 0.2 * s,
				z - cos(r) * out + sin(r) * wide,
				0.11 * s,
				INK,
				true,
				now
			)
		end
		return at * CFrame.Angles(0, r, 0) * CFrame.Angles(0.03 * swing, 0, 0.035 * sin(now * 0.9 + row.id))
	end
	local top = a.eave + 0.06 * s
	local middle = y + s / 2 + (top - s / 2 - y - s / 2) * k + 0.4 * s * sin(k * pi) * (1 - k)
	local feet = CFrame.new(x, middle, z)
		* CFrame.Angles(0, r, 0)
		* CFrame.new(0, s / 2, 0)
		* CFrame.Angles(0.1 * swing, 0, 0.13 * sin(now * 1.05 + 2 * row.id) * k)
		* CFrame.new(0, -s / 2, 0)
		* CFrame.Angles(0, 0, pi * k)
		* CFrame.new(0, -s / 2, 0)
	if k >= 1 and now > (a.drips or now) then
		local tip = feet * Vector3.new(0, 0.95 * s, -0.15 * s)
		self:_drip(tip.X, tip.Y, tip.Z, 0.16 * s, INK, true, now)
	end
	return feet
end

-- A balloon over its button; where it waters, flowers grow.
function Perch:_float(row, a, x, y, z, r, k, now): CFrame
	local s = row.studs
	local high = (1.05 * s + 3) * k + 0.18 * s * sin(now * 0.9 + row.id) * k
	local dx, dz = 0.22 * s * sin(now * 0.55 + row.id) * k, 0.22 * s * sin(now * 0.43 + 2 * row.id) * k
	local feet = CFrame.new(x + dx, y + high, z + dz)
		* CFrame.Angles(0, r + 0.5 * sin(now * 0.31 + row.id) * k, 0)
		* CFrame.Angles(0.5 * dz / s, 0, -0.5 * dx / s)
	if row.pixels > NEAR then
		if not a.string then
			a.string, a.button = self:_thing("wild/string"), self:_thing("wild/button", nil, true)
			a.blooms, a.grown = {}, now
			for i = 1, 5 do
				a.blooms[i] = self:_thing("wild/bloom", PETALS[(row.id + i) % #PETALS + 1])
			end
			a.button:At(CFrame.new(x, y - 0.02 * s, z) * CFrame.Angles(0, row.id, 0), 0.42 * s)
		end
		local from, to = Vector3.new(x, y + 0.15 * s, z), feet * Vector3.new(0, 0.06 * s, 0)
		local way = to - from
		local long = max(0.05, way.Magnitude)
		a.string:At(
			CFrame.lookAt(from, to, Vector3.xAxis) * CFrame.Angles(-pi / 2, 0, 0),
			1,
			Vector3.new(0.045 * s, long, 0.045 * s)
		)
		for i, bloom in a.blooms do
			local b = i / 5 * 2 * pi + row.id
			local far = (0.42 + 0.12 * (i % 2)) * s
			local grown = clamp((now - a.grown) / 9 - i * 0.08, 0.02, 1)
			if not a["y" .. i] then
				a["y" .. i] = self.Land:Height(x + cos(b) * far, z + sin(b) * far)
			end
			bloom:At(
				CFrame.new(x + cos(b) * far, a["y" .. i], z + sin(b) * far)
					* CFrame.Angles(0.07 * sin(now * 1.7 + i), b, 0.07 * sin(now * 1.3 + 2 * i)),
				(0.34 + 0.08 * (i % 3)) * s * ease(grown)
			)
		end
		if k >= 1 and now > (a.drips or now) then
			local b = now * 5
			local at = feet * Vector3.new(0.24 * s * cos(b), 0.05 * s, 0.24 * s * sin(b))
			self:_drip(at.X, at.Y, at.Z, 0.12 * s, WATER, false, now)
		end
	end
	return feet
end

function Perch:Pose(
	row,
	x: number,
	y: number,
	z: number,
	r: number,
	act: number,
	_speed: number,
	now: number,
	dt: number
): CFrame?
	local up = ACTS[act].up
	local a = row.aloft
	if not up and not a then
		return nil
	end
	if not a then
		a = { k = if row.seen then 0 else 1, act = act, high = 0 } -- whoever comes into the picture is up there already
		row.aloft, self.on[row] = a, true
	end
	if up and a.act ~= act then
		a.eave = nil
		if a.act ~= CODE.pocket and a.act ~= CODE.tuck or act ~= CODE.pocket and act ~= CODE.tuck then
			clear(a)
		end
		a.act = act
	end
	a.k = clamp(a.k + (if up then dt else -dt) / RISE, 0, 1)
	if not up and a.k <= 0 then
		self:Hide(row)
		return nil
	end
	local k, s = ease(a.k), row.studs
	local name = ACTS[a.act].name
	if name == "hang" then
		local feet = self:_hang(row, a, x, y, z, r, k, now)
		if a.k >= 1 and now > (a.drips or 0) then
			a.drips = now + 2.4 + 2.2 * ((row.id * 0.618 + now) % 1)
		end
		return feet
	elseif name == "float" then
		local feet = self:_float(row, a, x, y, z, r, k, now)
		if a.k >= 1 and now > (a.drips or 0) then
			a.drips = now + 0.5
		end
		return feet
	elseif name == "lamp" or name == "comet" then
		local land = Lands.at(x, z)
		local lamp, far = Perches.lamp(self.Land, land, x, z)
		if name == "lamp" then
			a.k = if up then 1 else 0
			return CFrame.new(x, lamp - 0.3 * s + 0.12 * s * sin(now * 0.7 + row.id), z)
				* CFrame.Angles(0, r, 0)
		end
		-- Down in a bow: slow over the edge, then steeper; just over the grass it lands.
		local high = (lamp - y) * max(0, 1 - far / 330) ^ 0.7
		a.high += (high - a.high) * (if a.high == 0 then 1 else min(1, dt * 10))
		if not up then
			a.high *= max(0, 1 - dt * 6)
		end
		self:_tail(row, a, CFrame.new(x, y + a.high + s / 2, z), up == true, now)
		return CFrame.new(x, y + a.high, z)
			* CFrame.Angles(0, r, 0)
			* CFrame.Angles(-0.7 * min(1, a.high / 20), 0, 0)
	elseif name == "pocket" or name == "tuck" then
		-- Only the head looks out. Every now and then one ducks, and comes up again higher than before.
		local pop = 0.16
		if name == "tuck" then
			pop = -0.06 + 0.02 * sin(now * 1.5 + row.id)
		else
			local beat = (now * 0.32 + row.id * 0.618) % 1
			if beat < 0.12 then
				pop -= 0.62 * sin(beat / 0.12 * pi)
			elseif beat < 0.24 then
				pop += 0.2 * sin((beat - 0.12) / 0.12 * pi)
			end
		end
		return CFrame.new(x, y + pop * s * k + 0.9 * s * sin(k * pi) * (1 - k), z) * CFrame.Angles(0, r, 0)
	elseif name == "skim" then
		local arc = abs(sin(now * 1.9 + row.id * 0.7))
		return CFrame.new(x, y + 0.75 * s * arc * k, z)
			* CFrame.Angles(0, r, 0)
			* CFrame.Angles(
				0.45
					* cos(now * 1.9 + row.id * 0.7)
					* k
					* (if sin(now * 1.9 + row.id * 0.7) < 0 then -1 else 1),
				0,
				0
			)
	end
	return nil
end

-- Behind a falling cometkit: stars, each smaller than the one before it.
function Perch:_tail(row, a, at: CFrame, on: boolean, now: number)
	if not on then
		for _, thing in a.tail or {} do
			thing:Destroy()
		end
		a.tail = nil
		return
	end
	if not a.tail then
		a.tail, a.way = {}, {}
		for i = 1, TAIL do
			a.tail[i] = self:_thing("wild/star")
		end
	end
	table.insert(a.way, 1, at)
	a.way[TAIL * 3 + 2] = nil
	for i, thing in a.tail do
		local place = a.way[min(#a.way, i * 3)]
		thing:At(place * CFrame.Angles(0, now * 3 + i, 0.6 * i), row.studs * (1.25 - i / TAIL) * 0.75)
	end
end

-- ─── What belongs to all ─────────────────────────────────────────────────────────────

local function lies(Land, x: number, z: number, turn: number): CFrame
	local y = Land:Height(x, z)
	local up = Vector3.new(
		Land:Height(x - 1, z) - Land:Height(x + 1, z),
		2,
		Land:Height(x, z - 1) - Land:Height(x, z + 1)
	).Unit
	local right = up:Cross(Vector3.new(0, 0, 1)).Unit
	return CFrame.fromMatrix(Vector3.new(x, y, z), right, up) * CFrame.Angles(0, turn, 0)
end

function Perch:_wet(now: number)
	for i = #self.drops, 1, -1 do
		local one = self.drops[i]
		local k = (now - one.from) / FALL
		if k >= 1 then
			one.thing:Destroy()
			table.remove(self.drops, i)
			if one.paints then
				if #self.pictures >= MOST then
					table.remove(self.pictures, 1).thing:Destroy()
				end
				self.painted = (self.painted or 0) + 1
				local name = PICTURES[(self.painted * 3) % #PICTURES + 1]
				local face = Workspace.CurrentCamera
				local turn = 0
				if face then
					local look = face.CFrame.LookVector
					turn = math.atan2(-look.X, -look.Z) + 0.5 * sin(self.painted * 2.3)
				end
				table.insert(self.pictures, {
					thing = self:_thing(name),
					at = lies(self.Land, one.x, one.z, turn),
					size = one.size * 2.1,
					from = now,
					n = self.painted,
				})
			end
		else
			local fall = one.y + (one.floor - one.y) * k * k
			local grow = min(1, k * 5)
			one.thing:At(CFrame.new(one.x, fall, one.z), one.size * grow, Vector3.new(1, 1 + 0.5 * k, 1))
		end
	end
	for i = #self.pictures, 1, -1 do
		local one = self.pictures[i]
		local t = now - one.from
		if t > LASTS then
			one.thing:Destroy()
			table.remove(self.pictures, i)
		else
			-- It splashes, lives for five seconds, then it only lies there and dries up.
			local size = 1 - math.exp(-t * 9) * cos(t * 16)
			local lives = clamp(6 - t, 0, 1)
			local at = one.at
				* CFrame.new(0, 0.12 * one.size * abs(sin(t * 5)) * lives, 0)
				* CFrame.Angles(0, 0.4 * sin(t * 4 + one.n) * lives, 0.12 * sin(t * 8) * lives)
			one.thing:At(at, one.size * size * clamp((LASTS - t) / 1.5, 0.02, 1))
		end
	end
end

-- One long scarf: whoever walks in the row holds on to the one before. They go by their numbers, as they do on the server.
function Perch:_knit(list, now: number)
	local walkers = {}
	for _, row in list do
		if
			row.act == CODE.scarf
			and row.line
			and row.at
			and not row.hidden
			and not row.veiled
			and row.pixels > NEAR
		then
			table.insert(walkers, row)
		end
	end
	table.sort(walkers, function(p, q)
		return if p.line ~= q.line
			then p.line < q.line
			elseif p.size ~= q.size then p.size > q.size
			else p.id < q.id
	end)
	local n = 0
	for i = 2, #walkers do
		local before, row = walkers[i - 1], walkers[i]
		local s = row.studs
		local from = before.at * Vector3.new(0, 0.5 * before.studs, 0.22 * before.studs)
		local to = row.at * Vector3.new(0, 0.5 * s, -0.24 * s)
		local long = (from - to).Magnitude
		if before.line == row.line and before.size == row.size and long < 3.2 * s and long > 0.1 then
			n += 1
			local link = self.scarves[n]
			if not link then
				link = { thing = self:_thing("wild/scarf", KNIT[(n - 1) % #KNIT + 1]) }
				self.scarves[n] = link
			end
			link.thing:At(
				CFrame.lookAt((from + to) / 2, from) * CFrame.new(0, 0.05 * s * sin(now * 5 + n), 0),
				1,
				Vector3.new(1.5 * s, 1.1 * s, long)
			)
		end
	end
	for i = #self.scarves, n + 1, -1 do
		self.scarves[i].thing:Destroy()
		self.scarves[i] = nil
	end
end

-- The pockets on the quilt stand there as long as somebody can see them.
function Perch:_sew()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	for _, land in Lands.List do
		for _, pocket in if Lands.open(land.id) then Perches.pockets(land.id) else {} do
			local far = math.sqrt((pocket.x - eye.X) ^ 2 + (pocket.z - eye.Z) ^ 2) / pocket.studs
			local there = self.pockets[pocket]
			if not there and far < 60 then
				-- It lies on the slope with its whole width, or one end of it would hang in the air.
				local wide = 2.3 * pocket.studs
				local sx, sz = math.cos(pocket.r) * wide, -sin(pocket.r) * wide
				local right = self.Land:Height(pocket.x + sx, pocket.z + sz)
				local left = self.Land:Height(pocket.x - sx, pocket.z - sz)
				local y = math.min(self.Land:Height(pocket.x, pocket.z), (left + right) / 2)
				self.pockets[pocket] = self.ctx.World.Kit:Put(
					"wild/pocket",
					CFrame.new(pocket.x, y, pocket.z)
						* CFrame.Angles(0, pocket.r, 0)
						* CFrame.Angles(0, 0, clamp(math.atan2(right - left, 2 * wide), -0.4, 0.4)),
					{ scale = pocket.studs, parent = Workspace, shadow = true }
				)
			elseif there and far > 75 then
				self.ctx.World.Kit:Drop(there)
				self.pockets[pocket] = nil
			end
		end
	end
end

-- The hill that is none: grass and flowers over somebody. It breathes; when it sneezes the whole meadow jumps.
function Perch:Under(row): boolean
	local one = row.line and Perches.mound(Lands.at(row.x, row.z))
	return one ~= nil and one.line == row.line and abs(one.x - row.x) + abs(one.z - row.z) < 6
end

-- True once for each sneeze, in the frame after it.
function Perch:Sneezed(now: number): boolean
	local at = self.sneezeAt
	self.sneezeAt = nil
	return at ~= nil and now - at < 0.5
end

function Perch:_mound(list, now: number)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	local land = Lands.at(eye.X, eye.Z)
	local one = if Lands.open(land) then Perches.mound(land) else nil
	if one and (one.x - eye.X) ^ 2 + (one.z - eye.Z) ^ 2 > 620 ^ 2 then
		one = nil
	end
	if not one then
		if self.meadow then
			self.meadow:Destroy()
			self.meadow = nil
		end
		return
	end
	one.floor = one.floor or self.Land:Floor(one.x, one.z)
	self.meadow = self.meadow or self:_thing("wild/mound", nil, true)
	local act, s = nil, one.studs
	for _, row in list do
		if row.size == 3 and row.line == one.line and abs(one.x - row.x) + abs(one.z - row.z) < 6 then
			act = ACTS[row.act].name
		end
	end
	if act ~= self.meadowAct then
		self.meadowAct, self.meadowAt = act, now
	end
	local breath = 0.5 + 0.5 * sin(now * 0.9)
	local lift, puff = 0, 1 + 0.018 * breath
	if act == "sneeze" then
		-- It draws breath, longer and longer. Then.
		local t = (now - self.meadowAt) % 3
		if t < 1.1 then
			puff += 0.07 * t / 1.1
		else
			lift = 0.05 * s * abs(sin((t - 1.1) * 7)) * math.exp(-(t - 1.1) * 3)
			if self.sneezed ~= self.meadowAt then
				self.sneezed, self.sneezeAt = self.meadowAt, now
				self.ctx.Stage.Sound:Play(
					"sneeze",
					{ volume = 1, at = Vector3.new(one.x, one.floor + 0.4 * s, one.z) }
				)
				for i = 1, 12 do
					local a = i * 2.4
					local d = (0.15 + 0.03 * i) * s
					self:_drip(
						one.x + cos(a) * d,
						one.floor + 0.7 * s,
						one.z + sin(a) * d,
						0.035 * s,
						PETALS[i % #PETALS + 1],
						false,
						now
					)
				end
			end
		end
	elseif act == "doze" then
		lift = 0.03 * s * min(1, (now - self.meadowAt) * 2)
	end
	self.meadow:At(
		CFrame.new(one.x, one.floor + lift, one.z) * CFrame.Angles(0, one.r, 0),
		s,
		Vector3.new(1, puff, 1)
	)
end

function Perch:Step(list, now: number)
	self:_mound(list, now)
	self:_wet(now)
	self:_knit(list, now)
	if now > self.looked then
		self.looked = now + 1
		self:_sew()
	end
end

function Perch:Stats(): any
	local things = 0
	for _ in self.on do
		things += 1
	end
	return { aloft = things, pictures = #self.pictures, drops = #self.drops, scarves = #self.scarves }
end

return Perch
