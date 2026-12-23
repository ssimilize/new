--!native
--[[
	Plane: the flat ground a wing is drawn on: `a` along it from the root, `b` across it and up, `out` to her back.

		local at, A, B, N = Plane.of(root, way, up?)      at(a, b, out?) -> Vector3; N looks away from her
		Plane.turn(N, side, degrees) -> CFrame            a turn in that ground, the same on both sides of her
		Plane.frame(at(a, b), A, B, degrees?) -> CFrame   where a shape drawn on x, y goes, turned by so many degrees
]]
local Plane = {}

function Plane.of(root: Vector3, way: Vector3, up: Vector3?): (any, Vector3, Vector3, Vector3)
	local A = way.Unit
	local u = up or Vector3.new(0, 1, 0)
	local B = (u - A * u:Dot(A)).Unit
	local N = A:Cross(B)
	return function(a: number, b: number, out: number?): Vector3
		return root + A * a + B * b + N * (out or 0)
	end,
		A,
		B,
		N
end

function Plane.turn(N: Vector3, side: number, degrees: number): CFrame
	return CFrame.fromAxisAngle(Vector3.new(N.X * side, N.Y, N.Z), math.rad(degrees) * side)
end

function Plane.frame(place: Vector3, A: Vector3, B: Vector3, degrees: number?): CFrame
	return CFrame.fromMatrix(place, A, B) * CFrame.Angles(0, 0, math.rad(degrees or 0))
end

return Plane
