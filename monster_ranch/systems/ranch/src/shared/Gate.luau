--[[
	Gate: the cat who is the gate, and how she is put together. Measures in studs, in the frame of her head: its middle is
	the origin, one of her two faces looks to +z, the other to -z.

		Gate.HEAD              where the head sits, seen from the place of the gate
		Gate.EAR[side]         CFrame of the foot of an ear in the head; side = 1 or 2, left and right for +z
		Gate.eye(side, front, x, y) -> CFrame     a pupil that looks x, y (-1 to 1); front = 1 or -1: which face
]]
local Gate = {}

Gate.HEAD = Vector3.new(0, 17, 0)
Gate.EAR = {
	CFrame.new(-5, 3.2, 0) * CFrame.Angles(0, 0, math.rad(17)),
	CFrame.new(5, 3.2, 0) * CFrame.Angles(0, 0, math.rad(-17)),
}
Gate.EYE = { x = 3.15, y = 0.55, z = 3.35, turn = 13, size = 2.5 }

function Gate.socket(side: number, front: number): CFrame
	local eye = Gate.EYE
	return CFrame.Angles(0, if front == 1 then 0 else math.pi, 0)
		* CFrame.new(side * eye.x, eye.y, eye.z)
		* CFrame.Angles(math.rad(-4), math.rad(side * eye.turn), 0)
end

function Gate.eye(side: number, front: number, x: number, y: number): CFrame
	local size = Gate.EYE.size
	return Gate.socket(side, front) * CFrame.new(x * size * 0.17, y * size * 0.2, size * 0.07)
end

return Gate
