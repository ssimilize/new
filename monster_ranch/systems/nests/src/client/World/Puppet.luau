--[[
	Puppet: a few things of the Kit that move as one and can be squashed (from systems/eggs; here the whole can also be any size).

		local puppet = Puppet.new(ctx, folder)
		puppet:Set("shell", "toon/egg", { scale, colour, rigid })     a layer; the same name again replaces it, nil takes it off
		puppet.layers.shell.offset = CFrame                            where it is in the puppet (before the squash)
		puppet:Paint("crack", colour)                                  every piece of a layer that glows
		puppet:Draw(cframe, wide, tall, k?)                            every frame that it moves; k = how large, 1 as made
		puppet:Destroy()

	rigid: is not squashed (a key, a ring).      layers.<id>.grown, .long: larger, taller, for this layer alone
]]

local Puppet = {}
Puppet.__index = Puppet

type Any = any

function Puppet.new(ctx: Any, folder: Any)
	return setmetatable({ _kit = ctx.World.Kit, _folder = folder, layers = {} }, Puppet) :: Any
end

local function gather(layer: Any)
	local thing = layer.thing
	local back = thing:GetPivot():Inverse()
	local list = thing:GetDescendants()
	if thing:IsA("BasePart") then
		table.insert(list, 1, thing)
	end
	local parts = {}
	for _, part in list do
		if part:IsA("BasePart") then
			local offset = back * part.CFrame
			table.insert(parts, {
				part = part,
				size = part.Size,
				at = offset.Position,
				turn = offset.Rotation,
				colour = part.Color,
				neon = part.Material == Enum.Material.Neon,
			})
		end
	end
	layer.parts = parts
	layer.wide, layer.tall = 1, 1
	if layer.light then
		for _, one in parts do
			if one.neon then
				one.part.Color = layer.light
			end
		end
	end
end

function Puppet:Set(id: string, name: string?, options: Any)
	local old = self.layers[id]
	if old then
		old.unwatch()
		self._kit:Drop(old.thing)
		self.layers[id] = nil
	end
	if not name then
		return
	end
	options = options or {}
	local layer: Any = {
		name = name,
		offset = options.offset or CFrame.identity,
		rigid = options.rigid,
		light = options.light,
		grown = 1,
	}
	layer.thing = self._kit:Put(name, self._at or CFrame.new(0, -500, 0), {
		scale = options.scale,
		colour = options.colour,
		parent = self._folder,
	})
	layer.unwatch = self._kit:Watch(layer.thing, function(gone)
		if not gone then
			gather(layer)
		end
	end)
	gather(layer)
	self.layers[id] = layer
	return layer
end

function Puppet:Paint(id: string, colour: Color3)
	local layer = self.layers[id]
	if layer then
		layer.light = colour
		for _, one in layer.parts do
			if one.neon then
				one.part.Color = colour
			end
		end
	end
end

-- share: how bright, 1 = as it was painted
function Puppet:Shade(id: string, share: number)
	local layer = self.layers[id]
	for _, one in layer and layer.parts or {} do
		local c = one.colour
		one.part.Color = Color3.new(c.R * share, c.G * share, c.B * share)
	end
end

-- As if a coloured light lay on it: white = as it was painted
function Puppet:Tint(id: string, colour: Color3)
	local layer = self.layers[id]
	for _, one in layer and layer.parts or {} do
		local c = one.colour
		one.part.Color = Color3.new(c.R * colour.R, c.G * colour.G, c.B * colour.B)
	end
end

function Puppet:Draw(cframe: CFrame, wide: number, tall: number, k: number?)
	self._at = cframe
	local large = k or 1
	for _, layer in self.layers do
		local grown = layer.grown * large
		local w, t = if layer.rigid then grown else wide * grown, if layer.rigid then grown else tall * grown
		t *= layer.long or 1
		local offset = layer.offset
		local place = cframe * (offset.Rotation + offset.Position * large)
		-- Sizes are dear: only when it shows.
		local sizes = math.abs(w - layer.wide) + math.abs(t - layer.tall) > 0.006
		if sizes then
			layer.wide, layer.tall = w, t
		end
		w, t = layer.wide, layer.tall
		local stretch = Vector3.new(w, t, w)
		for _, one in layer.parts do
			if sizes then
				one.part.Size = one.size * stretch
			end
			one.part.CFrame = place * (one.turn + one.at * stretch)
		end
	end
end

function Puppet:Destroy()
	for id in table.clone(self.layers) do
		self:Set(id, nil)
	end
end

return Puppet
