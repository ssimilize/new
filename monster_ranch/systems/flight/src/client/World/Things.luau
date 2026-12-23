--!native
--[[
	Things: shelves of things that move every frame. A thing is taken from the Kit once, kept out of sight when it is not
	needed, and moved with all others in one BulkMoveTo.

		local things = Things.new(kit, parent)
		local thing = things:Take("star", "toon/star", colour?, 40)    kind, name, tint, how many of the kind at most;
		                                                               nil: all of them are in the air
		things:Move(thing, cframe, scale?)                             the scale may change from frame to frame
		things:Give(thing)
		things:Flush()                                                 once a frame: moves what was asked for
		things:Clear()                                                 gives everything back to the Kit
]]

local Workspace = game:GetService("Workspace")

local Things = {}
Things.__index = Things

local AWAY = CFrame.new(0, -5000, 0)

type Thing = {
	kind: string,
	key: string,
	instance: any,
	parts: { any },
	offsets: { CFrame },
	sizes: { Vector3 },
	scale: number,
}

function Things.new(kit: any, parent: Instance)
	return setmetatable({
		_kit = kit,
		_parent = parent,
		_idle = {} :: { [string]: { Thing } }, -- by key
		_all = {} :: { [string]: { Thing } }, -- by kind
		_out = {} :: { [string]: number }, -- by kind
		_parts = {},
		_cframes = {},
		_count = 0,
		_was = 0,
	}, Things)
end

local function read(thing: Thing)
	local instance = thing.instance
	local list = if instance:IsA("Model") then instance:GetChildren() else { instance }
	local pivot = instance:GetPivot():Inverse()
	table.clear(thing.parts)
	for index, part in list do
		thing.parts[index] = part
		thing.offsets[index] = pivot * part.CFrame
		thing.sizes[index] = part.Size
	end
	thing.scale = 1
end

function Things:_make(kind: string, key: string, name: string, colour: Color3?): Thing
	local instance = self._kit:Put(name, AWAY, { parent = self._parent, colour = colour, shadow = false })
	local thing: Thing =
		{ kind = kind, key = key, instance = instance, parts = {}, offsets = {}, sizes = {}, scale = 1 }
	read(thing)
	self._kit:Watch(instance, function(gone)
		if not gone then
			-- The baked one has come: its parts stand where the pivot was left, at full size.
			instance.WorldPivot = AWAY
			read(thing)
			for index, part in thing.parts do
				part.CFrame = AWAY * thing.offsets[index]
			end
		end
	end)
	return thing
end

function Things:_drop(thing: Thing)
	local all = self._all[thing.kind]
	local index = table.find(all, thing)
	if index then
		all[index] = all[#all]
		all[#all] = nil
	end
	self:_size(thing, 1)
	self._kit:Drop(thing.instance)
end

function Things:Take(kind: string, name: string, colour: Color3?, most: number): Thing?
	local out = self._out[kind] or 0
	if out >= most then
		return nil
	end
	local key = if colour then name .. colour:ToHex() else name
	key = kind .. key
	local shelf = self._idle[key]
	local thing = shelf and table.remove(shelf)
	if not thing then
		local all = self._all[kind]
		if not all then
			all = {}
			self._all[kind] = all
		end
		if #all >= most then -- a new world: one of the last goes
			for other, list in self._idle do
				if #list > 0 and list[1].kind == kind and other ~= key then
					self:_drop(table.remove(list))
					break
				end
			end
		end
		thing = self:_make(kind, key, name, colour)
		table.insert(all, thing)
	end
	self._out[kind] = out + 1
	return thing
end

function Things:_size(thing: Thing, scale: number)
	thing.scale = scale
	for index, part in thing.parts do
		part.Size = thing.sizes[index] * scale
	end
end

function Things:Move(thing: Thing, cframe: CFrame, scale: number?)
	scale = scale or 1
	if math.abs(scale - thing.scale) > 0.01 then
		self:_size(thing, math.max(scale, 0.02))
	end
	local parts, cframes, count = self._parts, self._cframes, self._count
	if thing.scale == 1 then
		for index, part in thing.parts do
			count += 1
			parts[count], cframes[count] = part, cframe * thing.offsets[index]
		end
	else
		for index, part in thing.parts do
			local offset = thing.offsets[index]
			count += 1
			parts[count], cframes[count] = part, cframe * (offset.Rotation + offset.Position * thing.scale)
		end
	end
	self._count = count
end

function Things:Give(thing: Thing)
	self:Move(thing, AWAY)
	self._out[thing.kind] -= 1
	local shelf = self._idle[thing.key]
	if not shelf then
		shelf = {}
		self._idle[thing.key] = shelf
	end
	table.insert(shelf, thing)
end

function Things:Flush()
	local count = self._count
	for index = count + 1, self._was do
		self._parts[index], self._cframes[index] = nil, nil
	end
	self._was, self._count = count, 0
	if count > 0 then
		Workspace:BulkMoveTo(self._parts, self._cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function Things:Clear()
	for _, all in self._all do
		for _, thing in table.clone(all) do
			self:_drop(thing)
		end
	end
	self._all, self._idle, self._out = {}, {}, {}
	table.clear(self._parts)
	table.clear(self._cframes)
	self._count, self._was = 0, 0
end

return Things
