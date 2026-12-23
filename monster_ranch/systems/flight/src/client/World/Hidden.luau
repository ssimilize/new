--[[
	Hidden: a character that is not to be seen while its flyer is up. Its parts stay where they are.

		local hidden = Hidden.new(character)
		hidden:Step(dt)       now and then again: hats arrive late, and Roblox's camera writes to the same property
		hidden:Destroy()      seen again
]]

local Hidden = {}
Hidden.__index = Hidden

local AGAIN = 0.3

function Hidden.new(character: any)
	local self = setmetatable({ _character = character, _was = {}, _left = 0, _names = nil }, Hidden)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		self._names = humanoid.DisplayDistanceType
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	self:_hide()
	return self
end

function Hidden:_hide()
	for _, one in self._character:GetDescendants() do
		if one:IsA("BasePart") then
			one.LocalTransparencyModifier = 1
		elseif one:IsA("BillboardGui") and self._was[one] == nil then
			self._was[one] = one.Enabled
			one.Enabled = false
		end
	end
end

function Hidden:Step(dt: number)
	self._left -= dt
	if self._left <= 0 then
		self._left = AGAIN
		self:_hide()
	end
end

function Hidden:Destroy()
	for _, one in self._character:GetDescendants() do
		if one:IsA("BasePart") then
			one.LocalTransparencyModifier = 0
		end
	end
	for gui, enabled in self._was do
		gui.Enabled = enabled
	end
	local humanoid = self._character:FindFirstChildOfClass("Humanoid")
	if humanoid and self._names then
		humanoid.DisplayDistanceType = self._names
	end
	table.clear(self._was)
end

return Hidden
