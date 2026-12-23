-- Shot: where the camera stands to look at one pet, whatever her size.
local Shot = {}

Shot.FOV = 52

-- The way from her to the camera of now, flat: keeping it, the camera only comes closer.
function Shot.side(body: any): Vector3
	local way = workspace.CurrentCamera.CFrame.Position - body.place.Position
	return Vector3.new(way.X, 0, way.Z + 0.01).Unit
end

function Shot.reach(h: number): number
	return h * 1.75 + 3
end

-- near: 1 is the whole of her; shift: she stands that far right of the middle, in half pictures.
function Shot.frame(body: any, side: Vector3, near: number, shift: number?): CFrame
	local h = body.height
	local far = Shot.reach(h) * near
	local feet = body.place.Position
	local from = feet + side * far + Vector3.new(0, h * 0.62 + 1, 0)
	local way = feet + Vector3.new(0, h * 0.44, 0) - from
	local view = workspace.CurrentCamera.ViewportSize
	local half = math.tan(math.rad(Shot.FOV) / 2) * way.Magnitude * view.X / math.max(1, view.Y)
	return CFrame.lookAt(from, from + way) * CFrame.new(-(shift or 0) * half, 0, 0)
end

return Shot
