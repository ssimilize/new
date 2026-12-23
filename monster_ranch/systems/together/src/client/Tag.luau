--[[
	Tag: a name over something of the world.
		local tag = Tag.new(world, "Ana", { up = 3, size = 1, icon = "crown"? })
		tag:Place(position)      tag:Destroy()
]]

local Tag = {}
Tag.__index = Tag

function Tag.new(world: any, name: string, options: any)
	local UI = world.ctx.UI
	local part = Instance.new("Part")
	part.Name = "Tag"
	part.Size, part.Transparency = Vector3.one * 0.1, 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow =
		true, false, false, false, false
	part.Parent = world.folder
	local size = options.size or 1
	local stop = UI.Mount(part, function()
		return UI.Make("BillboardGui", {
			Name = "Name",
			Size = UDim2.fromOffset(170 * size, 34 * size),
			StudsOffsetWorldSpace = Vector3.new(0, options.up or 3, 0),
			LightInfluence = 0,
			MaxDistance = options.far or 400,
			Children = {
				UI.Text({
					Text = name,
					Raw = true,
					Style = "head",
					On = "sky",
					Wrap = false,
					Size = UDim2.fromScale(1, 1),
				}),
				options.icon and UI.Icon(options.icon, {
					Size = 26 * size,
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 0.05),
				}),
			},
		})
	end)
	return setmetatable({ part = part, stop = stop }, Tag)
end

function Tag:Place(at: Vector3)
	self.part.CFrame = CFrame.new(at)
end

function Tag:Destroy()
	self.stop()
	self.part:Destroy()
end

return Tag
