--!native
--[[
	Jacket for Later: the warm-up jacket, tied round her hips and forgotten there. It hangs behind her from hip to hip, its zip runs down
	the edge at her left, and in front it is knotted; two short ends with white cuffs dangle from the knot. Its sleeves have better
	things to do: they are the wings of this set (HeroWings, wings/sleeves).
	Measures: design/hero/anime/setpoint.md; the numbers of the cloth: Build/Court.
]]
local Build = script.Parent.Parent.Parent.Build
local Court = require(Build.Court)
local Lay = require(Build.Lay)
local Skirt = require(Build.Skirt)
local HeroWings = game:GetService("ReplicatedStorage").Systems.HeroWings
local Puff = require(HeroWings.Build.Puff)
local Sweep = require(HeroWings.Build.Sweep)
local V = Vector3.new

local INK = 0.034
local abs, max, min = math.abs, math.max, math.min
local KNOT = V(0.05, 1.92, -0.57)
local FROM = 62 -- degrees: where its front edges hang

return {
	id = "hipjacket",
	slot = "neck",
	name = "Jacket for Later",
	set = "setpoint",
	tier = 2,
	channels = { "accent", "second", "metal" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local c, few = w.colours, w.far
		local orange, white = c.accent, c.second
		local deep = Lay.tone(orange)
		local hang = Court.hang(w)
		local LAST = Court.ROWS[#Court.ROWS]

		-- ── The cloth behind her ──
		local function dip(degrees: number, i: number): number
			-- Its corners hang a little lower than the middle, and the hem waves.
			local a = math.rad(degrees)
			return if i < 4 then 0 else (i - 3) / 3 * (0.018 * math.cos(a * 5 + 0.7) + 0.03 * math.cos(a))
		end
		local cloth = Skirt.make(w, {
			rows = Court.ROWS,
			sides = if few then 12 else 24,
			inner = if few then { 1, 6 } else { 1, 4, 6 },
			from = FROM,
			to = 360 - FROM,
			colour = orange,
			inside = Lay.tone(deep),
			thick = 0.045,
			lift = dip,
			folds = { 5, 0.02 },
		})
		local function outer(rule: any): any
			return function(x, y, z, a, _, k)
				return if Skirt.inside(x, z, a, k) then -0.3 else rule(x, y, z)
			end
		end
		local function round(x: number, z: number): number
			return math.deg(math.atan2(x / LAST[2], -z / LAST[4])) % 360
		end
		local function low(x: number, y: number, z: number): number
			return y - LAST[1] - dip(math.deg(math.atan2(x, -z)) % 360, 6)
		end
		-- The knitted hem and a white line above it.
		Cut.split(
			cloth,
			outer(function(x, y, z)
				return 0.012 - abs(low(x, y, z) - 0.155)
			end),
			white
		)
		if not few then
			Cut.split(
				cloth,
				outer(function(x, y, z)
					return 0.0085 - abs(low(x, y, z) - 0.1)
				end),
				w.ink
			)
			Cut.split(
				cloth,
				outer(function(x, y, z)
					local t = round(x, z) / 5.2
					return min(
						0.0055 - abs(t - math.floor(t) - 0.5) * 0.062,
						0.092 - low(x, y, z),
						low(x, y, z) - 0.012
					)
				end),
				mix(deep, w.ink, 0.35)
			)
			-- A pocket on each side, its lip white: so it reads as a jacket and not as a skirt.
			local lips = Cut.strokes({
				{ { V(0.43, 1.6, 0), V(0.56, 1.38, 0) }, { 0.024, 0.024 }, true },
				{ { V(-0.43, 1.6, 0), V(-0.56, 1.38, 0) }, { 0.024, 0.024 }, true },
			})
			Lay.on(
				w,
				cloth,
				outer(function(x, y, z)
					return if z < 0 then -0.3 else lips(x, y, 0)
				end),
				white,
				0.02
			)
			-- Two folds that fall from the band, and the shorter ones beside them.
			local folds = Cut.strokes({
				{ { V(0.2, 1.84, 0), V(0.235, 1.62, 0), V(0.28, 1.36, 0) }, { 0.013, 0.012, 0.002 }, true },
				{
					{ V(-0.17, 1.84, 0), V(-0.21, 1.66, 0), V(-0.27, 1.42, 0) },
					{ 0.013, 0.012, 0.002 },
					true,
				},
				{ { V(0.03, 1.84, 0), V(0.025, 1.74, 0), V(0.035, 1.62, 0) }, { 0.011, 0.008, 0.002 }, true },
				{ { V(-0.42, 1.82, 0), V(-0.47, 1.7, 0), V(-0.5, 1.58, 0) }, { 0.01, 0.008, 0.002 }, true },
				{ { V(0.43, 1.82, 0), V(0.47, 1.7, 0), V(0.5, 1.55, 0) }, { 0.01, 0.008, 0.002 }, true },
			})
			Cut.split(
				cloth,
				outer(function(x, y, z)
					return if z < 0.05 then -0.3 else folds(x, y, 0)
				end),
				w.ink
			)
		end
		w:Put(cloth, {
			name = "jacket",
			bind = hang,
			far = true,
			line = INK,
			thin = if few then false else 0.8,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if Skirt.inside(x, z, a, k) then
						return -1
					end
					local s = math.atan2(x, -z)
					return max(
						y - 1.79 + 0.02 * math.sin(s * 8),
						-x - 0.4 - 0.12 * (1.8 - y),
						0.055 - low(x, y, z) - 0.03,
						-- The hollows of its folds.
						0.12 * (-math.cos(s * 5) - 0.9)
					)
				end,
			},
		})

		-- ── The zip down the edge at her left ──
		if not few then
			local line = {}
			for i, row in Court.ROWS do
				local a = math.rad(360 - FROM)
				local wave = 1 + 0.02 * ((i - 1) / 5) ^ 1.3 * math.cos(a * 5)
				line[i] =
					V(row[2] * math.sin(a) * wave, row[1] + dip(360 - FROM, i), -row[3] * math.cos(a) * wave)
			end
			local out = V(-0.62, 0, -0.78).Unit
			for i, p in line do
				line[i] = p + out * 0.004
			end
			local long = 0
			for i = 2, #line do
				long += (line[i] - line[i - 1]).Magnitude
			end
			local zip = Sweep.make({
				path = line,
				wide = 0.042,
				deep = 0.034,
				out = out,
				square = 3,
				sides = 6,
				rings = 7,
				ends = { 0, 0 },
				colour = white,
				place = true,
			})
			Cut.split(zip, function(_, _, _, _, _, _, p, q)
				local s = p * long / 0.044
				return min(0.0065 - abs(s - math.floor(s) - 0.5) * 0.044, 0.026 - abs(q) * 0.042)
			end, mix(c.metal, w.ink, 0.4))
			w:Put(zip, { name = "zip", bind = hang, line = 0.026, thin = false, tones = false })
		end

		-- ── The band: what is left of its shoulders, rolled up and tied ──
		local BAND = if few
			then {
				{ 1.85, 0.575, 0.485, 0.515 },
				{ 1.93, 0.625, 0.54, 0.57 },
				{ 2.02, 0.545, 0.46, 0.485 },
			}
			else {
				{ 1.835, 0.56, 0.475, 0.505 },
				{ 1.865, 0.604, 0.52, 0.55 },
				{ 1.925, 0.622, 0.54, 0.572 },
				{ 1.98, 0.603, 0.518, 0.548 },
				{ 2.015, 0.555, 0.468, 0.497 },
			}
		local band = Loft.make(BAND, {
			sides = if few then 14 else 25,
			bottom = false,
			top = false,
			crisp = 100,
			colour = orange,
			lift = function(degrees, i)
				-- Slim at the knot, thick behind.
				local a = math.rad(degrees)
				return (BAND[i][1] - 1.925) * (-0.12 * math.cos(a)) + 0.012 * math.sin(a * 2 + 1)
			end,
		})
		local function twist(x: number, y: number, z: number): number
			-- Creases that run round it aslant: rolled cloth.
			local a = math.atan2(x - KNOT.X, -z)
			local near = math.clamp(abs(a) / 1.1, 0, 1)
			local best = -0.3
			for _, one in { { 1.955, 0.4 }, { 1.905, 2.1 } } do
				local up = 1.925 + (one[1] - 1.925 + 0.02 * math.sin(a * 3 + one[2])) * near
				local thick = 0.0105 * math.clamp((math.sin(a * 2 + one[2] * 1.7) + 0.7) / 0.5, 0, 1)
				best = max(best, thick - abs(y - up) - (if thick <= 0 then 0.02 else 0))
			end
			return best
		end
		if not few then
			Cut.split(band, twist, w.ink)
		end
		w:Put(band, {
			name = "band",
			bind = hang,
			far = true,
			line = if few then 0.02 else INK,
			thin = if few then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return max(
						1.88 + 0.012 * math.sin(math.atan2(x, -z) * 3) - y,
						twist(x, y + 0.016, z) + 0.01,
						0.17 - (V(x, y + 0.03, z) - KNOT).Magnitude
					)
				end,
			},
		})

		-- ── The two short ends ──
		local function stiff(_: number, _: number, _: number, out: { number }): number
			return hang(KNOT.X, KNOT.Y, KNOT.Z, out)
		end
		if not few then
			for n, path in
				{
					{ V(0.09, 1.9, -0.6), V(0.17, 1.8, -0.69), V(0.215, 1.66, -0.7) },
					{ V(0.0, 1.9, -0.6), V(-0.08, 1.77, -0.7), V(-0.1, 1.6, -0.71) },
				}
			do
				local chain = w:Chain({
					name = "end",
					kind = "cloth",
					above = "root",
					points = path,
					stiff = 0.35,
					damp = 0.4,
					heavy = 0.8,
					wind = 0.8 + 0.3 * n,
				})
				local pull = w.Bind.chain(chain, 0.02)
				local pairs_ = {}
				local ride = Court.ride(w, KNOT, function(x, y, z)
					-- The stronger of its two bones: the ends are short.
					pull(x, y, z, pairs_)
					return if (pairs_[4] or 0) > pairs_[2] then pairs_[3] else pairs_[1]
				end)
				local tube, soft = Sweep.make({
					path = path,
					wide = { 0.055, 0.085, 0.095, 0.085 },
					deep = { 0.045, 0.06, 0.065, 0.06 },
					out = V(0, 0.3, -1).Unit,
					sides = 8,
					rings = 5,
					ends = { 0, 0 },
					colour = orange,
				})
				local last = soft[#soft] - soft[#soft - 3]
				local place = Court.place(soft[#soft] - last.Unit * 0.015, last, V(0, 0, -1))
				w:Put(tube, {
					name = "end",
					bind = ride,
					home = "waist",
					line = 0.03,
					thin = false,
					tones = {
						tint = Lay.tone,
						drawn = function(x: number, y: number): number
							local t = math.clamp((1.9 - y) / 0.27, 0, 1)
							local middle = path[1].X + (path[3].X - path[1].X) * t ^ 0.7
							return max(middle - 0.045 - x, 0.05 - (path[1].Y - y) * 0.9)
						end,
					},
				})
				w:Put(
					Puff.at(
						Court.cuff(w, {
							wide = 0.092,
							deep = 0.066,
							long = 0.1,
							ribs = 11,
							small = true,
							colour = white,
							rib = mix(Lay.tone(white), w.ink, 0.3),
							inside = deep,
						}),
						place
					),
					{ name = "cuff", bind = ride, home = "waist", line = 0.028, thin = false, tones = false }
				)
			end
		end

		if few then
			for _, path in
				{
					{ V(0.09, 1.92, -0.6), V(0.215, 1.62, -0.68) },
					{ V(0.0, 1.92, -0.6), V(-0.1, 1.56, -0.68) },
				}
			do
				local tube = Sweep.make({
					path = path,
					wide = { 0.07, 0.1 },
					deep = { 0.05, 0.06 },
					out = V(0, 0.3, -1).Unit,
					sides = 5,
					rings = 3,
					ends = { 0, 1 },
					colour = orange,
				})
				local low = path[2].Y
				Cut.split(tube, function(_, y)
					return low + 0.1 - y
				end, white)
				w:Put(
					tube,
					{ name = "end", bind = stiff, far = true, line = 0.02, thin = false, tones = false }
				)
			end
		end

		-- ── The knot ──
		local knot = if few
			then Puff.at(
				Loft.make({
					{ -0.1, 0.06, 0.05 },
					{ -0.045, 0.125, 0.1 },
					{ 0.055, 0.13, 0.1 },
					{ 0.12, 0.06, 0.05 },
				}, {
					sides = 7,
					colour = orange,
				}),
				CFrame.new(KNOT.X + 0.02, KNOT.Y, KNOT.Z - 0.02)
			)
			else w.Skin.over(
				Field.join(
					0.035,
					Field.egg(KNOT.X, KNOT.Y, KNOT.Z, 0.12, 0.115, 0.095),
					Field.egg(KNOT.X + 0.06, KNOT.Y + 0.035, KNOT.Z - 0.02, 0.085, 0.1, 0.085)
				),
				{ KNOT.X - 0.2, KNOT.Y - 0.2, KNOT.Z - 0.2, KNOT.X + 0.24, KNOT.Y + 0.22, KNOT.Z + 0.18 },
				0.09,
				{ colour = orange }
			)
		if not few then
			local crease = Cut.strokes({
				{ { V(0.055, 2.01, 0), V(0.03, 1.94, 0), V(0.045, 1.84, 0) }, { 0.004, 0.012, 0.004 }, true },
				{ { V(0.14, 2.0, 0), V(0.115, 1.95, 0), V(0.12, 1.9, 0) }, { 0.003, 0.01, 0.002 }, true },
				{
					{ V(-0.02, 1.96, 0), V(-0.03, 1.91, 0), V(-0.02, 1.87, 0) },
					{ 0.002, 0.009, 0.002 },
					true,
				},
			})
			Cut.split(knot, function(x, y, z)
				return if z > KNOT.Z then -0.2 else crease(x, y, 0)
			end, w.ink)
		end
		w:Put(knot, {
			name = "knot",
			bind = stiff,
			far = true,
			line = if few then 0.02 else 0.032,
			thin = if few then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(KNOT.Y - 0.055 - y + 0.25 * (x - KNOT.X), KNOT.X - 0.07 - x)
				end,
			},
		})
		w:Cover(Field.column({ { 1.87, 0.6, 0.5, 0.52 }, { 2.0, 0.55, 0.46, 0.48 } }, 0.02))
	end,
}
