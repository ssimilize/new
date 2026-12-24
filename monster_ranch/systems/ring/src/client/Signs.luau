--[[
	Signs: puts the drawings of shared/Kit/Signs up, large and small, as a hand holds up a card. Say in every frame what is
	there; what is not said again is gone by itself. Never more than MOST at once: what comes after that is not drawn.

		local signs = Signs.new(kit, folder)
		signs:Fetch(names)                                   they are wanted soon
		signs:Put(key, "bolt", cframe, scale, see?, colour?) cframe = of the world, its +Z looks at the lens; scale = number or
		                                                     Vector3; see = 0 to 1, how far one sees through it
		signs:Step()        after all of a frame             signs:Count()      signs:Clear()
]]

local Signs = {}
Signs.__index = Signs
Signs.MOST = 36

local HOLD = 240 -- seconds the kit keeps them for us: as long as a fight

function Signs.new(kit: any, folder: any)
	return setmetatable({ kit = kit, folder = folder, up = {}, count = 0, frame = 0 }, Signs)
end

function Signs:Fetch(names: { string })
	local list = {}
	for index, name in names do
		list[index] = "toon/sign_" .. name
	end
	self.kit:Expect(list, HOLD)
end

function Signs:Put(key: string, name: string, frame: CFrame, scale: any, see: number?, colour: Color3?)
	local size: Vector3 = if type(scale) == "number" then Vector3.new(scale, scale, scale) else scale
	if size.X < 0.01 or size.Y < 0.01 or size.Z < 0.001 or (see or 0) > 0.98 then
		return
	end
	local one = self.up[key]
	if one and one.name ~= name then
		self:_drop(key)
		one = nil
	end
	if not one then
		if self.count >= Signs.MOST or not self.kit:Expect("toon/sign_" .. name, HOLD) then
			return
		end
		local part =
			self.kit:Put("toon/sign_" .. name, CFrame.identity, { parent = self.folder, shadow = false })
		if not part:IsA("BasePart") then -- it is here, and still it came plain: another time
			self.kit:Drop(part)
			return
		end
		part.CastShadow = false
		one = { name = name, part = part, home = part.CFrame, size = part.Size, paint = part.Color, see = 0 }
		self.up[key] = one
		self.count += 1
	end
	one.frame = self.frame
	local part = one.part
	part.Size = one.size * size
	part.CFrame = frame * (one.home.Rotation + one.home.Position * size)
	local through = see or 0
	if one.see ~= through then
		one.see = through
		part.Transparency = through
	end
	if one.colour ~= colour then
		one.colour = colour
		local own = one.paint
		part.Color = if colour then Color3.new(own.R * colour.R, own.G * colour.G, own.B * colour.B) else own
	end
end

function Signs:_drop(key: string)
	local one = self.up[key]
	self.up[key] = nil
	self.count -= 1
	one.part.Transparency, one.part.Color = 0, one.paint
	self.kit:Drop(one.part)
end

function Signs:Step()
	for key, one in self.up do
		if one.frame ~= self.frame then
			self:_drop(key)
		end
	end
	self.frame += 1
end

function Signs:Count(): number
	return self.count
end

function Signs:Clear()
	for key in self.up do
		self:_drop(key)
	end
end

return Signs
