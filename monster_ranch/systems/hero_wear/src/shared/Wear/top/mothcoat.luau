--!native
-- Moonspot Coat: a wanderer's long midnight coat, worn open: a collar that stands, wide cuffs of cream, and on its wide hem the
-- big pale spots of a moth. Below it a cream shirt with a small collar. The coat is a piece of its own over the shirt, open from
-- the neck down, so its edges are real.
-- All places are read off the sheet (tools/cells.py lanternmoth grid 3.4 0).
local Hem = require(script.Parent.Parent.Parent.Build.Hem)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local Tint = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Tint)
local V = Vector3.new

local INK = 0.034

return {
	id = "mothcoat",
	slot = "top",
	name = "Moonspot Coat",
	set = "lanternmoth",
	tier = 4,
	channels = { "main", "second" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local cloth, done = Lay.night(w, c.main)
		local cream = c.second
		local lining = Lay.tone(cloth)

		-- ── The shirt: tucked in, a little fuller above the belt; a slit at the neck, two points of a collar ──
		local SHIRT = {
			{ 2.07, 0.41, 0.375, 0.35 },
			{ 2.14, 0.425, 0.4, 0.36 },
			{ 2.23, 0.45, 0.455, 0.38 },
			{ 2.36, 0.455, 0.475, 0.38 },
			{ 2.6, 0.445, 0.45, 0.375 },
			{ 2.8, 0.41, 0.4, 0.355 },
			{ 2.94, 0.345, 0.34, 0.325 },
			{ 3.03, 0.28, 0.285, 0.295 },
			{ 3.1, 0.24, 0.25, 0.27 },
		}
		local shirt = Loft.make(SHIRT, {
			sides = if w.far then 12 else 22,
			bottom = false,
			top = false,
			colour = cream,
		})
		local function front(rule: any): any
			return function(x, y, z)
				return if z < 0 then rule(math.abs(x), y) else -0.4
			end
		end
		-- Above 0 on her skin: a narrow V, open at the neck.
		local function slit(x: number, y: number): number
			return (y - 2.61) * 0.32 - x * 0.95
		end
		if not w.far then
			Lay.on(
				w,
				shirt,
				front(function(x, y)
					return math.min(y - 2.865 - 0.75 * math.abs(x - 0.19), 3.2 - y)
				end),
				cream,
				0.024
			)
		end
		Lay.on(w, shirt, front(slit), c.skin, INK)
		w:Put(shirt, {
			name = "shirt",
			bind = Torso.bind(w),
			line = false,
			tones = {
				tint = Lay.bare(w),
				drawn = function(x: number, y: number, z: number): number
					-- Under her chin, under the points, what the coat throws; soft folds above the belt.
					local neck = if slit(math.abs(x), y) > 0 then y - 2.86 else y - 3.04
					local points = 0.035
						- math.abs(y - 2.835 - 0.75 * math.abs(math.abs(x) - 0.19))
						- 0.4 * math.max(0, math.abs(math.abs(x) - 0.19) - 0.08)
					local side = x - 0.235 + 0.05 * math.sin(y * 9)
					local low = 2.25 + 0.035 * math.sin(x * 21) - y
					return if z > 0 then 0.1 else math.max(neck, points, side, low)
				end,
			},
		})
		w:Cover(function(x, y, z)
			return math.max(Field.column(SHIRT, 0.04)(x, y, z) - 0.07, y - 3.08)
		end)

		-- ── The coat ──
		local LOW = 0.62
		local ROWS = {
			{ 3.03, 0.33, 0.335, 0.33 },
			{ 2.93, 0.415, 0.395, 0.365 },
			{ 2.8, 0.47, 0.45, 0.395 },
			{ 2.55, 0.5, 0.51, 0.42 },
			{ 2.3, 0.535, 0.53, 0.45 },
			{ 2.05, 0.585, 0.54, 0.495 },
			{ 1.8, 0.66, 0.55, 0.555 },
			{ 1.5, 0.79, 0.565, 0.64 },
			{ 1.2, 0.99, 0.58, 0.74 },
			{ 0.92, 1.18, 0.592, 0.82 },
			{ LOW, 1.35, 0.6, 0.89 },
		}
		local FROM = 24
		-- Half of the opening: straight beside the shirt, wider below.
		local function half(y: number): number
			return 0.26 + 0.05 * math.clamp((2.5 - y) / 0.8, 0, 1) + 0.13 * math.clamp((1.9 - y) / 1.3, 0, 1)
		end
		local hem = Hem.new({
			{ -180, 0.6 },
			{ -135, 0.66 },
			{ -90, 0.74 },
			{ -55, 0.68 },
			{ -FROM, 0.6 },
			{ FROM, 0.6 },
			{ 55, 0.68 },
			{ 90, 0.74 },
			{ 135, 0.66 },
		}, { wide = 1.25, deep = 0.72 })
		local coat, body = Skirt.make(w, {
			rows = ROWS,
			inner = { 6, 8, 10 },
			sides = if w.far then 20 else 42,
			from = FROM,
			to = 360 - FROM,
			colour = cloth,
			inside = lining,
			thick = 0.03,
			hem = hem,
			front = half,
		})
		local inside = Skirt.inside
		local function outer(rule: any): any
			return function(x, y, z, a, _, k)
				return if inside(x, z, a, k) then -0.4 else rule(x, y, z)
			end
		end
		-- Six round spots: beside the opening, at her sides, behind.
		local dots = {}
		for i, o in { { 0.71, 1.02, -0.5, 0.25 }, { 1.08, 1.02, 0.05, 0.285 }, { 0.6, 0.99, 0.75, 0.285 } } do
			local p = w.Patch.onto(body, V(o[1], o[2], o[3]))
			dots[i] = { p.X, p.Y, p.Z, o[4] }
		end
		local spots = Lay.dots(dots, true)
		Cut.split(coat, outer(spots), Tint.seen(cream, cloth, 0.2))
		-- Where her arms hang down lies a line, as around an armhole.
		local function side(x: number, y: number, z: number): number
			local down = math.max(2.7 - y, -0.2)
			return math.abs(x) - 0.4 - (if z < 0 then 0.09 else 0.14) * down
		end
		-- The front edge.
		local function open(x: number, y: number, z: number): number
			return if z < 0 then math.abs(x) - half(y) else 0.4
		end
		-- (Broad enough that one sees it from the side as well.)
		Cut.split(
			coat,
			outer(function(x, y, z)
				return if z < 0 then 0.052 - open(x, y, z) else -0.4
			end),
			w.ink
		)
		-- It goes with her thighs in front, less behind, and from the knee on with the shins: or knees and boots come through
		-- when she crouches, runs and kneels.
		local index, soft = w.Figure.INDEX, w.Bind.soft
		local function hang(x: number, y: number, z: number, out: { number }): number
			local chest = soft(1.88, 2.36, y)
			local back = soft(-0.05, 0.55, z)
			local legs = (1 - soft(1.25 - 0.3 * back, 1.95, y)) * (0.97 - 0.2 * back)
			local shin = (1 - soft(0.84, 1.24, y)) * (0.55 - 0.05 * back)
			local right = soft(-0.36, 0.36, x)
			out[1], out[2] = index.root, (1 - legs) * (1 - chest)
			out[3], out[4] = index.waist, (1 - legs) * chest
			out[5], out[6] = index.righthip, legs * right * (1 - shin)
			out[7], out[8] = index.lefthip, legs * (1 - right) * (1 - shin)
			out[9], out[10] = index.rightknee, legs * right * shin
			out[11], out[12] = index.leftknee, legs * (1 - right) * shin
			return 6
		end
		w:Put(coat, {
			name = "coat",
			bind = hang,
			line = function(_, y)
				return if y > 2.99 then 0 else INK
			end,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if inside(x, z, a, k) then
						return 0.3
					end
					-- What the sword and the arms throw, the edge in front; never on the spots.
					local back = if z > 0
						then math.min(y - 1.44 - 2.8 * math.max(0, math.abs(x) - 0.33) ^ 2, 1.86 - y)
						else -1
					local pit = math.min(side(x, y, z) - 0.02 - 0.45 * math.max(0, 2.1 - y), 2.95 - y)
					local left = -x - 0.66 - 0.36 * (1.6 - y)
					local edge = if z < 0 and x < 0 then 0.06 - open(x, y, z) else -1
					return math.min(math.max(back, pit, left, edge, y - 2.9), -spots(x, y, z))
				end,
			},
		})
		w:Cover(function(x, y, z)
			-- (Only what the coat always lies on: not her legs, one sees them in front.)
			return if y > 3.06 or y < 1.9 then 0.3 else math.max(body(x, y, z) + 0.02, 0.27 - math.abs(x) - z)
		end)

		-- ── The collar: it stands, wide open, its corners turned out ──
		local OPEN = 36
		local function ease(degrees: number): number
			return 0.5 - 0.5 * math.cos(math.rad(degrees * 2)) -- 0 in front and behind, 1 at her sides
		end
		local collar = Loft.make({
			{ 2.87, 0.452, 0.44, 0.39 },
			{ 2.96, 0.462, 0.455, 0.4 },
			{ 3.1, 0.525, 0.51, 0.425 },
			{ 3.17, 0.585, 0.55, 0.445 },
			{ 3.175, 0.55, 0.515, 0.41 },
			{ 2.98, 0.4, 0.4, 0.355 },
		}, {
			sides = if w.far then 16 else 28,
			from = OPEN,
			to = 360 - OPEN,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { cloth, cloth, cloth, lining, lining },
			lift = function(degrees, row)
				return (if row == 4 or row == 5 then 0.05 else 0) * ease(degrees)
			end,
		})
		-- Its front corners are pulled out and back: a wide wedge, and one looks into it.
		for i = 1, #collar.x do
			local x, y, z = collar.x[i], collar.y[i], collar.z[i]
			if z < 0 then
				local near = math.clamp((76 - math.deg(math.atan2(math.abs(x), -z))) / 40, 0, 1)
				local up = math.clamp((y - 2.88) / 0.27, 0, 1)
				local pull = near * near * (3 - 2 * near) * up
				collar.x[i] = x + math.sign(x) * 0.27 * pull
				collar.z[i] = z + 0.13 * pull
			end
		end
		collar:Touch()
		w:Put(collar, {
			name = "collar",
			bind = "waist",
			line = function(_, y)
				return INK * math.clamp((y - 2.6) / 0.2, 0, 1)
			end,
			tones = {
				tint = Lay.tone,
				drawn = function(x, y, z, a, _, k)
					return if inside(x, z, a, k) then 3.12 - y else -x - 0.33
				end,
			},
		})

		-- ── The sleeves: pieces of their own, wider to the hand, the cream cuff turned up and in ──
		local wrist = -w.M.upper - w.M.fore
		local dark = Lay.tone(Lay.tone(cloth))
		local CUFF = 0.27
		local sleeve = Loft.make({
			{ wrist + 0.16, 0.15, 0.17, 0.17 },
			{ wrist - 0.05, 0.205, 0.255, 0.265 },
			{ wrist - 0.06, 0.24, 0.295, 0.305 },
			{ wrist - 0.04, 0.255, 0.31, 0.32 },
			{ wrist + CUFF - 0.06, 0.245, 0.3, 0.31 },
			{ wrist + CUFF - 0.045, 0.235, 0.29, 0.3 },
			{ wrist + CUFF - 0.055, 0.21, 0.265, 0.275 },
			{ -0.62, 0.2, 0.255, 0.262 },
			{ -0.32, 0.196, 0.24, 0.245 },
			{ -0.08, 0.198, 0.225, 0.23 },
			{ 0.08, 0.165, 0.185, 0.19 },
			{ 0.17, 0.08, 0.1, 0.1 },
		}, {
			sides = if w.far then 12 else 20,
			bottom = false,
			crisp = 60,
			colour = { dark, cream, cream, cream, cream, cream, cloth, cloth, cloth, cloth, cloth, cloth },
		})
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y)
					local under = math.min(wrist + CUFF + 0.02 - y, y - wrist - CUFF + 0.05)
					return math.max(under, -x - 0.09 + 0.05 * (y + 1))
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, wrist + 0.02, 0 }, 0.31, 0.22),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		done()
	end,
}
