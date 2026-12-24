--!native
--# selene: allow(mixed_table)
--[[
	Acts: small scenes she plays. What she does when nobody asks anything of her, how she takes what happens, and the dances.
	An act has a name like a pose: hero:Pose("yawn") plays it, and it ends by itself (mover.Ended). The contract of an act and
	of its keys is in Poses.

		Acts.IDLE = { { name, when?, weight, feel? } }  for whoever chooses one (core/client/Hero/Mind); when: "night" "rain"
		                                              "cold" "music" "long" "pet" "close" "own" "holds" "friend", or nil for any
		                                              time; feel = a row of Mood.FEEL that goes with it
		Acts.DANCES = { name, ... }                   go round until somebody ends them; all in the beat of the music, 120 a
		                                              minute, so whoever dances the same one does it together

	All of them are our own. No dance here is one that somebody else has made known: see HERO.md 11.
]]

local BEAT = 0.5 -- seconds: the music of the game has 120 a minute

return function(Poses: any): any
	local sin, cos, abs, max, min, pi = math.sin, math.cos, math.abs, math.max, math.min, math.pi
	local function v(x: number, y: number?, z: number?): Vector3
		return Vector3.new(x, y or 0, z or 0)
	end
	local ROWS, ACTS = Poses.ROWS, Poses.ACTS
	local FOLDED, HALF, OPEN = ROWS.stand.wings, ROWS.run.wings, ROWS.cheer.wings
	local WIDE = { up = 30, sweep = -4, bend = 10, beat = 9, pace = 5, flat = 0 }

	-- A pose in few words. Capital letters: both sides, as the right one has it (forward, turn, out); small ones: one side.
	local SIDES = { S = "shoulder", E = "elbow", W = "wrist", H = "hip", K = "knee", A = "ankle" }
	local ONE = { w = "waist", n = "neck" }
	for key, joint in SIDES do
		ONE["l" .. string.lower(key)], ONE["r" .. string.lower(key)] = "left" .. joint, "right" .. joint
	end
	local function P(p: any): any
		local more = {}
		local dip = p.dip or 0
		more.lefthip, more.righthip = v(dip, 0, -5), v(dip, 0, 5)
		more.leftknee, more.rightknee = v(-2 * dip), v(-2 * dip)
		more.leftankle, more.rightankle = v(dip), v(dip)
		for key, joint in SIDES do
			local turn = p[key]
			if turn then
				turn = if type(turn) == "number" then v(turn) else turn
				more["right" .. joint] = turn
				more["left" .. joint] = v(turn.X, -turn.Y, -turn.Z)
			end
		end
		for key, joint in ONE do
			local turn = p[key]
			if turn then
				more[joint] = if type(turn) == "number" then v(turn) else turn
			end
		end
		return {
			arm = { 4, 18 },
			elbow = 18,
			leg = { 0, 5 },
			more = more,
			hand = p.hand or 0.4,
			quick = p.quick or 20,
			damp = p.damp,
			before = p.before,
			tilt = p.tilt,
			ground = p.ground,
			high = p.high,
			ahead = p.ahead,
			wings = p.wings or HALF,
			face = p.face,
			move = p.move,
		}
	end
	local mirror = Poses.mirror

	-- ─── With nothing to do ──────────────────────────────────────────────────────────

	local reach =
		P({ S = v(168, 0, 16), E = v(16), w = 10, n = 16, A = -16, face = "blink", hand = 0.9, quick = 9 })
	ACTS.yawn = {
		seconds = 3.3,
		keys = {
			{ 0, P({ S = v(20, 0, 24), E = 40, w = -4, n = -6, face = "sleepy", quick = 10 }) },
			{
				0.35,
				P({
					ls = v(150, 0, -26),
					le = v(60),
					rs = v(76, 0, -8),
					re = v(116),
					w = 9,
					n = v(14, 0, 5),
					A = -10,
					quick = 7,
					hand = 0.7,
				}),
				face = "yawn",
				say = "yawn",
			},
			{
				2.1,
				P({ S = v(10, 0, 18), E = 22, w = -7, n = v(-12, 0, -6), face = "sleepy", quick = 11 }),
				press = 0.18,
			},
			{
				2.7,
				P({
					S = v(4, 0, 20),
					E = 16,
					w = 2,
					n = v(2, 0, 0),
					quick = 22,
					face = "blink",
					move = function(t, add)
						add("neck", 0, 26 * sin(t * 30) * max(0, 1 - t / 0.45))
					end,
				}),
			},
		},
	}
	ACTS.stretch = {
		seconds = 3.4,
		keys = {
			{ 0, P({ S = v(70, 0, -14), E = 24, dip = 12, w = -8, n = -8, quick = 13, face = "neutral" }) },
			{ 0.35, reach },
			{
				1.15,
				P({
					S = v(168, 0, 14),
					E = 14,
					w = v(4, 0, 20),
					n = v(6, 0, 10),
					rh = v(0, 0, 14),
					A = -4,
					face = "blink",
					quick = 9,
				}),
			},
			{
				1.8,
				P({
					S = v(168, 0, 14),
					E = 14,
					w = v(4, 0, -20),
					n = v(6, 0, -10),
					lh = v(0, 0, -14),
					A = -4,
					face = "blink",
					quick = 9,
				}),
			},
			{ 2.5, reach, face = "happy" },
			{ 2.85, P({ S = v(-10, 0, 34), E = 10, w = 2, n = 4, face = "happy", quick = 15 }), press = 0.3 },
		},
	}
	local shade = P({
		rs = v(142, 0, 32),
		re = v(40, 0, -30),
		rw = v(-34, 0, -30),
		ls = v(-14, 0, -64),
		le = v(24, 0, 86),
		w = -8,
		n = v(6),
		rh = v(20, 0, 5),
		rk = v(-26),
		ra = v(6),
		lh = v(-6, 0, -5),
		quick = 15,
		face = "neutral",
		hand = 0.1,
	})
	ACTS.lookout = {
		seconds = 3.2,
		keys = {
			{ 0, shade },
			{ 0.5, Poses.with(shade, { more = { waist = v(-8, 26, 0), neck = v(6, 24, 0) } }) },
			{ 1.3, Poses.with(shade, { quick = 9, more = { waist = v(-8, -26, 0), neck = v(6, -26, 0) } }) },
			{
				2.2,
				Poses.with(shade, {
					more = {
						waist = v(2, 0, 0),
						neck = v(14),
						rightankle = v(-22),
						leftankle = v(-26),
						righthip = v(0, 0, 5),
						rightknee = v(0),
					},
				}),
				face = "surprised",
			},
			{ 2.75, P({ S = v(6, 0, 22), E = 20, w = 2, n = 4, face = "happy" }), press = 0.2 },
		},
	}
	ACTS.pebble = {
		seconds = 3,
		keys = {
			{
				0,
				P({
					S = v(-26, 0, 14),
					E = v(30, 0, -30),
					w = v(-10),
					n = v(-20, 0, 8),
					rh = v(8, 0, 5),
					rk = v(-12),
					quick = 13,
					face = "neutral",
				}),
			},
			{
				0.5,
				P({
					rs = v(44, 0, 26),
					ls = v(-34, 0, -26),
					E = 24,
					w = v(-8, 14, 0),
					n = v(-14),
					rh = v(-38, 0, 6),
					rk = v(-62),
					ra = v(-14),
					lh = v(6, 0, -5),
					lk = v(-12),
					la = v(6),
					quick = 14,
					face = "determined",
				}),
			},
			{
				0.85,
				P({
					rs = v(-44, 0, 30),
					ls = v(62, 0, -30),
					E = 14,
					w = v(12, -16, 0),
					n = v(8),
					rh = v(74, 0, 4),
					rk = v(-6),
					ra = v(-20),
					lh = v(-6, 0, -5),
					la = v(-14),
					quick = 38,
					damp = 0.45,
					face = "power",
				}),
				face = "determined",
				say = "kick",
			},
			{ 1.3, shade, face = "happy" },
			{
				2.3,
				P({
					rs = v(66, 0, 20),
					re = v(106),
					rw = v(-16),
					ls = v(4, 0, -20),
					le = v(20),
					w = v(6, 0, -5),
					n = v(10, 0, -6),
					hand = 0.9,
					quick = 22,
					before = 0.08,
				}),
				face = "smile",
			},
		},
	}
	local crossed = { S = v(46, 0, 4), E = v(88, 0, -58) }
	ACTS.waiting = {
		seconds = 3.4,
		keys = {
			{
				0,
				P({
					S = crossed.S,
					E = crossed.E,
					w = v(5, 0, -5),
					n = v(2, 10, 8),
					rh = v(12, -14, 8),
					rk = v(-14),
					quick = 17,
					move = function(t, add)
						add("rightankle", 15 * max(0, sin(t * 4 * pi)))
					end,
				}),
				face = "neutral",
			},
			{
				1.6,
				P({
					S = crossed.S,
					E = crossed.E,
					w = v(7, 0, 5),
					n = v(16, -16, -6),
					lh = v(12, 14, -8),
					lk = v(-14),
					quick = 15,
					move = function(t, add)
						add("leftankle", 15 * max(0, sin(t * 4 * pi)))
					end,
				}),
				face = "blink",
			},
			{
				2.8,
				P({ S = v(0, 0, 24), E = 16, w = -6, n = -8, quick = 10 }),
				face = "neutral",
				press = 0.16,
			},
		},
	}
	ACTS.sneeze = {
		seconds = 2.7,
		keys = {
			{ 0, P({ S = v(40, 0, 10), E = 96, W = -20, w = 6, n = 12, quick = 12, face = "surprised" }) },
			{
				0.45,
				P({ S = v(44, 0, 12), E = 100, W = -20, w = 12, n = 20, A = -12, quick = 12 }),
				face = "blink",
			},
			{ 0.7, P({ S = v(40, 0, 10), E = 96, W = -20, w = 7, n = 13, quick = 12 }), face = "surprised" },
			{
				0.95,
				P({ S = v(48, 0, 16), E = 104, W = -20, w = 17, n = 26, A = -20, quick = 12 }),
				face = "blink",
			},
			{
				1.25,
				P({ S = v(-46, 0, 32), E = 6, w = -40, n = -22, dip = 22, quick = 44, damp = 0.4 }),
				face = "squeeze",
				hop = { 0.35, 0.22, 0.5 },
				say = "sneeze",
			},
			{
				1.8,
				P({
					rs = v(72, 0, -10),
					re = v(118),
					ls = v(2, 0, -22),
					le = v(14),
					w = 2,
					n = v(2, 0, 4),
					hand = 0.9,
					quick = 18,
					move = function(t, add)
						add("rightshoulder", 0, 0, 7 * sin(t * 26))
					end,
				}),
				face = "wobble",
			},
			{ 2.4, P({ S = v(4, 0, 20), E = 16, n = 4 }), face = "smile" },
		},
	}
	-- On one leg, for fun; it goes wrong, and she saves it.
	ACTS.balance = {
		seconds = 3.6,
		keys = {
			{
				0,
				P({
					S = v(0, 0, 84),
					E = 4,
					rh = v(66, 0, 4),
					rk = v(-92),
					ra = v(-20),
					lh = v(0, 0, -1),
					n = 4,
					quick = 15,
					hand = 0,
					move = function(t, add)
						local w = sin(t * 3) * min(1, t)
						add("tilt", 0, 0, 3 * w)
						add("leftshoulder", 0, 0, -8 * w)
						add("rightshoulder", 0, 0, -8 * w)
					end,
				}),
				face = "smile",
			},
			{
				1.4,
				P({
					S = v(0, 0, 96),
					E = 4,
					rh = v(60, 0, 12),
					rk = v(-70),
					lh = v(0, 0, -1),
					n = 6,
					quick = 18,
					hand = 0,
					move = function(t, add)
						-- Both arms go like mills.
						local p, much = t * 15, min(1, t * 2)
						add("tilt", 7 * sin(t * 9) * much, 0, 9 * sin(t * 7) * much)
						add("leftshoulder", 58 * cos(p) * much, 0, -44 * sin(p) * much)
						add("rightshoulder", 58 * cos(p + 1) * much, 0, 44 * sin(p + 1) * much)
						add("waist", 12 * sin(t * 8) * much, 0, 10 * cos(t * 7) * much)
					end,
				}),
				face = "surprised",
				say = "whoa",
			},
			{
				2.6,
				P({
					S = v(24, 0, 62),
					E = 14,
					dip = 30,
					H = v(30, 0, 14),
					w = -12,
					n = 12,
					quick = 26,
					wings = OPEN,
				}),
				face = "wobble",
				press = 0.35,
			},
			{
				3,
				P({
					rs = v(70, 0, 10),
					re = v(112, 0, -6),
					ls = v(-6, 0, -20),
					le = v(20),
					w = 4,
					n = v(4, 0, -6),
					quick = 16,
				}),
				face = "blink",
				say = "phew",
			},
		},
	}
	ACTS.shoes = {
		seconds = 2.9,
		keys = {
			{
				0,
				P({
					rs = v(-34, 0, 18),
					re = v(30),
					ls = v(24, 0, -56),
					le = v(16),
					rh = v(-16, 0, 4),
					rk = v(-104),
					ra = v(20),
					lh = v(4, 0, -2),
					lk = v(-6),
					w = v(8, -22, 10),
					n = v(-14, -40, 8),
					quick = 14,
				}),
				face = "neutral",
			},
			{
				1.2,
				P({
					ls = v(-34, 0, -18),
					le = v(30),
					rs = v(24, 0, 56),
					re = v(16),
					lh = v(-16, 0, -4),
					lk = v(-104),
					la = v(20),
					rh = v(4, 0, 2),
					rk = v(-6),
					w = v(8, 22, -10),
					n = v(-14, 40, -8),
					quick = 14,
				}),
				face = "neutral",
				press = 0.12,
			},
			{ 2.3, P({ S = v(4, 0, 24), E = 24, n = 6 }), face = "smile", hop = { 0.4, 0.3, 0.3 } },
		},
	}
	ACTS.dust = {
		seconds = 1.9,
		keys = {
			{
				0,
				P({
					S = v(34, 0, 2),
					E = v(58, 0, -36),
					w = -6,
					n = -16,
					quick = 18,
					move = function(t, add)
						local p = t * 24
						add("leftshoulder", 11 * sin(p))
						add("rightshoulder", 11 * sin(p + pi))
						add("leftelbow", 15 * sin(p))
						add("rightelbow", 15 * sin(p + pi))
					end,
				}),
				face = "neutral",
				say = "pat",
			},
			{
				1.05,
				P({ S = v(-14, 0, 64), E = v(24, 0, -86), w = 9, n = 7, hand = 1, quick = 20, wings = OPEN }),
				face = "smug",
				press = 0.15,
			},
		},
	}
	local apart = P({
		S = v(150, 0, 34),
		E = 8,
		H = v(0, 0, 22),
		n = 6,
		quick = 26,
		face = "joy",
		wings = WIDE,
		hand = 0.1,
	})
	local shut = P({ S = v(0, 0, 14), E = 8, H = v(0, 0, 3), n = 2, quick = 26, face = "happy" })
	ACTS.jacks = {
		seconds = 2.7,
		beat = true,
		keys = {
			{ 0, apart, hop = { 0.5, 0.24, 0.35 } },
			{ 0.25, shut, hop = { 0.5, 0.24, 0.35 } },
			{ 0.5, apart, hop = { 0.5, 0.24, 0.35 } },
			{ 0.75, shut, hop = { 0.5, 0.24, 0.35 } },
			{ 1, apart, hop = { 0.5, 0.24, 0.35 } },
			{ 1.25, shut, hop = { 0.5, 0.24, 0.35 } },
			{ 1.5, apart, hop = { 0.6, 0.3, 0.5 } },
			{
				1.9,
				P({
					S = v(20, 0, 14),
					E = 40,
					dip = 30,
					w = -26,
					n = 4,
					quick = 14,
					move = function(t, add)
						add("waist", 5 * sin(t * 14))
					end,
				}),
				face = "blink",
				say = "phew",
			},
		},
	}
	ACTS.twirl = {
		seconds = 1.7,
		keys = {
			{
				0,
				P({
					ls = v(56, 0, -30),
					rs = v(-30, 0, 40),
					E = 20,
					w = v(-2, 24, 0),
					n = v(2, 16, 0),
					dip = 18,
					quick = 18,
				}),
				face = "happy",
			},
			{
				0.28,
				P({
					S = v(10, 0, 78),
					E = 8,
					rh = v(30, 0, 4),
					rk = v(-64),
					ra = v(-30),
					la = v(-26),
					n = v(6),
					quick = 24,
					wings = WIDE,
					hand = 0,
				}),
				face = "joy",
				spin = { 720, 1 },
				say = "whirl",
			},
			{
				1.25,
				P({
					ls = v(-14, 0, -64),
					le = v(20, 0, 60),
					rs = v(150, 0, 26),
					re = v(10),
					w = v(4, 0, -7),
					n = v(8, 0, -8),
					H = v(0, 0, 9),
					quick = 24,
					wings = OPEN,
					hand = 0,
				}),
				face = "wink",
				press = 0.35,
			},
		},
	}
	ACTS.think = {
		seconds = 3.3,
		keys = {
			{
				0,
				P({
					rs = v(58, 0, -4),
					re = v(112, 0, -10),
					ls = v(38, 0, 4),
					le = v(82, 0, 40),
					w = v(-2, 0, 5),
					n = v(6, 14, 12),
					rh = v(10, -10, 5),
					rk = v(-12),
					quick = 13,
					hand = 0.8,
					move = function(t, add)
						add("neck", 2 * sin(t * 3), 8 * sin(t * 1.6))
					end,
				}),
				face = "neutral",
				say = "hmm",
			},
			{
				1.7,
				P({
					rs = v(58, 0, -4),
					re = v(112, 0, -10),
					ls = v(38, 0, 4),
					le = v(82, 0, 40),
					w = v(3, 0, -5),
					n = v(14, -12, -10),
					quick = 13,
					hand = 0.8,
				}),
				face = "o",
			},
			{
				2.4,
				P({
					rs = v(158, 0, 18),
					re = v(12),
					ls = v(-14, 0, -64),
					le = v(24, 0, 86),
					w = 5,
					n = 8,
					quick = 30,
					hand = { v(1, 1, 1), v(0.1, 1, 1) },
					wings = OPEN,
				}),
				face = "sparkle",
				hop = { 0.55, 0.3, 0.4 },
				say = "aha",
			},
		},
	}
	-- It rains: is that a drop? One palm out and a look up, one on the nose, hands for a roof, and then she likes it.
	ACTS.roof = {
		seconds = 4,
		keys = {
			{
				0,
				P({
					rs = v(74, 0, 34),
					re = v(34, 0, 6),
					rw = v(-46),
					ls = v(16, 0, 12),
					le = 34,
					w = 5,
					n = v(20, -10, 0),
					quick = 13,
					hand = { 0.4, 0 },
				}),
				face = "o",
			},
			{
				0.95,
				P({
					rs = v(66, 0, 26),
					re = v(48, 0, -8),
					rw = v(-30),
					ls = v(30, 0, 14),
					le = 52,
					w = -7,
					n = v(-14, 8, 0),
					dip = 6,
					quick = 38,
					hand = { 0.3, 0.2 },
					move = function(t, add)
						add("neck", 0, 13 * sin(t * 38) * max(0, 1 - t / 0.35))
					end,
				}),
				face = "squeeze",
			},
			{
				1.4,
				P({
					S = v(152, 0, 38),
					E = v(40, 0, -30),
					W = v(-40),
					w = -10,
					n = v(-6, -12, 0),
					dip = 12,
					quick = 18,
					hand = 0,
					move = function(t, add)
						-- From one foot to the other.
						local p = sin(t * 11)
						add("righthip", 20 * max(0, p))
						add("rightknee", -34 * max(0, p))
						add("lefthip", 20 * max(0, -p))
						add("leftknee", -34 * max(0, -p))
						add("neck", 0, 7 * p)
					end,
				}),
				face = "wobble",
			},
			{
				2.6,
				P({
					S = v(84, 0, 46),
					E = v(34),
					W = v(-50),
					w = 7,
					n = 20,
					quick = 13,
					hand = 0,
					wings = OPEN,
				}),
				face = "joy",
			},
		},
	}
	ACTS.shiver = {
		seconds = 2.8,
		keys = {
			{
				0,
				P({
					S = v(52, 0, -6),
					E = v(86, 0, -66),
					dip = 12,
					w = -12,
					n = v(-6),
					quick = 22,
					hand = 0.6,
					wings = { up = -26, sweep = -30, bend = -20, beat = 2, pace = 12, flat = 0 },
					move = function(t, add)
						local s = sin(t * 62)
						add("waist", 0, 2.6 * s)
						add("neck", 0, -3.4 * s, 2 * sin(t * 51))
						add("leftknee", 3 * sin(t * 57))
						add("rightknee", 3 * sin(t * 53 + 1))
					end,
				}),
				face = "wobble",
				say = "brr",
			},
			{
				1.7,
				P({
					S = v(58, 0, -2),
					E = 104,
					W = 10,
					w = -6,
					n = -8,
					quick = 18,
					hand = 0.2,
					move = function(t, add)
						add("leftelbow", 9 * sin(t * 30))
						add("rightelbow", -9 * sin(t * 30))
					end,
				}),
				face = "o",
				say = "breath",
			},
		},
	}
	-- She sits down when nothing happens for long, and one time her head gets too heavy.
	local sit = ROWS.sit
	ACTS.rest = {
		seconds = 24,
		after = "stand",
		keys = {
			{ 0, P({ S = v(-24, 0, 26), E = 14, dip = 34, w = -14, n = 6, quick = 13 }), face = "neutral" },
			{ 0.4, sit, face = "smile", press = 0.1 },
			{
				7,
				Poses.with(sit, { quick = 5, more = { waist = v(-8), neck = v(-14, 0, 7) } }),
				face = "sleepy",
			},
			{
				9.4,
				Poses.with(sit, { quick = 34, more = { waist = v(4), neck = v(10) } }),
				face = "surprised",
				say = "gasp",
			},
			{
				10,
				Poses.with(sit, { quick = 9, more = { waist = v(-2), neck = v(2, 20, 0) } }),
				face = "neutral",
			},
			{
				12,
				Poses.with(sit, {
					quick = 3.4,
					more = { waist = v(-12, 0, 5), neck = v(-22, 0, 10) },
					move = function(t, add)
						local b = sin(t * 1.5)
						add("waist", 2 * b)
						add("neck", 3 * sin(t * 1.5 - 0.7))
					end,
				}),
				face = "sleepy",
			},
			{ 13.5, false, face = "calm", say = "snore" },
			{ 16.5, false, say = "snore" },
			{ 19.5, false, say = "snore" },
			{
				22.4,
				Poses.with(sit, { quick = 26, more = { waist = v(8), neck = v(16) } }),
				face = "surprised",
				say = "gasp",
			},
			{ 22.9, P({ S = v(30, 0, 30), E = 30, dip = 30, w = -16, n = 10, quick = 18 }), face = "wobble" },
			{ 23.3, P({ S = v(4, 0, 22), E = 20, n = 4 }), face = "smile", press = 0.2 },
		},
	}
	-- Somebody is behind the screen.
	ACTS.hello = {
		seconds = 2.4,
		keys = {
			{ 0, P({ S = v(8, 0, 26), E = 24, dip = 10, n = v(-2, 0, 8), quick = 16 }), face = "o" },
			{
				0.3,
				P({
					rs = v(20, 0, 138),
					re = v(28),
					ls = v(-6, 0, -24),
					le = v(20),
					w = v(2, 0, -6),
					n = v(5, 0, 7),
					A = -10,
					quick = 22,
					hand = 0,
					wings = OPEN,
					move = function(t, add)
						add("rightelbow", 0, 0, 36 * sin(t * 15))
						add("rightwrist", 0, 0, 20 * sin(t * 15 - 0.7))
						add("waist", 0, 0, 3 * sin(t * 7.5))
					end,
				}),
				face = "laugh",
				hop = { 0.35, 0.26, 0.35 },
				say = "hello",
			},
			{ 1.9, P({ S = v(6, 0, 20), E = 22, n = v(4, 0, -5) }), face = "smile" },
		},
	}
	-- The song is in her feet.
	ACTS.hum = {
		seconds = 4,
		beat = true,
		keys = {
			{
				0,
				P({
					S = v(8, 0, 22),
					E = 52,
					n = 4,
					quick = 14,
					hand = 0.7,
					move = function(t, add)
						local down = 0.5 + 0.5 * cos(t * 4 * pi)
						local side = sin(t * 2 * pi)
						add("lefthip", 9 * down)
						add("leftknee", -18 * down)
						add("leftankle", 9 * down)
						add("righthip", 9 * down)
						add("rightknee", -18 * down)
						add("rightankle", 9 * down)
						add("waist", 0, 9 * side, 11 * side)
						add("neck", 5 * down, 0, -19 * side)
						add("leftshoulder", 20 * down, 0, -13 * side)
						add("rightshoulder", 20 * down, 0, -13 * side)
					end,
				}),
				face = "calm",
				say = "hum",
			},
			{ 2, false, face = "smile" },
		},
	}

	-- ─── What happens to her ─────────────────────────────────────────────────────────

	ACTS.amazed = {
		seconds = 1.8,
		keys = {
			{
				0,
				P({
					S = v(66, 0, 40),
					E = 74,
					W = -30,
					w = 12,
					n = 8,
					dip = 10,
					quick = 30,
					damp = 0.45,
					hand = 0,
					wings = WIDE,
				}),
				face = "surprised",
				hop = { 0.35, 0.22, 0.4 },
				say = "gasp",
			},
			{
				0.7,
				P({
					S = v(62, 0, -4),
					E = 108,
					W = -10,
					w = 2,
					n = 8,
					A = -14,
					quick = 18,
					hand = 0.8,
					wings = OPEN,
					move = function(t, add)
						local s = sin(t * 26)
						add("high", 0.05 * abs(s))
						add("neck", 0, 0, 3 * s)
					end,
				}),
				face = "sparkle",
			},
		},
	}
	ACTS.victory = {
		seconds = 2,
		keys = {
			{
				0,
				P({ S = v(-34, 0, 30), E = 34, dip = 38, w = -22, n = 14, quick = 22, hand = 1 }),
				face = "effort",
			},
			{
				0.24,
				P({
					rs = v(174, 0, 10),
					re = v(4),
					ls = v(-12, 0, -40),
					le = v(40),
					H = v(24),
					K = -70,
					A = -30,
					w = 8,
					n = 12,
					quick = 34,
					hand = 1,
					wings = WIDE,
				}),
				face = "joy",
				hop = { 1.9, 0.62, 0.9 },
				spin = { 360, 0.6 },
				say = "whirl",
			},
			{
				0.9,
				P({
					S = v(20, 0, 60),
					E = 22,
					dip = 24,
					H = v(24, 0, 13),
					w = -8,
					n = 12,
					quick = 26,
					hand = 1,
					wings = OPEN,
				}),
				face = "effort",
			},
			{
				1.2,
				P({
					rs = v(160, 0, 34),
					re = v(10),
					ls = v(-14, 0, -64),
					le = v(24, 0, 86),
					H = v(0, 0, 13),
					w = v(8, 0, -4),
					n = v(8, 0, -6),
					quick = 22,
					hand = { v(1, 1, 1), v(0, 1, 1) },
					wings = WIDE,
				}),
				face = "laugh",
			},
		},
	}
	ACTS.fistpump = {
		seconds = 1.3,
		keys = {
			{
				0,
				P({
					rs = v(60, 0, 24),
					re = v(60),
					ls = v(20, 0, -20),
					le = v(40),
					w = v(2, 14, 0),
					n = 4,
					quick = 24,
					hand = 1,
				}),
				face = "determined",
			},
			{
				0.2,
				P({
					rs = v(20, 0, 20),
					re = v(118),
					ls = v(-20, 0, -26),
					le = v(50),
					w = v(-9, -16, 0),
					n = v(6, 8, 0),
					dip = 22,
					quick = 40,
					damp = 0.42,
					hand = 1,
					wings = OPEN,
				}),
				face = "joy",
				press = 0.4,
				say = "yes",
			},
			{ 0.8, P({ S = v(4, 0, 24), E = 24, n = 6, quick = 18 }), face = "smile" },
		},
	}
	ACTS.startled = {
		seconds = 1.5,
		keys = {
			{
				0,
				P({
					S = v(120, 0, 44),
					E = 30,
					H = v(22, 0, 14),
					K = -40,
					w = 12,
					n = 10,
					quick = 42,
					damp = 0.4,
					hand = 0,
					wings = WIDE,
				}),
				face = "surprised",
				hop = { 0.9, 0.36, 0.7 },
				say = "gasp",
			},
			{
				0.42,
				P({
					S = v(74, 0, 2),
					E = 104,
					W = -20,
					dip = 36,
					w = -18,
					n = 6,
					quick = 22,
					hand = 0.8,
					wings = FOLDED,
					move = function(t, add)
						add("waist", 0, 2 * sin(t * 55))
					end,
				}),
				face = "wobble",
			},
			{ 1.15, P({ S = v(6, 0, 24), E = 22, dip = 6, n = 4, quick = 14 }), face = "tease" },
		},
	}
	ACTS.giggle = {
		seconds = 1.8,
		keys = {
			{
				0,
				P({
					rs = v(62, 0, -8),
					re = v(116),
					rw = v(-12),
					ls = v(24, 0, -10),
					le = v(70, 0, 50),
					w = v(-4, 0, 4),
					n = v(-3, 0, 8),
					dip = 8,
					quick = 18,
					hand = 0.7,
					move = function(t, add)
						local s = abs(sin(t * 13)) * max(0.3, 1 - t * 0.5)
						add("waist", -5 * s)
						add("neck", 5 * s)
						add("leftshoulder", 0, 0, -5 * s)
						add("rightshoulder", 0, 0, 5 * s)
					end,
				}),
				face = "laugh",
				say = "giggle",
			},
			{ 1.4, P({ S = v(6, 0, 22), E = 26, n = v(4, 0, 4), quick = 15 }), face = "joy" },
		},
	}
	ACTS.facepalm = {
		seconds = 2.2,
		keys = {
			{
				0,
				P({
					rs = v(100, 0, 26),
					re = v(60),
					ls = v(4, 0, -20),
					le = v(16),
					w = 5,
					n = 8,
					quick = 18,
					hand = 0,
				}),
				face = "surprised",
			},
			{
				0.3,
				P({
					rs = v(120, 0, 6),
					re = v(30, 0, -18),
					rw = v(-14),
					ls = v(2, 0, -14),
					le = v(10),
					w = -12,
					n = v(-16, 0, 6),
					dip = 6,
					quick = 32,
					hand = 0.1,
				}),
				face = "blink",
				say = "clap",
			},
			{
				1.2,
				P({
					S = v(24, 0, 44),
					E = v(66, 0, 20),
					W = v(-50),
					w = 3,
					n = v(4, 0, 12),
					quick = 16,
					hand = 0,
				}),
				face = "tease",
			},
		},
	}
	ACTS.call = {
		seconds = 1.7,
		keys = {
			{
				0,
				P({
					S = v(76, 0, 16),
					E = v(100, 0, -8),
					W = v(0, 0, 10),
					w = 9,
					n = 12,
					quick = 20,
					hand = 0.2,
				}),
				face = "o",
			},
			{
				0.3,
				P({
					S = v(82, 0, 18),
					E = v(96, 0, -8),
					W = v(0, 0, 10),
					w = -12,
					n = 12,
					A = -8,
					quick = 28,
					hand = 0.2,
				}),
				face = "laugh",
				say = "call",
			},
			{
				0.75,
				P({
					S = v(80, 0, 18),
					E = v(98, 0, -8),
					W = v(0, 0, 10),
					w = 4,
					n = 10,
					quick = 20,
					hand = 0.2,
				}),
				face = "o",
			},
			{
				1,
				P({
					S = v(82, 0, 18),
					E = v(96, 0, -8),
					W = v(0, 0, 10),
					w = -12,
					n = 12,
					A = -8,
					quick = 28,
					hand = 0.2,
				}),
				face = "laugh",
				say = "call",
			},
			{
				1.4,
				P({
					rs = v(62, 0, 24),
					re = v(30),
					ls = v(4, 0, -20),
					le = v(18),
					w = -4,
					n = 5,
					quick = 18,
					hand = 0,
				}),
				face = "smile",
			},
		},
	}
	-- Down to somebody small.
	ACTS.pat = {
		seconds = 2.6,
		keys = {
			{
				0,
				P({
					rs = v(82, 0, 6),
					re = v(12),
					rw = v(20),
					ls = v(30, 0, -12),
					le = v(50, 0, 20),
					dip = 52,
					w = -30,
					n = 24,
					quick = 14,
					hand = 0.1,
					move = function(t, add)
						local s = sin(t * 7)
						add("rightshoulder", 6 * s, 0, 9 * cos(t * 7))
						add("rightwrist", 12 * s)
						add("neck", 0, 0, 4 * sin(t * 3.5))
					end,
				}),
				face = "love",
				say = "pat",
			},
			{ 2, P({ S = v(8, 0, 22), E = 26, w = 2, n = 4, quick = 14 }), face = "smile", press = 0.1 },
		},
	}
	ACTS.hug = {
		seconds = 2.4,
		keys = {
			{
				0,
				P({ S = v(70, 0, 46), E = 18, dip = 26, w = -14, n = 14, quick = 18, hand = 0, wings = OPEN }),
				face = "joy",
			},
			{
				0.4,
				P({
					S = v(64, 0, 0),
					E = v(60, 0, -52),
					dip = 30,
					w = -16,
					n = v(4, 0, 12),
					quick = 17,
					hand = 0.5,
					wings = { up = 0, sweep = -60, bend = -10, beat = 3, pace = 2, flat = 0 },
					move = function(t, add)
						local s = sin(t * 5)
						add("waist", 0, 8 * s, 3 * s)
						add("neck", 0, 0, 4 * s)
					end,
				}),
				face = "love",
				say = "hug",
			},
			{ 1.9, P({ S = v(20, 0, 30), E = 26, n = 5, quick = 14 }), face = "joy" },
		},
	}
	local clap = P({ S = v(66, 0, 6), E = v(44, 0, -30), w = 3, n = 6, quick = 38, hand = 0, face = "joy" })
	local open = P({
		S = v(66, 0, 38),
		E = v(40, 0, 2),
		w = 5,
		n = 8,
		quick = 30,
		hand = 0,
		face = "joy",
		wings = OPEN,
	})
	ACTS.applaud = { seconds = 2, keys = {} }
	for i = 0, 6 do
		table.insert(ACTS.applaud.keys, { i * 0.25, open })
		table.insert(ACTS.applaud.keys, { i * 0.25 + 0.12, clap, say = "clap", press = 0.08 })
	end
	ACTS.point = {
		seconds = 1.8,
		keys = {
			{
				0,
				P({
					rs = v(40, 0, 10),
					re = v(96),
					ls = v(4, 0, -20),
					le = v(20),
					w = v(4, -10, 0),
					n = 4,
					quick = 22,
					hand = { v(2, 2, 2), v(0, 1, 1) },
				}),
				face = "o",
			},
			{
				0.22,
				P({
					rs = v(116, 0, 24),
					re = v(4),
					ls = v(-20, 0, -30),
					le = v(24),
					w = v(-6, 14, 0),
					n = v(12, -8, 0),
					rh = v(22, 0, 4),
					rk = v(-20),
					lh = v(-12, 0, -5),
					la = v(-10),
					quick = 34,
					hand = { v(2, 2, 2), v(0, 1, 1) },
					wings = OPEN,
				}),
				face = "surprised",
				say = "there",
			},
		},
	}
	ACTS.bow = {
		seconds = 2.1,
		keys = {
			{
				0,
				P({
					rs = v(30, 0, 96),
					re = v(20),
					ls = v(-20, 0, -34),
					le = v(20),
					w = 5,
					n = 8,
					quick = 18,
					hand = 0,
					wings = OPEN,
				}),
				face = "smile",
			},
			{
				0.4,
				P({
					rs = v(40, 0, 4),
					re = v(86, 0, -64),
					ls = v(-46, 0, -34),
					le = v(10),
					w = -44,
					n = -8,
					rh = v(-14, 0, 5),
					rk = v(-10),
					ra = v(-6),
					lh = v(20, 0, -5),
					lk = v(-24),
					la = v(4),
					quick = 13,
					hand = 0.2,
					wings = WIDE,
				}),
				face = "calm",
			},
			{ 1.4, P({ S = v(6, 0, 24), E = 22, w = 4, n = 6, quick = 16 }), face = "joy" },
		},
	}
	ACTS.phew = {
		seconds = 1.7,
		keys = {
			{
				0,
				P({
					rs = v(140, 0, 8),
					re = v(26, 0, -30),
					ls = v(-8, 0, -40),
					le = v(24, 0, 66),
					w = 3,
					n = v(4, 0, 6),
					quick = 18,
					hand = 0.4,
					move = function(t, add)
						add("rightshoulder", 0, 0, 26 * min(1, max(0, t - 0.25) * 3))
					end,
				}),
				face = "blink",
			},
			{
				0.75,
				P({ S = v(8, 0, 22), E = 16, w = -8, n = -5, dip = 8, quick = 12 }),
				face = "tease",
				press = 0.15,
				say = "phew",
			},
		},
	}
	ACTS.shrug = {
		seconds = 1.7,
		keys = {
			{
				0,
				P({
					S = v(24, 0, 44),
					E = v(72, 0, 34),
					W = v(-54),
					w = v(5, 0, 4),
					n = v(3, 0, 16),
					quick = 22,
					hand = 0,
				}),
				face = "o",
			},
			{
				0.75,
				P({
					S = v(20, 0, 40),
					E = v(66, 0, 34),
					W = v(-54),
					w = v(5, 0, -4),
					n = v(3, 0, -16),
					quick = 18,
					hand = 0,
				}),
				face = "tease",
			},
		},
	}
	-- Out of the air onto her nose. She is fine.
	ACTS.splat = {
		seconds = 3.2,
		keys = {
			{
				0,
				P({
					S = v(150, 0, 50),
					E = 20,
					H = v(-8, 0, 16),
					K = -14,
					A = -40,
					w = -4,
					n = 34,
					tilt = -66,
					quick = 34,
					damp = 0.5,
					hand = 0,
					wings = WIDE,
				}),
				face = "squeeze",
				say = "splat",
			},
			{
				1,
				P({
					S = v(120, 0, 40),
					E = 50,
					H = v(20, 0, 14),
					K = -80,
					A = -20,
					w = 6,
					n = 30,
					tilt = -42,
					quick = 15,
					hand = 0,
				}),
				face = "dizzy",
			},
			{ 1.6, P({ S = v(20, 0, 26), E = 30, dip = 30, w = -12, n = 6, quick = 15 }), face = "wobble" },
			{ 1.95, ACTS.dust.keys[1][2], face = "tease", say = "pat" },
			{
				2.6,
				P({
					rs = v(66, 0, 20),
					re = v(106),
					ls = v(4, 0, -20),
					le = v(20),
					w = 6,
					n = 8,
					hand = 0.9,
					quick = 22,
				}),
				face = "laugh",
			},
		},
	}
	-- Dizzy: she was turned too often.
	ACTS.dizzy = {
		seconds = 2.6,
		keys = {
			{
				0,
				P({
					S = v(20, 0, 58),
					E = 24,
					H = v(6, 0, 12),
					K = -12,
					A = 6,
					quick = 12,
					hand = 0.2,
					wings = HALF,
					move = function(t, add)
						local much = max(0.25, 1 - t / 2.4)
						add("tilt", 7 * sin(t * 5.1) * much, 0, 13 * sin(t * 4) * much)
						add("neck", 10 * cos(t * 6) * much, 0, 18 * sin(t * 6) * much)
						add("leftshoulder", 20 * sin(t * 5) * much, 0, -12 * sin(t * 4) * much)
						add("rightshoulder", 20 * cos(t * 5) * much, 0, -12 * sin(t * 4) * much)
					end,
				}),
				face = "dizzy",
				say = "whoa",
			},
			{
				1.9,
				P({
					S = v(6, 0, 24),
					E = 22,
					n = v(2, 0, 0),
					quick = 16,
					move = function(t, add)
						add("neck", 0, 24 * sin(t * 28) * max(0, 1 - t / 0.5))
					end,
				}),
				face = "blink",
			},
		},
	}

	-- ─── Trying things on (the studio) ───────────────────────────────────────────────

	ACTS.trytop = {
		seconds = 2.1,
		keys = {
			{
				0,
				P({
					S = v(38, 0, 8),
					E = v(70, 0, -40),
					w = -8,
					n = -20,
					quick = 20,
					hand = 0.8,
					move = function(t, add)
						add("waist", 0, 16 * sin(t * 6))
					end,
				}),
				face = "surprised",
			},
			{
				1.1,
				P({
					S = v(-14, 0, 64),
					E = v(24, 0, -86),
					w = v(8, 12, 0),
					n = v(6, -10, 6),
					H = v(0, 0, 10),
					quick = 20,
					hand = 1,
					wings = OPEN,
				}),
				face = "smile",
			},
		},
	}
	-- Something new in her right hand: held out and looked at, once around, up in the air with it.
	ACTS.tryhand = {
		seconds = 2.8,
		keys = {
			{
				0,
				P({
					rs = v(52, -16, 34),
					re = v(34),
					rw = v(0, -66, 0),
					ls = v(10, 0, -26),
					le = v(42),
					n = v(-6, -34, -6),
					w = v(4, -8, 0),
					quick = 17,
					hand = 1,
					move = function(t, add)
						add("rightwrist", 0, 0, 13 * sin(t * 9))
						add("neck", 0, 0, 5 * sin(t * 4.5))
					end,
				}),
				face = "surprised",
			},
			{
				0.95,
				P({
					rs = v(158, 0, 24),
					re = v(10),
					ls = v(-18, 0, -52),
					le = v(28),
					w = 8,
					n = v(12, -10, 0),
					quick = 22,
					hand = 1,
					wings = OPEN,
					move = function(t, add)
						add("rightshoulder", 0, 0, 7 * sin(t * 11))
					end,
				}),
				face = "joy",
				hop = { 0.9, 0.42, 0.7 },
				spin = { 360, 0.5 },
			},
			{
				1.7,
				P({
					rs = v(148, 0, 34),
					re = v(14),
					ls = v(-14, 0, -64),
					le = v(24, 0, 86),
					w = v(7, 8, 0),
					n = v(6, -8, 6),
					H = v(0, 0, 10),
					quick = 20,
					hand = 1,
					wings = OPEN,
				}),
				face = "smile",
			},
		},
	}
	-- Somebody small beside her left shoulder: a look up, a finger held out, a laugh.
	ACTS.tryfriend = {
		seconds = 2.6,
		keys = {
			{
				0,
				P({
					S = v(12, 0, 26),
					E = 30,
					n = v(10, 34, 8),
					w = v(-4, 10, 0),
					quick = 18,
				}),
				face = "surprised",
			},
			{
				0.7,
				P({
					ls = v(96, 0, -46),
					le = v(38),
					rs = v(-6, 0, 30),
					re = v(24),
					n = v(12, 32, 10),
					w = v(-3, 14, 4),
					H = v(0, 0, 6),
					quick = 17,
					hand = 0.15,
					wings = OPEN,
					move = function(t, add)
						add("leftwrist", 0, 0, 12 * sin(t * 10))
						add("neck", 0, 0, 5 * sin(t * 5))
					end,
				}),
				face = "joy",
			},
			{
				1.7,
				P({
					S = v(14, 0, 16),
					E = v(96, 0, -34),
					n = v(-4, 20, 12),
					w = v(-6, 6, 0),
					quick = 18,
					move = function(t, add)
						add("waist", 0, 0, 3 * sin(t * 13))
					end,
				}),
				face = "laugh",
			},
		},
	}
	-- She uses what she holds: back with it, out it goes, and a look at what it does.
	ACTS.use = {
		seconds = 1.7,
		keys = {
			{
				0,
				P({
					rs = v(20, 0, 20),
					re = v(92),
					rw = v(0, -80, 0),
					ls = v(6, 0, -24),
					le = v(30),
					w = v(5, 12, 0),
					dip = 16,
					quick = 24,
					hand = 1,
				}),
			},
			{
				0.2,
				P({
					rs = v(76, -8, 30),
					re = v(18),
					rw = v(0, -80, 0),
					ls = v(-22, 0, -44),
					le = v(24),
					w = v(-9, -10, 0),
					n = v(6, -8, -4),
					quick = 24,
					hand = 1,
					wings = OPEN,
				}),
				face = "joy",
			},
			{
				1,
				P({
					rs = v(40, -10, 34),
					re = v(58),
					rw = v(0, -80, 0),
					ls = v(4, 0, -22),
					le = v(24),
					n = v(-2, -16, -5),
					quick = 15,
					hand = 1,
				}),
				face = "laugh",
			},
		},
	}
	ACTS.trylegs = {
		seconds = 2.2,
		keys = {
			{
				0,
				P({
					rh = v(62, 0, 14),
					rk = v(-30),
					ra = v(-14),
					rs = v(24, 0, 34),
					re = v(18),
					ls = v(20, 0, -48),
					le = v(16),
					w = -8,
					n = -20,
					quick = 18,
				}),
				face = "neutral",
			},
			{
				0.7,
				P({
					S = v(20, 0, 30),
					E = 34,
					dip = 44,
					H = v(44, 0, 16),
					w = -8,
					n = 8,
					quick = 18,
					move = function(t, add)
						local s = 0.5 - 0.5 * cos(t * 12)
						add("lefthip", -14 * s)
						add("righthip", -14 * s)
						add("leftknee", 28 * s)
						add("rightknee", 28 * s)
						add("leftankle", -14 * s)
						add("rightankle", -14 * s)
					end,
				}),
				face = "determined",
			},
			{
				1.65,
				P({
					S = v(-14, 0, 64),
					E = v(24, 0, -86),
					w = 8,
					n = 7,
					H = v(0, 0, 11),
					quick = 22,
					hand = 1,
				}),
				face = "smile",
			},
		},
	}
	ACTS.tryfeet = {
		seconds = 2.2,
		keys = {
			{
				0,
				P({
					rh = v(52, 0, 8),
					rk = v(-8),
					ra = v(14),
					S = v(-20, 0, 34),
					E = 16,
					w = 6,
					n = -22,
					quick = 18,
					move = function(t, add)
						add("rightankle", 0, 22 * sin(t * 9), 0)
					end,
				}),
				face = "sparkle",
			},
			{
				0.8,
				P({
					S = v(20, 0, 30),
					E = 40,
					n = -8,
					quick = 26,
					move = function(t, add)
						-- They walk on the spot by themselves.
						local p = t * 22
						add("righthip", 30 * max(0, sin(p)))
						add("rightknee", -54 * max(0, sin(p)))
						add("lefthip", 30 * max(0, -sin(p)))
						add("leftknee", -54 * max(0, -sin(p)))
					end,
				}),
				face = "laugh",
				say = "step",
			},
			{
				1.7,
				P({ S = v(24, 0, 60), E = 16, n = 6, H = v(0, 0, 8), quick = 24, wings = OPEN }),
				face = "joy",
				hop = { 0.6, 0.32, 0.5 },
			},
		},
	}
	ACTS.tryhead = {
		seconds = 2,
		keys = {
			{
				0,
				P({
					S = v(150, 0, 46),
					E = v(46, 0, -34),
					w = 2,
					n = v(10, 0, 0),
					quick = 20,
					hand = 0.3,
					move = function(t, add)
						add("neck", 0, 0, 11 * sin(t * 8))
					end,
				}),
				face = "o",
			},
			{
				1,
				P({
					rs = v(140, 0, 32),
					re = v(40, 0, -26),
					ls = v(-14, 0, -64),
					le = v(24, 0, 86),
					w = v(5, 0, -5),
					n = v(4, 14, -8),
					quick = 20,
					hand = 0.2,
				}),
				face = "wink",
			},
		},
	}
	ACTS.tryback = {
		seconds = 2.8,
		keys = {
			-- Over one shoulder, then over the other: what have I got there?
			{
				0,
				P({
					rs = v(-30, 0, 34),
					re = v(40),
					ls = v(10, 0, -30),
					le = v(20),
					w = v(6, -34, 0),
					n = v(2, -52, 6),
					quick = 16,
				}),
				face = "surprised",
			},
			{
				0.8,
				P({
					ls = v(-30, 0, -34),
					le = v(40),
					rs = v(10, 0, 30),
					re = v(20),
					w = v(6, 34, 0),
					n = v(2, 52, -6),
					quick = 16,
				}),
				face = "sparkle",
			},
			{
				1.6,
				P({ S = v(-16, 0, 62), E = 12, dip = 26, w = -16, n = 14, quick = 22, hand = 0 }),
				face = "effort",
			},
			{
				1.85,
				P({
					S = v(24, 0, 100),
					E = 6,
					K = -34,
					A = -36,
					w = 8,
					n = 14,
					quick = 26,
					hand = 0,
					wings = { up = 40, sweep = -6, bend = 14, beat = 34, pace = 9, flat = 0 },
				}),
				face = "joy",
				hop = { 1.3, 0.7, 0.6 },
				say = "flap",
			},
		},
	}
	ACTS.tryhair = {
		seconds = 1.9,
		keys = {
			{
				0,
				P({
					S = v(20, 0, 30),
					E = 20,
					n = v(-14, 0, 0),
					w = -5,
					quick = 20,
					move = function(t, add)
						add("neck", 0, 40 * sin(t * 17) * max(0, 1 - t / 0.9), 8 * sin(t * 17))
						add("waist", 0, -8 * sin(t * 17) * max(0, 1 - t / 0.9))
					end,
				}),
				face = "squeeze",
			},
			{
				0.95,
				P({
					rs = v(150, 0, 52),
					re = v(46, 0, -30),
					ls = v(-14, 0, -64),
					le = v(24, 0, 86),
					w = v(4, 10, -6),
					n = v(7, -14, -9),
					quick = 19,
					hand = 0.3,
				}),
				face = "smug",
			},
		},
	}

	-- ─── Dances ──────────────────────────────────────────────────────────────────────

	local DANCES = {}
	local function dance(name: string, beats: number, keys: any)
		for _, key in keys do -- written in beats
			key[1] *= BEAT
		end
		ACTS[name] = { seconds = beats * BEAT, loop = true, beat = true, keys = keys }
		table.insert(DANCES, name)
	end
	-- Down on every beat, up between them.
	local function bounce(t: number, add: any, much: number)
		local down = (0.5 + 0.5 * cos(t * 4 * pi)) * much
		add("lefthip", down)
		add("leftknee", -2 * down)
		add("leftankle", down)
		add("righthip", down)
		add("rightknee", -2 * down)
		add("rightankle", down)
	end

	-- The seesaw: she is the plank. Down on one side, down on the other, and whoever sits on the end flies.
	local plank = P({
		S = v(0, 0, 90),
		E = 2,
		H = v(0, 0, 17),
		n = 5,
		quick = 24,
		hand = 0,
		face = "happy",
		wings = OPEN,
	})
	local function tip(side: number, deep: number): any
		return Poses.with(plank, {
			damp = 0.5,
			more = {
				waist = v(0, 0, 25 * side * deep),
				neck = v(6, 0, -16 * side * deep),
				[if side > 0 then "righthip" else "lefthip"] = v(38 * deep, 0, 15 * side),
				[if side > 0 then "rightknee" else "leftknee"] = v(-70 * deep),
				[if side > 0 then "rightankle" else "leftankle"] = v(32 * deep),
			},
		})
	end
	dance("seesaw", 8, {
		{ 0, tip(1, 0.8), press = 0.15, say = "step" },
		{ 1, tip(-1, 0.8), press = 0.15, say = "step" },
		{ 2, tip(1, 0.8), press = 0.15, say = "step" },
		{ 3, tip(-1, 0.8), press = 0.15, say = "step" },
		{ 4, tip(1, 1.05), say = "step", face = "tease" },
		{ 5, tip(1, 1.25), face = "effort" },
		{
			6,
			P({
				S = v(166, 0, 20),
				E = 6,
				H = v(14, 0, 16),
				K = -30,
				A = -34,
				w = 8,
				n = 14,
				quick = 32,
				hand = 0,
				wings = WIDE,
			}),
			face = "joy",
			hop = { 2, 0.86, 0.7 },
			spin = { 360, 0.8 },
			say = "whirl",
		},
		{ 7.75, plank, press = 0.2, face = "laugh" },
	})

	local paw = P({
		rs = v(66, 0, 8),
		re = v(104),
		ls = v(28, 0, -10),
		le = v(96),
		W = -58,
		w = v(2, 0, -9),
		n = v(4, 0, 11),
		rh = v(16, 0, 4),
		rk = v(-30),
		ra = v(-14),
		hand = 0.75,
		quick = 26,
		face = "happy",
		move = function(t, add)
			add("rightwrist", 26 * sin(t * 8 * pi))
			bounce(t, add, 6)
		end,
	})
	dance("paws", 8, {
		{ 0, paw, say = "step" },
		{ 1, mirror(paw), say = "step" },
		{ 2, paw, say = "step" },
		{ 3, mirror(paw), say = "step" },
		{
			4,
			P({
				S = v(48, 0, 14),
				E = 104,
				W = -60,
				dip = 40,
				w = -8,
				n = v(8, 0, 12),
				hand = 0.75,
				quick = 22,
				move = function(t, add)
					local s = sin(t * 4 * pi)
					add("waist", 0, 0, 11 * s)
					add("neck", 0, 0, -9 * s)
				end,
			}),
			face = "smug",
		},
		{
			6,
			P({
				S = v(60, 0, 26),
				E = 100,
				W = -60,
				K = -40,
				H = v(26),
				A = -26,
				n = 8,
				hand = 0.75,
				quick = 28,
				wings = OPEN,
			}),
			face = "joy",
			hop = { 0.9, 0.46, 0.5 },
			spin = { 360, 0.5 },
		},
		{
			7,
			P({
				rs = v(78, 0, 20),
				re = v(100),
				ls = v(30, 0, -10),
				le = v(98),
				W = -60,
				w = v(4, 0, -10),
				n = v(6, 0, 16),
				hand = 0.75,
				quick = 26,
			}),
			face = "wink",
			say = "meow",
		},
	})

	-- The arms are a mill with an egg in it, lower and lower, and then it hatches.
	local function mill(low: number): any
		return P({
			S = v(52 - 8 * low, 0, 2),
			E = v(66, 0, -44),
			dip = 8 + 34 * low,
			w = -6 - 10 * low,
			n = 4 + 8 * low,
			hand = 0.8,
			quick = 24,
			face = "determined",
			move = function(t, add)
				local p = t * 8 * pi
				add("leftshoulder", 17 * sin(p))
				add("rightshoulder", -17 * sin(p))
				add("leftelbow", 22 * cos(p))
				add("rightelbow", -22 * cos(p))
				add("waist", 0, 7 * sin(t * 2 * pi), 5 * sin(t * 2 * pi))
				bounce(t, add, 5)
			end,
		})
	end
	dance("eggroll", 8, {
		{ 0, mill(0), say = "step" },
		{ 2, mill(0.5), say = "step" },
		{ 4, mill(1), face = "effort", say = "step" },
		{
			5.5,
			P({
				S = v(56, 0, -6),
				E = v(92, 0, -40),
				dip = 52,
				w = -26,
				n = -10,
				hand = 1,
				quick = 24,
				wings = FOLDED,
			}),
			face = "squeeze",
		},
		{
			6,
			P({
				S = v(140, 0, 52),
				E = 6,
				H = v(16, 0, 20),
				K = -26,
				A = -30,
				w = 10,
				n = 16,
				hand = 0,
				quick = 36,
				wings = WIDE,
			}),
			face = "sparkle",
			hop = { 1.3, 0.6, 0.6 },
			say = "pop",
		},
		{
			7.3,
			P({
				S = v(110, 0, 60),
				E = 10,
				H = v(0, 0, 13),
				w = 6,
				n = 10,
				hand = 0,
				quick = 20,
				wings = OPEN,
				move = function(t, add)
					add("leftwrist", 0, 0, 26 * sin(t * 30))
					add("rightwrist", 0, 0, 26 * sin(t * 30))
				end,
			}),
			face = "joy",
		},
	})

	-- Step, together, step, kick; then all five points of a star.
	local go = P({
		rs = v(20, 0, 66),
		re = v(20),
		ls = v(44, 0, -8),
		le = v(84, 0, 30),
		rh = v(6, 0, 30),
		rk = v(-14),
		ra = v(6),
		lh = v(0, 0, -2),
		w = v(2, 10, 7),
		n = v(4, -8, -4),
		hand = 0,
		quick = 26,
		face = "happy",
		wings = HALF,
	})
	local meet = P({
		S = v(48, 0, 6),
		E = v(80, 0, -20),
		dip = 16,
		w = -4,
		n = 5,
		hand = 0.8,
		quick = 28,
		face = "happy",
	})
	local kick = P({
		rh = v(84, 0, 8),
		rk = v(-6),
		ra = v(-24),
		lh = v(-4, 0, -3),
		la = v(-10),
		ls = v(84, 0, -16),
		le = v(6),
		rs = v(-34, 0, 34),
		re = v(10),
		w = v(8, 14, 0),
		n = v(8, -8, 0),
		hand = 0,
		quick = 32,
		face = "laugh",
		wings = OPEN,
	})
	dance("starshuffle", 8, {
		{ 0, go, say = "step" },
		{ 0.5, meet, press = 0.1 },
		{ 1, go, say = "step" },
		{ 1.75, kick, hop = { 0.35, 0.22, 0.3 } },
		{ 2.25, mirror(go), say = "step" },
		{ 2.75, meet, press = 0.1 },
		{ 3.25, mirror(go), say = "step" },
		{ 4, mirror(kick), hop = { 0.35, 0.22, 0.3 } },
		{
			4.75,
			P({
				S = v(40, 0, 4),
				E = v(96, 0, -20),
				dip = 34,
				w = -14,
				n = -8,
				hand = 1,
				quick = 26,
				wings = FOLDED,
			}),
			face = "effort",
			spin = { 360, 0.5 },
		},
		{
			6,
			P({
				S = v(20, 0, 122),
				E = 2,
				H = v(0, 0, 27),
				w = 5,
				n = 10,
				hand = 0,
				quick = 36,
				damp = 0.45,
				wings = WIDE,
			}),
			face = "sparkle",
			hop = { 0.9, 0.42, 0.6 },
			say = "pop",
		},
		{
			7.2,
			P({
				S = v(20, 0, 112),
				E = 2,
				H = v(0, 0, 22),
				w = v(4, 0, 6),
				n = v(8, 0, -8),
				hand = 0,
				quick = 20,
				wings = OPEN,
			}),
			face = "wink",
		},
	})

	-- No bones today.
	local jelly = P({
		S = v(20, 0, 40),
		E = 26,
		dip = 14,
		n = 4,
		hand = 0.2,
		quick = 12,
		damp = 0.4,
		face = "tease",
		move = function(t, add)
			local p = t * 2 * pi
			add("tilt", 0, 0, 9 * sin(p))
			add("waist", 6 * sin(2 * p), 0, -20 * sin(p - 0.7))
			add("neck", 6 * sin(2 * p - 1), 0, 22 * sin(p - 1.5))
			add("leftshoulder", 24 * sin(p - 0.9), 0, -22 * sin(p - 0.9))
			add("rightshoulder", -24 * sin(p - 0.9), 0, -22 * sin(p - 0.9))
			add("leftelbow", 26 * sin(p - 1.6))
			add("rightelbow", -26 * sin(p - 1.6))
			add("leftwrist", 30 * sin(p - 2.3), 0, 20 * sin(p - 2.3))
			add("rightwrist", -30 * sin(p - 2.3), 0, 20 * sin(p - 2.3))
			add("lefthip", 6 * sin(2 * p), 0, 9 * sin(p))
			add("righthip", 6 * sin(2 * p), 0, 9 * sin(p))
			bounce(t, add, 7)
		end,
	})
	dance("jelly", 8, {
		{ 0, jelly, say = "wobble" },
		{
			4,
			Poses.with(jelly, {
				more = {
					leftshoulder = v(140, 0, -30),
					rightshoulder = v(140, 0, 30),
					waist = v(6),
					neck = v(8),
				},
			}),
			face = "laugh",
			say = "wobble",
		},
		{
			6,
			Poses.with(jelly, {
				more = {
					lefthip = v(44, 0, -10),
					righthip = v(44, 0, 10),
					leftknee = v(-88),
					rightknee = v(-88),
					leftankle = v(44),
					rightankle = v(44),
					waist = v(-12),
					neck = v(10),
				},
			}),
			face = "dizzy",
			say = "wobble",
		},
	})

	local penguin = P({
		S = v(-10, 0, 32),
		E = 0,
		W = v(0, 0, 56),
		w = 4,
		n = 6,
		hand = 0,
		quick = 26,
		face = "happy",
		wings = { up = -16, sweep = 10, bend = -8, beat = 14, pace = 12.57, flat = 0 },
		move = function(t, add)
			local s = sin(t * 2 * pi)
			add("tilt", 0, 0, 15 * s)
			add("neck", 0, 0, -9 * s)
			add("righthip", 12 * max(0, -s))
			add("lefthip", 12 * max(0, s))
			add("rightknee", -24 * max(0, -s))
			add("leftknee", -24 * max(0, s))
		end,
	})
	dance("penguins", 8, {
		{ 0, penguin, say = "step" },
		{ 1, false, say = "step" },
		{ 2, false, say = "step" },
		{ 3, false, say = "step" },
		{
			4,
			P({ S = v(-16, 0, 62), E = 0, W = v(0, 0, 50), dip = 14, w = 3, n = 8, hand = 0, quick = 30 }),
			hop = { 0.6, 0.38, 0.4 },
			spin = { 90, 0.34 },
			face = "o",
		},
		{ 5, false, hop = { 0.6, 0.38, 0.4 }, spin = { 90, 0.34 } },
		{ 6, false, hop = { 0.6, 0.38, 0.4 }, spin = { 90, 0.34 } },
		{ 7, false, hop = { 0.6, 0.38, 0.4 }, spin = { 90, 0.34 }, face = "joy" },
	})

	-- A machine finds out about music.
	local function robot(p: any): any
		p.hand, p.quick, p.damp, p.face = 0, 46, 0.85, p.face or "neutral"
		return P(p)
	end
	local ONE_ARM =
		robot({ ls = v(0, 0, -88), le = v(0, 0, -88), rs = v(0, 0, 88), re = v(0, 0, 88), n = v(0, 0, 0) })
	dance("robot", 8, {
		{ 0, robot({ S = v(0, 0, 12), E = 90, n = v(0, 38, 0) }), say = "tick" },
		{ 0.5, robot({ S = v(0, 0, 12), E = 90, n = v(0, -38, 0) }), say = "tick" },
		{
			1,
			robot({
				ls = v(90, 0, -8),
				le = v(0),
				rs = v(0, 0, 12),
				re = v(90),
				w = v(0, -20, 0),
				n = v(0, 20, 0),
			}),
			say = "tick",
		},
		{
			2,
			robot({
				rs = v(90, 0, 8),
				re = v(0),
				ls = v(0, 0, -12),
				le = v(90),
				w = v(0, 20, 0),
				n = v(0, -20, 0),
			}),
			say = "tick",
		},
		{ 3, ONE_ARM, say = "tick" },
		{
			3.5,
			robot({
				ls = v(0, 0, -88),
				le = v(0, 0, 88),
				rs = v(0, 0, 88),
				re = v(0, 0, 88),
				n = v(0, 0, 14),
			}),
			say = "tick",
		},
		{
			4,
			robot({
				ls = v(0, 0, -88),
				le = v(0, 0, -88),
				rs = v(0, 0, 88),
				re = v(0, 0, -88),
				n = v(0, 0, -14),
			}),
			say = "tick",
		},
		{ 5, robot({ S = v(0, 0, 8), E = 0, w = -62, n = 20 }), face = "sleepy", say = "off" },
		{ 6, robot({ S = v(0, 0, 8), E = 0, w = -40, n = 8 }), say = "tick" },
		{ 6.5, robot({ S = v(0, 0, 8), E = 0, w = -16, n = 0 }), say = "tick" },
		{ 7, robot({ S = v(90, 0, 14), E = 70, w = 6, n = 8 }), face = "joy", press = 0.3, say = "on" },
	})

	-- As if there were hardly any ground to come back to.
	local soar = P({
		rs = v(120, 0, 40),
		re = v(14),
		ls = v(30, 0, -70),
		le = v(14),
		rh = v(58, 0, 5),
		rk = v(-70),
		ra = v(-26),
		lh = v(-10, 0, -5),
		lk = v(-16),
		la = v(-40),
		w = 6,
		n = 12,
		hand = 0,
		quick = 8,
		damp = 0.8,
		face = "calm",
		wings = { up = 26, sweep = 0, bend = 10, beat = 10, pace = 2.2, flat = 0 },
	})
	local sink =
		P({ S = v(20, 0, 54), E = 24, dip = 30, w = -10, n = 10, hand = 0, quick = 10, face = "smile" })
	dance("moonhop", 8, {
		{ 0, soar, hop = { 1.5, 1.4, 0.35 }, say = "float" },
		{ 2.9, sink },
		{ 4, mirror(soar), hop = { 1.5, 1.4, 0.35 }, spin = { 360, 1.5 }, face = "joy", say = "float" },
		{ 6.9, sink },
	})

	-- Two feet, as heavy as the world: pets love it.
	local stomp = P({
		rh = v(66, 0, 18),
		rk = v(-86),
		ra = v(16),
		lh = v(10, 0, -14),
		lk = v(-20),
		la = v(10),
		S = v(30, 0, 62),
		E = v(80, 0, 20),
		w = v(-4, 0, -9),
		n = v(8, 0, 6),
		hand = 1,
		quick = 24,
		face = "determined",
		wings = OPEN,
	})
	local down = P({
		S = v(16, 0, 48),
		E = v(70, 0, -20),
		dip = 40,
		H = v(40, 0, 19),
		w = -16,
		n = 14,
		hand = 1,
		quick = 40,
		damp = 0.45,
		face = "power",
		wings = HALF,
	})
	dance("stomp", 8, {
		{ 0, down, press = 0.45, say = "stomp" },
		{ 0.5, mirror(stomp) },
		{ 1, down, press = 0.45, say = "stomp" },
		{ 1.5, stomp },
		{ 2, down, press = 0.45, say = "stomp" },
		{
			2.5,
			P({
				S = v(40, 0, 20),
				E = v(100, 0, -30),
				dip = 24,
				H = v(24, 0, 17),
				w = 8,
				n = 10,
				hand = 1,
				quick = 26,
				face = "determined",
				move = function(t, add)
					-- Drums on her own chest.
					add("leftelbow", 16 * sin(t * 8 * pi))
					add("rightelbow", -16 * sin(t * 8 * pi))
				end,
			}),
			say = "drum",
		},
		{ 4, down, press = 0.45, say = "stomp" },
		{ 4.5, stomp },
		{ 5, down, press = 0.45, say = "stomp" },
		{ 5.5, mirror(stomp) },
		{
			6,
			P({
				S = v(70, 0, 78),
				E = v(70, 0, 20),
				dip = 26,
				H = v(26, 0, 20),
				w = 14,
				n = 18,
				hand = 0.5,
				quick = 30,
				wings = WIDE,
			}),
			face = "power",
			press = 0.5,
			say = "roar",
		},
	})

	-- On a polished floor in socks: the feet go, she stays.
	local slide = P({
		rh = v(34, 0, 4),
		rk = v(-6),
		ra = v(-28),
		lh = v(-26, 0, -4),
		lk = v(-34),
		la = v(30),
		ls = v(54, 0, -14),
		le = v(60),
		rs = v(-40, 0, 20),
		re = v(60),
		w = v(-7, 8, 0),
		n = v(10, -5, 0),
		hand = 0.8,
		quick = 20,
		face = "smug",
		wings = HALF,
	})
	dance("sockslide", 8, {
		{ 0, slide, say = "slide" },
		{ 1, mirror(slide), say = "slide" },
		{ 2, slide, say = "slide" },
		{ 2.5, mirror(slide), say = "slide" },
		{ 3, slide, say = "slide" },
		{
			3.5,
			P({
				S = v(10, 0, 74),
				E = 6,
				rh = v(34, 0, 4),
				rk = v(-76),
				la = v(-24),
				n = 6,
				hand = 0,
				quick = 26,
				wings = OPEN,
			}),
			face = "joy",
			spin = { 720, 0.9 },
			say = "whirl",
		},
		{
			5.5,
			P({
				rs = v(-20, 0, 60),
				re = v(20, 0, -80),
				ls = v(150, 0, -34),
				le = v(10),
				dip = 20,
				H = v(20, 0, 15),
				w = v(2, 0, 10),
				n = v(8, 0, -10),
				hand = { v(0, 1, 1), v(1, 1, 1) },
				quick = 26,
				wings = OPEN,
			}),
			face = "wink",
			press = 0.3,
		},
		{
			7,
			P({ S = v(20, 0, 26), E = 60, dip = 14, w = -4, n = 6, hand = 0.8, quick = 20 }),
			face = "smug",
			press = 0.15,
		},
	})

	-- For a thousand little lights in the dark.
	dance("idol", 16, {
		{
			0,
			P({
				rs = v(36, 0, 128),
				re = v(8),
				ls = v(-14, 0, -64),
				le = v(24, 0, 86),
				w = v(4, 0, -9),
				n = v(8, 0, 9),
				H = v(0, 0, 10),
				hand = { v(1, 1, 1), v(0, 1, 1) },
				quick = 28,
				face = "wink",
				wings = OPEN,
				move = function(t, add)
					bounce(t, add, 7)
				end,
			}),
			say = "step",
		},
		{
			2,
			P({
				ls = v(36, 0, -128),
				le = v(8),
				rs = v(-14, 0, 64),
				re = v(24, 0, -86),
				w = v(4, 0, 9),
				n = v(8, 0, -9),
				H = v(0, 0, 10),
				hand = { v(0, 1, 1), v(1, 1, 1) },
				quick = 28,
				face = "happy",
				wings = OPEN,
				move = function(t, add)
					bounce(t, add, 7)
				end,
			}),
			say = "step",
		},
		{
			4,
			P({
				S = v(66, 0, 4),
				E = v(70, 0, -36),
				w = 2,
				n = v(6, 0, 10),
				hand = 0.6,
				quick = 24,
				face = "love",
				move = function(t, add)
					add("waist", 0, 0, 8 * sin(t * 4 * pi / 2))
					bounce(t, add, 7)
				end,
			}),
			say = "heart",
		},
		{
			6,
			P({ S = v(64, 0, 56), E = 14, w = 6, n = 10, H = v(0, 0, 8), hand = 0, quick = 20, wings = WIDE }),
			face = "sparkle",
			press = 0.15,
		},
		{
			8,
			P({
				S = v(172, 0, 12),
				E = 26,
				W = 20,
				A = -30,
				w = 4,
				n = 8,
				hand = 0,
				quick = 24,
				wings = WIDE,
			}),
			spin = { 720, 1 },
			face = "joy",
			say = "whirl",
		},
		{ 10.4, meet, press = 0.25 },
		{ 11, go, say = "step" },
		{ 12, mirror(go), say = "step" },
		{
			13,
			P({ S = v(-24, 0, 30), E = 34, dip = 36, w = -18, n = 10, hand = 1, quick = 24 }),
			face = "effort",
		},
		{
			13.5,
			P({
				rs = v(150, 0, 30),
				re = v(4),
				ls = v(20, 0, -70),
				le = v(6),
				rh = v(50, 0, 6),
				rk = v(-86),
				ra = v(-20),
				lh = v(-14, 0, -6),
				lk = v(-20),
				la = v(-36),
				w = 8,
				n = 12,
				hand = 0,
				quick = 32,
				wings = WIDE,
			}),
			hop = { 1.7, 0.66, 0.7 },
			face = "laugh",
		},
		{
			15,
			P({
				rs = v(70, 0, 30),
				re = v(100, 0, 20),
				ls = v(-14, 0, -64),
				le = v(24, 0, 86),
				w = v(5, 0, -8),
				n = v(6, 0, 12),
				rh = v(10, -20, 10),
				rk = v(-18),
				hand = { v(1, 1, 1), v(0, 1, 0.2) },
				quick = 26,
				wings = OPEN,
			}),
			face = "wink",
			say = "pop",
		},
	})

	-- Pre-wash, main wash, spin cycle.
	local function wash(much: number, high: number): any
		return P({
			S = v(34 + 50 * high, 0, 30),
			E = 70,
			dip = 26 - 20 * high,
			w = -4,
			n = 5,
			hand = 1,
			quick = 20,
			face = "determined",
			move = function(t, add)
				local s = sin(t * 4 * pi)
				add("waist", 0, 32 * s * much)
				add("neck", 0, -30 * s * much)
				add("lefthip", 0, -12 * s * much)
				add("righthip", 0, -12 * s * much)
				add("leftshoulder", 26 * s * much)
				add("rightshoulder", -26 * s * much)
			end,
		})
	end
	dance("washer", 8, {
		{ 0, wash(0.7, 0), say = "wash" },
		{ 2, wash(1, 0.4), say = "wash" },
		{ 3.5, wash(1.1, 1), face = "effort", say = "wash" },
		{
			4.5,
			P({
				S = v(168, 0, 8),
				E = 14,
				H = v(0, 0, 1),
				A = -34,
				n = 6,
				hand = 1,
				quick = 24,
				wings = FOLDED,
			}),
			spin = { 1440, 1.1 },
			face = "gale",
			say = "whirl",
		},
		{
			6.8,
			P({
				S = v(20, 0, 56),
				E = 24,
				H = v(8, 0, 14),
				K = -16,
				A = 8,
				hand = 0.1,
				quick = 14,
				wings = HALF,
				move = function(t, add)
					add("tilt", 0, 0, 12 * sin(t * 9))
					add("neck", 6 * cos(t * 11), 0, 18 * sin(t * 11))
				end,
			}),
			face = "dizzy",
			press = 0.25,
		},
	})

	return {
		BEAT = BEAT,
		P = P,
		DANCES = DANCES,
		IDLE = {
			{ name = "stretch", weight = 1 },
			{ name = "lookout", weight = 1.2 },
			{ name = "pebble", weight = 1.2 },
			{ name = "waiting", weight = 0.8 },
			{ name = "sneeze", weight = 0.7 },
			{ name = "balance", weight = 1.1 },
			{ name = "shoes", weight = 0.9 },
			{ name = "dust", weight = 0.6 },
			{ name = "jacks", weight = 0.7 },
			{ name = "twirl", weight = 0.9 },
			{ name = "think", weight = 1 },
			{ name = "hello", weight = 1.4, when = "own" },
			{ name = "hum", weight = 1.6, when = "music" },
			{ name = "yawn", weight = 2.4, when = "night" },
			{ name = "roof", weight = 4, when = "rain" },
			{ name = "shiver", weight = 3, when = "cold" },
			{ name = "call", weight = 1.4, when = "pet" },
			{ name = "pat", weight = 2, when = "close" },
			{ name = "rest", weight = 6, when = "long" },
			{ name = "use", weight = 3, when = "holds", feel = "use" },
			{ name = "tryfriend", weight = 2.2, when = "friend", feel = "love" },
		},
	}
end
