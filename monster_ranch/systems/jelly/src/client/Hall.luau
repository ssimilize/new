--[[
	Hall: Under the Bell, for whoever is in it. Built when I come in, gone when I am out; the rules are shared/Bell.

		local hall = Hall.new(ctx)
		hall:Swallow(at, fell, beat) -> boolean         I have come down on her mouth: does she take me?
		hall:Step(at, beat)
		hall:Under(x, z, top) -> y, recipe | nil        nil: I am not in there
		hall:Aim(what) -> { x, y, z, high } | nil       a pearl touched in time throws me to the next one
		hall:In() -> boolean                            hall:Clear()
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Jelly
local Bell = require(Shared.Bell)
local Clock = require(Shared.Clock)
local Place = require(Shared.Place)

local Hall = {}
Hall.__index = Hall

local V, CF = Vector3.new, CFrame.new
local BASE = CF(Place.X, Bell.Y, Place.Z)
local SIDES = 16
local WALL, FLOOR, ROOF =
	Color3.fromRGB(120, 52, 190), Color3.fromRGB(255, 120, 196), Color3.fromRGB(70, 30, 140)
local PEARL, CRACKED, NEXT =
	Color3.fromRGB(255, 236, 246), Color3.fromRGB(180, 120, 200), Color3.fromRGB(255, 226, 110)
local DOOR = V(math.sin(Bell.DOOR) * (Bell.R - 3), 0, math.cos(Bell.DOOR) * (Bell.R - 3))

function Hall.new(ctx: any): any
	return setmetatable({ ctx = ctx, inside = false, run = Bell.new(), at = 0, asked = false }, Hall)
end

function Hall:In(): boolean
	return self.inside
end

-- Is this place under the bell?
function Hall:Here(at: Vector3): boolean
	return at.Y < Bell.Y + Bell.HIGH + 40 and (at.X - Place.X) ^ 2 + (at.Z - Place.Z) ^ 2 < (Bell.R + 20) ^ 2
end

function Hall:_ask(name: string)
	if self.asked then
		return
	end
	self.asked = true
	task.spawn(function()
		local ok = self.ctx.Net:Request(name)
		if ok and name == "Bubble" then
			self.ctx.Stage.Sound:Play("cheer", {})
		end
		task.wait(1)
		self.asked = false
	end)
end

function Hall:Swallow(at: Vector3, fell: number, beat: number): boolean
	local mouth = Place.MOUTH
	if
		self.inside
		or (at.X - mouth.x) ^ 2 + (at.Z - mouth.z) ^ 2 > mouth.r * mouth.r
		or not Bell.swallows(self.ctx:Get("Mount"):Size(), fell, beat)
	then
		return false
	end
	self:_ask("Swallow")
	return true
end

function Hall:_under(x: number, y: number, z: number): (number, string, number?)
	for n, one in Bell.PEARLS do
		if
			one.y <= y
			and not Bell.gone(self.run, n)
			and (x - one.x) ^ 2 + (z - one.z) ^ 2 < Bell.WIDE * Bell.WIDE
		then
			return one.y, "jelly/pearl", n
		end
	end
	return 0, "jelly/hall", nil
end

function Hall:Under(x: number, z: number, top: number): (number?, string?)
	if not self.inside then
		return nil, nil
	end
	local y, recipe = self:_under(x - Place.X, top - Bell.Y, z - Place.Z)
	return Bell.Y + y, recipe
end

function Hall:Aim(what: any): any
	if not self.inside then
		return nil
	elseif what.recipe ~= "jelly/pearl" then
		return nil
	end
	local n = Bell.pearl(what.x - Place.X, what.y - Bell.Y, what.z - Place.Z)
	local to = n and Bell.touch(self.run, n, what.tapped)
	if not to then
		return nil
	end
	self.at = to
	local one = Bell.PEARLS[to] or Bell.BUBBLE
	return { x = Place.X + one.x, y = Bell.Y + one.y, z = Place.Z + one.z, high = Bell.Y + one.y - what.y + 9 }
end

function Hall:_world(): any
	return {
		inside = true,
		ground = function(): number
			return Bell.Y
		end,
		floor = function(x: number, z: number, top: number): (number?, any)
			local y, recipe = self:_under(x - Place.X, top - Bell.Y, z - Place.Z)
			if recipe == "jelly/pearl" then
				return Bell.Y + y, { id = "jelly_pearl", recipe = recipe }
			end
			return nil, nil
		end,
		push = function(x: number, z: number, r: number): (number, number, any, number)
			local dx, dz = x - Place.X, z - Place.Z
			local far, most = math.sqrt(dx * dx + dz * dz), Bell.R - r
			if far <= most then
				return x, z, nil, 0
			end
			return Place.X + dx / far * most,
				Place.Z + dz / far * most,
				{ id = "jelly_hall", recipe = "jelly/bell" },
				far - most
		end,
		roof = function(): (number, any)
			return Bell.Y + Bell.HIGH, nil
		end,
	}
end

local function part(name: string, size: Vector3, cframe: CFrame, colour: Color3, material: Enum.Material): any
	local one = Instance.new("Part")
	one.Name, one.Anchored, one.CanCollide, one.CanQuery, one.CanTouch = name, true, false, false, false
	one.CastShadow, one.Size, one.CFrame, one.Color, one.Material = false, size, cframe, colour, material
	one.Parent = workspace
	return one
end

function Hall:_build()
	local Kit = self.ctx.World.Kit
	local wide = 2 * (Bell.R + 4) * math.tan(math.pi / SIDES) + 0.5
	self.parts, self.pearls, self.things = {}, {}, {}
	local plain, glow = Enum.Material.SmoothPlastic, Enum.Material.Neon
	local across = 2 * Bell.R + 14
	table.insert(self.parts, part("Hall", V(across, 2, across), BASE * CF(0, -1, 0), FLOOR, plain))
	table.insert(self.parts, part("Hall", V(across, 2, across), BASE * CF(0, Bell.HIGH, 0), ROOF, plain))
	for side = 1, SIDES do
		local wall = BASE * CFrame.Angles(0, side / SIDES * 2 * math.pi, 0) * CF(0, Bell.HIGH / 2, Bell.R + 5)
		table.insert(
			self.parts,
			part("Hall", V(wide, Bell.HIGH, 2), wall, WALL:Lerp(ROOF, side % 2 * 0.35), plain)
		)
	end
	for n, one in Bell.PEARLS do
		local size = Bell.WIDE * 1.5
		local pearl =
			part("Pearl", V(size, size, size), BASE * CF(one.x, one.y - size / 2, one.z), PEARL, plain)
		pearl.Shape = Enum.PartType.Ball
		pearl.Reflectance = 0.12
		self.pearls[n] = pearl
		table.insert(self.parts, pearl)
	end
	local lamp = part("HallLamp", V(3, 3, 3), BASE * CF(0, Bell.BUBBLE.y, 0), NEXT, glow)
	lamp.Shape = Enum.PartType.Ball
	local light = Instance.new("PointLight")
	light.Range, light.Brightness, light.Color, light.Parent = 60, 2, NEXT, lamp
	table.insert(self.parts, lamp)
	local top = Bell.BUBBLE
	table.insert(
		self.things,
		Kit:Put("jelly/bubble", BASE * CF(0, top.y, 0), { scale = 2 * top.r / 40, shadow = false })
	)
	table.insert(self.things, Kit:Put("jelly/star", BASE * CF(0, top.y, 0), { scale = 2.4, shadow = false }))
	table.insert(
		self.things,
		Kit:Put(
			"jelly/mouse_door",
			BASE * CF(DOOR) * CFrame.Angles(0, Bell.DOOR + math.pi, 0),
			{ scale = 3, shadow = false }
		)
	)
	for arm = 1, 5 do
		local a = arm / 5 * 2 * math.pi + 0.3
		table.insert(
			self.things,
			Kit:Put(
				"jelly/tentacle",
				BASE * CF(math.sin(a) * 62, Bell.HIGH - 4, math.cos(a) * 62) * CFrame.Angles(0, a, 0),
				{ scale = 1.4, shadow = false }
			)
		)
	end
end

function Hall:Step(at: Vector3, beat: number)
	local inside = self:Here(at)
	if inside ~= self.inside then
		if inside then
			self.inside, self.at, self.run = true, 1, Bell.new()
			-- a room: no rain falls in here
			self.ctx:Get("Land"):Roof("jelly_hall", {
				x = Place.X,
				z = Place.Z,
				r = Bell.R + 6,
				low = Bell.Y - 2,
				high = Bell.Y + Bell.HIGH,
			})
			self:_build()
			self.ctx:Get("Mount"):World(self:_world())
			self.ctx.Stage.Sound:Play("breath", { pitch = 0.6 })
		else
			self:Clear()
		end
	end
	if not inside then
		return
	end
	local pulse = 0.5 + 0.5 * Clock.pulse(beat)
	for n, pearl in self.pearls do
		local missed = self.run.missed[n] or 0
		pearl.Transparency = if missed >= 2 then 1 else 0
		pearl.Color = if missed == 1 then CRACKED elseif n == self.at then PEARL:Lerp(NEXT, pulse) else PEARL
	end
	local mine = at - BASE.Position
	if mine.Y < 1 and next(self.run.missed) then
		Bell.floor(self.run)
		self.at = 1
	end
	local top = Bell.BUBBLE
	if (mine - V(top.x, top.y, top.z)).Magnitude < top.r then
		self:_ask("Bubble")
	elseif (mine - DOOR).Magnitude < 12 then
		self:_ask("Out")
	end
end

function Hall:Clear()
	if self.inside then
		self.inside = false
		self.ctx:Get("Mount"):World(nil)
		self.ctx:Get("Land"):Roof("jelly_hall", nil)
	end
	if self.parts then
		for _, one in self.parts do
			one:Destroy()
		end
		for _, thing in self.things do
			self.ctx.World.Kit:Drop(thing)
		end
		self.parts, self.pearls, self.things = nil, nil, nil
	end
end

return Hall
