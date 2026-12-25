--[[
	Lining: the room under the quilt as one sees it. A low tent of padded cloth with the light of outside in its seams, on the striped mattress;
	stuffing in drifts, a red thread as the street, pockets that turn out what somebody lost, and the knot the thread belongs to; of its three ends
	the one that comes next cannot keep still.

	  Lining.new(ctx) -> lining
	  lining:Go(inside)                    builds it and puts her on its floor; or takes all of it away
	  lining:Step(dt, now, at, drawn)      drawn = { [cord id] = Cord }
	  lining:Fact(fact)                    pocket, knot
	  lining:Slit(out, now)                the zip from outside: a gap of light, as far as it is open
	  lining:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Shared = ReplicatedStorage.Systems.Plush
local Config = require(Shared.Config)
local Rules = require(Shared.Lining)
local LINING = Config.LINING

local REDS = { Color3.fromRGB(196, 58, 72), Color3.fromRGB(170, 44, 62), Color3.fromRGB(214, 84, 84) }
local GLOW, CREAM = Color3.fromRGB(255, 150, 96), Color3.fromRGB(255, 240, 214)
local TICKING, STRIPE, THREAD =
	Color3.fromRGB(255, 222, 176), Color3.fromRGB(112, 168, 236), Color3.fromRGB(226, 40, 66)
local EAVE, RIDGE = 34, 47 -- the tent: so high over the mattress at the walls and in the middle; a panel is 44 long
local PAD = 21 -- a square of the padding
local WALL = 60 -- as wide is a wall of land
local SLITS = 9
local V, sin = Vector3.new, math.sin

local Lining = {}
Lining.__index = Lining

function Lining.new(ctx: any): any
	return setmetatable(
		{ ctx = ctx, parts = {}, kit = {}, pets = {}, slits = {}, lost = {}, inside = false, shift = 0 },
		Lining
	)
end

local function part(colour: Color3, material: Enum.Material, size: Vector3, at: CFrame, round: boolean?): Part
	local it = Instance.new("Part")
	it.Anchored, it.CanCollide, it.CanTouch, it.CanQuery, it.CastShadow = true, false, false, false, false
	it.Material, it.Color, it.Size, it.CFrame = material, colour, size, at
	if round then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = it
	end
	return it
end

local function place(x: number, up: number, z: number): Vector3
	return V(Config.LAND.x + x, LINING.y + up, Config.LAND.z + z)
end

function Lining:_add(it: Part): Part
	it.Parent = workspace
	table.insert(self.parts, it)
	return it
end

function Lining:_putAt(name: string, at: CFrame, scale: number): any
	local thing = self.ctx.World.Kit:Put("plush/" .. name, at, { scale = scale })
	table.insert(self.kit, thing)
	return thing
end

function Lining:_put(name: string, at: Vector3, turn: number, scale: number): any
	return self:_putAt(name, CFrame.new(at) * CFrame.Angles(0, turn, 0), scale)
end

function Lining:_pad(at: Vector3, out: Vector3, n: number)
	-- A cushion that stands out of the wall; between two of them the light comes through.
	local look = if math.abs(out.Y) > 0.9
		then CFrame.lookAlong(at, out, Vector3.xAxis)
		else CFrame.lookAlong(at, out)
	self:_add(part(REDS[n % 3 + 1], Enum.Material.Fabric, V(PAD * 1.12, PAD * 1.12, 9), look, true))
end

function Lining:_build()
	local W, E = LINING.west, LINING.east
	local middle, long = (W + E) / 2, E - W
	local fabric, neon = Enum.Material.Fabric, Enum.Material.Neon
	-- What she walks on is the mattress of the bed: cream with blue stripes, so that everything red is quilt.
	self:_add(part(TICKING, fabric, V(long + 20, 4, LINING.half * 2 + 12), CFrame.new(place(middle, -2, 0))))
	for i = -3, 3 do
		self:_add(part(STRIPE, fabric, V(long + 20, 0.2, 4.4), CFrame.new(place(middle, 0, i * 13))))
		self:_add(part(STRIPE, fabric, V(long + 20, 0.2, 0.8), CFrame.new(place(middle, 0, i * 13 + 4))))
	end
	-- The walls are land's: padding with the warm light of outside between the pads. Edge to edge along both sides, and one at each end.
	local count = math.ceil(long / WALL)
	for i = 0, count - 1 do
		local x = W + (i + 0.5) * long / count
		for _, side in { -1, 1 } do
			self:_put(
				"lining_wall",
				place(x, -1, side * (LINING.half + 4)),
				if side > 0 then math.pi else 0,
				1.02
			)
		end
	end
	self:_put("lining_wall", place(W - 4, -1, 0), math.pi / 2, 1.5)
	self:_put("lining_wall", place(E + 4, -1, 0), -math.pi / 2, 1.5)
	-- The same cloth leans from both walls to the ridge, and along the ridge runs the widest seam with the most light.
	local up = V(0, RIDGE - EAVE, LINING.half).Unit
	for i = 0, count - 1 do
		local x = W + (i + 0.5) * long / count
		for _, side in { -1, 1 } do
			local rise = V(0, up.Y, -side * up.Z)
			local look = V(0, -up.Z, -side * up.Y) -- down into the room
			self:_putAt(
				"lining_wall",
				CFrame.fromMatrix(place(x, EAVE, side * LINING.half), rise:Cross(look), rise, look),
				1.02
			)
		end
	end
	self:_add(part(GLOW, neon, V(long + 20, 1, 3), CFrame.new(place(middle, RIDGE - 1, 0))))
	for x = W + 6, E - 6, 9 do
		self:_add(
			part(
				CREAM,
				fabric,
				V(1.5, 1.5, 11),
				CFrame.new(place(x, RIDGE - 2.5, 0)) * CFrame.Angles(0, 0.25 * sin(x * 2.3), 0),
				true
			)
		)
	end
	local n = 0
	for j = -1.5, 1.5 do
		for k = 0, 1 do
			n += 1
			-- The wall with the knot in it: the gap stays free.
			local z = Rules.street(LINING.knot) + (j + (if j > 0 then 1 else -1) * 0.02) * PAD
			if k == 1 or math.abs(j) > 1 then
				self:_pad(place(LINING.knot, 9 + k * PAD, z), V(1, 0, 0), n)
				self:_pad(place(LINING.knot, 9 + k * PAD, z), V(-1, 0, 0), n)
			end
		end
	end
	for _, drift in LINING.drifts do
		self:_put("lint_drift", place(drift.x, 0, drift.z), drift.x, drift.r * 2 / 15)
	end
	-- The street: one fat stitch behind the other, all of one red thread that ends in the knot.
	for x = W + 6, E - 6, 6.5 do
		local a, b = place(x - 1.8, 0.2, Rules.street(x - 1.8)), place(x + 1.8, 0.2, Rules.street(x + 1.8))
		self:_add(part(THREAD, fabric, V(1.7, 1, (b - a).Magnitude + 1), CFrame.lookAt((a + b) / 2, b), true))
	end
	for i = 0, 4 do
		local lamp = self:_add(part(GLOW, neon, Vector3.one, CFrame.new(place(E - 20 - i * 65, 26, 0))))
		lamp.Transparency = 1
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows = GLOW, 60, 1.5, false
		light.Parent = lamp
	end
	-- Daylight at both ends: the zip, and a gap under her chin.
	for _, at in { place(E - 5, 9, 0), place(W + 5, 9, Rules.street(W + 4)) } do
		local gap = self:_add(part(CREAM, neon, V(2, 30, 15), CFrame.new(at), true)) -- before the pads, or they hide it
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows = CREAM, 44, 1.2, false
		light.Parent = gap
	end
	for _, row in Config.Cords do
		if row.does == "pocket" then
			local side = if row.z > 0 then 1 else -1
			self:_put(
				"pocket",
				place(row.x, 1, side * (LINING.half - 1)),
				if side > 0 then math.pi else 0,
				1.25
			)
		end
	end
	self.knot = self:_put("lining_knot", place(LINING.knot, 0, Rules.street(LINING.knot)), math.pi / 2, 1.5)
end

function Lining:_empty()
	for _, it in self.parts do
		it:Destroy()
	end
	for _, it in self.kit do
		self.ctx.World.Kit:Drop(it)
	end
	for _, it in self.lost do
		self.ctx.World.Kit:Drop(it.thing)
	end
	for _, it in self.pets do
		it.pet:Destroy()
	end
	table.clear(self.parts)
	self.kit, self.lost, self.pets, self.knot = {}, {}, {}, nil
end

function Lining:Go(inside: boolean)
	if inside == self.inside then
		return
	end
	self.inside = inside
	local ctx = self.ctx
	local Land, Mount = ctx:Get("Land"), ctx:Get("Mount")
	if not inside then
		Mount:World(nil)
		Land:Roof("lining", nil)
		self:_empty()
		return
	end
	local x, z = Config.at((LINING.west + LINING.east) / 2, 0)
	Land:Roof("lining", { x = x, z = z, r = 170, low = LINING.y - 6, high = LINING.y + RIDGE + 8 })
	Mount:World(Rules.world(function()
		local knot = ctx.Store:Get("global.Plush.knot")
		return knot and knot.loose or 0
	end))
	self:_build()
	ctx.Stage.Sound:Play("poof", {})
end

function Lining:Step(_dt: number, now: number, _at: Vector3, drawn: any)
	if not self.inside then
		return
	end
	local knot = self.ctx.Store:Get("global.Plush.knot") or { seed = 1, loose = 0 }
	local loose = knot.loose
	self.shift += (loose - self.shift) * 0.12
	if self.knot then
		-- Each turn it gets smaller; loose, it lies beside the street.
		local size = math.max(1 - self.shift * 0.3, 0.12)
		self.knot:ScaleTo(1.5 * size)
		local aside = math.max(0, self.shift - 2.4) * 22
		self.knot:PivotTo(
			CFrame.new(place(LINING.knot, 0, Rules.street(LINING.knot) + aside))
				* CFrame.Angles(0, math.pi / 2 + self.shift * 2.2, sin(now * 1.7) * 0.03)
		)
	end
	local next = if loose < 3 then Rules.order(knot.seed)[loose + 1] else 0
	for n = 1, 3 do
		local cord = drawn["knot_" .. n]
		if cord and n == next and sin(now * 1.6) > 0.2 then
			cord:Wiggle()
		end
	end
	for i = #self.lost, 1, -1 do
		local it = self.lost[i]
		local t = now - it.since
		if t > 25 then
			self.ctx.World.Kit:Drop(it.thing)
			table.remove(self.lost, i)
		else
			-- Out of the pocket in a bow, one hop, then it lies there and turns.
			local go = math.min(t / 0.6, 1)
			local up = 8 * (1 - go)
				+ 7 * sin(go * math.pi)
				+ math.max(0, sin((t - 0.6) * 9) * math.exp(-(t - 0.6) * 4) * 3)
			it.thing:PivotTo(CFrame.new(it.from:Lerp(it.to, go) + V(0, up, 0)) * CFrame.Angles(0, t * 0.8, 0))
		end
	end
	for i = #self.pets, 1, -1 do
		if now - self.pets[i].since > 25 then
			self.pets[i].pet:Destroy()
			table.remove(self.pets, i)
		end
	end
end

function Lining:Fact(fact: any)
	if not self.inside then
		return
	end
	local ctx = self.ctx
	local row = Config.ById[(if fact.what == "pocket" then "pocket_" else "knot_") .. fact.n]
	local at = place(row.x, row.up, row.z)
	if fact.what == "knot" then
		ctx.Stage.Sound:Play(if fact.good then "unwrap" else "nope", { at = at })
		ctx.Stage.Fx:Burst(if fact.good then "sparkle" else "dust", at, { size = 2 })
		return
	end
	local side = if row.z > 0 then 1 else -1
	local from, to = place(row.x, 0, row.z), place(row.x, 0.4, row.z - side * 12)
	local what = Rules.inside(ctx:Now() // Lands.DAY)[fact.n]
	ctx.Stage.Sound:Play("pop", { at = at })
	ctx.Stage.Fx:Burst("feathers", at, { size = 1.4 })
	if what.line then
		-- Three of them, still warm, and not yet quite awake.
		for i = -1, 1 do
			local pet =
				ctx.Critters.New({ line = what.line, form = 1, size = 1.7, stuff = "plush", still = true })
			pet:Place(CFrame.lookAlong(to + V(i * 2.6, 0, 0), V(0, 0, -side)))
			pet:Do(if i == 0 then "cheer" else "shy", { seconds = 2 })
			table.insert(self.pets, { pet = pet, since = ctx:Now() })
		end
		ctx.Stage.Sound:Voice(what.line, "yawn", { kg = 2 })
	else
		table.insert(self.lost, {
			thing = ctx.World.Kit:Put(what.recipe, CFrame.new(from), { scale = what.scale }),
			from = from,
			to = to,
			since = ctx:Now(),
		})
	end
end

-- From outside: warm light where the zip stands open, wide in the middle like an eye.
function Lining:Slit(out: number, now: number)
	if out < 0.03 or self.inside then
		for _, it in self.slits do
			it:Destroy()
		end
		table.clear(self.slits)
		return
	end
	local Land = self.ctx:Get("Land")
	local x0, x1 = Rules.mouth(out)
	local long = (x1 - x0) / SLITS
	for i = 1, SLITS do
		local it = self.slits[i]
		if not it then
			it = part(GLOW, Enum.Material.Neon, Vector3.one, CFrame.new(), true)
			it.Parent = workspace
			self.slits[i] = it
			if i == 5 then
				local light = Instance.new("PointLight")
				light.Color, light.Range, light.Brightness, light.Shadows = GLOW, 50, 2, false
				light.Parent = it
			end
		end
		local share = (i - 0.5) / SLITS
		local a, b = x0 + (i - 1) * long, x0 + i * long
		local z = Config.ById.zip.z
		local ax, az = Config.at(a, z)
		local bx, bz = Config.at(b, z)
		local from, to = V(ax, Land:Floor(ax, az), az), V(bx, Land:Floor(bx, bz), bz)
		local wide = LINING.slit
			* 2
			* sin(share * math.pi) ^ 0.6
			* math.min(1, out * 1.6)
			* (1 + 0.04 * sin(now * 2 + i))
		it.Size = V(wide, 2.2, (to - from).Magnitude * 1.5)
		it.CFrame = CFrame.lookAt((from + to) / 2, to)
	end
end

function Lining:Destroy()
	self:Go(false)
	self:Slit(0, 0)
end

return Lining
