--[[
	Face: where the features of Medusa stand, and what she does with them. A face painted on a dome is a cushion from the road, so hers stands
	up: two eyes like those of a frog, a nose, cheeks, lips. The pictures: shared/FaceKit; who moves them: client/Face.

	  Face.skin(x, z) -> studs              her skin as it is drawn, in studs of the world (x, z from her middle; -z is where her chin is);
	                                        what one walks on is Place.face, the same but for the rim
	  Face.EYES, NOSE, MOUTH, CHEEKS, HEM   where, from her middle
	  Face.part(x, y, z) -> "left" | "right" | "nose" | nil          what somebody comes down on
	  Face.gaze(eye, target) -> yaw, pitch  each eye for itself: whoever sits on her nose makes her squint
	  Face.lid(open) -> degrees             how far the lid is turned back: 0 shut, 1 wide open
	  Face.awake(hour) -> 0..1              how wide she has her eyes by herself: dreamy at night
	  Face.blink(beat, eye) -> 0..1         1 = shut, for a moment, never at the same interval; one eye after the other
	  Face.mouth(gum, laugh) -> pout, laugh 0..1 each: what is there of the two mouths. With a bubble before it no mouth can laugh
	  Face.hem(n, beat, giggle) -> cframe, swell       the n-th scallop of her hem, from her middle: it breathes with her heart, and a giggle
	                                        (0..1) runs round it from her chin to both sides
	  Face.pick(list, old) -> user | nil    whom she looks at: { user, x, y, z, up } (up = in the air); not another one every moment
]]

local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

local UP, RIM, HIGH, THICK = 12, 124, 30, 8.7 -- her bell: world_jelly/Kit/floor, and Place

local Face = {
	X = Lands.ById.jelly.x,
	Z = Lands.ById.jelly.z,
	R = 34, -- an eye
	OUT = 4, -- its middle over the skin
	HEM = { count = 16, r = 119, y = 7 },
	SEE = 420, -- so far she sees whoever moves
}

function Face.skin(x: number, z: number): number
	local r = math.min(math.sqrt(x * x + z * z) / RIM, 1)
	local steep = (HIGH * 2.4 * r ^ 1.4 + 9 / 0.14 * math.clamp((r - 0.84) / 0.12, 0, 1)) / RIM
	return UP + HIGH * (1 - r ^ 2.4) - 9 * math.max(0, r - 0.86) / 0.14 + THICK * math.sqrt(1 + steep * steep)
end

local function on(x: number, z: number, lift: number): Vector3
	return Vector3.new(x, Face.skin(x, z) + lift, z)
end

Face.EYES = { on(-46, -34, Face.OUT), on(46, -34, Face.OUT) }
Face.NOSE = on(0, -56, 4)
Face.MOUTH = on(0, -91, 0)
Face.CHEEKS = { on(-55, -83, 0), on(55, -83, 0) }

function Face.part(x: number, y: number, z: number): string?
	for n, eye in Face.EYES do
		if (x - eye.X) ^ 2 + (z - eye.Z) ^ 2 < (Face.R * 0.85) ^ 2 and y > eye.Y + 4 then
			return if n == 1 then "left" else "right"
		end
	end
	local nose = Face.NOSE
	return if (x - nose.X) ^ 2 + (z - nose.Z) ^ 2 < 13 * 13 and y < nose.Y + 14 then "nose" else nil
end

function Face.gaze(eye: Vector3, target: Vector3): (number, number)
	local way = target - eye
	local flat = math.sqrt(way.X * way.X + way.Z * way.Z)
	if flat < 1e-3 and math.abs(way.Y) < 1e-3 then
		return math.pi, 0
	end
	return math.atan2(way.X, way.Z), math.clamp(math.atan2(way.Y, flat), math.rad(-14), math.rad(82))
end

function Face.lid(open: number): number
	return 62 + 88 * math.clamp(open, 0, 1)
end

function Face.awake(hour: number): number
	local late = math.clamp(math.min((hour - 19.5) / 2, 24), 0, 1)
	local early = if hour < 12 then math.clamp((6.5 - hour) / 1.5, 0, 1) else 0
	return 0.86 - 0.4 * math.max(late, early)
end

function Face.blink(beat: number, eye: number): number
	beat -= (eye - 1) * 0.3
	local n = math.floor(beat / 7)
	local at = 1 + (n * 0.618 % 1) * 5 -- somewhere in these seven beats
	local p = beat % 7 - at
	if p >= 0 and p < 0.4 then
		return 1 - math.abs(p / 0.2 - 1)
	end
	return 0
end

function Face.mouth(gum: number, laugh: number): (number, number)
	local free = 1 - math.clamp((gum - 0.12) / 0.1, 0, 1)
	local wide = math.clamp(laugh, 0, 1) * free
	return 1 - wide, wide
end

function Face.hem(n: number, beat: number, giggle: number): (CFrame, number)
	local hem = Face.HEM
	local a = math.pi + (n - 0.5) / hem.count * 2 * math.pi
	local round = math.abs((n - 0.5) / hem.count - 0.5) * 2 -- 1 at her chin, 0 behind her head
	local breath = math.sin((beat / 8 - 0.06) * 2 * math.pi)
	local wave = math.sin(beat * math.pi * 1.5 * 2 + round * 9)
	local up = hem.y + 0.9 * breath + 3.4 * giggle * wave
	return CFrame.Angles(0, a, 0) * CFrame.new(0, up, hem.r + 1.2 * breath),
		1 + 0.03 * breath + 0.09 * giggle * wave
end

function Face.pick(list: { any }, old: number?): number?
	local best, most = nil, -math.huge
	for _, one in list do
		local far = math.sqrt(one.x * one.x + one.z * one.z)
		if far < Face.SEE then
			local score = (if one.up then 300 else 0) - far + (if one.user == old then 60 else 0)
			if score > most then
				best, most = one.user, score
			end
		end
	end
	return best
end

return Face
