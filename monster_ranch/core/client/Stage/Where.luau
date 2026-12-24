--[[
	Where: every place an effect, a sound or a camera shot can be given as: Vector3, CFrame, part, model, attachment,
	or a function that returns one of them.

		Where.cframe(where) -> CFrame        Where.position(where) -> Vector3
		Where.distance(where) -> studs from the camera
		Where.side(where) -> "left" "halfleft" "halfright" "right" "behind" "behindleft" "behindright", or nil: in front, or too
		                     near to have a side. For the ears (Audio.luau)
]]

local Where = {}

function Where.cframe(where: any): CFrame
	local kind = typeof(where)
	if kind == "CFrame" then
		return where
	elseif kind == "Vector3" then
		return CFrame.new(where)
	elseif kind == "function" then
		return Where.cframe(where())
	elseif kind == "Instance" then
		if where:IsA("Attachment") then
			return where.WorldCFrame
		elseif where:IsA("PVInstance") then
			return where:GetPivot()
		end
	end
	error("a place is a Vector3, CFrame, part, model or attachment, not " .. kind, 2)
end

function Where.position(where: any): Vector3
	return if typeof(where) == "Vector3" then where else Where.cframe(where).Position
end

function Where.distance(where: any): number
	local camera = workspace.CurrentCamera
	return if camera then (Where.position(where) - camera.CFrame.Position).Magnitude else 0
end

function Where.side(where: any): string?
	local camera = workspace.CurrentCamera
	if not camera then
		return nil
	end
	local way = camera.CFrame:VectorToObjectSpace(Where.position(where) - camera.CFrame.Position)
	local flat = math.sqrt(way.X * way.X + way.Z * way.Z)
	if flat < 9 then
		return nil
	end
	local x = way.X / flat
	if way.Z / flat > 0.35 then
		return if x < -0.5 then "behindleft" elseif x > 0.5 then "behindright" else "behind"
	elseif math.abs(x) < 0.22 then
		return nil
	end
	local name = if x < 0 then "left" else "right"
	return if math.abs(x) < 0.65 then "half" .. name else name
end

return Where
