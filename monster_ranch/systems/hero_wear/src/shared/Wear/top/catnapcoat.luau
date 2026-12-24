--!native
-- Catnap Coat: a king's short coat, worn open: silver edges and buttons, wide cuffs, a collar that stands. Its lining is a violet
-- night full of stars; one corner is turned out, and in the flight, from below, that is what one sees.
-- All places are read off the sheet (tools/cells.py shadowking grid 3.4 0).
local Arm = require(script.Parent.Parent.Parent.Build.Arm)
local Hem = require(script.Parent.Parent.Parent.Build.Hem)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local V = Vector3.new

local INK = 0.034
local BORDER = 0.105 -- with half of both lines

return {
	id = "catnapcoat",
	slot = "top",
	name = "Catnap Coat",
	set = "shadowking",
	tier = 4,
	channels = { "main", "accent", "metal", "second" },
	make = function(w)
		local Cut, Loft = w.Cut, w.Loft
		local c = w.colours
		local silver, lining = c.metal, c.accent
		local cloth, done = Lay.night(w, c.main)
		local shirt = w.Colour.mix(cloth, 0x8C86B0, 0.06)
		local points = w.Colour.mix(c.second, 0x9A90C8, 0.3)
		local belt = w.Colour.mix(c.second, 0x9A90C8, 0.4)

		local TRUNK = {
			{ 2.03, 0.51, 0.455, 0.405 },
			{ 2.09, 0.53, 0.475, 0.42 },
			{ 2.2, 0.535, 0.485, 0.43 },
			{ 2.45, 0.5, 0.47, 0.4 },
			{ 2.65, 0.48, 0.45, 0.39 },
			{ 2.82, 0.45, 0.41, 0.375 },
			{ 2.94, 0.39, 0.355, 0.35 },
			{ 3.02, 0.34, 0.33, 0.325 },
		}
		local arm = Arm.make(w, { trunk = TRUNK, long = 0.95, r = 0.232, r2 = 0.2, soft = 0.07, off = 0.03 })
		-- Open in front, wider below: above 0 on the coat.
		local function half(y: number): number
			return 0.105 + 0.125 * math.max(0, (2.45 - y) / 0.98) ^ 1.2
		end
		local function open(x: number, y: number, z: number): number
			return if z < 0 then math.abs(x) - half(y) else 0.4
		end
		local body = w.Skin.over(arm.form, { -1.6, 1.98, -0.65, 1.6, 3.2, 0.6 }, 0.142, { colour = cloth })
		Lay.trim(w, body, open, BORDER, silver, INK)
		-- (Its border ends at the collar, which has one of its own.)
		Cut.split(body, function(_, y)
			return y - 2.85
		end, cloth)
		Cut.line(body, open, INK, w.ink)
		-- The seam around the armhole, one down the back.
		Cut.line(body, arm.hole, INK * 0.85, w.ink)
		Cut.line(body, function(x, y, z)
			return if z > 0 and y < 2.8 then x else 1
		end, 0.02, w.ink)
		Cut.split(body, function(x, y, z)
			return -open(x, y, z)
		end, shirt)
		if not w.far then
			-- Her shirt: a small collar with two points; the belt of the trousers.
			local function slit(rule: any): any
				return function(x, y, z)
					return if z < 0 then math.min(-open(x, y, z) - 0.01, rule(math.abs(x), y)) else -0.4
				end
			end
			Lay.on(
				w,
				body,
				slit(function(x, y)
					return math.min(y - 2.79 + 0.5 * x, 2.93 + 0.55 * x - y)
				end),
				points,
				0.024
			)
			Cut.split(
				body,
				slit(function(x, y)
					return y - 2.925 - 0.55 * x
				end),
				c.skin
			)
			Lay.on(
				w,
				body,
				slit(function(_, y)
					return 2.185 - y
				end),
				belt,
				0.03
			)
		end
		local studs = {}
		for i, o in { { 0.275, 2.6 }, { 0.315, 2.27 } } do
			local p = w.Patch.onto(arm.trunk, V(o[1], o[2], -0.44))
			studs[i] = { p.X, p.Y, p.Z, 0.11 }
		end
		local buttons = Lay.dots(studs, true)
		Lay.on(w, body, buttons, silver, INK)
		local shade = Lay.shade(buttons)
		w:Put(body, {
			name = "coat",
			line = function(x, y, z)
				return if (y < 2.1 or y > 2.88) and z < 0 and math.abs(x) < 0.3 then 0 else INK
			end,
			tones = {
				tint = Lay.bare(w),
				drawn = function(x: number, y: number, z: number): number
					local far, p = -1, nil
					if math.abs(x) > 0.42 then
						far, p = arm.down(x, y, z)
					end
					-- Under the arm, the under side of the sleeve; on the shirt what the coat throws.
					local slit = open(x, y, z)
					local on = if slit < 0 then 0.03 + slit else -1
					local hole = arm.hole(x, y, z)
					local pit = if hole > 0 and y < 2.6 then 0.06 - hole else -1
					local low = if p and hole < 0 and far > 0.05 then -p.X - 0.12 else -1
					return math.max(shade(x, y, z), on, pit, low, y - 2.95)
				end,
			},
		})
		w:Cover(function(x, y, z)
			return math.max(arm.form(x, y, z) - 0.05, y - 3.06)
		end)

		-- ── The tails: to the hip, open in front, the stars inside ──
		local HEM = 1.47
		local ROWS = {
			{ 2.13, 0.556, 0.493, 0.45 },
			{ 1.98, 0.592, 0.512, 0.485 },
			{ 1.8, 0.645, 0.53, 0.53 },
			{ 1.63, 0.69, 0.555, 0.585 },
			{ HEM, 0.725, 0.575, 0.63 },
		}
		local FROM = 18
		local hem = Hem.new({
			{ -180, 1.4 },
			{ -140, 1.43 },
			{ -95, 1.5 },
			{ -FROM, HEM },
			{ FROM, HEM },
			{ 95, 1.5 },
			{ 140, 1.43 },
		}, { wide = 0.7, deep = 0.57 })
		local tails = Skirt.make(w, {
			rows = ROWS,
			inner = { 3, 5 },
			sides = if w.far then 20 else 46,
			from = FROM,
			to = 360 - FROM,
			colour = cloth,
			inside = lining,
			thick = 0.04,
			hem = hem,
			-- (Its line stands beside the edge, that of the body on it.)
			front = function(y)
				return half(y) + INK / 2
			end,
		})
		local inside = Skirt.inside
		local function outer(rule: any): any
			return function(x, y, z, a, _, k)
				return if inside(x, z, a, k) then -0.4 else rule(x, y, z)
			end
		end
		-- To the edge of the cloth: the front edges and the hem, one border around the corner.
		local function edge(x: number, y: number, z: number): number
			return math.min(open(x, y, z), hem.far(x, y, z))
		end
		-- Her left corner is turned out: violet, with one large star.
		Cut.split(
			tails,
			outer(function(x, y, z)
				return if z > 0 or x > 0 then -0.4 else math.min(1.965 - y, -x - 0.3, 0.68 + x)
			end),
			lining
		)
		local star = Cut.poly(Cut.star(1, 0.3, 4))
		Cut.split(
			tails,
			outer(function(x, y, z)
				return if z > 0 or x > 0 then -0.4 else 0.16 * star((x + 0.485) / 0.13, (y - 1.775) / 0.19)
			end),
			0xFFFFFF
		)
		Lay.trim(w, tails, outer(edge), BORDER, silver, INK)
		-- The stars of the lining: large and small, thrown by hand.
		if not w.far then
			local sky = {}
			for i = 0, 13 do
				sky[i + 1] = {
					math.rad((i * 137.5 + 24) % 360),
					HEM + 0.08 + ((i * 0.618) % 1) * 0.34,
					if i % 3 == 0 then 0.075 else 0.035,
				}
			end
			Cut.split(tails, function(x, y, z, a, _, k)
				if not inside(x, z, a, k) then
					return -1
				end
				local turn, r, best = math.atan2(x, -z) % (2 * math.pi), math.sqrt(x * x + z * z), -1
				for _, o in sky do
					local u, v = (turn - o[1]) * r, y - o[2]
					if math.abs(u) < 0.08 and math.abs(v) < 0.08 then
						best = math.max(best, star(u / o[3] * 1.3, v / o[3]) * o[3])
					end
				end
				return best
			end, 0xFFFFFF)
		end
		w:Put(tails, {
			name = "tails",
			bind = Skirt.close(w),
			thin = if w.far then false else nil, -- (with so few corners left it lost its front)
			line = function(_, y)
				return if y > 2.1 then 0 else INK
			end,
			tones = {
				tint = Lay.tone,
				drawn = function(x, y, z, a, _, k): number
					if inside(x, z, a, k) then
						return y - 1.72
					end
					-- Two soft folds behind, one at her left side.
					local back = if z > 0
						then 0.05 * (2 - y) - math.abs(math.abs(x) - 0.3 - 0.1 * (2 - y))
						else -1
					local border = edge(x, y, z)
					return math.max(back, if border < 0.09 then -x - 0.52 else -x - 0.6)
				end,
			},
		})

		-- ── The collar: it stands wide open, its corners turned out, violet inside ──
		local OPEN = 15
		local function ease(degrees: number): number
			return 0.5 - 0.5 * math.cos(math.rad(degrees)) -- 0 in front, 1 behind
		end
		local collar = Loft.make({
			{ 2.79, 0.462, 0.432, 0.392 },
			{ 2.95, 0.482, 0.48, 0.42 },
			{ 3.09, 0.55, 0.545, 0.465 },
			{ 3.1, 0.512, 0.51, 0.43 },
			{ 2.95, 0.42, 0.42, 0.37 },
		}, {
			sides = if w.far then 16 else 30,
			from = OPEN,
			to = 360 - OPEN,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { cloth, cloth, lining, lining },
			lift = function(degrees, row)
				return (if row == 3 or row == 4 then 0.15 else 0) * ease(degrees)
			end,
		})
		Lay.trim(w, collar, function(x, y, z, a, _, k)
			if inside(x, z, a, k) then
				return -0.4
			end
			local degrees = math.deg(math.atan2(math.abs(x) / 0.5, -z / 0.52))
			return math.min(3.095 + 0.15 * ease(degrees) - y, (degrees - OPEN) * 0.0088)
		end, 0.1, silver, INK)
		w:Put(collar, {
			name = "collar",
			bind = "waist",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x, y, z, a, _, k)
					return if inside(x, z, a, k) then 3.08 - y else -x - 0.3
				end,
			},
		})

		-- ── Wide cuffs, turned up: silver above, three buttons around ──
		local wrist = -w.M.upper - w.M.fore
		local cuff = Loft.make({
			{ wrist + 0.06, 0.14, 0.15, 0.15 },
			{ wrist + 0.03, 0.225, 0.265, 0.265 },
			{ wrist + 0.06, 0.235, 0.275, 0.275 },
			{ wrist + 0.37, 0.222, 0.262, 0.262 },
			{ wrist + 0.4, 0.212, 0.252, 0.252 },
			{ wrist + 0.39, 0.17, 0.19, 0.19 },
		}, { sides = if w.far then 12 else 24, bottom = false, top = false, crisp = 50, colour = cloth })
		Lay.trim(w, cuff, function(_, y)
			return wrist + 0.405 - y
		end, 0.105, silver, INK)
		local round = {}
		for i, turn in { 14, 96, 168 } do
			local a = math.rad(turn)
			round[i] = { 0.232 * math.sin(a), wrist + 0.17, -0.272 * math.cos(a), 0.098 }
		end
		local stud = Lay.dots(round)
		Lay.on(w, cuff, stud, silver, INK)
		w:Put(cuff, {
			name = "cuff",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(
					w,
					"arm",
					Lay.shade(stud, function(x)
						return -x - 0.12
					end)
				),
			},
		})
		done()
	end,
}
