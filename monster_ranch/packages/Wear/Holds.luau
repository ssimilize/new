--!native
--# selene: allow(mixed_table)
--[[
	Holds: a kitten in her arms. One hand is under it, the other arm around it; in the eight games of the hold the free hand does
	what the game is. Deeds like the others (Deeds.luau), with two things more:

		cradle = fn(d) -> CFrame      where the kitten's feet are, seen from her waist; it looks along -Z. She breathes, and it with her
		d.nest = that place, softened; d.wide, d.tall = half how wide and how high the kitten is, all in her own size

		Holds.NAME = { [game of lane ring or "" "sneeze" "cheek"] = name of the deed }
]]

return function(Poses: any): any
	local sin, cos, abs, max, min, rad = math.sin, math.cos, math.abs, math.max, math.min, math.rad
	local function v(x: number, y: number?, z: number?): Vector3
		return Vector3.new(x, y or 0, z or 0)
	end
	local ROWS, P, LIST = Poses.ROWS, Poses.Acts.P, Poses.Deeds.LIST
	local HALF = ROWS.run.wings
	local SOFT, CUP = 0.22, 0.34
	local CHEST = 0.17 -- so high, in shares of the kitten, a hand lies on its chest: below its chin, when it looks outward
	local NAME: { [string]: string } = {}

	local function ease(x: number): number
		x = math.clamp(x, 0, 1)
		return x * x * (3 - 2 * x)
	end

	-- Where it sits: across her arms, before her belly, its head under her chin. In the calm ones it looks
	-- half outward: whoever sees them from the front sees two faces.
	local LOW = 0.78
	local function lap(x: number, y: number, z: number, turn: number, roll: number?): CFrame
		return CFrame.new(x, y - LOW, z)
			* CFrame.Angles(0, 0, rad(roll or 0))
			* CFrame.Angles(0, rad(turn), 0)
	end

	-- ─── Hands ───────────────────────────────────────────────────────────────────────

	-- Under it: a palm that carries its belly, the fingers towards the other side; its legs dangle.
	local function under(d: any, side: number, across: number?): any
		return {
			at = d.nest.Position
				+ d.up * (0.21 * d.tall)
				+ d.right * ((across or 0.12) * side)
				+ d.look * 0.02,
			out = -d.up + d.look * 0.15,
			way = -d.right * side + d.look * 0.35,
			pole = d.right * side - d.up * 0.7,
			grip = SOFT,
			lift = 0.02,
		}
	end
	-- Around it: the whole arm lies along its side, the hand on its back.
	local function around(d: any, side: number, high: number?): any
		local out = d.right * side
		return {
			at = d.nest.Position + out * d.wide + d.up * (d.tall * (high or 0.42)) + d.look * 0.12,
			out = out + d.look * 0.35,
			way = d.look + d.up * 0.35 - out * 0.3,
			pole = out - d.up * 0.5,
			grip = CUP,
			lift = 0,
		}
	end
	-- On it: x to its left, y in shares of its height, on the side it looks to; or on its cheek and ear.
	local function on(d: any, x: number, y: number, grip: any): any
		local face = d.nest.LookVector
		return {
			at = d.nest * v(x, y * d.tall, -d.wide * 0.8),
			out = face + d.up * 0.1,
			way = d.up * 0.5 - d.right * 0.9,
			pole = d.right - d.up * 0.6,
			grip = grip,
			lift = 0.02,
		}
	end

	local function hold(game: string, body: any, cradle: (any) -> CFrame, hand: (any, number) -> any)
		local name = "hold" .. game
		body.quick, body.wings = body.quick or 14, HALF
		body.S, body.E, body.hand = body.S or v(46, 0, -8), body.E or 74, body.hand or SOFT
		LIST[name] = { body = P(body), arms = "both", turn = 0, cradle = cradle, hand = hand }
		NAME[game] = name
	end

	-- ─── Still, and the eight games ──────────────────────────────────────────────────

	hold("", { w = 5, n = v(-13, 6, -9), face = "love" }, function(d)
		return lap(0.16, -0.05 + 0.02 * sin(d.t * 1.7), -0.98, 66, 3 * sin(d.t * 0.8))
	end, function(d, side)
		return if side > 0 then under(d, side) else around(d, side, CHEST)
	end)
	hold("rub", { w = 4, n = v(-17, 4, -12), face = "happy" }, function(d)
		return lap(0.1, 0, -1, 152, 2 * sin(d.t * 3))
	end, function(d, side)
		if side < 0 then
			return under(d, side, -0.05)
		end
		local a = d.t * 6.5
		return on(d, 0.2 * cos(a), 0.36 + 0.09 * sin(a), 0.12)
	end)
	hold("scratch", { w = 4, n = v(-12, 8, -14), face = "smile" }, function(d)
		return lap(0.05, 0, -0.98, 140, -5 + 2 * sin(d.t * 9))
	end, function(d, side)
		if side < 0 then
			return under(d, side, -0.05)
		end
		-- behind the ear that is on her right side
		local quick = 0.055 * sin(d.t * 27)
		return {
			at = d.nest.Position
				+ d.right * (d.wide * 0.72)
				+ d.up * (d.tall * 0.86 + quick)
				+ d.look * quick,
			out = d.right + d.up * 0.5,
			way = d.look * 0.6 - d.right * 0.2 + d.up * 0.55,
			pole = d.right - d.up * 0.4,
			grip = 0.45 + 0.2 * sin(d.t * 27),
			lift = 0.02,
		}
	end)
	hold("rock", {
		w = 5,
		n = v(-16, 0, -10),
		face = "calm",
		move = function(t: number, add: any)
			local s = sin(t * 2.4)
			add("waist", 0, 11 * s, 5 * s)
			add("neck", 0, -5 * s, -4 * s)
			add("high", 0.04 * abs(s))
		end,
	}, function(d)
		local s = sin(d.t * 2.4)
		return lap(0.1 + 0.14 * s, 0.05 + 0.08 * abs(s), -0.94, 105, -12 * s)
	end, function(d, side)
		return if side > 0 then under(d, side) else around(d, side, 0.5)
	end)
	hold("lift", { S = v(150, 0, 0), E = 20, w = 14, n = 30, A = -20, face = "joy", quick = 11 }, function(d)
		local s = sin(d.t * 5)
		return lap(0, 1.42 + LOW + 0.1 * abs(s), -0.86, 180, 6 * s)
	end, function(d, side)
		local out = d.right * side
		return {
			at = d.nest.Position + out * (d.wide * 0.8) + d.up * (d.tall * 0.3),
			out = out - d.up * 0.25,
			way = d.up + d.look * 0.4,
			pole = out - d.up * 0.3,
			grip = CUP,
			lift = 0.02,
		}
	end)
	hold("still", { w = -4, n = v(-20, 10, -16), face = "calm", quick = 8 }, function(d)
		return lap(0.2, 0.1 + 0.012 * sin(d.t * 1.3), -0.8, 100)
	end, function(d, side)
		return if side > 0 then under(d, side) else around(d, side, 0.55)
	end)
	hold("tickle", { w = 4, n = v(-14, 5, -9), face = "tease" }, function(d)
		return lap(0.1, 0.02 + 0.03 * abs(sin(d.t * 8)), -1, 150, 7 * sin(d.t * 8))
	end, function(d, side)
		if side < 0 then
			return under(d, side, -0.05)
		end
		local f = sin(d.t * 24)
		return on(
			d,
			0.22 * sin(d.t * 3.1) + 0.05 * f,
			0.3 + 0.12 * sin(d.t * 2.3),
			Vector3.new(0.4 + 0.4 * f, 0.4 - 0.4 * f, 0.3)
		)
	end)
	hold("hum", {
		w = 6,
		n = v(-10, 14, -18),
		face = "calm",
		quick = 9,
		move = function(t: number, add: any)
			local s = sin(t * 2.1)
			add("waist", 0, 5 * s, 4 * s)
			add("neck", 2 * sin(t * 4.2), 0, 5 * s)
		end,
	}, function(d)
		return lap(0.24, 0.12, -0.8, 96, -6 * sin(d.t * 2.1))
	end, function(d, side)
		return if side > 0 then under(d, side) else around(d, side, 0.5)
	end)
	-- It is shy: she looks at something else, whistles, and holds it all the same.
	hold("look", { w = v(4, 14, 0), n = v(12, 34, 8), face = "o", quick = 10 }, function(d)
		return lap(0.12, 0, -0.98, 74, 2 * sin(d.t * 1.1))
	end, function(d, side)
		return if side > 0 then under(d, side) else around(d, side, CHEST)
	end)

	-- ─── Two moments ─────────────────────────────────────────────────────────────────

	-- It sneezes: her head goes back, one eye shut, the hands do not let go; then she laughs so much that it shakes.
	hold("sneeze", { w = 5, n = -13, face = "love" }, function(d)
		local kick = max(0, 1 - d.t / 0.34)
		local shake = max(0, min(1, (d.t - 0.5) * 3)) * max(0, 1 - (d.t - 0.5) / 1.5)
		return lap(
			0.16,
			-0.05 + 0.16 * kick + 0.05 * shake * abs(sin(d.t * 15)),
			-1 - 0.24 * kick,
			66,
			-10 * kick
		)
	end, function(d, side)
		return if side > 0 then under(d, side) else around(d, side, CHEST)
	end)
	LIST.holdsneeze.long = 2.1
	LIST.holdsneeze.next = "hold"
	LIST.holdsneeze.body = {
		seconds = 2.1,
		keys = {
			{
				0,
				P({
					S = v(52, 0, -8),
					E = 66,
					w = 15,
					n = v(20, 0, 10),
					hand = SOFT,
					face = "squeeze",
					quick = 46,
					wings = HALF,
				}),
			},
			{
				0.3,
				P({
					S = v(48, 0, -8),
					E = 72,
					w = 5,
					n = v(-10, 0, -6),
					hand = SOFT,
					face = "surprised",
					quick = 18,
				}),
			},
			{
				0.55,
				P({
					S = v(46, 0, -8),
					E = 74,
					w = 9,
					n = v(4, 0, -10),
					hand = SOFT,
					face = "laugh",
					quick = 16,
					move = function(t: number, add: any)
						local b = abs(sin(t * 15)) * max(0, 1 - t / 1.4)
						add("waist", 4 * b)
						add("neck", 7 * b)
					end,
				}),
			},
			{
				1.6,
				P({
					S = v(46, 0, -8),
					E = 74,
					w = 5,
					n = v(-13, 6, -9),
					hand = SOFT,
					face = "love",
					quick = 10,
				}),
			},
		},
	}
	-- Cheek to cheek: what comes after a fight, and before a good-bye.
	hold("cheek", { w = 2, n = v(-6, 16, -24), face = "love", quick = 9 }, function(d)
		local s = sin(d.t * 3)
		return lap(0.42, 0.34 + 0.05 * ease(d.t / 0.4), -0.72, 104, 6 + 3 * s)
	end, function(d, side)
		return if side > 0 then under(d, side) else around(d, side, 0.5)
	end)

	return { NAME = NAME }
end
