--!native
--[[
	High Tide: wide trousers, night on her right leg and day on her left one, the other way round than the coat. The moon pulls at the
	water: from the hem it rises around her shins in teeth, blue with a white edge. Page: design/hero/lands/moon.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Lunar = require(Build.Lunar)
local abs, max, sin, min, floor, sqrt = math.abs, math.max, math.sin, math.min, math.floor, math.sqrt

return {
	id = "hightide",
	slot = "bottom",
	name = "High Tide",
	set = "fallsup",
	tier = 4,
	channels = { "second", "main", "metal", "accent" },
	make = function(w)
		local Field, mix, far = w.Field, w.Colour.mix, w.far
		local c = w.colours
		local k = Lunar.colours(w)
		local function swap(x: number, y: number, z: number): number
			return -x - 0.05 * sin(y * 6 + (if z > 0 then 1.5 else 0))
		end
		-- (On the day side one sees that they are trousers: a seam along the leg, and below the belt a line of shade.)
		local function seams(x: number, y: number, z: number): number?
			if y > 1.93 then
				return if y < 1.95 then w.ink else k.crust
			end
			if z < 0 then
				return nil
			elseif abs(x) < 0.013 then
				return w.ink
			end
			-- Two back pockets, each with a flap like a half moon.
			local u, v = abs(abs(x) - 0.255), y - 1.68
			local d = max(u - 0.115, abs(v) - 0.12)
			if d < 0 and d > -0.02 then
				return w.ink
			end
			local flap = sqrt(u * u + (v - 0.12) ^ 2 * 1.6) - 0.115
			return if d < 0 and abs(flap) < 0.011 then w.ink elseif d < 0 and flap < 0 then k.crust else nil
		end

		-- ── Hips ──
		local hips = Field.column({
			{ 1.36, 0.4, 0.37, 0.38 },
			{ 1.6, 0.53, 0.42, 0.45 },
			{ 1.8, 0.53, 0.4, 0.44 },
			{ 2.0, 0.465, 0.375, 0.385 },
			{ 2.06, 0.44, 0.355, 0.36 },
		}, 0.08)
		local thigh = Field.pair(Field.column({
			{ 1.2, 0.33, 0.35, 0.35, 0.345 },
			{ 1.6, 0.3, 0.33, 0.34, 0.31 },
			{ 1.8, 0.2, 0.26, 0.26, 0.31 },
		}, 0.05))
		local body = w.Skin.over(
			Field.join(0.07, hips, thigh),
			{ -0.8, 1.3, -0.55, 0.8, 2.1, 0.55 },
			if far then 0.25 else 0.17,
			{ colour = k.night }
		)
		Lunar.on(w, body, { side = swap, size = 0.42, seed = 21, first = seams })
		w:Put(body, { name = "hips", bind = "skin", line = 0.034, tones = false, far = true })
		w:Cover(Field.grow(Field.join(0.07, hips, thigh), 0.07))
		w:Cover(
			Field.pair(
				Field.column({ { 0.98, 0.42, 0.42, 0.42, 0.32 }, { 1.5, 0.42, 0.42, 0.42, 0.32 } }, 0.02)
			)
		)

		-- ── The legs: widest above the knee, for the cloth would like to go up ──
		local LEG = {
			{ 0.44, 0.19, 0.2, 0.21, 0.305 },
			{ 0.47, 0.235, 0.24, 0.25, 0.305 },
			{ 0.62, 0.275, 0.285, 0.3, 0.315 },
			{ 0.85, 0.33, 0.345, 0.36, 0.345 },
			{ 1.08, 0.36, 0.38, 0.39, 0.372 },
			{ 1.28, 0.35, 0.37, 0.38, 0.362 },
			{ 1.45, 0.32, 0.345, 0.35, 0.335 },
		}
		-- The water: an outer wall in teeth, a second one inside of it that is a step ahead.
		local water, foam = mix(c.metal, c.second, 0.16), mix(c.main, 0xFFFFFF, 0.6)
		local under = mix(c.metal, c.main, 0.42)
		for side = 1, -1, -2 do
			local rows = {}
			for i, row in LEG do
				rows[i] = { row[1], row[2], row[3], row[4], row[5] * side }
			end
			local bind = w.Bind.limb("leg", side)
			local leg = w.Loft.make(rows, {
				sides = if far then 8 else 18,
				crisp = 180,
				colour = if side > 0 then k.night else k.day,
				bottom = true,
				top = false,
			})
			do
				Lunar.on(w, leg, {
					side = -side,
					size = 0.4,
					seed = 25 + side,
					first = function(x, y, z)
						-- Down the back of it a dark band, and on it the moon of a whole month, one below the other.
						local u = math.atan2((x - 0.35 * side) * side, z) * 0.34
						if abs(u) > 0.075 then
							return nil
						elseif far then
							return w.ink
						end
						local n = floor((y - 0.62) / 0.135)
						local v = y - 0.62 - (n + 0.5) * 0.135
						if u * u + v * v < 0.0024 and n >= 0 then
							local phase = (n - 3) / 3
							return if (u * side - phase * 0.075) ^ 2 + v * v < 0.0024 then k.gold else w.ink
						end
						return w.ink
					end,
				})
			end
			w:Put(leg, { name = "leg", bind = bind, line = 0.034, tones = false, thin = false, far = true })
			for ring, one in
				if far
					then { { 0.055, 0.3, 0, water } }
					else { { 0.07, 0.26, 0, water }, { 0.035, 0.4, 0.5, under } }
			do
				local out, high, turn, colour = one[1], one[2], one[3], one[4]
				local teeth = 7
				local tide = w.Loft.make({
					{ 0.4, 0.17, 0.18, 0.19, 0.305 * side },
					{ 0.41, 0.24 + out, 0.25 + out, 0.26 + out, 0.305 * side },
					{ 0.5, 0.25 + out, 0.26 + out, 0.27 + out, 0.308 * side },
					{ 0.56, 0.262 + out, 0.272 + out, 0.285 + out, 0.312 * side },
				}, {
					sides = if far then 7 else teeth * 4,
					crisp = 180,
					colour = colour,
					bottom = true,
					top = false,
					lift = function(degrees, row)
						if row < 4 then
							return 0
						end
						-- Teeth as of a wave: steep before, round behind, each of its own height.
						local n = degrees / 360 * teeth + turn
						local p = n - floor(n)
						local own = 0.72 + 0.4 * sin(floor(n) % teeth * 2.4 + ring + side)
						return high
							* own
							* (if p < 0.68 then (p / 0.68) ^ 1.7 else max(1 - (p - 0.68) / 0.32, 0) ^ 0.8)
					end,
				})
				if not far then
					w.Cut.split(tide, function(x, y, z)
						local n = math.deg(math.atan2(x - 0.305 * side, -z)) % 360 / 360 * teeth + turn
						local p = n - floor(n)
						local own = 0.72 + 0.4 * sin(floor(n) % teeth * 2.4 + ring + side)
						local edge = 0.56
							+ high
								* own
								* (if p < 0.68 then (p / 0.68) ^ 1.7 else max(1 - (p - 0.68) / 0.32, 0) ^ 0.8)
						return min(y - edge + 0.036, 0.03)
					end, foam)
					if ring == 1 then
						w.Cut.split(tide, function(x, y, z)
							local a = math.atan2(x - 0.305 * side, -z)
							return 0.013 - abs(y - 0.485 - 0.02 * sin(a * 7 + 1))
						end, foam)
					end
				end
				w:Put(tide, {
					name = "tide",
					bind = bind,
					line = if ring == 1 then 0.026 else 0.02,
					tones = false,
					thin = false,
					finish = "satin",
					far = true,
				})
			end
		end
		w:Cover(Field.pair(Field.column({
			{ 0.4, 0.2, 0.21, 0.22, 0.305 },
			{ 0.85, 0.33, 0.34, 0.35, 0.345 },
			{ 1.4, 0.34, 0.36, 0.37, 0.35 },
		}, 0.02)))
	end,
}
