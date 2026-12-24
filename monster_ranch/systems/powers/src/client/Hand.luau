--!native
--[[
	Hand: draws in the world, from a pool. Say in every frame what is there; what is not said again goes by itself.

		local hand = Hand.new({ kit, fx, parent })
		hand:Rope(key, points, thick, colour, see?)          light through points
		hand:Bolt(key, from, to, wild, thick, colour, pieces?)     jumps 22 times a second, as lightning does
		hand:Hoop(key, cframe, radius, thick, colour, pieces?, see?)   flat on the plane x, y of the cframe
		hand:Ball(key, position, radius, colour, look?)      look = { material, see = transparency, solid }
		hand:Disc(key, cframe, radius, thick, colour, look?) its face looks along y of the cframe
		hand:Toy(key, recipe, cframe, scale, colour?)        a thing of the kit
		hand:Loop(key, effect, position, size, colour?, ground?)   an effect of Stage.Fx that stays
		hand:Step(dt)      after all shows of a frame: moves everything at once, takes back what nobody drew
		hand:Count() -> parts out, things out                hand:Clear()

	STREAKS and FORMS are hard limits: beyond them a show is thinner, never the frame longer.
]]

local Workspace = game:GetService("Workspace")

local Glow = require(game:GetService("ReplicatedStorage").Packages.Craft.Glow)

local Hand = {}
Hand.__index = Hand

local STREAKS, FORMS, TOYS, LOOPS = 130, 44, 34, 8
local REST = 6 -- seconds until the last particle of a loop is gone
local AWAY = CFrame.new(0, -5000, 0)
local FLAT = CFrame.Angles(0, 0, math.pi / 2) -- a cylinder lies along x

local noise, sin, cos, floor, pi = math.noise, math.sin, math.cos, math.floor, math.pi

function Hand.new(options: any): any
	local folder = Instance.new("Folder")
	folder.Name = "Powers"
	folder.Parent = options.parent or Workspace
	return setmetatable({
		kit = options.kit,
		fx = options.fx,
		folder = folder,
		time = 0,
		_frame = 0,
		_things = {}, -- [key] = { frame, streaks | form | toy | loop }
		_idle = {}, -- streaks
		_forms = {}, -- balls and discs nobody uses
		_hosts = {}, -- of loops that ended: { host, free = when it may be used again }
		_made = 0,
		_built = 0,
		_toys = 0,
		_loops = 0,
		_parts = {},
		_cframes = {},
		_moved = 0,
		_was = 0,
	}, Hand)
end

local function plain(folder: any, name: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow =
		true, false, false, false, false
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.CFrame = AWAY
	part.Parent = folder
	return part
end

function Hand:_move(part: any, cframe: CFrame)
	local count = self._moved + 1
	self._moved = count
	self._parts[count], self._cframes[count] = part, cframe
end

function Hand:_entry(key: string, make: () -> any): any
	local entry = self._things[key]
	if not entry then
		entry = make()
		if not entry then
			return nil
		end
		self._things[key] = entry
	end
	entry.frame = self._frame
	return entry
end

function Hand:_streak(): any
	local free = table.remove(self._idle)
	if free then
		return free
	elseif self._made >= STREAKS then
		return nil
	end
	self._made += 1
	local part = plain(self.folder, "Streak")
	part.Material = Enum.Material.Neon
	return { part = part, size = Vector3.zero, see = 0 }
end

function Hand:Rope(key: string, points: { Vector3 }, thick: number, colour: Color3, see: number?)
	local entry = self:_entry(key, function()
		return { streaks = {} }
	end)
	local list, count = entry.streaks, #points - 1
	for index = 1, count do
		local one = list[index]
		if not one then
			one = self:_streak()
			if not one then
				return
			end
			list[index] = one
		end
		local a, b = points[index], points[index + 1]
		local far = (b - a).Magnitude
		if far < 0.01 then
			self:_move(one.part, AWAY)
			continue
		end
		if one.colour ~= colour then
			one.colour = colour
			one.part.Color = Glow.colour(colour, true)
		end
		local through = see or 0
		if math.abs(one.see - through) > 0.04 or (through == 0 and one.see ~= 0) then
			one.see = through
			one.part.Transparency = through
		end
		local long, was = far + thick * 0.6, one.size
		if math.abs(was.X - thick) > thick * 0.06 or math.abs(was.Z - long) > long * 0.04 then
			one.size = Vector3.new(thick, thick, long)
			one.part.Size = one.size
		end
		self:_move(one.part, CFrame.lookAt((a + b) / 2, b))
	end
	for index = count + 1, #list do
		self:_move(list[index].part, AWAY)
	end
end

function Hand:Bolt(
	key: string,
	from: Vector3,
	to: Vector3,
	wild: number,
	thick: number,
	colour: Color3,
	pieces: number?
)
	local count = pieces or 6
	local tick = floor(self.time * 22)
	local along = to - from
	local aside = along:Cross(Vector3.yAxis)
	aside = if aside.Magnitude > 0.01 then aside.Unit else Vector3.xAxis
	local up = if along.Magnitude > 0.01 then aside:Cross(along).Unit else Vector3.yAxis
	local seed = #key * 7.3 + (string.byte(key, #key) :: number) * 1.7
	local points = table.create(count + 1)
	for index = 0, count do
		local u = index / count
		local off = wild * sin(u * pi) ^ 0.5 * 2
		points[index + 1] = from:Lerp(to, u)
			+ aside * (noise(tick * 3.7, index * 5.3, seed) * off)
			+ up * (noise(tick * 3.7, index * 5.3, seed + 40) * off)
	end
	self:Rope(key, points, thick * (if tick % 3 == 0 then 0.6 else 1), colour)
end

function Hand:Hoop(
	key: string,
	cframe: CFrame,
	radius: number,
	thick: number,
	colour: Color3,
	pieces: number?,
	see: number?
)
	local count = pieces or 14
	local points = table.create(count + 1)
	for index = 0, count do
		local a = index / count * 2 * pi
		points[index + 1] = cframe * Vector3.new(cos(a) * radius, sin(a) * radius, 0)
	end
	self:Rope(key, points, thick, colour, see)
end

function Hand:_form(key: string, shape: string, look: any): any
	return self:_entry(key, function()
		local shelf = self._forms
		local part = table.remove(shelf)
		if not part then
			if self._built >= FORMS then
				return nil
			end
			self._built += 1
			part = plain(self.folder, "Form")
		end
		part.Shape = (Enum.PartType :: any)[shape]
		part.Material = (Enum.Material :: any)[look.material or "SmoothPlastic"]
		part.CanCollide = look.solid == true
		part.CanQuery = look.solid == true
		return { form = part, size = Vector3.zero, material = look.material }
	end)
end

function Hand:_shape(entry: any, size: Vector3, cframe: CFrame, colour: Color3, see: number)
	local part = entry.form
	if (entry.size - size).Magnitude > size.Magnitude * 0.02 then
		entry.size = size
		part.Size = size
	end
	if entry.colour ~= colour then
		entry.colour = colour
		part.Color = if entry.material == "Neon" then Glow.colour(colour, true) else colour
	end
	if entry.see ~= see then
		entry.see = see
		part.Transparency = see
	end
	self:_move(part, cframe)
end

local NONE = {}

function Hand:Ball(key: string, at: Vector3, radius: number, colour: Color3, look: any?)
	local how: any = look or NONE
	local entry = self:_form(key, "Ball", how)
	if entry then
		self:_shape(entry, Vector3.one * math.max(0.05, radius * 2), CFrame.new(at), colour, how.see or 0)
	end
end

function Hand:Disc(key: string, cframe: CFrame, radius: number, thick: number, colour: Color3, look: any?)
	local how: any = look or NONE
	local entry = self:_form(key, "Cylinder", how)
	if entry then
		local across = math.max(0.05, radius * 2)
		self:_shape(entry, Vector3.new(thick, across, across), cframe * FLAT, colour, how.see or 0)
	end
end

function Hand:Toy(key: string, recipe: string, cframe: CFrame, scale: number, colour: Color3?)
	local entry = self:_entry(key, function()
		if self._toys >= TOYS or not self.kit:Has(recipe) then
			return nil
		end
		self._toys += 1
		return { recipe = recipe, scale = 0 }
	end)
	if not entry then
		return
	end
	local now = math.max(scale, 0.02)
	-- Size is dear: a thing that grows does so in steps of a twelfth. What was put with another size is put again from the shelf.
	if not entry.toy or math.abs(now - entry.scale) > entry.scale * 0.08 then
		if entry.toy then
			self.kit:Drop(entry.toy)
		end
		entry.scale = now
		entry.toy = self.kit:Put(
			recipe,
			cframe,
			{ scale = now, colour = colour, parent = self.folder, shadow = false }
		)
	else
		entry.toy:PivotTo(cframe)
	end
end

function Hand:Loop(key: string, effect: string, at: Vector3, size: number, colour: Color3?, room: number?)
	local entry = self:_entry(key, function()
		if self._loops >= LOOPS then
			return nil
		end
		self._loops += 1
		-- A host is never destroyed: the emitter of Stage.Fx stays in it until its last particle is gone.
		local host
		for index, one in self._hosts do
			if one.free <= self.time then
				host = table.remove(self._hosts, index).host
				break
			end
		end
		host = host or plain(self.folder, "Host")
		host.Transparency = 1
		host.Size = Vector3.new(room or 0.2, 0.2, room or 0.2)
		host.CFrame = CFrame.new(at)
		return { host = host, loop = self.fx:Loop(effect, host, { size = size, colour = colour }) }
	end)
	if entry then
		self:_move(entry.host, CFrame.new(at))
	end
end

function Hand:_back(entry: any)
	if entry.streaks then
		for _, one in entry.streaks do
			self:_move(one.part, AWAY)
			table.insert(self._idle, one)
		end
	elseif entry.form then
		entry.form.CanCollide, entry.form.CanQuery = false, false
		self:_move(entry.form, AWAY)
		table.insert(self._forms, entry.form)
	elseif entry.recipe then
		self._toys -= 1
		if entry.toy then
			self.kit:Drop(entry.toy)
		end
	elseif entry.loop then
		self._loops -= 1
		entry.loop:Stop()
		table.insert(self._hosts, { host = entry.host, free = self.time + REST })
	end
end

function Hand:Step(dt: number)
	for key, entry in self._things do
		if entry.frame ~= self._frame then
			self._things[key] = nil
			self:_back(entry)
		end
	end
	local count = self._moved
	for index = count + 1, self._was do
		self._parts[index], self._cframes[index] = nil, nil
	end
	self._was, self._moved = count, 0
	if count > 0 then
		Workspace:BulkMoveTo(self._parts, self._cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
	self._frame += 1
	self.time += dt
end

function Hand:Count(): (number, number)
	return self._made + self._built, self._toys
end

function Hand:Clear()
	self._frame += 1
	self:Step(0)
end

return Hand
