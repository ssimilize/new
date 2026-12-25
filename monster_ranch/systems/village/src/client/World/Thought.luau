--[[
	Thought: a cloud over a head, and in it what somebody wishes for: the thing itself, and beside it the one who wishes. It always looks
	at the lens and stays as large on the glass from near and from far, so that one can read it from the other end of the ranch, and it
	steps aside from the buttons in the upper corners (Shown.clear).

		local thought = Thought.new(ctx, folder, { recipe | pal = { line, stuff }, thing = 0..1, body = 0..1, doll = look | { line, stuff } })
		thought:Step(dt, at, share)      at = the top of the head; share = 0..1: how nearly it is true (it hops, faster and faster)
		thought:Destroy()                thought.At = where the cloud is
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rig = require(ReplicatedStorage.Systems.Decor.Rig)
local Looks = require(ReplicatedStorage.Systems.Folk.Looks)
local Shown = require(ReplicatedStorage.Systems.Village.Shown)

type Any = any

local Thought = {}
Thought.__index = Thought

local HIGH = 3.7 -- studs of what is drawn at 1
local FLOOR = -1.75 -- where both stand in the cloud
local READ = 30 -- studs: from there on the cloud grows with the distance
local LEAST, MOST = 0.35, 5
local BACK = CFrame.Angles(0, math.pi, 0) -- critters look along -Z

-- How high and wide the parts of a thing are together, seen from their pivot.
local function bounds(parts: { Any }): (number, number, number)
	local low, high, wide = math.huge, -math.huge, 0.1
	for _, one in parts do
		for _, row in one.thing.rows do
			local offset = one.rest * CFrame.new(row.offset.Position * one.scale) * row.offset.Rotation
			local size = row.size * one.scale / 2
			local r, u, l = offset.RightVector, offset.UpVector, offset.LookVector
			local up = math.abs(r.Y) * size.X + math.abs(u.Y) * size.Y + math.abs(l.Y) * size.Z
			local out = math.abs(r.X) * size.X + math.abs(u.X) * size.Y + math.abs(l.X) * size.Z
			low, high = math.min(low, offset.Y - up), math.max(high, offset.Y + up)
			wide = math.max(wide, math.abs(offset.X) + out)
		end
	end
	if low > high then
		return 0, 1, 0.5
	end
	return low, high, wide
end

function Thought.new(ctx: Any, folder: Instance, picture: Any): Any
	local Folk = ctx:Get("Folk")
	local self: Any = setmetatable({
		_ctx = ctx,
		_time = 0,
		_grow = 0,
		_picture = picture,
		_cloud = Folk:Thing("village/thought", folder),
		_things = {},
		_doll = {},
		_side = Vector2.zero,
		At = Vector3.zero,
	}, Thought)
	local id = picture.recipe
	if id then
		local row = Rig.Row(id)
		for _, part in if row then row.parts else { { Shown.kit(id) } } do
			table.insert(self._things, {
				thing = Folk:Thing(if row then Rig.Recipe(row, part) else part[1], folder, {
					colour = part.colour and Color3.fromHex(string.format("%06x", part.colour)),
				}),
				rest = if row then Rig.Rest(part) else CFrame.identity,
				scale = part[8] or 1,
			})
		end
	elseif picture.pal then
		self._pal = self:_critter(folder, picture.pal, picture.thing)
	end
	if picture.body > 0 and picture.doll then
		if type(picture.doll) == "string" then
			local look = Looks[picture.doll]
			self._doll = {
				{ thing = Folk:Thing(look.recipe .. "_head", folder), rest = CFrame.identity, scale = 1 },
			}
		else
			self._mini = self:_critter(folder, picture.doll, picture.body)
		end
	end
	return self
end

function Thought:_critter(folder: Instance, who: Any, share: number): Any
	local critter = self._ctx.Critters.New({
		line = who.line,
		form = 1,
		stuff = who.stuff,
		coat = who.coat or nil,
		size = HIGH * share * 0.9,
		still = true,
		parent = folder,
	})
	return { it = critter, studs = HIGH * share * 0.9, k = 1 }
end

local function stand(parts: { Any }, spot: CFrame, high: number, most: number)
	local low, top, wide = bounds(parts)
	local scale = math.min(high / math.max(0.1, top - low), most / wide)
	for _, one in parts do
		local rest = one.rest
		one.thing:At(
			spot * CFrame.new(rest.X * scale, (rest.Y - low) * scale, rest.Z * scale) * rest.Rotation,
			scale * one.scale
		)
	end
end

local function put(mini: Any, spot: CFrame, k: number)
	if math.abs(k - mini.k) > mini.k * 0.12 then
		mini.k = k
		mini.it:Resize(mini.studs * k, 0.2)
	end
	mini.it:Place(spot)
end

-- So far it has to go to the side or down, for the buttons: not in one jump.
function Thought:_aside(camera: any, middle: Vector3, k: number, dt: number): Vector3
	local place, glass = camera.CFrame, camera.ViewportSize
	local seen = place:PointToObjectSpace(middle)
	local deep, x, y = -seen.Z, 0, 0
	local high = math.max(1, deep) * math.tan(math.rad(camera.FieldOfView) / 2)
	local wide = high * glass.X / math.max(1, glass.Y)
	if deep > 1 then
		x, y = Shown.clear(seen.X / wide, seen.Y / high, 4 * k / wide, 2.8 * k / high)
	end
	self._side = self._side:Lerp(Vector2.new(x, y), 1 - math.exp(-dt * 8))
	return place.RightVector * (self._side.X * wide) + place.UpVector * (self._side.Y * high)
end

function Thought:Step(dt: number, at: Vector3, share: number)
	self._time += dt * (1 + 2.5 * share)
	self._grow += (1 - self._grow) * (1 - math.exp(-dt * 9))
	local t = self._time
	local camera = workspace.CurrentCamera
	local lens = camera.CFrame.Position
	local far = (lens - at).Magnitude
	local k = math.clamp(far / READ, LEAST, MOST) * self._grow
	local middle = at + Vector3.new(0, (4.9 + 0.12 * math.sin(t * 1.7)) * k, 0)
	middle += self:_aside(camera, middle, k, dt)
	local to = (lens - middle) * Vector3.new(1, 0.6, 1)
	local face = if to.Magnitude > 0.1 then CFrame.lookAt(middle, middle - to) else CFrame.new(middle)
	self.At = middle
	self._cloud:At(face * CFrame.Angles(0, 0, 0.03 * math.sin(t * 1.3)), k)

	local picture = self._picture
	local alone = picture.body == 0
	local hop = math.abs(math.sin(t * 3.2)) * (0.1 + 0.45 * share)
	local left = face * CFrame.new((if alone then 0 else -1.25) * k, FLOOR * k, 0.9 * k)
	local right = face * CFrame.new(1.95 * k, (FLOOR + hop) * k, 1.0 * k)
	local sway = CFrame.Angles(0, 0.35 * math.sin(t * 0.8), 0)
	if self._pal then
		put(self._pal, left * sway * BACK, k)
	else
		stand(self._things, left * sway, HIGH * picture.thing * k, 1.75 * k)
	end
	if self._mini then
		put(self._mini, right * BACK, k)
	elseif #self._doll > 0 then
		stand(self._doll, right, HIGH * picture.body * k, 1.3 * k)
	end
end

function Thought:Destroy()
	self._cloud:Destroy()
	for _, list in { self._things, self._doll } do
		for _, one in list do
			one.thing:Destroy()
		end
	end
	for _, mini in { self._pal or false, self._mini or false } do
		if mini then
			mini.it:Destroy()
		end
	end
end

return Thought
