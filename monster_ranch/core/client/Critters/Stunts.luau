--[[
	Stunts: what a pet from the workshop does when the game says `critter:Do(name)`. Where the workshop's library (Kit/Clips and
	the line's own Moves) has the move, it is named here; what only this game needs (falling, clinging to a back, stars
	to the mouth ...) is written here in the same words (Kit/Clips and Kit/Solver say what the channels mean).

		Stunts.list[act] = { clip?, posture?, eyes? }
		Stunts.clips(library, solver, outline?) -> library with the moves below, for one form
		    outline = her outermost corners as she stands (Rigs.luau): long ones jump higher for a somersault
		Stunts.moods[name] = { channel = amount, eyes?, mouth? }     laid over everything while she feels so
]]

local Stunts = {}

-- a = clip played, posture = how she stays until it ends, eyes = while it lasts
Stunts.list = {
	jump = { clip = "leap" },
	land = { clip = "leap" },
	fall = { clip = "drop" },
	fly = { clip = "cling" },
	eat = { clip = "feast" },
	sleep = { posture = "sleep" },
	doze = { posture = "lie", eyes = "half" },
	lie = { posture = "lie" },
	sit = { posture = "sit" },
	curl = { posture = "sleep" },
	yawn = { clip = "yawn" },
	stretch = { clip = "stretch" },
	cheer = { clip = "victory" },
	wave = { clip = "wave" },
	wink = { clip = "wink" },
	pet = { clip = "petted" },
	shy = { clip = "shy" },
	proud = { clip = "proud" },
	shake = { clip = "shake" },
	sneeze = { clip = "sneeze" },
	tumble = { clip = "tumble" },
	bump = { clip = "bump" },
	shove = { clip = "shove" },
	peek = { clip = "peek" },
	shiver = { clip = "shiver" },
	hop = { clip = "hop" },
	trick = { clip = "spin" },
	roll = { clip = "roll" },
	dance = { clip = "dance" },
}

Stunts.moods = {
	calm = {},
	dizzy = { nod = -7, neck = -8, ear = 14, eyes = "dizzy", mouth = "mOh" }, -- a body too large for her
	happy = { tailUp = 8, nod = 2 },
	excited = { tailUp = 16, nod = 4, ear = -6, browY = 0.5 },
	hungry = { nod = 5, neck = 4, browY = 0.6, mouth = "mOh" },
	sleepy = { nod = -9, neck = -8, y = -0.05, ear = 22, tailUp = -14, eyes = "half", mouth = "mSmile" },
	sad = {
		nod = -14,
		neck = -20,
		y = -0.10,
		ear = 48,
		tailUp = -30,
		browTilt = 22,
		browY = 0.4,
		mouth = "mSad",
	},
	scared = { y = -0.24, arch = 12, ear = 60, tailUp = -34, browTilt = 24, browY = 0.7, mouth = "mSad" },
	proud = { chest = 7, neck = 6, nod = 6, tailUp = 18, crown = 0.3 },
}

-- there and back, `times` in `seconds`, `size` to each side
local function sway(seconds: number, times: number, size: number, around: number?): { any }
	local out, middle = {}, around or 0
	for i = 0, times * 2 do
		table.insert(out, i / (times * 2) * seconds)
		table.insert(out, middle + (if i % 2 == 0 then -size else size))
	end
	return out
end

local MOVES = {
	-- paws in the air, everything that hangs flies up
	drop = {
		len = 1.2,
		loop = true,
		into = 0.18,
		keys = {
			Fw = { 0, 0 },
			Hw = { 0, 0 },
			Fz = { 0, 0.30, 0.6, 0.42, 1.2, 0.30 },
			Fy = { 0, 0.34 },
			Fx = { 0, 0.24 },
			Fp = { 0, 34 },
			Hz = { 0, -0.36, 0.6, -0.26, 1.2, -0.36 },
			Hy = { 0, 0.12 },
			Hx = { 0, 0.24 },
			Hp = { 0, 44 },
			pitch = { 0, -7, 0.6, -2, 1.2, -7 },
			roll = { 0, -4, 0.6, 4, 1.2, -4 },
			nod = { 0, -4 },
			ear = { 0, 42, 0.3, 56, 0.6, 42, 0.9, 56, 1.2, 42 },
			tailUp = { 0, 48 },
			tailWag = sway(1.2, 2, 18),
			squash = { 0, 0.35 },
			cy = { 0, 0.5 },
			browY = { 0, 0.8 },
		},
		face = { { 0, "open", "mOpen" }, { 0.75, "happy", "mOpen" } },
	},
	-- belly on somebody's back, four paws hold on, the wind pulls at the rest
	cling = {
		len = 1.0,
		loop = true,
		into = 0.2,
		keys = {
			low = { 0, 0.80, 0.5, 0.74, 1.0, 0.80 },
			Fw = { 0, 0 },
			Hw = { 0, 0 },
			Fz = { 0, 0.46 },
			Fx = { 0, 0.34 },
			Fy = { 0, 0.22 },
			Fp = { 0, 34 },
			Hz = { 0, -0.36 },
			Hx = { 0, 0.36 },
			Hy = { 0, 0.18 },
			Hp = { 0, 46 },
			nod = { 0, 8, 0.5, 11, 1.0, 8 },
			ear = sway(1.0, 3, 6, 50),
			tailUp = { 0, 14 },
			tailWag = sway(1.0, 2, 24),
			cy = { 0, 0.2 },
			browY = { 0, 0.5 },
		},
		face = { { 0, "open", "mOpen" }, { 0.6, "happy", "mOpen" } },
	},
	-- the stars come from in front: up on the toes, paws treading, mouth open
	feast = {
		len = 0.92,
		loop = true,
		into = 0.18,
		keys = {
			FLy = { 0, 0, 0.23, 0.26, 0.46, 0, 0.92, 0 },
			FRy = { 0, 0, 0.46, 0, 0.69, 0.26, 0.92, 0 },
			y = { 0, 0.03, 0.23, 0.09, 0.46, 0.03, 0.69, 0.09, 0.92, 0.03 },
			roll = { 0, -2, 0.23, 3, 0.69, -3, 0.92, -2 },
			neck = { 0, 8 },
			nod = { 0, 9 },
			tailUp = { 0, 14 },
			tailWag = sway(0.92, 2, 30),
			ear = { 0, -10 },
			browY = { 0, 0.8 },
		},
		face = { { 0, "open", "mOpen" } },
	},
	yawn = {
		len = 2.0,
		keys = {
			nod = { 0, 0, 0.25, -5, 0.7, 22, 1.3, 27, 1.65, -4, 2.0, 0 },
			neck = { 0, 0, 0.7, 10, 1.3, 12, 1.7, 0, 2.0, 0 },
			squash = { 0, 0, 0.25, -0.2, 0.8, 0.45, 1.3, 0.5, 1.6, -0.25, 2.0, 0 },
			ear = { 0, 0, 0.6, 34, 1.3, 38, 1.7, 0, 2.0, 0 },
			tailUp = { 0, 0, 0.8, 20, 1.3, 24, 1.8, 0, 2.0, 0 },
			browY = { 0, 0, 0.6, 0.8, 1.3, 0.8, 1.7, 0, 2.0, 0 },
		},
		face = {
			{ 0, "half", "mSmile" },
			{ 0.32, "shut", "mOh" },
			{ 0.55, "shut", "mShout" },
			{ 1.38, "shut", "mOh" },
			{ 1.6, "half", "mSmile" },
			{ 1.85, "open", "mSmile" },
		},
	},
	sneeze = {
		len = 1.5,
		into = 0.08,
		keys = {
			nod = { 0, 0, 0.2, 10, 0.34, 6, 0.66, 24, 0.80, 26, "in", 0.86, -30, 1.0, -12, 1.2, 0, 1.5, 0 },
			neck = { 0, 0, 0.66, 10, 0.80, 12, "in", 0.86, -16, 1.1, 0, 1.5, 0 },
			squash = { 0, 0, 0.7, 0.5, 0.80, 0.55, "in", 0.86, -0.9, 1.05, 0.2, 1.25, 0, 1.5, 0 },
			gz = { 0, 0, 0.82, 0, "out", 0.92, -0.22, 1.2, -0.10, 1.5, 0 },
			ear = { 0, 0, 0.7, 24, 0.86, -20, 1.0, 30, 1.2, 0, 1.5, 0 },
			tailUp = { 0, 0, 0.8, 26, 0.92, -16, 1.2, 0, 1.5, 0 },
			cheeks = { 0, 0, 0.7, 0.8, 0.86, 0, 1.5, 0 },
			tilt = { 0, 0, 0.95, 0, 1.05, 10, 1.15, -10, 1.25, 6, 1.35, 0, 1.5, 0 },
		},
		face = {
			{ 0, "half", "mSmile" },
			{ 0.3, "half", "mOh" },
			{ 0.82, "zap", "mShout" },
			{ 1.0, "dot", "mOh" },
			{ 1.28, "open", "mSmile" },
		},
	},
	wave = {
		len = 1.7,
		keys = {
			FRy = { 0, 0, 0.24, 1.35, 1.35, 1.35, 1.7, 0 },
			FRz = { 0, 0, 0.24, 0.50, 1.35, 0.50, 1.7, 0 },
			FRx = {
				0,
				0,
				0.24,
				0.30,
				0.42,
				0.75,
				0.62,
				0.15,
				0.82,
				0.75,
				1.02,
				0.15,
				1.22,
				0.70,
				1.4,
				0.2,
				1.7,
				0,
			},
			FRp = { 0, 0, 0.24, -30, 1.35, -30, 1.7, 0 },
			x = { 0, 0, 0.24, -0.10, 1.35, -0.10, 1.7, 0 },
			roll = { 0, 0, 0.24, 5, 1.35, 5, 1.7, 0 },
			tilt = { 0, 0, 0.3, -12, 0.82, -7, 1.35, -12, 1.7, 0 },
			nod = { 0, 0, 0.3, 5, 1.35, 5, 1.7, 0 },
			tailWag = { 0, 0, 0.2, 28, 0.5, -28, 0.8, 28, 1.1, -28, 1.4, 20, 1.7, 0 },
			browY = { 0, 0, 0.2, 0.8, 1.4, 0.8, 1.7, 0 },
		},
		face = { { 0, "open", "mOpen" }, { 0.5, "happy", "mOpen" }, { 1.3, "open", "mOpen" } },
	},
	wink = {
		len = 0.55,
		into = 0.06,
		keys = {
			tilt = { 0, 0, 0.12, -13, 0.4, -13, 0.55, 0 },
			nod = { 0, 0, 0.12, 4, 0.4, 4, 0.55, 0 },
			squash = { 0, 0, 0.10, 0.3, 0.3, -0.1, 0.55, 0 },
			earL = { 0, 0, 0.12, 14, 0.4, 14, 0.55, 0 },
			cheeks = { 0, 0, 0.12, 0.7, 0.4, 0.7, 0.55, 0 },
		},
		face = { { 0, "happy|open", "mOpen" } },
	},
	shy = {
		len = 2.6,
		into = 0.2,
		keys = {
			turn = { 0, 0, 0.35, 30, 1.45, 30, 1.65, 14, 1.95, 14, 2.1, 28, 2.4, 24, 2.6, 0 },
			nod = { 0, 0, 0.35, -20, 1.45, -20, 1.65, -10, 1.95, -10, 2.1, -20, 2.6, 0 },
			tilt = { 0, 0, 0.35, 12, 2.3, 12, 2.6, 0 },
			y = { 0, 0, 0.35, -0.16, 2.3, -0.16, 2.6, 0 },
			FRy = { 0, 0, 0.4, 0.42, 0.7, 0.30, 1.0, 0.42, 1.3, 0.30, 1.6, 0.42, 2.3, 0.35, 2.6, 0 },
			FRz = { 0, 0, 0.4, 0.26, 2.3, 0.26, 2.6, 0 },
			FRx = { 0, 0, 0.4, -0.18, 2.3, -0.18, 2.6, 0 },
			ear = { 0, 0, 0.3, 46, 2.2, 46, 2.6, 0 },
			tailUp = { 0, 0, 0.4, -20, 2.3, -20, 2.6, 0 },
			tailWag = { 0, 0, 0.6, 26, 1.2, -10, 1.8, 26, 2.3, 0, 2.6, 0 },
			cheeks = { 0, 0, 0.4, 0.9, 2.3, 0.9, 2.6, 0 },
			browTilt = { 0, 0, 0.3, 18, 2.3, 18, 2.6, 0 },
			lookX = { 0, 0, 1.6, 0, 1.7, -1, 1.95, -1, 2.05, 0, 2.6, 0 },
		},
		face = {
			{ 0, "open", "mOh" },
			{ 0.25, "shut", "mSmile" },
			{ 1.62, "open", "mSmile" },
			{ 2.02, "shut", "mSmile" },
			{ 2.45, "open", "mSmile" },
		},
	},
	proud = {
		len = 1.8,
		into = 0.16,
		keys = {
			chest = { 0, 0, 0.35, 12, 1.4, 12, 1.8, 0 },
			neck = { 0, 0, 0.35, 11, 1.4, 11, 1.8, 0 },
			nod = { 0, 0, 0.35, 12, 1.4, 12, 1.8, 0 },
			squash = { 0, 0, 0.12, -0.35, 0.4, 0.45, 1.4, 0.40, 1.8, 0 },
			tailUp = { 0, 0, 0.35, 30, 1.4, 30, 1.8, 0 },
			tailWag = { 0, 0, 0.5, 16, 0.8, -16, 1.1, 16, 1.4, -8, 1.8, 0 },
			ear = { 0, 0, 0.3, -12, 1.4, -12, 1.8, 0 },
			crown = { 0, 0, 0.35, 0.6, 1.4, 0.6, 1.8, 0 },
			bib = { 0, 0, 0.35, -14, 1.4, -14, 1.8, 0 },
			browY = { 0, 0, 0.3, 0.7, 1.4, 0.7, 1.8, 0 },
		},
		face = { { 0, "zap", "mSmile" }, { 0.3, "happy", "mSmile" }, { 1.3, "open", "mOpen" } },
	},
	bump = {
		len = 1.6,
		into = 0.03,
		keys = {
			gz = { 0, 0, "out", 0.16, -0.55, 1.2, -0.40, 1.6, 0 },
			squash = { 0, -0.9, 0.16, 0.5, 0.34, -0.5, 0.55, 0.2, 0.8, 0, 1.6, 0 },
			pitch = { 0, 0, 0.12, 14, 0.36, -4, 0.6, 0, 1.6, 0 },
			nod = { 0, -14, 0.14, 26, 0.4, -10, 0.7, 0, 1.6, 0 },
			tilt = { 0, 0, 0.45, 12, 0.75, -12, 1.05, 10, 1.3, -4, 1.6, 0 },
			ear = { 0, 0, 0.14, -26, 0.5, 40, 1.3, 30, 1.6, 0 },
			tailUp = { 0, 0, 0.14, 30, 0.5, -16, 1.3, -10, 1.6, 0 },
			Fz = { 0, 0, 0.16, 0.30, 1.2, 0.20, 1.6, 0 },
		},
		face = {
			{ 0, "zap", "mShout" },
			{ 0.36, "dizzy", "mOh" },
			{ 1.2, "open", "mSad" },
			{ 1.45, "open", "mSmile" },
		},
	},
	shove = {
		len = 1.1,
		into = 0.06,
		keys = {
			gz = { 0, 0, 0.20, -0.22, "in", 0.36, 0.55, 0.7, 0.45, 1.1, 0 },
			pitch = { 0, 0, 0.20, 10, 0.36, -11, 0.7, -8, 1.1, 0 },
			Fy = { 0, 0, 0.20, 0.30, 0.36, 0.75, 0.6, 0.70, 0.85, 0, 1.1, 0 },
			Fz = { 0, 0, 0.20, 0.10, 0.36, 0.72, 0.6, 0.70, 0.9, 0.1, 1.1, 0 },
			Fp = { 0, 0, 0.36, -40, 0.6, -40, 0.9, 0, 1.1, 0 },
			nod = { 0, 0, 0.20, -10, 0.36, 8, 0.7, 6, 1.1, 0 },
			squash = { 0, 0, 0.20, -0.5, 0.36, 0.5, 0.8, -0.2, 1.1, 0 },
			tailUp = { 0, 0, 0.3, 26, 1.1, 0 },
			browTilt = { 0, 0, 0.15, -14, 0.6, -14, 0.9, 0, 1.1, 0 },
		},
		face = { { 0, "zap", "mSmile" }, { 0.32, "zap", "mShout" }, { 0.7, "happy", "mOpen" } },
	},
	-- its nose comes down to somebody small who stands before it (hero, Fond: stopped where they touch)
	nose = {
		len = 2.6,
		into = 0.15,
		away = 0.5,
		keys = {
			dip = { 0, 0, 1.3, 1, 1.9, 1, 2.6, 0 },
			ear = { 0, 0, 0.5, 12, 1.9, 12, 2.6, 0 },
			tailUp = { 0, 0, 0.5, 12, 2.6, 0 },
			tailWag = sway(2.6, 4, 16),
		},
		face = {
			{ 0, "open", "mSmile" },
			{ 0.45, "half", "mSmile" },
			{ 0.62, "shut", "mSmile" },
			{ 2.1, "happy", "mOpen" },
		},
	},
	peek = {
		len = 2.4,
		loop = true,
		into = 0.25,
		keys = {
			hz = { 0, 0.26 },
			hy = { 0, 0.05, 1.2, 0.0, 2.4, 0.05 },
			z = { 0, 0.12 },
			pitch = { 0, -4 },
			tilt = { 0, 14, 0.9, 14, 1.2, -14, 2.1, -14, 2.4, 14 },
			ear = { 0, -16 },
			tailUp = { 0, 18 },
			tailWag = sway(2.4, 2, 14),
			browY = { 0, 1 },
		},
		face = { { 0, "open", "mOh" }, { 1.2, "open", "mSmile" } },
	},
	shiver = {
		len = 0.24,
		loop = true,
		into = 0.08,
		keys = {
			x = { 0, -0.035, 0.06, 0.035, 0.12, -0.035, 0.18, 0.035, 0.24, -0.035 },
			tilt = { 0, -2.5, 0.06, 2.5, 0.12, -2.5, 0.18, 2.5, 0.24, -2.5 },
			y = { 0, -0.14 },
			ear = { 0, 34 },
			tailUp = { 0, 16 },
			squash = { 0, -0.2 },
		},
		face = { { 0, "zap", "mSad" } },
	},
	hop = {
		len = 0.6,
		into = 0.05,
		keys = {
			ry = { 0, 0, 0.13, 0, "out", 0.30, 0.50, "in", 0.46, 0, 0.6, 0 },
			squash = { 0, 0, 0.11, -0.7, "out", 0.20, 0.6, 0.38, 0.1, "out", 0.50, -0.7, 0.6, 0 },
			Fy = { 0, 0, 0.13, 0, 0.30, 0.22, 0.46, 0, 0.6, 0 },
			Hy = { 0, 0, 0.14, 0, 0.30, 0.14, 0.46, 0, 0.6, 0 },
			ear = { 0, 0, 0.13, -8, 0.32, 26, 0.5, -6, 0.6, 0 },
			tailUp = { 0, 0, 0.3, 14, 0.6, 0 },
		},
		face = { { 0, "happy", "mOpen" } },
	},
	spin = {
		len = 1.3,
		into = 0.05,
		keys = {
			ry = { 0, 0, 0.26, 0, "out", 0.56, 2.1, "in", 0.88, 0, 1.3, 0 },
			ryaw = { 0, 0, 0.24, 0, 0.86, 360, "hold", 0.861, 0, 1.3, 0 },
			squash = { 0, 0, 0.18, -0.9, "out", 0.32, 0.8, 0.6, 0.2, "out", 0.95, -0.9, 1.12, 0.25, 1.3, 0 },
			Fy = { 0, 0, 0.28, 0, 0.5, 0.55, 0.86, 0, 1.3, 0 },
			Hy = { 0, 0, 0.28, 0, 0.5, 0.45, 0.86, 0, 1.3, 0 },
			Fx = { 0, 0, 0.28, 0, 0.5, 0.30, 0.86, 0, 1.3, 0 },
			ear = { 0, 0, 0.26, 10, 0.6, 40, 0.92, -14, 1.3, 0 },
			tailUp = { 0, 0, 0.5, 30, 0.9, 0, 1.3, 0 },
			nod = { 0, 0, 0.9, 0, 1.05, 10, 1.3, 0 },
		},
		face = { { 0, "zap", "mSmile" }, { 0.3, "happy", "mOpen" } },
	},
}

-- A turn in the air: { it starts, she is highest, it ends, she is down again }, in seconds.
local TUMBLE, ROLL = { 0, 0.42, 0.86, 0.88 }, { 0.28, 0.74, 1.18, 1.2 }
local DEEP, FINE = 0.25, 0.1 -- body heights in the ground: too much, and nobody sees it
local MOST = 1.6 -- body heights: who needs a higher jump than that whirls round instead (WHIRL)

-- Turns that are high enough for her head (over, in legs) can still push the rest of her into the ground: a wyrm is long, a
-- ghost wears a hat. Then this says how high she has to be; nil: she is too long to turn over at all.
local function room(over: number, turn: { number }, pitch: boolean, solver: any, points: { Vector3 }): number?
	local pivot, leg = solver.pivot, solver.leg
	local worst, need = 0, over
	for i = 1, 15 do
		local t = turn[1] + (turn[4] - turn[1]) * i / 16
		local angle = 2 * math.pi * math.clamp((t - turn[1]) / (turn[3] - turn[1]), 0, 1)
		local up = if t < turn[2]
			then 1 - (1 - (t - turn[1]) / (turn[2] - turn[1])) ^ 2
			else 1 - ((t - turn[2]) / (turn[4] - turn[2])) ^ 2
		local sin, cos = math.sin(angle), math.cos(angle)
		local low = 0
		for _, point in points do
			local y = point.Y - pivot.Y
			low =
				math.min(low, pivot.Y + (if pitch then y * cos + point.Z * sin else y * cos + point.X * sin))
		end
		worst = math.min(worst, low + up * over * leg)
		need = math.max(need, (-low - FINE) / (up * leg))
	end
	if worst >= -DEEP then
		return over
	end
	return if need * leg <= MOST then need else nil
end

-- For the long ones: a hop and once round; a newborn flops from side to side.
local WHIRL = {
	roll = {
		len = 1.6,
		into = 0.06,
		keys = {
			ry = { 0, 0, 0.28, 0, "out", 0.74, 1.6, "in", 1.2, 0, 1.6, 0 },
			ryaw = { 0, 0, 0.26, 0, 1.18, 360, "hold", 1.181, 0, 1.6, 0 },
			squash = { 0, 0, 0.2, -0.9, "out", 0.36, 0.6, 0.74, -0.2, "out", 1.27, -0.9, 1.44, 0.2, 1.6, 0 },
			ear = { 0, 0, 0.5, 40, 1.0, 40, 1.25, -14, 1.6, 0 },
		},
		face = { { 0, "zap", "mSmile" }, { 0.34, "happy", "mOpen" } },
	},
	tumble = {
		len = 3.0,
		into = 0.04,
		keys = {
			ry = { 0, 0, "out", 0.42, 1.5, "in", 0.88, 0, 3.0, 0 },
			rroll = { 0, 0, 0.42, 14, 0.88, 0, 1.2, 7, 1.6, -6, 2.0, 5, 2.4, 0, 3.0, 0 },
			squash = { 0, -0.3, 0.42, -0.4, 0.9, -1.0, 1.1, 0.35, 1.3, 0, 3.0, 0 },
			tilt = { 0, 0, 1.1, 0, 1.35, 14, 1.7, -14, 2.05, 12, 2.3, 0, 3.0, 0 },
			ear = { 0, 30, 0.9, -20, 1.2, 30, 2.3, 30, 2.7, 0, 3.0, 0 },
		},
		face = {
			{ 0, "zap", "mShout" },
			{ 0.9, "zap", "mSad" },
			{ 1.12, "dizzy", "mOh" },
			{ 2.36, "zap", "mSad" },
			{ 2.72, "open", "mSmile" },
		},
	},
}

-- Turns head over heels in the air, and over her side.
local function somersault(over: number, roll: number): any
	return {
		tumble = {
			len = 3.0,
			into = 0.04,
			keys = {
				ry = { 0, 0, "out", 0.42, over, "in", 0.88, 0, 3.0, 0 },
				rpitch = { 0, 0, "line", 0.86, -360, "hold", 0.861, 0, 3.0, 0 },
				Fw = { 0, 0, 0.70, 0, 0.88, 1, 3.0, 1 },
				Hw = { 0, 0, 0.70, 0, 0.88, 1, 3.0, 1 },
				Fy = { 0, 0.3, 0.7, 0.3, 0.88, 0, 3.0, 0 },
				Hy = { 0, 0.3, 0.7, 0.3, 0.88, 0, 3.0, 0 },
				squash = { 0, -0.3, 0.42, -0.4, 0.9, -1.0, 1.1, 0.35, 1.3, 0, 3.0, 0 },
				y = { 0, 0, 0.9, -0.30, 1.3, -0.12, 2.3, -0.12, 2.6, 0, 3.0, 0 },
				Fx = { 0, 0, 0.95, 0.14, 2.3, 0.14, 2.7, 0, 3.0, 0 },
				Hx = { 0, 0, 0.95, 0.16, 2.3, 0.16, 2.7, 0, 3.0, 0 },
				tilt = {
					0,
					0,
					1.1,
					0,
					1.35,
					14,
					1.7,
					-14,
					2.05,
					12,
					2.3,
					0,
					2.42,
					-16,
					2.54,
					16,
					2.66,
					-12,
					2.78,
					0,
					3.0,
					0,
				},
				roll = { 0, 0, 1.1, 0, 1.4, 4, 1.8, -4, 2.2, 3, 2.5, 0, 3.0, 0 },
				ear = { 0, 30, 0.9, -20, 1.2, 30, 2.3, 30, 2.7, 0, 3.0, 0 },
			},
			face = {
				{ 0, "zap", "mShout" },
				{ 0.9, "zap", "mSad" },
				{ 1.12, "dizzy", "mOh" },
				{ 2.36, "zap", "mSad" },
				{ 2.72, "open", "mSmile" },
			},
		},
		roll = {
			len = 1.6,
			into = 0.06,
			keys = {
				ry = { 0, 0, 0.28, 0, "out", 0.74, roll, "in", 1.2, 0, 1.6, 0 },
				rroll = { 0, 0, 0.28, 0, "line", 1.18, 360, "hold", 1.181, 0, 1.6, 0 },
				squash = {
					0,
					0,
					0.20,
					-0.9,
					"out",
					0.36,
					0.6,
					0.74,
					-0.2,
					"out",
					1.27,
					-0.9,
					1.44,
					0.2,
					1.6,
					0,
				},
				Fw = { 0, 1, 0.28, 1, 0.40, 0, 1.06, 0, 1.18, 1, 1.6, 1 },
				Hw = { 0, 1, 0.28, 1, 0.40, 0, 1.06, 0, 1.18, 1, 1.6, 1 },
				Fy = { 0, 0, 0.30, 0, 0.5, 0.35, 1.0, 0.35, 1.18, 0, 1.6, 0 },
				Hy = { 0, 0, 0.30, 0, 0.5, 0.35, 1.0, 0.35, 1.18, 0, 1.6, 0 },
				ear = { 0, 0, 0.5, 40, 1.0, 40, 1.25, -14, 1.6, 0 },
			},
			face = { { 0, "zap", "mSmile" }, { 0.34, "happy", "mOpen" } },
		},
	}
end

-- The leap without its way up: where she is is the critter's business.
local function leap(jump: any): any
	local out = table.clone(jump)
	out.keys = table.clone(jump.keys)
	out.keys.ry, out.keys.gz, out.keys.gx = nil, nil, nil
	out.tracks, out.marks = nil, nil
	out.into, out.stay = 0.06, true
	return out
end

function Stunts.clips(library: any, solver: any, outline: string?): any
	local out = table.clone(library)
	local top = 1
	for _, name in { "crown", "earL2", "head" } do
		if solver.tip[name] then
			top = solver.tip[name].Y
			break
		end
	end
	local over = math.max(1.2, (top - 2 * solver.pivot.Y) / solver.leg + 0.35)
	local points = {}
	local numbers = string.split(outline or "", " ")
	for i = 1, #numbers - 3, 4 do -- the bone, then its place in thousandths
		local x, y, z = tonumber(numbers[i + 1]), tonumber(numbers[i + 2]), tonumber(numbers[i + 3])
		if x and y and z then
			table.insert(points, Vector3.new(x / 1000, y / 1000, z / 1000))
		end
	end
	local head, side = room(over, TUMBLE, true, solver, points), room(over, ROLL, false, solver, points)
	local turns = if head and side then somersault(head, side) else WHIRL
	for _, list in { MOVES, turns } do
		for name, clip in list do
			out[name] = clip
		end
	end
	-- A line may bring its own way of doing them.
	for name in Stunts.list do
		if library["game_" .. name] then
			out[Stunts.list[name].clip or name] = library["game_" .. name]
		end
	end
	out.leap = leap(out.jump)
	return out
end

return Stunts
