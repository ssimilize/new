--!native
--!optimize 2
--[[
	Figure: the skeleton of the hero and the measures every piece is cut to. Studs; feet on y = 0; she looks along -Z,
	so her right hand is on +X, as with every character of the engine.

		Figure.JOINTS            { { name, from = number of the joint above, at = Vector3 in the bind pose, turn = CFrame } }
		Figure.INDEX[name]       its number. Names as in the flight's Doll: root waist neck left/right shoulder elbow wrist
		                         hip knee ankle
		Figure.M                 the measures, by name: what a piece reads instead of writing numbers down
		Figure.bind(name)        CFrame of a joint in the bind pose. Its -Y runs down the limb: the space of a sleeve or a boot
		Figure.solve(root, angles, out)   out[number] = CFrame of every joint; angles[name] = Vector3 in degrees, around the
		                         axes of the body, 0 = arms straight down (as Doll:Solve)
		Figure.warp(out, base, i) -> CFrame   what moves the skin of joint i from the bind pose to `out`, seen from `base`

	In the bind pose the arms stand 35 degrees out: skin that is near in space then belongs together.
]]

local Figure = {}

local V3 = Vector3.new

Figure.HEIGHT = 5.2
Figure.FOOT = 1.85 -- from the ground up to the root
Figure.SPREAD = 35

-- Frozen measures: change them once, early, or never (design/HERO.md, section 5).
Figure.M = {
	head = V3(0, 4.13, 0), -- the middle of the head
	headWide = 0.93, -- half of it, at the eyes: the sides are nearly flat (Head)
	headHigh = 0.98,
	headFront = 0.96,
	headBack = 1.0,
	neck = 0.27, -- radius
	shoulder = V3(0.5, 2.83, 0), -- the right one
	upper = 0.62, -- shoulder to elbow
	fore = 0.6, -- elbow to wrist
	hand = 0.42,
	arm = 0.2, -- radius above, below
	wrist = 0.165,
	hip = V3(0.3, 1.8, 0),
	thigh = 0.76,
	shin = 0.69,
	leg = 0.27, -- radius above, below
	ankle = 0.19,
	foot = 0.8, -- how long
	waistY = 2.1,
	neckY = 3.1,
}

local M = Figure.M
local function arm(side: number): CFrame
	return CFrame.Angles(0, 0, math.rad(Figure.SPREAD * side))
end

local function row(name: string, from: string?, x: number, y: number, z: number, side: number?)
	return { name = name, above = from, off = V3(x, y, z), side = side }
end

-- off: from the joint above, in its own space.
local ROWS = {
	row("root", nil, 0, Figure.FOOT, 0),
	row("waist", "root", 0, M.waistY - Figure.FOOT, 0),
	row("neck", "waist", 0, M.neckY - M.waistY, 0.02),
	row("leftshoulder", "waist", -M.shoulder.X, M.shoulder.Y - M.waistY, 0, -1),
	row("rightshoulder", "waist", M.shoulder.X, M.shoulder.Y - M.waistY, 0, 1),
	row("leftelbow", "leftshoulder", 0, -M.upper, 0),
	row("rightelbow", "rightshoulder", 0, -M.upper, 0),
	row("leftwrist", "leftelbow", 0, -M.fore, 0),
	row("rightwrist", "rightelbow", 0, -M.fore, 0),
	row("lefthip", "root", -M.hip.X, M.hip.Y - Figure.FOOT, 0),
	row("righthip", "root", M.hip.X, M.hip.Y - Figure.FOOT, 0),
	row("leftknee", "lefthip", 0, -M.thigh, 0),
	row("rightknee", "righthip", 0, -M.thigh, 0),
	row("leftankle", "leftknee", 0, -M.shin, 0),
	row("rightankle", "rightknee", 0, -M.shin, 0),
}

Figure.JOINTS = {} :: { any }
Figure.INDEX = {} :: { [string]: number }
local binds: { CFrame } = {}
local undo: { CFrame } = {}

for index, one in ROWS do
	Figure.INDEX[one.name] = index
	local from = if one.above then Figure.INDEX[one.above] else nil
	local place = CFrame.new(one.off)
	if one.side then
		place *= arm(one.side)
	end
	local bind = if from then binds[from] * place else place
	binds[index], undo[index] = bind, bind:Inverse()
	Figure.JOINTS[index] = {
		name = one.name,
		from = from,
		off = one.off,
		side = one.side,
		arm = one.side ~= nil and one.name:find("shoulder") ~= nil,
		at = bind.Position,
		turn = bind.Rotation,
	}
end

function Figure.bind(name: string): CFrame
	return binds[Figure.INDEX[name]]
end

local rad, angles3 = math.rad, CFrame.Angles

function Figure.solve(root: CFrame, angles: { [string]: Vector3 }, out: { CFrame }): { CFrame }
	out[1] = root
	local joints = Figure.JOINTS
	for index = 2, #joints do
		local joint = joints[index]
		local turn = angles[joint.name]
		local off = joint.off
		if turn and joint.side and joint.arm then
			-- With a head as big as this a raised arm needs its shoulder: it goes up and out with the arm.
			local up = math.clamp((-math.cos(rad(turn.X)) * math.cos(rad(turn.Z)) + 0.15) / 1.15, 0, 1)
			off += V3(0.17 * joint.side * up, 0.24 * up, 0)
		end
		local place = out[joint.from] * CFrame.new(off)
		out[index] = if turn then place * angles3(rad(turn.X), rad(turn.Y), rad(turn.Z)) else place
	end
	return out
end

-- Only her waist, for whoever does not need the rest yet.
function Figure.waist(root: CFrame, angles: { [string]: Vector3 }): CFrame
	local joint = Figure.JOINTS[Figure.INDEX.waist]
	local turn = angles.waist
	local place = root * CFrame.new(joint.off)
	return if turn then place * angles3(rad(turn.X), rad(turn.Y), rad(turn.Z)) else place
end

function Figure.warp(out: { CFrame }, base: CFrame, index: number): CFrame
	return base * out[index] * undo[index]
end

-- The bind pose itself as `out`.
function Figure.rest(): { CFrame }
	return table.clone(binds)
end

return Figure
