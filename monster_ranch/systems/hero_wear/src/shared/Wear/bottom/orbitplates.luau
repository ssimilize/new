--!native
-- Orbit Plates: the hips and legs of the armour. A cream belt that runs down to a point, a plate with a stripe on the outer
-- side of each thigh, a thick ring with a pad around each knee, dark cloth below it.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Mech = require(script.Parent.Parent.Parent.Build.Mech)

local INK = 0.034

return {
	id = "orbitplates",
	slot = "bottom",
	name = "Orbit Plates",
	set = "cometunit",
	tier = 3,
	seat = "own",
	channels = { "main", "second", "accent", "metal" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local paint, done = Mech.paint(w)
		local abs, min, max = math.abs, math.min, math.max
		local hips = Field.column({
			{ 1.36, 0.2, 0.2, 0.2 },
			{ 1.48, 0.42, 0.3, 0.31 },
			{ 1.62, 0.49, 0.34, 0.36 },
			{ 1.78, 0.47, 0.395, 0.385 },
			{ 1.93, 0.435, 0.435, 0.39 },
			{ 2.05, 0.41, 0.435, 0.385 },
			{ 2.2, 0.4, 0.41, 0.385 },
			{ 2.45, 0.4, 0.4, 0.385 },
		}, 0.1)

		local leg = Field.column({
			{ 1.26, 0.225, 0.29, 0.29, 0.31 },
			{ 1.4, 0.24, 0.305, 0.31, 0.295 },
			{ 1.6, 0.25, 0.32, 0.33, 0.285 },
			{ 1.78, 0.22, 0.32, 0.33, 0.27 },
		}, 0.04)
		-- Its upper edge: low in front, high behind.
		local function edge(_: number, y: number, z: number): number
			return 2.225 + 0.33 * z - y
		end
		local half = Field.both(
			0.02,
			Field.join(0.06, hips, leg),
			Field.plane(-1, 0, 0, 0.075),
			function(x, y, z)
				return -edge(x, y, z) * 0.95
			end
		)
		local shape = w.Skin.over(half, { -0.12, 1.2, -0.6, 0.62, 2.4, 0.5 }, 0.12, { colour = paint.deep })
		-- ── The belt, down to a point in front and behind, a dark border below it ──
		local front = Cut.poly({
			{ -0.3, 2.7 },
			{ 0.7, 2.7 },
			{ 0.7, 2.1 },
			{ 0.42, 2.07 },
			{ 0.235, 1.99 },
			{ 0.2, 1.915 },
			{ 0.115, 1.78 },
			{ 0.08, 1.75 },
			{ -0.3, 1.75 },
		})
		local function belt(x: number, y: number, z: number): number
			return front(x, y - 0.04 * math.clamp(z / 0.3, 0, 1) * math.clamp(abs(x) / 0.4, 0, 1))
		end
		Cut.split(shape, function(x, y, z)
			return min(belt(x, y, z) + 0.085, 0.42 - abs(x))
		end, paint.joint)
		Lay.on(w, shape, belt, paint.plate, INK)
		if not w.far then
			local pad = Cut.poly({
				{ -0.3, 2.3 },
				{ 0.165, 2.3 },
				{ 0.175, 2.08 },
				{ 0.235, 1.99 },
				{ 0.12, 1.77 },
				{ -0.3, 1.77 },
			})
			Cut.line(shape, function(x, y, z)
				return if z > 0 or y < 1.97 then 1 else pad(x, y)
			end, 0.024, w.ink)
		end
		-- Behind, the dark buckle a back piece stands on.
		local buckle = Mech.box(0, 2.12, 0.215, 0.075, 0.03)
		Lay.on(w, shape, function(x, y, z)
			return if z < 0 then -0.3 else buckle(x, y)
		end, paint.joint, 0.026)
		-- ── The plate on the thigh ──
		local side = Cut.poly({ { 0.285, 1.72 }, { 0.47, 1.885 }, { 0.8, 1.9 }, { 0.8, 1.2 }, { 0.3, 1.2 } })
		local function plate(x: number, y: number, z: number): number
			return min(side(x, y), 0.02 - z)
		end
		local function slant(x: number, y: number): number
			return (y - 1.475 - 0.86 * (x - 0.36)) * 0.758
		end
		Lay.on(w, shape, function(x, y, z)
			return min(plate(x, y, z), slant(x, y))
		end, paint.plate, 0.026)
		Cut.split(shape, function(x, y)
			return if x < 0.27 then -0.3 else min(0.038 - abs(slant(x, y)), x - 0.3)
		end, paint.stripe)
		-- The rim of the belt, one line with what one sees of its upper side.
		Cut.split(shape, function(x, y, z)
			return 0.012 - edge(x, y, z)
		end, w.ink)
		-- The line above the knee ring.
		Cut.split(shape, function(_, y)
			return 1.44 - y
		end, w.ink)
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = "half",
			-- Where the two halves lie over each other it goes below the cloth, or each draws its edge on the other.
			line = if w.far
				then INK
				else function(x, y)
					return INK
						* max(math.clamp((x - 0.02) / 0.06, -0.4, 1), math.clamp((1.66 - y) / 0.06, -0.4, 1))
				end,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local cream = belt(x, y, z)
					if cream > 0 then
						return if y < 1.97 then 0.02 - cream else y - 2.17 - 0.33 * z
					end
					return max(belt(x, y + 0.035, z), 0.075 - x, 1.49 - y)
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.1, hips, Field.pair(leg)), 0.14))
		w:Cover(Field.both(0, Field.grow(hips, 0.13), Field.plane(0, 1, 0, 2.1)))

		-- ── The knee ring, and what looks out below it ──
		local low = w.Loft.make({
			{ 1.02, 0.2, 0.25, 0.27, 0.355 },
			{ 0.975, 0.25, 0.305, 0.33, 0.363 },
			{ 0.99, 0.277, 0.335, 0.36, 0.363 },
			{ 1.06, 0.245, 0.305, 0.33, 0.35 },
			{ 1.165, 0.237, 0.3, 0.32, 0.342 },
			{ 1.175, 0.262, 0.335, 0.34, 0.33 },
			{ 1.215, 0.28, 0.36, 0.358, 0.325 },
			{ 1.3, 0.287, 0.368, 0.362, 0.322 },
			{ 1.375, 0.277, 0.355, 0.352, 0.318 },
			{ 1.415, 0.235, 0.3, 0.31, 0.31 },
		}, {
			sides = if w.far then 8 else 18,
			top = false,
			bottom = false,
			crisp = 100,
			colour = function(row)
				return if row < 5 then paint.joint else paint.plate
			end,
		})
		Cut.line(low, function(_, y)
			return y - 1.17
		end, INK, w.ink)
		if not w.far then
			local tab = function(x: number, y: number, z: number): number
				return if z > 0 or y > 1.17
					then -0.3
					else (1 - math.sqrt(((x - 0.35) / 0.15) ^ 2 + ((y - 1.18) / 0.13) ^ 2)) * 0.13
			end
			Lay.on(w, low, tab, paint.stripe, 0.024)
			local pad = Mech.box(0.355, 1.297, 0.185, 0.112, 0.065)
			Cut.line(low, function(x, y, z)
				return if z > 0 or y < 1.18 then 1 else pad(x, y)
			end, 0.026, w.ink)
		end
		-- (its rim, or a cream ring could be skin from behind)
		Cut.split(low, function(_, y)
			return y - 1.385
		end, w.ink)
		w:Put(low, {
			name = "knee",
			pair = true,
			bind = "half",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					if y > 1.17 then
						return max(1.225 - y, 0.13 - x + 0.03 * math.sin(y * 9))
					end
					return max(y - 1.115, 0.17 - x)
				end,
			},
		})
		w:Cover(Field.pair(Field.rod({ 0.33, 1.5, 0 }, { 0.36, 0.98, 0 }, 0.4, 0.36)))
		done()
	end,
}
