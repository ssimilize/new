--!strict
--[[
	Moves: poses that only the effects need. Requiring this adds them to the figure's own list (Wear/Poses, a row is all it
	takes); then hero:Pose("tiptoe").

		tiptoe    creeping past somebody who sleeps: hands dangling, knees high, slow
		caught    the same, frozen on one leg
		royal     chin up, a fist on the hip, the other hand held out to be kissed
		nod       asleep on her feet
		dangle    held by the scruff
		patted    a hand on her head: she ducks a little and likes it
		still     both hands on what stands before her on the ground
		draw      low, one hand (her left) at the other hip: before the cut
		cut       after it: a long step, that arm out and up
		poke      on her toes, leaning over, one finger out (her left)
		halt      one finger up and out to the side (her left), the other hand at the hip: that is far enough
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Poses: any = require(ReplicatedStorage.Packages.Wear.Poses)

local sin, cos, max = math.sin, math.cos, math.max
local function v(x: number, y: number?, z: number?): Vector3
	return Vector3.new(x, y or 0, z or 0)
end

local FOLDED = Poses.ROWS.stand.wings

local Moves: { [string]: any } = {
	tiptoe = {
		hand = 0.45,
		arm = { 62, 6 },
		elbow = 82,
		leg = { 16, 4 },
		knee = 24,
		foot = -26,
		waist = -16,
		neck = 14,
		quick = 20,
		wings = FOLDED,
		face = "sad",
		move = function(t, add)
			local p = t * 8.5
			local s = sin(p)
			local one, two = max(0, s), max(0, -s)
			add("lefthip", 58 * one)
			add("leftknee", -64 * one)
			add("righthip", 58 * two)
			add("rightknee", -64 * two)
			add("waist", 3 * cos(2 * p), 6 * s, 3 * s)
			add("neck", 0, -12 * sin(t * 3.1), 0)
			add("leftelbow", 10 * sin(2 * p))
			add("rightelbow", 10 * sin(2 * p + 1))
		end,
	},
	caught = {
		hand = 0,
		arm = { 74, 24 },
		elbow = 92,
		leg = { 6, 4 },
		knee = 8,
		foot = -26,
		waist = 6,
		neck = 4,
		quick = 40,
		wings = FOLDED,
		face = "surprised",
		more = { lefthip = v(72, 0, -4), leftknee = v(-88), leftankle = v(-20) },
		move = function(t, add)
			-- She does not move. She trembles.
			add("waist", 0.7 * sin(t * 47), 0, 0.8 * sin(t * 31))
			add("leftknee", 2 * sin(t * 43))
		end,
	},
	royal = {
		hand = { 0.15, 1 },
		arm = { 6, 24 },
		elbow = 30,
		leg = { 0, 7 },
		waist = 9,
		neck = 9,
		quick = 15,
		wings = Poses.ROWS.cheer and Poses.ROWS.cheer.wings or FOLDED,
		face = "smirk",
		more = {
			rightshoulder = v(-26, 0, 56),
			rightelbow = v(20, 0, 92),
			leftshoulder = v(58, 0, -34),
			leftelbow = v(38),
			neck = v(9, 12, -5),
			righthip = v(12, -16, 10),
			rightknee = v(-14),
		},
		move = function(t, add)
			add("waist", 1.2 * sin(t * 2.4))
			add("leftshoulder", 3 * sin(t * 2.4))
			add("neck", 1.4 * sin(t * 2.4 - 0.7))
		end,
	},
	nod = {
		hand = 0.3,
		arm = { 6, 8 },
		elbow = 10,
		leg = { 6, 4 },
		knee = 12,
		foot = 6,
		waist = -10,
		neck = -20,
		quick = 7,
		wings = FOLDED,
		face = "sleepy",
		move = function(t, add)
			add("neck", 4 * sin(t * 2.2), 0, 7)
			add("waist", 1.5 * sin(t * 2.2 + 0.6), 0, 4 * sin(t * 1.3))
		end,
	},
	dangle = {
		hand = 0.2,
		arm = { 26, 26 },
		elbow = 30,
		leg = { 26, 12 },
		knee = 40,
		ground = false,
		high = 0.1,
		waist = -6,
		neck = 8,
		foot = -24,
		quick = 14,
		wings = FOLDED,
		face = "surprised",
		move = function(t, add)
			for side, sign in { left = -1, right = 1 } do
				add(side .. "hip", 13 * sign * sin(t * 7))
				add(side .. "knee", 12 * sin(t * 7 + sign))
				add(side .. "shoulder", 7 * sin(t * 6 + sign), 0, 5 * sign * sin(t * 6.5))
			end
		end,
	},
	halt = {
		hand = { 0.1, 0.8 },
		arm = { 4, 18 },
		elbow = 18,
		leg = { 0, 8 },
		waist = 3,
		neck = -6,
		quick = 30,
		wings = FOLDED,
		face = "calm",
		more = {
			leftshoulder = v(20, 0, -138),
			leftelbow = v(6),
			rightshoulder = v(-24, 0, 52),
			rightelbow = v(40, 0, -92),
			waist = v(2, 0, -5),
		},
	},
	poke = {
		hand = { 0.1, 0.9 },
		arm = { -20, 16 },
		elbow = 24,
		leg = { 4, 4 },
		foot = -34,
		waist = -15,
		neck = 12,
		quick = 26,
		wings = FOLDED,
		face = "tease",
		more = {
			leftshoulder = v(96, 0, -4),
			leftelbow = v(4),
			righthip = v(-16, 0, 4),
			rightknee = v(-22),
		},
		move = function(t, add)
			add("waist", 0.8 * sin(t * 9), 0, 0.8 * sin(t * 7))
		end,
	},
	patted = {
		hand = 0.25,
		arm = { 12, 14 },
		elbow = 34,
		leg = { 18, 8 },
		knee = 34,
		foot = 16,
		waist = -7,
		neck = -9,
		quick = 26,
		wings = FOLDED,
		face = "happy",
	},
	still = {
		hand = 0.8,
		arm = { 34, -10 },
		elbow = 38,
		leg = { 0, 5 },
		neck = -4,
		quick = 10,
		wings = FOLDED,
		face = "sleepy",
		move = function(t, add)
			add("waist", 0.8 * sin(t * 1.6))
			add("neck", -0.8 * sin(t * 1.6))
		end,
	},
	draw = {
		hand = { 1, 0.6 },
		arm = { 10, 22 },
		elbow = 30,
		leg = { 34, 14 },
		knee = 62,
		foot = 24,
		waist = -16,
		neck = 12,
		quick = 26,
		wings = FOLDED,
		face = "determined",
		more = {
			leftshoulder = v(52, 0, 34),
			leftelbow = v(48),
			rightshoulder = v(-12, 0, 24),
			waist = v(-16, 22, 0),
			neck = v(12, -18, 0),
		},
	},
	cut = {
		hand = { 1, 0.3 },
		arm = { 0, 40 },
		elbow = 16,
		leg = { 6, 26 },
		knee = 8,
		waist = -4,
		neck = 6,
		quick = 60,
		wings = FOLDED,
		face = "neutral",
		more = {
			leftshoulder = v(12, 0, -100),
			leftelbow = v(6),
			rightshoulder = v(-26, 0, 46),
			lefthip = v(26, 0, -34),
			leftknee = v(-46),
			righthip = v(-8, 0, 36),
			waist = v(-4, 0, -12),
			neck = v(6, 0, 10),
		},
	},
}
for name, one in Moves do
	Poses.ROWS[name] = one
end

return Moves
