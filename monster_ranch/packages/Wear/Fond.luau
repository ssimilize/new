--!native
--# selene: allow(mixed_table)
--[[
	Fond: she strokes her own monster, on her own feet, for as long as a finger rests on it (design/wild/HERO.md 7.4). Four sizes, four
	ways to love somebody: she kneels to a kitten and takes its face in her hands, she lays her cheek in the neck of a horse, she
	throws both arms round the paw of a house, and on a hill she leans with all of herself and looks up. As Deeds, which take these in.

		Fond.NAME[size + 1] = name of the deed          Fond.REACH[size + 1] = studs from her middle to its fur: nearer, or her hands
		                                                do not get there
	d.flank(point) -> place on its fur beside that point, way out of it (Hero/Deed, Hero/Fur)
]]

return function(Poses: any): any
	local sin, pi = math.sin, math.pi
	local function v(x: number, y: number?, z: number?): Vector3
		return Vector3.new(x, y or 0, z or 0)
	end
	local ROWS, P = Poses.ROWS, Poses.Acts.P
	local HALF = ROWS.run.wings
	local Fond = { LIST = {} :: { [string]: any }, NAME = {}, REACH = { 1.7, 2, 1.7, 1.9 } }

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
