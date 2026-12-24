--[[
	Thing: one thing of the kit that moves or changes its size every frame.

		local one = Thing.new(ctx, recipe, cframe, { colour }?)
		one:Set(cframe, scale)             scale = a number, or a Vector3 along its own axes (for recipes whose pieces lie straight)
		one:Fade(share)                    how much of it is to be seen: 1 = as it is made, 0 = nothing
		one:Drop()                         as large as it was, back to the kit
]]

local Thing = {}
Thing.__index = Thing

function Thing.new(ctx: any, name: string, cframe: CFrame, more: any?): any
	local instance = ctx.World.Kit:Put(name, cframe, { shadow = false, colour = more and more.colour })
	local one = setmetatable({ kit = ctx.World.Kit, instance = instance, parts = {} }, Thing)
	local function read()
		table.clear(one.parts)
		one.at, one.scale, one.share = nil, nil, nil
		local list = instance:GetDescendants()
		table.insert(list, instance)
		for _, part in list do
			if part:IsA("BasePart") then
				table.insert(one.parts, {
					part = part,
					size = part.Size,
					clear = part.Transparency,
					offset = instance:GetPivot():ToObjectSpace(part.CFrame),
				})
			end
		end
	end
	read()
	one.stop = ctx.World.Kit:Watch(instance, read)
	return one
end

function Thing:Set(cframe: CFrame, scale: any)
	if self.at == cframe and self.scale == scale then
		return -- it stands as it stood
	end
	self.at, self.scale = cframe, scale
	if self.instance:IsA("Model") then
		self.instance.WorldPivot = cframe
	end
	for _, row in self.parts do
		row.part.Size = row.size * scale
		row.part.CFrame = cframe * (row.offset.Rotation + row.offset.Position * scale)
	end
end

function Thing:Fade(share: number)
	share = math.floor(share * 50 + 0.5) / 50 -- not for a change nobody sees
	if self.share == share then
		return
	end
	self.share = share
	for _, row in self.parts do
		row.part.Transparency = 1 - (1 - row.clear) * share
	end
end

function Thing:Drop()
	self:Fade(1)
	if self.stop then
		self.stop()
	end
	self:Set(self.instance:GetPivot(), 1)
	self.kit:Drop(self.instance)
end

return Thing
