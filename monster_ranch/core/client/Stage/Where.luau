--[[
	Where: every place an effect, a sound or a camera shot can be given as: Vector3, CFrame, part, model, attachment,
	or a function that returns one of them.

		Where.cframe(where) -> CFrame        Where.position(where) -> Vector3
		Where.distance(where) -> studs from the camera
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

return Where
