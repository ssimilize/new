--!native
--# selene: allow(mixed_table)
--[[
	Life: what the world does to her, and she with it (design/wild/HERO.md, 3): into the bath and out again, warm hands at a fire, a
	song in three heights, a foot in the clay. Acts like all others: on a monster arms, back and head do them.

		dunk         2.5 s   under she goes, nose shut; up again, shakes herself like a dog, looks what has become of her
		shakeoff     1.1 s   only the shaking
		warm         loop    hands to the fire, rubbed, and to the fire again
		sing1..3     loops   low (from the belly), middle (hand on her heart), high (on her toes, an arm in the air), on the beat
		stuck        loop    a foot that does not come out of the clay

		Life.TOUCH[act] = { left | right = { spot, from, to } }   as in Calls
		Life.SING = { names, low to high }
]]

return function(Poses: any): any
	local sin, cos, abs, max, min, pi = math.sin, math.cos, math.abs, math.max, math.min, math.pi
	local function v(x: number, y: number?, z: number?): Vector3
		return Vector3.new(x, y or 0, z or 0)
	end
	local ROWS, ACTS, P = Poses.ROWS, Poses.ACTS, Poses.Acts.P
	local HALF, OPEN, FOLDED = ROWS.run.wings, ROWS.cheer.wings, ROWS.stand.wings
	local Life = { TOUCH = {}, SING = { "sing1", "sing2", "sing3" } }

	-- ─── The bath ────────────────────────────────────────────────────────────────────

	-- Water leaves her at the ends: the head first, the arms a little later.
	local function shaking(long: number)
		return function(t: number, add: any)
			local much = min(1, t * 9) * max(0, 1 - t / long)
			local p = t * 46
			add("waist", 0, 17 * much * sin(p), 5 * much * sin(p + 0.8))
			add("neck", 0, -30 * much * sin(p + 0.5), 14 * much * sin(p + 1.3))
			for _, side in { "left", "right" } do
				add(side .. "shoulder", 14 * much * sin(p + 1.1), 0, 9 * much * cos(p))
				add(side .. "elbow", 16 * much * abs(sin(p + 1.5)))
			end
		end
	end
	local function shake(long: number): any
		return P({
			S = v(34, 0, 46),
			E = 34,
			H = v(26, 0, 16),
			K = -38,
			A = 12,
			w = -22,
			n = v(-10, 0, 0),
			hand = 0.1,
			face = "squeeze",
			quick = 34,
			wings = OPEN,
			move = shaking(long),
		})
	end
	ACTS.shakeoff = {
		seconds = 1.1,
		keys = {
			{ 0, shake(0.95), say = "shake" },
			{ 0.95, P({ S = v(8, 0, 20), E = 24, w = 3, n = 6, face = "happy", quick = 13, wings = HALF }) },
		},
	}
	ACTS.dunk = {
		seconds = 2.6,
		keys = {
			-- Breath, nose, down.
			{
				0,
				P({
					rs = v(70, 0, 6),
					re = 120,
					ls = v(158, 0, -18),
					le = 14,
					H = v(18, 0, 6),
					K = -34,
					A = 14,
					w = v(8, 0, 4),
					n = v(-6, 0, 6),
					hand = 0.1,
					face = "pout",
					quick = 26,
					wings = FOLDED,
					move = function(t, add)
						add("leftwrist", 0, 0, 24 * sin(t * 17)) -- bye-bye
					end,
				}),
				say = "gasp",
				press = 0.25,
			},
			{ 0.5, false, face = "squeeze" },
			-- And there she is again.
			{
				0.98,
				P({
					S = v(30, 0, 62),
					E = 20,
					w = 16,
					n = 20,
					hand = 0,
					face = "gale",
					quick = 34,
					wings = OPEN,
				}),
			},
			{ 1.14, shake(0.8), say = "shake" },
			-- What has become of me? Both sleeves, and she likes it.
			{
				1.95,
				P({
					S = v(66, 0, 16),
					E = 42,
					W = v(-30, 0, 0),
					w = 2,
					n = v(-14, 14, 4),
					hand = 0,
					face = "surprised",
					quick = 20,
					wings = HALF,
				}),
			},
			{ 2.2, false, face = "joy" },
		},
	}
	Life.TOUCH.dunk = { right = { "mouth", 0.04, 0.95 } }

	-- ─── The fire ────────────────────────────────────────────────────────────────────

	ACTS.warm = {
		seconds = 6,
		loop = true,
		work = true,
		keys = {
			{
				0,
				P({
					S = v(66, 0, 2),
					E = 22,
					W = v(-52, 0, 0),
					w = -9,
					n = v(-4, 6, 4),
					hand = 0.05,
					face = "happy",
					quick = 9,
					wings = FOLDED,
					move = function(t, add)
						local b = sin(t * 1.9)
						add("leftshoulder", 5 * b)
						add("rightshoulder", -5 * b)
						add("neck", 2 * sin(t * 0.9), 8 * sin(t * 0.6))
					end,
				}),
			},
			{
				3.4,
				P({
					S = v(56, 0, -16),
					E = v(62, 0, 0),
					w = -13,
					n = v(-8),
					hand = 0.25,
					face = "calm",
					quick = 15,
					wings = FOLDED,
					move = function(t, add)
						local r = sin(t * 19)
						add("leftshoulder", 7 * r)
						add("rightshoulder", -7 * r)
						add("neck", 0, 0, 3 * r)
					end,
				}),
			},
			{ 4.8, false, face = "smile" },
		},
	}

	-- ─── The song ────────────────────────────────────────────────────────────────────

	-- One mouth full of air a bar; her whole body goes along with it.
	local function song(name: string, face: string, pose: any, sway: number)
		pose.quick, pose.wings = 13, HALF
		pose.move = function(t: number, add: any)
			local bar = sin(t * pi) -- mover.Clock counts beats of half a second
			add("waist", 2.5 * abs(bar), sway * 0.6 * bar, sway * bar)
			add("neck", 5 * abs(bar), 0, -sway * 0.8 * bar)
			add("rightelbow", 6 * bar)
		end
		ACTS[name] = {
			seconds = 4,
			loop = true,
			work = true,
			beat = true,
			keys = { { 0, P(pose), face = face }, { 1.5, false, face = "smile" }, { 2, false, face = face } },
		}
	end
	song("sing1", "o", {
		rs = v(36, 0, -6),
		re = 84,
		ls = v(-6, 0, -30),
		le = 30,
		H = v(12, 0, 14),
		K = -20,
		A = 8,
		w = -3,
		n = -13,
		hand = 0.2,
	}, 8)
	song("sing2", "open", {
		rs = v(50, 0, -10),
		re = 98,
		ls = v(26, 0, -46),
		le = 26,
		H = v(4, 0, 9),
		K = -8,
		w = 5,
		n = 8,
		hand = 0.1,
	}, 6)
	song("sing3", "shout", {
		rs = v(158, 0, 46),
		re = 6,
		ls = v(46, 0, 6),
		le = 96,
		A = -26,
		high = 0.14,
		w = 13,
		n = 20,
		hand = 0,
	}, 4)
	Life.TOUCH.sing1 = { right = { "belly", 0.1, math.huge } }
	Life.TOUCH.sing2 = { right = { "heart", 0.1, math.huge } }

	-- ─── The clay ────────────────────────────────────────────────────────────────────

	ACTS.stuck = {
		seconds = 2.4,
		loop = true,
		work = true,
		keys = {
			-- Both hands at the knee, and up with it.
			{
				0,
				P({
					S = v(44, 0, -4),
					E = 30,
					rh = v(52, 0, 6),
					rk = -78,
					ra = -20,
					lh = v(10, 0, -10),
					lk = -24,
					la = 12,
					w = -30,
					n = 12,
					hand = 0.8,
					face = "effort",
					quick = 18,
					wings = HALF,
				}),
			},
			{
				0.5,
				P({
					S = v(30, 0, -4),
					E = 44,
					rh = v(66, 0, 6),
					rk = -84,
					ra = -34,
					lh = v(-2, 0, -12),
					lk = -10,
					la = 6,
					w = 16,
					n = -8,
					hand = 0.9,
					face = "squeeze",
					quick = 10,
					wings = OPEN,
					move = function(t, add)
						add("waist", 1.6 * sin(t * 44))
						add("rightankle", 3 * sin(t * 44))
					end,
				}),
				say = "whoa",
			},
			-- It pulls her back down.
			{
				1.5,
				P({
					S = v(40, 0, 70),
					E = 16,
					rh = v(30, 0, 8),
					rk = -46,
					ra = 6,
					lh = v(16, 0, -14),
					lk = -30,
					la = 10,
					w = -16,
					n = 14,
					hand = 0,
					face = "surprised",
					quick = 30,
					wings = OPEN,
				}),
				press = 0.3,
			},
			{ 1.9, false, face = "laugh" },
		},
	}

	return Life
end
