--!native
--!optimize 2
--[[
	Reach: a hand on a place and a foot on a ground, after the pose has said how she stands. Works on what Figure.solve
	wrote (`out`), so whatever moves her body, the palm stays where it holds on: the elbow gives way.

		Reach.arm(out, side, want)      side 1 = right, -1 = left
		    want = {
		        at = Vector3,           the place the palm lies on, in the space of `out`
		        out = Vector3?,         away from what she touches (the normal of its skin); nil: the hand stays turned as it is
		        way = Vector3?,         where the fingers point; nil: on along the arm
		        share = 0..1,           how much of it (default 1): blend it in and out
		        lift = number?,         studs between palm and place (0.06: fur gives way a little)
		        pole = Vector3?,        which way the elbow goes; nil: where the pose has it
		    }
		    -> studs that are missing: 0 when she reaches it. An arm stretches a little (MOST), as in a cartoon
		Reach.leg(out, side, want)      want = { at = Vector3 of the ankle, turn = CFrame? of the foot, share, pole }
		Reach.palm(out, side) -> Vector3, Vector3      where her palm is now, and the way out of it (from the back of her hand)
		Reach.touch(out, side, name, share?, lift?)    a hand on her own body, wherever that is now: Reach.SPOTS
		Reach.knee(out, side), Reach.ankle(out, side) -> Vector3
		Reach.aim(from, down) -> CFrame                `from` turned the shortest way so that its -Y runs along `down`
]]

local Figure = require(script.Parent.Figure)

type Any = any

local Reach = {}

local V3 = Vector3.new
local M, INDEX = Figure.M, Figure.INDEX
local clamp, sqrt, max, abs = math.clamp, math.sqrt, math.max, math.abs

Reach.MOST = 1.12
local PALM = V3(-0.1, -0.24, 0) -- in the space of the right hand (Hand)
local TURN = CFrame.Angles(0, math.rad(46), 0) -- as Hand.TURN; Hand itself draws, and is not needed here
local BACK = { [1] = TURN:Inverse(), [-1] = TURN }
local TURNS = { [1] = TURN, [-1] = TURN:Inverse() }
local ARM = {
	[1] = { INDEX.rightshoulder, INDEX.rightelbow, INDEX.rightwrist },
	[-1] = { INDEX.leftshoulder, INDEX.leftelbow, INDEX.leftwrist },
}
local LEG = {
	[1] = { INDEX.righthip, INDEX.rightknee, INDEX.rightankle },
	[-1] = { INDEX.lefthip, INDEX.leftknee, INDEX.leftankle },
}
local WAIST, ROOT = INDEX.waist, INDEX.root

local function unit(v: Vector3, other: Vector3): Vector3
	local long = v.Magnitude
	return if long > 1e-4 then v / long else other
end

-- `from`, turned the shortest way so that its -Y runs along `down`.
local function aim(from: CFrame, down: Vector3): CFrame
	local old = -from.UpVector
	local axis = old:Cross(down)
	local s, c = axis.Magnitude, old:Dot(down)
	if s < 1e-5 then
		return if c > 0
			then from.Rotation
			else CFrame.fromAxisAngle(from.RightVector, math.pi) * from.Rotation
	end
	return CFrame.fromAxisAngle(axis / s, math.atan2(s, c)) * from.Rotation
end
Reach.aim = aim

function Reach.palm(out: { CFrame }, side: number): (Vector3, Vector3)
	local hand = out[ARM[side][3]] * TURNS[side]
	return hand * V3(PALM.X * side, PALM.Y, 0), hand.RightVector * -side
end

function Reach.knee(out: { CFrame }, side: number): Vector3
	return out[LEG[side][2]].Position
end

function Reach.ankle(out: { CFrame }, side: number): Vector3
	return out[LEG[side][3]].Position
end

-- Where the joint in the middle goes: a and b are the lengths, pole the side it bends to. Returns it and how much longer both are.
local function bend(
	from: Vector3,
	to: Vector3,
	a: number,
	b: number,
	pole: Vector3,
	most: number
): (Vector3, Vector3, number)
	local way = to - from
	local long = way.Magnitude
	local along = unit(way, V3(0, -1, 0))
	local whole = a + b
	local stretch = clamp(long / (whole * 0.995), 1, most)
	a *= stretch
	b *= stretch
	long = clamp(long, abs(a - b) + 0.02, (a + b) * 0.9995)
	local x = (long * long + a * a - b * b) / (2 * long)
	local y = sqrt(max(0, a * a - x * x))
	local side = pole - along * pole:Dot(along)
	side = unit(side, unit(along:Cross(V3(0.3, 0.2, 1)), V3(1, 0, 0)))
	return from + along * x + side * y, from + along * long, stretch
end

-- The turn about its own length that lies between two frames, -pi to pi.
local function twist(from: CFrame, to: CFrame): number
	local x = from:VectorToObjectSpace(to.RightVector)
	return math.atan2(-x.Z, x.X)
end

function Reach.arm(out: { CFrame }, side: number, want: Any): number
	local share = clamp(want.share or 1, 0, 1)
	if share <= 0.002 then
		return 0
	end
	local ids = ARM[side]
	local S, E, W = ids[1], ids[2], ids[3]
	local waist = out[WAIST]
	local shoulder, elbow, wrist = out[S], out[E], out[W]
	local from = shoulder.Position

	-- How the hand lies: its back away from the thing, the fingers along it.
	local hand = wrist.Rotation * TURNS[side]
	local fore = unit(want.at - (elbow.Position * 0.5 + from * 0.5), -wrist.UpVector)
	if want.out then
		local up = want.out.Unit
		local way = want.way or (fore * 0.75 - hand.UpVector * 0.35)
		way -= up * way:Dot(up)
		way = unit(way, unit(waist.LookVector - up * waist.LookVector:Dot(up), hand.LookVector))
		hand = CFrame.fromMatrix(Vector3.zero, up * side, -way, (up * side):Cross(-way))
	end
	local lift = want.lift or 0.06
	local goal = want.at
		+ (if want.out then want.out.Unit * lift else Vector3.zero)
		- hand:VectorToWorldSpace(V3(PALM.X * side, PALM.Y, 0))
	if share < 1 then
		goal = wrist.Position:Lerp(goal, share)
	end

	-- The shoulder goes along with the arm (Figure.solve lifts it by the angle; here by where the arm goes).
	local base = V3(M.shoulder.X * side, M.shoulder.Y - M.waistY, 0)
	for _ = 1, 2 do
		local down = waist:VectorToObjectSpace(unit(goal - from, V3(0, -1, 0)))
		local up = clamp((down.Y + 0.15) / 1.15, 0, 1)
		local off = base + V3(0.17 * side * up, 0.24 * up, 0)
		-- and a little towards what is far away
		local far = clamp(((goal - waist * off).Magnitude - (M.upper + M.fore) * 0.96) / 0.3, 0, 1)
		off += down * (0.12 * far)
		from = shoulder.Position:Lerp(waist * off, share)
	end

	local pole = want.pole
	if not pole then
		local line = unit(wrist.Position - shoulder.Position, V3(0, -1, 0))
		local own = elbow.Position - shoulder.Position
		own -= line * own:Dot(line)
		pole = own * 2 + waist:VectorToWorldSpace(V3(0.16 * side, -0.14, 0.12))
	end
	local mid, tip = bend(from, goal, M.upper, M.fore, pole, Reach.MOST)
	local missing = (goal - tip).Magnitude

	local upper = aim(shoulder, unit(mid - from, V3(0, -1, 0)))
	local lower = aim(upper * shoulder.Rotation:ToObjectSpace(elbow.Rotation), unit(tip - mid, V3(0, -1, 0)))
	local turned = hand * BACK[side]
	if share < 1 then
		turned = wrist.Rotation:Lerp(turned, share)
	end
	-- An arm turns along its whole length, not only at the wrist.
	local round = clamp(twist(lower, turned), -2.4, 2.4)
	upper *= CFrame.Angles(0, round * 0.18, 0)
	lower *= CFrame.Angles(0, round * 0.55, 0)
	out[S] = upper + from
	out[E] = lower + mid
	out[W] = turned + tip
	return missing
end

--[[
	Places on herself, for the right hand: the joint, the place in its space, the way out of it, where the fingers point.
	Angles alone never bring a hand exactly there, least of all when the head turns.
]]
Reach.SPOTS = {
	brow = { "neck", V3(0.66, 1.2, -0.74), V3(0.35, 0.75, -0.55), V3(-0.8, 0.12, -0.5) }, -- against the sun
	cheek = { "neck", V3(0.72, 0.72, -0.62), V3(0.62, -0.1, -0.75), V3(-0.2, 0.95, 0) },
	mouth = { "neck", V3(0.24, 0.5, -1.06), V3(0, -0.2, -1), V3(-0.75, 0.6, 0) }, -- she laughs behind it, or whispers
	ear = { "neck", V3(1.0, 0.95, -0.05), V3(1, 0.05, -0.25), V3(0, 1, 0.1) }, -- she listens
	heart = { "waist", V3(-0.08, 0.52, -0.42), V3(0, 0.1, -1), V3(-0.95, 0.3, 0) },
	belly = { "waist", V3(0.06, 0.12, -0.44), V3(0, 0, -1), V3(-1, 0.05, 0) },
	hip = { "waist", V3(0.44, -0.2, -0.04), V3(1, 0.35, 0), V3(0.1, -0.6, -0.8) },
	knee = { "righthip", V3(0.05, -0.62, -0.27), V3(0.15, 0, -1), V3(-0.2, -1, 0) },
	thigh = { "righthip", V3(0.24, -0.3, -0.08), V3(1, 0, -0.25), V3(0, -1, -0.1) },
} :: { [string]: Any }

function Reach.touch(out: { CFrame }, side: number, name: string, share: number?, lift: number?)
	local spot = Reach.SPOTS[name]
	local joint = spot[1]
	if side < 0 and string.sub(joint, 1, 5) == "right" then
		joint = "left" .. string.sub(joint, 6)
	end
	local at = out[INDEX[joint]]
	local p, n, w = spot[2], spot[3], spot[4]
	Reach.arm(out, side, {
		at = at * V3(p.X * side, p.Y, p.Z),
		out = at:VectorToWorldSpace(V3(n.X * side, n.Y, n.Z)),
		way = at:VectorToWorldSpace(V3(w.X * side, w.Y, w.Z)),
		share = share,
		lift = lift or 0.02,
	})
end

function Reach.leg(out: { CFrame }, side: number, want: Any): number
	local share = clamp(want.share or 1, 0, 1)
	if share <= 0.002 then
		return 0
	end
	local ids = LEG[side]
	local H, K, A = ids[1], ids[2], ids[3]
	local hip, knee, ankle = out[H], out[K], out[A]
	local from = hip.Position
	local goal = ankle.Position:Lerp(want.at, share)
	local pole = want.pole
	if not pole then
		local line = unit(ankle.Position - from, V3(0, -1, 0))
		local own = knee.Position - from
		own -= line * own:Dot(line)
		pole = own * 2 + out[ROOT]:VectorToWorldSpace(V3(0.03 * side, 0, -0.14)) -- knees look ahead
	end
	local mid, tip = bend(from, goal, M.thigh, M.shin, pole, 1.06)
	local upper = aim(hip, unit(mid - from, V3(0, -1, 0)))
	local lower = aim(upper * hip.Rotation:ToObjectSpace(knee.Rotation), unit(tip - mid, V3(0, -1, 0)))
	local turned = if want.turn
		then want.turn.Rotation
		else lower * knee.Rotation:ToObjectSpace(ankle.Rotation)
	if share < 1 then
		turned = ankle.Rotation:Lerp(turned, share)
	end
	out[H] = upper + from
	out[K] = lower + mid
	out[A] = turned + tip
	return (goal - tip).Magnitude
end

return Reach
