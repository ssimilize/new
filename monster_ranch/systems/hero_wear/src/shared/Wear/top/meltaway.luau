--!native
-- Meltaway Tunic: a candle that wears itself. A round bodice with bell sleeves under a collar of wax, a belt of wax, and a
-- skirt whose hem was dipped in it. Every line of wax is the one of the sheet (Patterns/surge).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Pattern = require(script.Parent.Parent.Parent.Build.Pattern)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local surge = require(script.Parent.Parent.Parent.Patterns.surge)

local INK = 0.036

return {
	id = "meltaway",
	slot = "top",
	name = "Meltaway Tunic",
	set = "surge",
	tier = 3,
	channels = { "main", "second" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local wax, cloth = c.second, c.main

		-- The bodice: round, drawn in by the belt.
		local trunk = Field.column({
			{ 2.06, 0.475, 0.44, 0.4 },
			{ 2.3, 0.485, 0.465, 0.405 },
			{ 2.55, 0.5, 0.455, 0.405 },
			{ 2.76, 0.505, 0.44, 0.415 },
			{ 2.88, 0.485, 0.405, 0.39 },
			{ 2.97, 0.435, 0.345, 0.355 },
			{ 3.02, 0.365, 0.29, 0.32 },
			{ 3.05, 0.305, 0.272, 0.313 },
		}, 0.05)
		-- A bell: flat between front and back, wide from the side; its hem is higher on the outer side.
		local TILT = 0.2
		local HEM = -0.455
		local function hem(x: number, y: number): number
			return HEM + TILT * (x - 0.12) - y
		end
		local wide = Field.column({
			{ -0.62, 0.335, 0.44, 0.47, 0.175 },
			{ -0.42, 0.295, 0.395, 0.42, 0.13 },
			{ -0.22, 0.262, 0.325, 0.345, 0.075 },
			{ -0.06, 0.228, 0.265, 0.275, 0.022 },
			{ 0.08, 0.175, 0.215, 0.225, -0.02 },
			{ 0.17, 0.12, 0.16, 0.17, -0.06 },
		}, 0.09)
		local bell = Field.both(0.1, wide, function(x, y)
			return hem(x, y) * 0.97
		end)
		local arm = w.Figure.bind("rightshoulder")
		local back = arm:Inverse()
		local right = Field.put(bell, arm)
		local left = Field.flip(right)
		-- A soft valley where the sleeve is sewn on; round over the shoulder.
		local crisp, round = Field.join(0.09, trunk, right, left), Field.join(0.2, trunk, right, left)
		local function bodice(x: number, y: number, z: number): number
			local t = math.clamp((y - 2.52) / 0.2, 0, 1)
			if t <= 0 then
				return crisp(x, y, z)
			end
			local one, two = crisp(x, y, z), round(x, y, z)
			return one + (two - one) * t * t * (3 - 2 * t)
		end
		local function own(x: number, y: number, z: number): Vector3
			return back * Vector3.new(math.abs(x), y, z)
		end

		-- The collar lies on both shoulders: its line is asked where she stands with her arms down, as in the drawing.
		local stand = Pattern.stand(w, w.Bind.body(w._fields))
		local line = Pattern.line(surge, "collar", { at = stand })
		local function collar(x: number, y: number, z: number): number
			return if y > 3.0 then 0.1 else line(x, y, z)
		end
		local form = Lay.swell(w, bodice, collar, 0.07)
		local body = w.Skin.over(form, { -1.35, 2.0, -0.65, 1.35, 3.2, 0.65 }, 0.115, { colour = cloth })
		-- One looks into the sleeves: dark, with a line around the opening.
		local function open(x: number, y: number, z: number): number
			local p = own(x, y, z)
			return if math.abs(x) > 0.45 then hem(p.X, p.Y) + INK else -0.2
		end
		Cut.split(body, open, w.ink)
		Cut.split(body, function(x, y, z)
			local p = own(x, y, z)
			return math.min(open(x, y, z), -wide(p.X, p.Y, p.Z) - INK)
		end, Lay.tone(Lay.tone(cloth)))
		-- Where the sleeve is sewn on: from under the arm up into the collar.
		local function sewn(x: number, y: number, z: number): number
			-- (Lower down the sleeve hangs over the seam: there it lies farther in.)
			local u = math.abs(x)
			return (trunk(u, y, z) - right(u, y, z)) * 0.9
				+ 0.045
				+ 0.09 * math.clamp((2.78 - y) / 0.35, 0, 1)
		end
		Cut.line(body, function(x, y, z)
			return if math.abs(x) < 0.3 then -0.3 elseif math.abs(x) > 0.75 then 0.3 else sewn(x, y, z)
		end, INK, w.ink)
		Lay.on(w, body, collar, wax, INK)
		-- Over the belt lies its line.
		Cut.split(body, function(_, y)
			return 2.262 + INK - y
		end, w.ink)
		local under = Lay.shade(collar, function(x: number, y: number, z: number): number
			-- A soft crescent of shade on both sides of the seam.
			return if math.abs(x) > 0.3 and math.abs(x) < 0.75
				then 0.075 - math.abs(sewn(x, y, z) - 0.02)
				else -0.1
		end)
		w:Put(body, { name = "bodice", thin = 1.45, line = INK, tones = { tint = Lay.tone, drawn = under } })
		-- Her shoulders are higher than those of the drawing: they are left out, up to the neck.
		local whole = Field.join(0.1, trunk, right, left)
		w:Cover(function(x, y, z)
			local shoulder = math.clamp((math.abs(x) - 0.29) / 0.07, 0, 1)
				* math.clamp((y - 2.6) / 0.15, 0, 1)
				* math.clamp((3.17 - y) / 0.06, 0, 1)
			return whole(x, y, z) - 0.045 - 0.2 * shoulder
		end)
		Lay.seam(w, { 3.045, 0.28, 0.255, 0.303, 0, 0, 0.03 }, { bind = "body", name = "neckline" })

		-- Belt and skirt are one piece of cloth. The hem swings in the waves of the sheet, its wax has no line, only its colour.
		local edge = Pattern.edge(surge, "skirt")
		local LOW = 1.25
		local ROWS = {
			{ 2.262, 0.44, 0.44, 0.38 },
			{ 2.26, 0.49, 0.5, 0.42 },
			{ 2.215, 0.525, 0.535, 0.455 },
			{ 2.06, 0.505, 0.525, 0.44 },
			{ 1.98, 0.545, 0.545, 0.47 },
			{ 1.8, 0.64, 0.62, 0.545 },
			{ 1.6, 0.735, 0.705, 0.625 },
			{ 1.43, 0.795, 0.755, 0.675 },
			{ LOW + 0.09, 0.825, 0.78, 0.7 },
			{ LOW + 0.035, 0.815, 0.77, 0.69 },
			{ LOW, 0.79, 0.745, 0.67 },
		}
		local SHARE = { 0, 0, 0, 0, 0, 0, 0.12, 0.5, 0.9, 1, 1 }
		local skirt, over = Skirt.make(w, {
			rows = ROWS,
			sides = if w.far then 30 else 90,
			inner = { 7, 9, 11 }, -- farther up it would come through the front when her legs do
			colour = cloth,
			inside = Lay.tone(Lay.tone(cloth)),
			thick = 0.03,
			lift = function(degrees, i)
				return (edge(degrees) - LOW) * SHARE[i]
			end,
		})
		local drips = Pattern.line(surge, "belt")
		local waves = Pattern.line(surge, "waves")
		local function belt(x: number, y: number, z: number): number
			return math.max(drips(x, y, z), y - 2.12)
		end
		local function dipped(x: number, y: number, z: number): number
			return math.max(waves(x, y, z), 1.33 - y)
		end
		local function outer(rule: any): any
			return function(x, y, z, a, b, k)
				return if Skirt.inside(x, z, a, k) then -0.2 else rule(x, y, z, a, b, k)
			end
		end
		Cut.split(skirt, outer(dipped), wax)
		Cut.split(skirt, function(x, y, z, a, _, k)
			return if Skirt.inside(x, z, a, k) then 1.44 - y else -0.2
		end, Lay.tone(wax))
		Lay.on(w, skirt, outer(belt), wax, INK)
		local shade = Lay.shade(belt, function(x: number, y: number, z: number): number
			-- The wax of the hem has its own lower shade, wave by wave.
			return edge(math.deg(math.atan2(x, -z))) + 0.045 - y
		end)
		w:Put(skirt, {
			name = "skirt",
			thin = 1.7,
			line = INK,
			bind = Skirt.bind(w, 1.98, 1.25),
			tones = { tint = Lay.tone, drawn = outer(shade) },
		})
		w:Cover(Field.both(0, Field.grow(over, 0.06), Field.plane(0, -1, 0, -1.55)))
	end,
}
