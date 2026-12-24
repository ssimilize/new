--!native
--[[
	Last Minute Shorts: wide sky blue shorts with a white stripe at each side, short tight black ones below them, so that she may jump
	as high as she likes, and black pads on both knees: whoever wants the last ball has to slide for it.
	Measures: design/hero/anime/setpoint.md.
]]
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034
local X, HEM = 0.345, 1.14
local abs, max, min = math.abs, math.max, math.min

return {
	id = "lastminute",
	slot = "bottom",
	name = "Last Minute Shorts",
	set = "setpoint",
	tier = 2,
	channels = { "main", "second", "metal" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local c, few = w.colours, w.far
		local sky, white = c.main, c.second

		-- ── The wide ones ──
		local hips = Field.column({
			{ 1.45, 0.48, 0.38, 0.4 },
			{ 1.8, 0.49, 0.375, 0.41 },
			{ 1.95, 0.46, 0.35, 0.385 },
			{ 2.06, 0.43, 0.33, 0.35 },
		}, 0.08)
		local leg = Field.column({
			{ 0.95, 0.325, 0.405, 0.415, X },
			{ 1.2, 0.318, 0.395, 0.405, X },
			{ 1.45, 0.29, 0.38, 0.395, X - 0.005 },
			{ 1.72, 0.23, 0.34, 0.37, X - 0.03 },
		}, 0.03)
		local half = Field.both(
			0.012,
			Field.both(0.03, Field.join(0.07, hips, leg), Field.plane(-1, 0, 0, 0.002)),
			Field.plane(0, -1, 0, -HEM - 0.035)
		)
		local cloth = w.Skin.over(
			half,
			{ -0.06, 1.02, -0.6, 0.85, 2.15, 0.6 },
			0.14,
			{ colour = sky, crisp = 60 }
		)
		local function round(x: number, z: number): number
			return math.atan2(x - X, -z)
		end
		local function stripe(x: number, _: number, z: number): number
			return if x < X then -0.3 else 0.062 - abs(z - 0.01)
		end
		-- (On the hem: not on its inner wall.)
		local function out(x: number, z: number): boolean
			return ((x - X) / 0.32) ^ 2 + (z / 0.4) ^ 2 > 0.92 or z > 0.3 or z < -0.3
		end
		local dark = mix(Lay.tone(sky), w.ink, 0.6)
		-- What is painted on them, the same for the cloth and for its hem.
		local function paint(shape: any)
			Lay.on(w, shape, function(x, y, z)
				return if out(x, z) then stripe(x, y, z) else -0.3
			end, white, 0.024)
			if not few then
				-- The slit at the outside of the hem, the seam above the hem, folds that fall from the hip.
				Cut.split(shape, function(x, y, z)
					return if x < X or not out(x, z)
						then -0.3
						else 0.036 * (1 - (y - HEM) / 0.115) - abs(z - 0.01)
				end, w.ink)
				Cut.split(shape, function(x, y, z)
					return min(0.007 - abs(y - HEM - 0.06), if x > X then abs(z - 0.01) - 0.08 else 0.1)
				end, mix(Lay.tone(sky), w.ink, 0.35))
				Cut.split(shape, function(x, y, z)
					local a = round(x, z)
					local best = -0.1
					if not out(x, z) then
						return best
					end
					for _, one in
						{
							{ -0.35, 0.16, 1.5 },
							{ 0.55, -0.14, 1.42 },
							{ 2.35, 0.16, 1.5 },
							{ -2.75, -0.12, 1.44 },
						}
					do
						local t = (one[3] - y) / (one[3] - HEM)
						if t > 0 and t < 1.2 then
							local off = math.atan2(
								math.sin(a - one[1] - one[2] * t),
								math.cos(a - one[1] - one[2] * t)
							)
							best = max(best, 0.013 * t - abs(off) * 0.38)
						end
					end
					return best
				end, w.ink)
				-- Behind: the seam below the waist, so that it reads as cloth in every colour.
				Cut.split(shape, function(_, y, z)
					return if z < 0 then -0.2 else 0.011 - abs(y - 1.68)
				end, w.ink)
			end
		end
		paint(cloth)
		-- (It is closed below, inside of the hem: dark, one looks up into it.)
		Cut.split(cloth, function(_, y)
			return HEM + 0.045 - y
		end, dark)
		w:Put(cloth, {
			name = "trousers",
			pair = true,
			bind = "half",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(X - 0.17 - x - 0.25 * max(0, y - 1.35), y - 1.75)
				end,
			},
		})
		local function round_(more: number, y: number): { number }
			return { y, 0.32 + more, 0.397 + more, 0.407 + more, X }
		end
		local hem = Loft.make(
			if few
				then { round_(-0.05, HEM + 0.03), round_(0.006, HEM), round_(0.004, HEM + 0.07) }
				else {
					round_(-0.07, HEM + 0.06),
					round_(-0.03, HEM),
					round_(0.012, HEM),
					round_(0.012, HEM + 0.05),
					round_(-0.014, HEM + 0.085),
				},
			{
				sides = if few then 9 else 17,
				bottom = false,
				top = false,
				crisp = 70,
				colour = if few then { dark, sky } else { dark, w.ink, sky, sky },
			}
		)
		paint(hem)
		w:Put(hem, {
			name = "hem",
			pair = true,
			bind = "half",
			far = true,
			line = INK,
			thin = if few then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return if out(x, z)
						then max(X - 0.17 - x, HEM + 0.022 + 0.012 * math.sin(round(x, z) * 5 + 0.8) - y)
						else -0.1
				end,
			},
		})
		w:Cover(
			Field.both(
				0,
				Field.grow(Field.join(0.1, hips, Field.pair(leg)), 0.14),
				Field.plane(0, -1, 0, -HEM - 0.05)
			)
		)

		-- ── The tight ones below, and the pads ──
		local black, done = Lay.night(w, c.metal)
		local light = mix(black, 0xFFFFFF, 0.3)
		local at = w.Figure.bind("righthip"):Inverse()
		w:Put(
			Loft.make(
				if few
					then { { 0.95, 0.24, 0.255, 0.25, 0.308 }, { 1.25, 0.265, 0.275, 0.275, 0.3 } }
					else {
						-- (They end inside of the pad: a gap at the knee itself would open and close with every step.)
						{ 0.93, 0.236, 0.25, 0.246, 0.31 },
						{ 1.04, 0.248, 0.258, 0.256, 0.306 },
						{ 1.15, 0.262, 0.27, 0.273, 0.3 },
						{ 1.32, 0.27, 0.285, 0.285, 0.3 },
					},
				{ sides = if few then 8 else 16, bottom = false, top = false, crisp = 80, colour = black }
			),
			{
				name = "tights",
				on = "leg",
				at = at,
				bind = "limb",
				far = true,
				line = 0.03,
				thin = if few then false else nil,
				tones = false,
			}
		)
		local K = 0.312
		local pad = Loft.make(
			if few
				then {
					{ 0.75, 0.235, 0.25, 0.24, K },
					{ 0.78, 0.262, 0.335, 0.265, K },
					{ 0.93, 0.262, 0.33, 0.265, K },
					{ 1.0, 0.235, 0.25, 0.24, K },
				}
				else {
					{ 0.77, 0.215, 0.225, 0.22, K },
					{ 0.748, 0.238, 0.262, 0.245, K },
					{ 0.76, 0.255, 0.305, 0.262, K },
					{ 0.8, 0.264, 0.35, 0.27, K },
					{ 0.875, 0.266, 0.366, 0.272, K },
					{ 0.94, 0.264, 0.348, 0.27, K },
					{ 0.985, 0.256, 0.3, 0.264, K },
					{ 1.0, 0.24, 0.258, 0.248, K },
				},
			{
				sides = if few then 8 else 15,
				bottom = false,
				top = false,
				crisp = 80,
				colour = black,
				square = 2.4,
			}
		)
		if not few then
			-- The cushion: its outline, and one bow across it.
			local bow = Cut.strokes({ Lay.arc(K, 0.895, 0.24, 0.045, 0.011, 0.003) })
			Cut.split(pad, function(x, y, z)
				if z > -0.08 then
					return -0.2
				end
				local u, v = abs(x - K) / 0.19, abs(y - 0.875) / 0.098
				local edge = (1 - (u ^ 3 + v ^ 3) ^ (1 / 3)) * 0.1
				return max(0.007 - abs(edge), bow(x, y, 0))
			end, light)
		end
		w:Put(pad, {
			name = "pad",
			on = "leg",
			at = at,
			bind = "limb",
			far = true,
			line = INK,
			thin = if few then false else nil,
			tones = {
				tint = function(colour: number): number
					return mix(colour, 0x08060D, 0.35)
				end,
				drawn = function(x: number, y: number): number
					return max(0.79 - y, K - 0.2 - abs(x))
				end,
			},
		})
		-- (No skin at all below the black: the net of the skin is wide and would come through at the back of the knee.)
		w:Cover(
			Field.pair(Field.column({ { 0.8, 0.3, 0.32, 0.31, 0.3 }, { 1.4, 0.31, 0.33, 0.33, 0.3 } }, 0.02))
		)
		done()
	end,
}
