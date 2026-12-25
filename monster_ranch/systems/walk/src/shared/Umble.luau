--!strict
--[[
	Umble: where the parts of his face sit and what they do in each mood. Numbers only: the Kit models him round them, client/Giant moves him
	by them, the preview and the check of his eyes read the same ones. In the frame of his head: front +z, the neck ends at the origin.

		Umble.FACES[name] = asleep, peek, doze, awake, happy, glad, wow, hum, yawn
		Umble.face(name) -> face                 a copy to blend with
		Umble.blend(face, to, share)             face goes this far towards the other one
		Umble.parts(face) -> { [part] = CFrame } eye_l eye_r lid_l lid_r low_l low_r brow_l brow_r jaw nose, to be put behind the head's own CFrame
		Umble.ear(side, flap, back) -> CFrame    the root of an ear; flap = degrees it is lifted, back = degrees it is laid back
]]

export type Face = {
	lid: number, -- the upper lids: 0 wide open, 1 shut
	low: number, -- the lower ones: 0 down, 1 up under the eye, 2.4 so far that it meets the upper one in an arch (his eyes smile)
	wink: number, -- so much more shut is the lid on his right
	up: number, -- the brows, studs
	tilt: number, -- degrees, the inner ends up
	jaw: number, -- degrees it hangs open
	lookX: number,
	lookY: number, -- -1 to 1
	ear: number, -- degrees both ears are lifted
	nose: number, -- 1 = it twitches up
}

local Umble = {
	EYE = { x = 15.2, y = 14.4, z = 26.4, r = 11.3, turn = 13, lean = -4, droop = 6 },
	BROW = { x = 14, y = 27.6, z = 31.4 },
	HINGE = { y = 0.5, z = 14 },
	NOSE = { y = 5.4, z = 47.6 },
	EAR = { x = 21, y = 23, z = 8 },
	FACES = {} :: { [string]: Face },
}

local function face(
	lid: number,
	low: number,
	wink: number,
	up: number,
	tilt: number,
	jaw: number,
	x: number,
	y: number,
	ear: number
): Face
	return {
		lid = lid,
		low = low,
		wink = wink,
		up = up,
		tilt = tilt,
		jaw = jaw,
		lookX = x,
		lookY = y,
		ear = ear,
		nose = 0,
	}
end

local FACES = Umble.FACES
FACES.awake = face(0.12, 0.35, 0, 1.8, 8, 0, 0, 0.04, 8) -- lids up, brows lifted: how he walks, and how he looks at her
FACES.doze = face(0.52, 0.4, 0, 0, 8, 0, 0, -0.1, 0) -- half shut, when nothing happens
FACES.happy = face(0.3, 2.35, 0, 2.8, 11, 12, 0, 0.1, 16) -- she strokes his nose: his eyes smile
FACES.asleep = face(1, 0.4, 0, -1.4, 6, 0, 0, 0, -4)
FACES.peek = face(1, 0.4, -0.72, 0.6, 2, 0, 0.35, 0.1, 4) -- one eye, to see who is there
FACES.glad = face(0.05, 0.85, 0, 2.6, 13, 13, 0, 0.12, 12)
FACES.wow = face(0, 0.15, 0, 3.4, 12, 17, 0, 0.18, 24)
FACES.hum = face(0.93, 0.8, 0, 1.2, 10, 4, 0, 0, 3)
FACES.yawn = face(1, 0.9, 0, 2.6, 16, 38, 0, 0, -10)

function Umble.face(name: string): Face
	return table.clone(FACES[name])
end

function Umble.blend(face_: Face, to: Face, share: number)
	local a, b = face_ :: any, to :: any
	for key, value in b do
		a[key] += (value - a[key]) * share
	end
end

local rad = math.rad
local OPEN, SHUT = 58, -15 -- degrees of the edge of an upper lid
local DOWN, HIGH = -58, -17 -- of a lower one

function Umble.eye(side: number): CFrame
	local e = Umble.EYE
	return CFrame.new(side * e.x, e.y, e.z)
		* CFrame.Angles(0, rad(side * e.turn), 0)
		* CFrame.Angles(rad(e.lean), 0, rad(-side * e.droop)) -- the inner corners a little higher: level ones look angry from below
end

-- Between which degrees an eye is open: { the upper lid's edge, the lower one's }.
function Umble.open(f: Face, side: number): { number }
	local shut = math.clamp(f.lid + (if side == -1 then f.wink else 0), 0, 1)
	local low = DOWN + (HIGH - DOWN) * math.clamp(f.low, 0, 2.5)
	low = math.max(low, low + (SHUT - 1 - low) * math.clamp(shut * 3 - 2, 0, 1)) -- they meet
	return { math.max(OPEN + (SHUT - OPEN) * shut, low + 1), low }
end

function Umble.parts(f: Face): { [string]: CFrame }
	local out = {}
	for _, side in { -1, 1 } do
		local name, eye = if side == 1 then "_l" else "_r", Umble.eye(side)
		out["eye" .. name] = eye * CFrame.Angles(rad(-f.lookY * 20), rad(f.lookX * 16 - side * 9), 0)
		local open = Umble.open(f, side)
		out["lid" .. name] = eye * CFrame.Angles(rad(-open[1]), 0, 0)
		out["low" .. name] = eye * CFrame.Angles(rad(-open[2]), 0, 0)
		local shut = math.clamp(f.lid + (if side == -1 then f.wink else 0), 0, 1)
		local b = Umble.BROW
		out["brow" .. name] = CFrame.new(
			side * b.x,
			b.y + f.up - 2 * math.max(0, shut - 0.6),
			b.z - f.up * 0.45
		) * CFrame.Angles(0, rad(side * 24), 0) * CFrame.Angles(0, 0, rad(-side * f.tilt))
	end
	local h = Umble.HINGE
	out.jaw = CFrame.new(0, h.y, h.z) * CFrame.Angles(rad(f.jaw), 0, 0) * CFrame.new(0, -h.y, -h.z)
	local n, up = Umble.NOSE, f.nose
	out.nose = CFrame.new(0, n.y + 0.9 * up, n.z - 0.3 * up) * CFrame.Angles(rad(-7 * up), 0, 0)
	return out
end

function Umble.ear(side: number, flap: number, back: number): CFrame
	local e = Umble.EAR
	return CFrame.new(side * e.x, e.y, e.z)
		* CFrame.Angles(0, rad(side * back), 0)
		* CFrame.Angles(0, 0, rad(side * flap))
end

return Umble
