--[[
	Pose: where the pieces of him go that bend. Pure sums, for client/Giant, the pictures and the tests.

		Pose.leg(hip, ankle, way, fore) -> upper, shin      two bones of 21 from the hip to the ankle, which is ANKLE above the sole; `way` =
		                                                   where he goes. The elbows of his fore legs bend back, the knees of his hind legs
		                                                   to the front
		Pose.rest(edge, now, ground) -> { head, neck, ear_l, ear_r, breath, paw1, paw2, mound1.., tail1.. }
		                                                   how he sleeps round a ranch whose rim is `edge` studs out, in the frame of the
		                                                   ranch (y = 0 its ground, +z its gate); ground(x, z) -> studs in the same frame.
		                                                   Nothing of him lies before the gate (|x| < 12) or on the side of the cushions
]]
local Umble = require(script.Parent.Umble)

local Pose = { BONE = 21, ANKLE = 8, SLOW = 5.4 }
local rad, sin, cos = math.rad, math.sin, math.cos

function Pose.leg(hip: Vector3, ankle: Vector3, way: Vector3, fore: boolean): (CFrame, CFrame)
	local line = ankle - hip
	local long = math.clamp(line.Magnitude, 1, Pose.BONE * 2 - 0.4)
	local down = line.Unit
	local ahead = way - down * way:Dot(down)
	ahead = if ahead.Magnitude < 0.05 then Vector3.yAxis else ahead.Unit
	local out = math.sqrt(Pose.BONE ^ 2 - (long / 2) ^ 2)
	local knee = hip + down * (long / 2) + ahead * (if fore then -out else out)
	local function bone(from: Vector3, to: Vector3): CFrame
		local up = (from - to).Unit
		local right = up:Cross(ahead).Unit
		return CFrame.fromMatrix(from, right, up, right:Cross(up))
	end
	return bone(hip, knee), bone(knee, hip + down * long)
end

type Ground = (number, number) -> number

function Pose.rest(edge: number, now: number, ground: Ground): { [string]: CFrame | number }
	-- In for two fifths, out for three.
	local t = now / Pose.SLOW % 1
	local air = if t < 0.4 then sin(t / 0.4 * math.pi / 2) else cos((t - 0.4) / 0.6 * math.pi / 2) ^ 2
	local out: { [string]: any } = { breath = air, out = t > 0.42 and t < 0.6 }
	local hx, hz = -50, edge + 29
	local chin = ground(hx + 6, hz + 34)
	local head = CFrame.new(hx, chin + 21 + 0.7 * air, hz)
		* CFrame.Angles(0, rad(15), 0)
		* CFrame.Angles(rad(-1.5 - 1.2 * air), 0, rad(5))
	out.head = head
	out.neck = head * CFrame.Angles(rad(12), 0, 0) * CFrame.new(0, -17, -34)
	out.ear_l = head * Umble.ear(1, 1 + 2 * air, 44) -- laid back, out of the way to the gate
	out.ear_r = head * Umble.ear(-1, 6 + 2 * air, -34) -- forward, along his cheek and into the grass
	local function lay(name: string, x: number, z: number, turn: number, sunk: number)
		out[name] = CFrame.new(x, ground(x, z) - sunk, z) * CFrame.Angles(0, rad(turn), 0)
	end
	lay("paw1", hx + 12, hz + 36, 8, 9.5) -- his chin on it
	lay("paw2", hx - 27, hz + 21, -14, 4)
	for i, at in { { -80, 13 }, { 146, 14 }, { -132, 14 } } do -- degrees from the gate, studs beyond the rim
		local a = rad(at[1])
		local x, z = sin(a) * (edge + at[2]), cos(a) * (edge + at[2])
		out["mound" .. i] = CFrame.new(x, 1.4 * air - 4.5, z) * CFrame.Angles(0, a, 0)
	end
	-- The tail comes out behind and lies round him on the side away from his head.
	local a, r = rad(188), edge + 17
	local from = Vector3.new(sin(a) * r, -3, cos(a) * r)
	for i, long in { 36, 34, 30 } do
		a -= rad(if i == 1 then 34 else 27)
		r = edge + 20 + i
		local x, z = sin(a) * r, cos(a) * r
		local to = Vector3.new(x, ground(x, z) + 10 - 2 * i, z)
		out["tail" .. i] = CFrame.lookAt(from, to)
		from += (to - from).Unit * long
	end
	return out
end

return Pose
