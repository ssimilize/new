--[[
	Bits: the small parts that several stories need.

		Bits.bar(parent, colour) -> Part                 a smooth box nobody can touch
		Bits.span(part, from, to, wide)                  the box as a piece of thread between two points
		Bits.finger(parent, key, natural) -> Part        what a ray of the finger meets, so that a thing of the story can be sized (big)

		local rope = Bits.rope(parent, colour, pieces)   a thread that sags
		rope:At(from, to, { wide, sag, veil? })          rope:Destroy()

		local things = Bits.things(Kit, parent)          things of the Kit by a name of their own
		things:Put(name, recipe, colour?) -> Thing       made when it is not there yet, or has another colour
		things:Drop(name)      things:Only(prefix)       takes away one, or all whose name begins so
		things.list                                      things:Clear()
]]

local Thing = require(script.Parent.Minute.Thing)

local V = Vector3.new

local Bits = {}

function Bits.bar(parent: Instance, colour: Color3): Part
	local part = Instance.new("Part")
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.Material, part.Color = Enum.Material.SmoothPlastic, colour
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

function Bits.span(part: Part, from: Vector3, to: Vector3, wide: number)
	local long = (to - from).Magnitude
	part.Size = V(wide, wide, math.max(0.1, long + wide * 0.5))
	if long > 0.05 then
		part.CFrame = CFrame.lookAt(from:Lerp(to, 0.5), to)
	end
end

function Bits.finger(parent: Instance, key: string, natural: number): Part
	local part = Bits.bar(parent, Color3.new(1, 1, 1))
	part.Name, part.Transparency, part.CastShadow, part.CanQuery = key, 1, false, true
	part:SetAttribute("Body", key)
	part:SetAttribute("Natural", natural)
	return part
end

local Rope = {}
Rope.__index = Rope

function Bits.rope(parent: Instance, colour: Color3, pieces: number): any
	local rope = setmetatable({ bars = {} }, Rope)
	for i = 1, pieces do
		rope.bars[i] = Bits.bar(parent, colour)
	end
	return rope
end

function Rope:At(from: Vector3, to: Vector3, how: any)
	local count = #self.bars
	local last = from
	for i, part in self.bars do
		local k = i / count
		local at = from:Lerp(to, k) - V(0, how.sag * 4 * k * (1 - k), 0)
		Bits.span(part, last, at, how.wide)
		part.Transparency = how.veil or 0
		last = at
	end
end

function Rope:Destroy()
	for _, part in self.bars do
		part:Destroy()
	end
end

local Things = {}
Things.__index = Things

function Bits.things(Kit: any, parent: Instance): any
	return setmetatable({ kit = Kit, parent = parent, list = {}, tones = {} }, Things)
end

function Things:Put(name: string, recipe: string, colour: Color3?): any
	if self.list[name] and self.tones[name] ~= colour then
		self:Drop(name)
	end
	if not self.list[name] then
		self.list[name] = Thing.new(self.kit, recipe, self.parent, { colour = colour, shadow = true })
		self.tones[name] = colour
	end
	return self.list[name]
end

function Things:Drop(name: string)
	if self.list[name] then
		self.list[name]:Destroy()
		self.list[name], self.tones[name] = nil, nil
	end
end

function Things:Only(prefix: string)
	for name in table.clone(self.list) do
		if string.sub(name, 1, #prefix) == prefix then
			self:Drop(name)
		end
	end
end

function Things:Clear()
	self:Only("")
end

return Bits
