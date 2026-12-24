--[[
	Picture: a work as one sees it, its body and what it has besides (Places.picture), moved and dropped as one. The pinwheel spins, the
	invitation flaps.

		local picture = Picture.new(Kit, parts, at, options?)     options as for Kit:Put: scale, parent, shadow
		picture:PivotTo(at, clock?)      at = the foot of its body; clock = seconds, for what moves by itself
		picture:Scale(scale)             picture:Size() -> Vector3 of its body       picture:Drop()
]]
local Picture = {}
Picture.__index = Picture

local TAU = 2 * math.pi

function Picture.new(Kit: any, parts: { any }, at: CFrame, options: any?): any
	local self = setmetatable({ Kit = Kit, scale = options and options.scale or 1, list = {} }, Picture)
	for index, part in parts do
		if index == 1 or Kit:Has(part.recipe) then
			local thing = Kit:Put(part.recipe, at, options)
			local size = if thing:IsA("Model") then nil else thing.Size / self.scale -- as it was made
			table.insert(self.list, { thing = thing, part = part, size = size })
		end
	end
	self:PivotTo(at)
	return self
end

function Picture:PivotTo(at: CFrame, clock: number?)
	local t = clock or 0
	for _, one in self.list do
		local rest, move = one.part.at, one.part.move
		local turn = if move == "spin"
			then CFrame.Angles(0, 0, t * 1.3 % TAU)
			elseif move == "flap" then CFrame.Angles(0, 0, 0.45 * math.sin(t * 7))
			else CFrame.identity
		one.thing:PivotTo(at * (rest.Rotation + rest.Position * self.scale) * turn)
	end
end

function Picture:Scale(scale: number)
	self.scale = scale
	for _, one in self.list do
		if one.size then
			one.thing.Size = one.size * scale
		else
			one.thing:ScaleTo(scale)
		end
	end
end

function Picture:Size(): Vector3
	local body = self.list[1]
	return if body.size then body.size * self.scale else body.thing:GetExtentsSize()
end

function Picture:Drop()
	for _, one in self.list do
		self.Kit:Drop(one.thing)
	end
	table.clear(self.list)
end

return Picture
