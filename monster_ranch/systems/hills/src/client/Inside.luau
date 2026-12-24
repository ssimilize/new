--[[
	Inside: what the finished Hollows share (client/Bolster, client/Posy).

		Inside.holder(frame) -> part                      one part for all lamps, for nothing else
		Inside.lamp(holder, at, range, colour) -> light   at = in the world; dark at first
		Inside.beam(holder, at, range, angle, colour) -> light      straight down, with shadows: one for a room, no more
		Inside.shine(one, level)                          the Neon of one.thing from dusk (0) to bright (1); cheap when nothing changed
		Inside.part(name, shape, size, colour) -> part    a plain thing that glows
		Inside.warm                                       the colour of a small lamp
]]

local Inside = { warm = Color3.fromRGB(255, 190, 110) }

local DUSK = Color3.fromRGB(96, 74, 104)

function Inside.part(name: string, shape: Enum.PartType, size: Vector3, colour: Color3): Part
	local part = Instance.new("Part")
	part.Name, part.Shape, part.Size, part.Color = name, shape, size, colour
	part.Material = Enum.Material.Neon
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.CastShadow = false
	part.Parent = workspace
	return part
end

function Inside.holder(frame: CFrame): Part
	local part = Inside.part("HollowLamps", Enum.PartType.Block, Vector3.one, Color3.new())
	part.CFrame, part.Transparency = frame, 1
	return part
end

function Inside.lamp(holder: Instance, at: Vector3, range: number, colour: Color3): PointLight
	local spot = Instance.new("Attachment")
	spot.Parent = holder
	spot.WorldPosition = at
	local light = Instance.new("PointLight")
	light.Range, light.Color, light.Brightness, light.Shadows = range, colour, 0, false
	light.Parent = spot
	return light
end

function Inside.beam(holder: Instance, at: Vector3, range: number, angle: number, colour: Color3): SpotLight
	local spot = Instance.new("Attachment")
	spot.Parent = holder
	spot.WorldPosition = at
	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Bottom
	light.Range, light.Angle, light.Color, light.Brightness, light.Shadows = range, angle, colour, 0, true
	light.Parent = spot
	return light
end

-- The pieces come and go with the real mesh, so they are asked for each time; only when it changes.
function Inside.shine(one: any, level: number)
	local step = math.floor(level * 24 + 0.5) / 24
	local count = #one.thing:GetChildren()
	if one.shown == step and one.count == count then
		return
	end
	one.shown, one.count = step, count
	local tint = DUSK:Lerp(Color3.new(1, 1, 1), step)
	local function on(part: Instance)
		if part:IsA("BasePart") and part.Material == Enum.Material.Neon then
			part.Color = tint
		end
	end
	on(one.thing)
	for _, part in one.thing:GetDescendants() do
		on(part)
	end
end

return Inside
