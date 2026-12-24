--[[
	Thing: something of the Kit whose size changes while one looks: a mill that is sucked small, a bag that fills.

		local mill = Thing.new(Kit, "toon/mill", parent, { shadow = true })
		mill:At(cframe, scale?)      its pivot and its size; as often as you like, cheap when the size stays
		mill:At(cframe, scale, Vector3.new(1.2, 0.8, 1.2))      also squashed, along its own axes
		mill:Show(on)                out of sight, but kept
		mill:Veil(0..1, shine?)      see-through, and how much it mirrors the sky
		mill:Tail(on)                a ribbon of light behind it; only THE LIGHT has one
		mill:Destroy()               back to the Kit as it came

	"toon/most_drop" is THE LIGHT, and that is no model: Big draws it, everywhere the same (Story sets Thing.Light). The old drop
	stands in where Big is not there or has too many out.
]]

local Thing = {}
Thing.__index = Thing

local ONE = Vector3.one
local LIGHT, WIDE = "toon/most_drop", 1.8 -- studs of light for scale 1

Thing.Light = nil :: ((number) -> any)?

local Lit = {}
Lit.__index = Lit

function Lit:At(cframe: CFrame, scale: number?)
	self.at, self.scale = cframe, scale or self.scale
	self.light:Put(cframe.Position, self.scale * WIDE)
end

function Lit:Show(on: boolean)
	self.light:Show(if on then 1 else 0)
end

function Lit:Veil(share: number)
	self.light:Show(1 - share)
end

function Lit:Tail(on: boolean)
	self.light:Tail(on)
end

function Lit:Destroy()
	if self.light then
		self.light:Stop()
		self.light = nil
	end
end

function Thing.new(Kit: any, name: string, parent: Instance, options: any?): any
	local light = if name == LIGHT and Thing.Light then Thing.Light(WIDE) else nil
	if light then
		light:Put(Vector3.new(0, -500, 0))
		return setmetatable({ light = light, scale = 1, at = CFrame.new(0, -500, 0) }, Lit)
	end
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

-- Its pieces as they are in full size, around the pivot.
function Thing:_read()
	local it = self.it
	local pivot = it:GetPivot()
	local rows = {}
	local list = if it:IsA("BasePart") then { it } else it:GetDescendants()
	for _, part in list do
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
	if not again and cframe == self.at and to == self.scale and form == self.form then
		return
	end
	local new = again or to ~= self.scale or form ~= self.form
	self.at, self.scale, self.form = cframe, to, form
	local all = form * to
	for _, row in self.rows do
		local offset = row.offset
		if new then
			-- Most pieces lie along the axes of the whole; a turned one of a plain version takes the mean, nobody sees it.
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

function Thing:Veil(share: number, shine: number?)
	self.veiled = true
	for _, row in self.rows do
		row.part.Transparency, row.part.Reflectance = share, shine or 0
		row.part.CastShadow = false
	end
end

function Thing:Tail(_: boolean) end

function Thing:Destroy()
	if self.it then
		self.stop()
		if self.veiled then -- it goes back to the shelf as it came
			for _, row in self.rows do
				row.part.Transparency, row.part.Reflectance = 0, 0
			end
		end
		self:At(self.at, 1, ONE)
		self.kit:Drop(self.it)
		self.it = nil
	end
end

return Thing
