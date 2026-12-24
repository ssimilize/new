--[[
	Thing: something of the Kit that moves every frame and can be squashed (as in systems/story and folk; its own copy, so that wild needs neither).

		local head = Thing.new(Kit, "wild/foot", parent, { shadow = true, colour = nil })
		head:At(cframe, scale?, Vector3.new(1.2, 0.8, 1.2)?)      as often as you like, cheap when the size stays
		head:Show(on)       out of sight, but kept
		head:Destroy()      back to the Kit as it came
]]

local Thing = {}
Thing.__index = Thing

local ONE = Vector3.one

function Thing.new(Kit: any, name: string, parent: Instance, options: any?): any
	local o = options or {}
	local self =
		setmetatable({ kit = Kit, name = name, parent = parent, scale = 1, form = ONE }, Thing) :: any
	self.it = Kit:Put(name, CFrame.new(0, -500, 0), { parent = parent, shadow = o.shadow, colour = o.colour })
	self:_read()
	self.stop = Kit:Watch(self.it, function()
		self:_read()
		self:At(self.at, self.scale, self.form, true)
	end)
	return self
end

function Thing:_read()
	local it = self.it
	local pivot = it:GetPivot()
	local rows = {}
	for _, part in if it:IsA("BasePart") then { it } else it:GetDescendants() do
		if part:IsA("BasePart") then
			table.insert(rows, { part = part, size = part.Size, offset = pivot:ToObjectSpace(part.CFrame) })
		end
	end
	self.rows, self.at = rows, self.at or pivot
end

local function by(v: Vector3, form: Vector3): Vector3
	return Vector3.new(v.X * form.X, v.Y * form.Y, v.Z * form.Z)
end

function Thing:At(cframe: CFrame, scale: number?, squash: Vector3?, again: boolean?)
	local to, form = scale or self.scale, squash or ONE
	local new = again or to ~= self.scale or form ~= self.form
	self.at, self.scale, self.form = cframe, to, form
	local all = form * to
	for _, row in self.rows do
		local offset = row.offset
		if new then
			row.part.Size = if offset.Rotation == CFrame.identity then by(row.size, all) else row.size * to
		end
		row.part.CFrame = cframe * CFrame.new(by(offset.Position, all)) * offset.Rotation
	end
end

function Thing:Show(on: boolean)
	local parent = if on then self.parent else nil
	if self.it.Parent ~= parent then
		self.it.Parent = parent
	end
end

function Thing:Destroy()
	if self.it then
		self.stop()
		self:At(self.at, 1, ONE)
		self.kit:Drop(self.it)
		self.it = nil
	end
end

return Thing
