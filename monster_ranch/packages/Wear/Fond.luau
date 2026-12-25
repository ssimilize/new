--!native
--# selene: allow(mixed_table)
--[[
	Fond: she strokes her own monster, on her own feet, for as long as a finger rests on it (design/wild/HERO.md 7.4). Four sizes, four
	ways to love somebody: she kneels to a kitten and takes its face in her hands, she lays her cheek in the neck of a horse, she
	throws both arms round the paw of a house, and on a hill she leans with all of herself and looks up. As Deeds, which take these in.

		Fond.NAME[size + 1] = name of the deed          Fond.REACH[size + 1] = studs from her middle to its fur: nearer, or her hands
		                                                do not get there
		Fond.NOSE[size + 1] = name of the scene in which their noses touch, false: its nose is too high up
		and the scene "beckon": come here, with one hand
		Fond.nudged(size, left) -> name         it has pushed her from her left or right, to see whether she is still there (HERO.md 7.4):
		                                        she stumbles, swings back, laughs and pats it. The push falls at the start
		Fond.meet(touch, dt, mouth, head, look, back) -> back, event?     every frame while two noses meet (touch = {}): how far its
		                                                snout pushes her back (mover.Back; `back` = as far as she is now), on the way
		                                                down and up again; "touch" once, where they are nearest, then "gone"
	d.flank(point) -> place on its fur beside that point, way out of it (Hero/Deed, Hero/Fur)
]]

return function(Poses: any): any
	local sin, pi = math.sin, math.pi
	local function v(x: number, y: number?, z: number?): Vector3
		return Vector3.new(x, y or 0, z or 0)
	end
	local ROWS, P = Poses.ROWS, Poses.Acts.P
	local HALF = ROWS.run.wings
	local FACE, PUSH = 1.3, 2.8 -- studs: from the middle of her head to a nose at hers; as far as it may push her
	local Fond = {
		LIST = {} :: { [string]: any },
		NAME = {},
		REACH = { 1.7, 2, 1.7, 1.9 },
		NOSE = { "nosekitten", "nosehorse", false, false },
	}

	function Fond.meet(
		touch: any,
		dt: number,
		mouth: Vector3,
		head: Vector3,
		look: Vector3,
		back: number
	): (number, string?)
		local way = mouth - head
		local before, high = way.X * look.X + way.Z * look.Z, math.abs(way.Y)
		-- Above her nothing is in the way; below her face there is the rest of her.
		local room = if way.Y < 0 then FACE * 0.8 else 0
		room = math.max(room, math.sqrt(math.max(0, FACE * FACE - high * high)))
		local want = math.clamp(back + room - before, 0, PUSH)
		touch.t = (touch.t or 0) + dt
		touch.least = math.min(touch.least or math.huge, way.Magnitude)
		if touch.at then
			local since = touch.t - touch.at
			-- A long neck needs a while until it is out of her way; from a small one she herself has risen.
			local gone = since > (if way.Y < 0 then 0.3 else 0.75) or since > 0.2 and want < 0.05
			return want, if gone then "gone" else nil
		end
		-- Up and down only: she herself gives way along the ground.
		local past = touch.t > 0.4 and high > (touch.high or math.huge) + 0.04
		touch.high = math.min(touch.high or math.huge, high)
		if high < 0.35 and before < room + 0.4 or past or touch.t > 1.1 then
			touch.at = touch.t
			return want, "touch"
		end
		return want, nil
	end

	-- Come here: her hand folds twice, and the second time all of her asks.
	Poses.ACTS.beckon = {
		seconds = 1.35,
		keys = {
			{
				0,
				P({
					rs = v(104, 0, 30),
					re = v(6),
					ls = v(-8, 0, -20),
					le = v(22),
					w = v(4, -6, 0),
					n = v(4, 6, 0),
					quick = 20,
					hand = 0,
				}),
				face = "o",
			},
			{
				0.22,
				P({
					rs = v(74, 0, 34),
					re = v(6),
					ls = v(-10, 0, -22),
					le = v(24),
					w = v(-9, 8, 0),
					n = v(4, -8, 0),
					dip = 8,
					quick = 24,
					hand = 0.2,
					move = function(t, more)
						local fold = 0.5 - 0.5 * math.cos(t * 13)
						more("rightelbow", 74 * fold)
						more("rightwrist", 40 * fold)
						more("rightshoulder", 10 * fold)
						more("waist", -3 * fold)
					end,
				}),
				face = "laugh",
				say = "call",
			},
			{ 1.15, P({ S = v(6, 0, 20), E = 22, n = v(4, 0, -5), quick = 16 }), face = "smile" },
		},
	}
	-- Nose to nose. Her eyes are shut for it, and then she has to laugh.
	local function nose(name: string, before: any, there: any, after: any)
		Poses.ACTS[name] = {
			seconds = 1.35,
			keys = {
				{ 0, P(before), face = "love" },
				{ 0.34, P(there), face = "kiss" },
				{ 0.92, P(after), face = "laugh" },
			},
		}
	end
	local function kneels(more: any): any
		local row: any =
			{ rh = v(88, 0, 10), rk = -92, ra = 4, lh = v(-6, 0, -8), lk = -92, la = -34, quick = 15 }
		for key, value in more do
			row[key] = value
		end
		return row
	end
	-- To a kitten she goes down on all fours: only there her nose is as low as its nose.
	local function fours(more: any): any
		local row: any = { H = v(6, 0, 6), K = -96, A = -34, S = v(80, 0, 18), E = 14, hand = 0, quick = 15 }
		for key, value in more do
			row[key] = value
		end
		return row
	end
	nose(
		"nosekitten",
		fours({ w = -58, n = v(34), ahead = -0.7 }),
		fours({ w = -92, n = v(26), S = v(94, 0, 26), E = 34, ahead = -0.6, quick = 14 }),
		kneels({ S = v(52, 0, 14), E = 34, w = -20, n = v(4, 0, 9) })
	)
	nose(
		"nosehorse",
		{ S = v(-14, 0, 16), E = 18, w = -4, n = 8, quick = 14 },
		{ S = v(-30, 0, 20), E = 14, w = -15, n = 20, A = -20, quick = 15 },
		{ S = v(20, 0, 18), E = 40, w = 2, n = v(2, 0, 9), quick = 16 }
	)

	-- Pushed from her left: one foot catches her, she swings back to it, and has to laugh. A kitten pushes her shin.
	local function nudged(name: string, pushed: any, sees: any, pats: any)
		for side, turn in
			{
				left = function(row)
					return row
				end,
				right = Poses.mirror,
			}
		do
			Poses.ACTS[name .. side] = {
				seconds = 2.7,
				keys = {
					{ 0, turn(P(pushed)), face = "startled", say = "step" },
					{ 0.36, turn(P(sees)), face = "laugh", say = "giggle" },
					{ 1.35, turn(P(pats)), face = "love", say = "pat" },
				},
			}
		end
	end
	local function shakes(t: number, more: any)
		local s = math.abs(sin(t * 13)) * math.max(0.25, 1 - t * 0.7)
		more("waist", -5 * s)
		more("neck", 5 * s)
	end
	nudged("nudge", {
		rs = v(26, 0, 104),
		re = v(14),
		ls = v(34, 0, -58),
		le = v(34),
		rh = v(8, 0, 30),
		rk = -8,
		lh = v(-4, 0, 4),
		lk = -22,
		la = -14,
		w = v(-5, -8, -19),
		n = v(6, 8, 14),
		hand = 0,
		quick = 27,
	}, {
		rs = v(44, 0, -10),
		re = v(98),
		ls = v(22, 0, -64),
		le = v(16),
		rh = v(0, 0, 14),
		lh = v(0, 0, -5),
		w = v(-3, 18, 7),
		n = v(12, 46, 5),
		quick = 17,
		move = shakes,
	}, {
		rs = v(8, 0, 18),
		re = v(24),
		ls = v(38, 0, -84),
		le = v(10),
		rh = v(0, 0, 8),
		lh = v(0, 0, -6),
		w = v(-2, 14, 9),
		n = v(8, 44, 9),
		hand = 0.05,
		quick = 15,
		move = function(t, more)
			more("leftshoulder", 0, 0, 13 * math.max(0, sin(t * 11)))
		end,
	})
	nudged("nudgelow", {
		rs = v(14, 0, 88),
		re = v(16),
		ls = v(14, 0, -80),
		le = v(16),
		rh = v(4, 0, 9),
		rk = -14,
		lh = v(46, 0, -16),
		lk = -78,
		w = v(-4, 0, -9),
		n = v(-26, 26, 4),
		hand = 0,
		quick = 27,
	}, {
		S = v(10, 0, 26),
		E = 74,
		rh = v(0, 0, 8),
		lh = v(0, 0, -8),
		w = v(-20, 20, 5),
		n = v(-24, 34, 6),
		quick = 17,
		move = shakes,
	}, {
		rs = v(30, 0, 14),
		re = v(56),
		ls = v(46, 0, -30),
		le = v(4),
		H = v(66, 0, 12),
		K = -104,
		A = 26,
		w = v(-34, 22, 6),
		n = v(-2, 22, 6),
		hand = 0.05,
		quick = 15,
		move = function(t, more)
			more("leftshoulder", 9 * math.max(0, sin(t * 11)))
		end,
	})
	function Fond.nudged(size: number, left: boolean): string
		return (if size == 0 then "nudgelow" else "nudge") .. (if left then "left" else "right")
	end

	-- There and back, and there it takes its time: a hand strokes with the fur and comes back over the air.
	local function stroke(t: number, pace: number): (number, number)
		local u = t * pace % 1
		if u < 0.7 then
			return 0.5 - 0.5 * math.cos(u / 0.7 * pi), 0
		end
		local back = (u - 0.7) / 0.3
		return 0.5 + 0.5 * math.cos(back * pi), sin(back * pi)
	end

	local function add(
		size: number,
		name: string,
		row: any,
		hand: (any, number) -> (Vector3, Vector3, number, number)
	)
		local whole = "fond" .. name
		ROWS[whole] = row
		Fond.NAME[size + 1] = whole
		Fond.LIST[whole] = {
			body = whole,
			whole = whole,
			arms = "both",
			turn = 0.8,
			hand = function(d: any, side: number): any
				-- where she would like to have it, how her fingers lie, how far it is lifted off, how closed it is
				local want, way, lift, grip = hand(d, side)
				local spot, out = d.flank(want)
				if not spot then
					return nil
				end
				return { at = spot + out * lift, out = out, way = way, grip = grip, lift = 0.02 }
			end,
		}
	end

	add(
		0,
		"kitten",
		P({
			rh = v(88, 0, 10),
			rk = -92,
			ra = 4,
			lh = v(-6, 0, -8),
			lk = -92,
			la = -34,
			S = v(58, 0, 10),
			E = 34,
			w = -22,
			n = v(2, 0, 7),
			face = "love",
			quick = 13,
			hand = 0.1,
			wings = HALF,
			move = function(t, more)
				more("neck", 1.5 * sin(t * 1.9), 0, 5 * sin(t * 1.1))
				more("waist", 1.2 * sin(t * 1.9))
			end,
		}),
		-- One hand holds its cheek, the other one goes from its forehead down behind the ear.
		function(d, side)
			local much, air = 0, 0
			if side > 0 then
				much, air = stroke(d.t, 0.62)
			end
			local at = d.chest + d.look * 1.1 + d.right * ((0.36 + 0.12 * much) * side)
			return at - d.up * (0.35 + 0.45 * (if side > 0 then much else 0.7)),
				d.look * 0.7 + d.up * 0.5,
				0.12 * air,
				0.12
		end
	)
	add(
		1,
		"horse",
		P({
			rh = v(14, 0, 8),
			rk = -18,
			ra = 4,
			lh = v(-14, 0, -8),
			lk = -10,
			la = -4,
			S = v(74, 0, 18),
			E = 40,
			w = v(-13, 10, 0),
			n = v(-2, 34, -16),
			face = "calm",
			quick = 12,
			hand = 0,
			wings = HALF,
			move = function(t, more)
				more("neck", 1.5 * sin(t * 1.4), 4 * sin(t * 0.9), 2 * sin(t * 1.2))
				more("waist", 1.2 * sin(t * 1.4), 2 * sin(t * 0.9))
			end,
		}),
		-- One lies in its neck, the other one strokes along it, long and slow.
		function(d, side)
			if side < 0 then
				return d.chest + d.look * 1.2 - d.right * 0.42 + d.up * 0.55,
					d.up * 0.8 + d.right * 0.5,
					0,
					0.1
			end
			local much, air = stroke(d.t, 0.42)
			return d.chest + d.look * 1.2 + d.right * (0.1 + 0.75 * much) + d.up * (0.4 - 0.45 * much),
				d.up * 0.5 - d.right * 0.6,
				0.16 * air,
				0.05
		end
	)
	add(
		2,
		"house",
		P({
			H = v(6, 0, 7),
			K = -10,
			A = 3,
			S = v(78, 0, 52),
			E = 26,
			w = v(-9, -6, 0),
			n = v(-4, -52, -6),
			face = "love",
			quick = 11,
			hand = 0,
			wings = HALF,
			move = function(t, more)
				more("waist", 1.4 * sin(t * 1.3), 0, 2.4 * sin(t * 1.05))
				more("neck", 1.5 * sin(t * 1.3))
			end,
		}),
		-- As far round it as her arms go, and one hand pats.
		function(d, side)
			local pat = if side > 0 then math.max(0, sin(d.t * 5.2)) * math.max(0, sin(d.t * 0.8)) else 0
			return d.chest + d.look * 0.9 + d.right * (1.15 * side) + d.up * (0.12 * side),
				d.up * 0.25 - d.right * side,
				0.13 * pat,
				0.12
		end
	)
	add(
		3,
		"hill",
		P({
			rh = v(34, 0, 7),
			rk = -38,
			ra = 6,
			lh = v(-24, 0, -7),
			lk = -6,
			la = -22,
			S = v(108, 0, 14),
			E = 18,
			w = -16,
			n = v(40, 0, 6),
			face = "sparkle",
			quick = 10,
			hand = 0,
			wings = HALF,
			move = function(t, more)
				-- It breathes, and she goes along with it.
				more("waist", 2.4 * sin(t * 0.8))
				more("neck", 4 * sin(t * 0.5), 9 * sin(t * 0.37))
			end,
		}),
		function(d, side)
			local much, air = 0, 0
			if side > 0 then
				much, air = stroke(d.t, 0.3)
			end
			return d.chest
				+ d.look * 1.2
				+ d.right * ((0.46 + 0.2 * much) * side)
				+ d.up * (0.85 - 0.6 * much),
				d.up,
				0.14 * air,
				0
		end
	)

	return Fond
end
