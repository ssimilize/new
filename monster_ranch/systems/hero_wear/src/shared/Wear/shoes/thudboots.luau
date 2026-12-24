--!native
-- Thud Boots: a thick cream pillow around the ankle, below it a heavy round boot: deep toe and heel, a cream bow over the
-- instep with a stripe down its middle. Both lines are bows as one sees them from the side: s to the front, y up.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Mech = require(script.Parent.Parent.Parent.Build.Mech)

local INK = 0.036

return {
	id = "thudboots",
	slot = "shoes",
	name = "Thud Boots",
	set = "cometunit",
	tier = 3,
	channels = { "main", "second", "accent" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local paint, done = Mech.paint(w)
		local min, max, sqrt = math.min, math.max, math.sqrt
		-- (Never nearer to the middle than its own ink: `follow` tells right from left by x.)
		local X = 0.463
		-- Above 0 inside of the bow over the instep, and of the toe.
		local function bow(x: number, y: number, z: number): number
			-- Lower at both sides: from the front it is a bow as well.
			local p, q =
				(-z - 0.45) / 0.61,
				max(y - 0.1 + 0.15 * ((x - X) / 0.4) ^ 2 * math.clamp(-z / 0.4, 0, 1), 0) / 0.635
			return (1 - sqrt(p * p + q * q)) * 0.6
		end
		local function toe(x: number, y: number, z: number): number
			local p, q =
				(-z - 0.74) / 0.65,
				max(y - 0.07 + 0.15 * ((x - X) / 0.4) ^ 2 * math.clamp(-z / 0.6, 0, 1), 0) / 0.45
			return (1 - sqrt(p * p + q * q)) * 0.5
		end
		-- Above 0 over the heel: where the pillow begins.
		local function heel(_: number, y: number, z: number): number
			return y - 0.41 - 0.15 * math.sin(math.clamp((z - 0.1) / 0.3, 0, 1) * math.pi / 2)
		end
		local pillow = Field.column({
			{ 0.36, 0.28, 0.4, 0.4, X },
			{ 0.47, 0.34, 0.48, 0.47, X },
			{ 0.56, 0.392, 0.575, 0.535, X },
			{ 0.68, 0.41, 0.615, 0.555, X },
			{ 0.79, 0.385, 0.58, 0.52, X },
			{ 0.87, 0.325, 0.48, 0.45, X - 0.015 },
			{ 0.92, 0.25, 0.37, 0.36, X - 0.04 },
			{ 0.94, 0.17, 0.26, 0.26, X - 0.07 },
		}, 0.05)
		local shoe = Field.column({
			{ 0.02, 0.36, 0.76, 0.49, X, 0, 2.3 },
			{ 0.1, 0.393, 0.82, 0.53, X, 0, 2.3 },
			{ 0.26, 0.402, 0.835, 0.54, X, 0, 2.3 },
			{ 0.4, 0.393, 0.8, 0.53, X, 0, 2.3 },
			{ 0.5, 0.365, 0.75, 0.49, X, 0, 2.2 },
			{ 0.59, 0.31, 0.655, 0.4, X, 0, 2.1 },
			{ 0.655, 0.21, 0.51, 0.2, X, 0, 2 },
			{ 0.68, 0.1, 0.36, 0.1, X, 0, 2 },
		}, 0.05)
		local boot = Field.join(0.05, pillow, shoe)
		-- (For the net: gentle far away from the skin, or it leaves out a cell that the skin only just touches.)
		local function calm(x: number, y: number, z: number): number
			local far = boot(x, y, z)
			return if far > 0.15
				then 0.15 + (far - 0.15) * 0.6
				elseif far < -0.15 then -0.15 + (far + 0.15) * 0.6
				else far
		end
		local shape = w.Skin.over(
			calm,
			{ X - 0.47, -0.02, -0.9, X + 0.47, 1.02, 0.6 },
			0.132,
			{ colour = paint.plate }
		)
		-- ── Paint: the deep heel and sole, the bow, the deep toe ──
		Cut.split(shape, function(x, y, z)
			return -heel(x, y, z)
		end, paint.deep)
		Cut.line(shape, heel, INK, w.ink)
		local instep = function(x: number, y: number, z: number): number
			return min(bow(x, y, z), y - 0.2)
		end
		Lay.on(w, shape, instep, paint.plate, INK)
		Cut.split(shape, function(x, y, z)
			return min(bow(x, y, z) - INK / 2, 0.095 - math.abs(x - X - 0.03), 0.3 - z, y - 0.2)
		end, paint.stripe)
		Lay.on(w, shape, function(x, y, z)
			return max(toe(x, y, z), if z < 0 then min(0.2 - y, bow(x, y, z)) else -0.3)
		end, paint.deep, INK)
		-- The whole shoe goes with the foot, its high toe as well: parted at the height of the ankle, as slim shoes are, the upper
		-- half of the toe sinks into the lower one when she crouches. The pillow goes with the shin.
		local soft, index = w.Bind.soft, w.Figure.INDEX
		local function follow(x: number, y: number, z: number, out: { number }): number
			local side = if x > 0 then "right" else "left"
			local foot = soft(-0.13, 0.13, 0.43 + 0.33 * soft(0, 0.4, -z) - y)
			out[1], out[2], out[3], out[4] = index[side .. "knee"], 1 - foot, index[side .. "ankle"], foot
			return 2
		end
		w:Put(shape, {
			name = "boot",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = follow,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local over = bow(x, y, z)
					if over > 0 then
						return max(0.09 - y, X - 0.33 - x)
					end
					-- The pillow at its lower edge, and what it throws on the heel.
					local up = heel(x, y, z)
					return max(
						if up > 0 then 0.055 - up else -0.05 - up - 0.0,
						over + 0.04,
						X - 0.34 - x,
						0.09 - y
					)
				end,
			},
		})
		if not w.far then
			-- A star under the sole, where the sky sees it: a thin form, paint tears at the seams of the net there.
			local star = w.Loft.star(0.2, 0.5, 0.03, paint.stripe)
			w:Put(star, {
				name = "star",
				on = "leg",
				at = w.Figure.bind("righthip"):Inverse()
					* CFrame.new(X, 0.012, -0.24)
					* CFrame.Angles(0, math.pi, 0),
				bind = follow,
				line = false,
				tones = false,
				thin = false,
			})
		end
		w:Cover(Field.pair(Field.grow(boot, 0.03)))
		w:Cover(Field.pair(Field.column({ { 0, 0.4, 0.8, 0.5, X }, { 0.85, 0.36, 0.45, 0.45, X } }, 0.02)))
		done()
	end,
}
