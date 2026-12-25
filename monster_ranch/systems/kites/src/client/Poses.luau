--[[
	Poses: how the hero holds a rope, as rows of packages/Wear/Poses. kites_hold leaning into it, kites_up on tiptoe when a kitten pulls,
	kites_drag heels in the grass, kites_brace a gust, kites_lost nothing left in the hand, kites_fly herself on the rope, kites_glad.
]]
local Poses = require(game:GetService("ReplicatedStorage").Packages.Wear.Poses)

local P = Poses.Acts.P
local V3 = Vector3.new
local sin = math.sin

local function pull(size: number, pace: number)
	return function(t: number, add: any)
		local s = sin(t * pace)
		add("waist", size * 0.5 * s)
		add("rightshoulder", size * s, 0, 0)
		add("leftshoulder", size * sin(t * pace - 0.7), 0, 0)
		add("neck", -size * 0.4 * s, 3 * sin(t * 0.8))
	end
end

local ROWS = {
	kites_hold = P({
		rs = V3(122, 0, -4),
		re = 26,
		ls = V3(92, 0, 10),
		le = 40,
		w = 7,
		n = 13,
		rh = V3(16, 0, 10),
		lh = V3(-14, 0, -9),
		K = -8,
		face = "gale",
		hand = 1,
		quick = 13,
		move = pull(4, 3.1),
	}),
	kites_up = P({
		rs = V3(166, 0, 4),
		re = 8,
		ls = V3(150, 0, -2),
		le = 16,
		w = 9,
		n = 24,
		A = -26,
		face = "joy",
		hand = 1,
		quick = 15,
		move = pull(6, 8),
	}),
	kites_drag = P({
		S = V3(88, 0, -4),
		E = 8,
		w = -14,
		n = 12,
		H = V3(46, 0, 9),
		K = -14,
		A = 22,
		tilt = 24,
		face = "effort",
		hand = 1,
		quick = 14,
		move = pull(4, 13),
	}),
	kites_brace = P({
		S = V3(100, 0, -2),
		E = 34,
		w = -4,
		n = 8,
		H = V3(30, 0, 16),
		K = -34,
		A = 10,
		tilt = 12,
		face = "determined",
		hand = 1,
		quick = 18,
		move = pull(3, 17),
	}),
	kites_lost = P({ S = V3(60, 0, 46), E = 50, w = 6, n = 12, face = "surprised", hand = 0, quick = 20 }),
	kites_laugh = P({
		S = V3(30, 0, -12),
		E = 86,
		w = -12,
		n = 6,
		face = "laugh",
		hand = 0.6,
		quick = 14,
		move = pull(7, 15),
	}),
	kites_fly = P({
		S = V3(166, 0, 0),
		E = 6,
		H = V3(-14, 0, 8),
		K = -22,
		w = 12,
		n = 22,
		tilt = -74,
		ground = false,
		high = 0,
		face = "joy",
		hand = 1,
		quick = 10,
		move = function(t, add)
			add("lefthip", 24 * sin(t * 9))
			add("righthip", -24 * sin(t * 9))
			add("tilt", 6 * sin(t * 2.3))
			add("waist", 5 * sin(t * 4))
		end,
	}),
}
for name, row in ROWS do
	Poses.ROWS[name] = row
end
return ROWS
