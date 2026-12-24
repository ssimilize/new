--!native
--[[
	Court Squeaks: chunky white court shoes with a sky blue toe and heel, a tongue that stands up and laces somebody tied in a hurry,
	over high white socks with two tangerine rings. Below the sole waves, and a small star where she takes off.
	Measures: design/hero/anime/setpoint.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Court = require(Build.Court)
local Foot = require(Build.Foot)
local Lay = require(Build.Lay)
local V = Vector3.new

local INK = 0.035
local X, S = 0.36, 0.318
local abs, max, min, sqrt = math.abs, math.max, math.min, math.sqrt

return {
	id = "courtsqueaks",
	slot = "shoes",
	name = "Court Squeaks",
	set = "setpoint",
	tier = 2,
	channels = { "second", "main", "accent" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local c, few = w.colours, w.far
		local white, sky, orange = c.second, c.main, c.accent
		local pale = mix(white, c.main, 0.08)
		local hip = w.Figure.bind("righthip"):Inverse()
		local bind = Foot.bind(w)
		local function put(shape: any, name: string, more: any)
			local o = { name = name, on = "leg", at = hip, bind = bind, far = true, line = INK }
			for key, value in more do
				o[key] = value
			end
			w:Put(shape, o)
		end

		-- ── The sock ──
		local sock = Loft.make(
			if few
				then {
					{ 0.32, 0.215, 0.23, 0.225, S },
					{ 0.62, 0.228, 0.238, 0.238, S },
					{ 0.655, 0.2, 0.21, 0.21, S },
				}
				else {
					{ 0.32, 0.216, 0.235, 0.228, S },
					{ 0.42, 0.212, 0.222, 0.222, S },
					{ 0.55, 0.226, 0.236, 0.238, S - 0.01 },
					{ 0.585, 0.24, 0.25, 0.252, S - 0.01 },
					{ 0.632, 0.242, 0.252, 0.254, S - 0.01 },
					{ 0.645, 0.228, 0.238, 0.24, S - 0.01 },
					{ 0.625, 0.195, 0.205, 0.207, S - 0.01 },
				},
			{ sides = if few then 8 else 16, bottom = false, top = false, crisp = 80, colour = white }
		)
		for i = 0, 1 do
			local y = 0.54 - 0.085 * i
			Lay.on(w, sock, function(_, v)
				return 0.024 - abs(v - y)
			end, orange, 0.018)
		end
		if not few then
			-- The knitted rim.
			Cut.split(sock, function(x, y, z)
				local t = math.atan2(z, x - S) / (2 * math.pi) * 20
				return min(0.006 - abs(t - math.floor(t) - 0.5) * 0.078, y - 0.59, 0.638 - y)
			end, mix(Lay.tone(white), w.ink, 0.3))
			Cut.split(sock, function(_, y)
				return 0.007 - abs(y - 0.585)
			end, w.ink)
		end
		put(sock, "sock", {
			thin = if few then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return max(
						S - 0.12 - abs(x),
						min(0.02 - abs(y - 0.47 - 0.25 * (abs(x) - S) + 0.1 * z), z - 0.05)
					)
				end,
			},
		})

		-- ── The shoe ──
		local SHOE = if few
			then {
				{ 0.012, 0.235, 0.575, 0.35, X, 0, 2.4 },
				{ 0.13, 0.285, 0.64, 0.4, X, 0, 2.4 },
				{ 0.29, 0.27, 0.6, 0.37, X, 0, 2.2 },
				{ 0.44, 0.235, 0.33, 0.32, X - 0.02, 0, 2 },
			}
			else {
				{ 0.012, 0.24, 0.58, 0.355, X, 0, 2.4 },
				{ 0.04, 0.278, 0.632, 0.395, X, 0, 2.4 },
				{ 0.12, 0.288, 0.645, 0.405, X, 0, 2.4 },
				{ 0.142, 0.27, 0.622, 0.383, X, 0, 2.4 },
				{ 0.16, 0.272, 0.625, 0.38, X, 0, 2.35 },
				{ 0.25, 0.275, 0.622, 0.375, X, 0, 2.25 },
				{ 0.33, 0.268, 0.57, 0.365, X, 0, 2.15 },
				{ 0.39, 0.256, 0.48, 0.352, X - 0.006, 0, 2.05 },
				{ 0.435, 0.246, 0.37, 0.338, X - 0.014, 0, 2 },
				{ 0.465, 0.24, 0.29, 0.33, X - 0.022, 0, 2 },
				{ 0.468, 0.21, 0.25, 0.3, X - 0.022, 0, 2 },
			}
		local shoe = Loft.make(SHOE, {
			sides = if few then 9 else 19,
			crisp = 100,
			colour = if few then white else { pale, pale, pale, w.ink, white },
		})
		local function above(rule: any): any
			return function(x: number, y: number, z: number): number
				return min(rule(x, y, z), y - 0.155)
			end
		end
		-- Toe cap and heel; the panel of the laces reaches from one to the shaft.
		Lay.on(
			w,
			shoe,
			above(function(x, y, z)
				return -z - 0.37 - 0.5 * (x - X) ^ 2 - 0.12 * (y - 0.15)
			end),
			sky,
			0.024
		)
		Lay.on(
			w,
			shoe,
			above(function(x, y, z)
				return z - 0.17 + 0.35 * (y - 0.15) - 0.3 * abs(x - X)
			end),
			sky,
			0.024
		)
		if not few then
			local function laces(x: number, y: number, z: number): number
				return if z > 0.05 or y < 0.24
					then -0.3
					else min(0.125 - abs(x - X) + 0.1 * (z + 0.3), -0.2 - z + 0.6 * (y - 0.4), z + 0.475)
			end
			Lay.on(w, shoe, laces, sky, 0.022)
			for i = 0, 2 do
				local z0 = -0.425 + 0.078 * i
				Lay.on(w, shoe, function(x, y, z)
					return if y < 0.24 or z > 0
						then -0.3
						else min(0.019 - abs(z - z0 - 0.09 * abs(x - X)), 0.145 - abs(x - X))
				end, white, 0.014)
			end
			-- A wedge in the sole that grows towards the heel.
			Lay.on(w, shoe, function(_, y, z)
				return min(y - 0.036, 0.04 + 0.075 * (z + 0.35) / 0.55 - y, 0.12 - y)
			end, orange, 0.014)
			-- Below it: waves, and a small star.
			Cut.split(shoe, function(x, y, z)
				if y > 0.022 then
					return -0.1
				end
				local u = (z + 0.028 * math.sin((x - X) * 24)) / 0.105
				return min(
					0.013 - abs(u - math.floor(u) - 0.5) * 0.1,
					0.185 - abs(x - X) * 1.05,
					-abs(z + 0.11) + 0.42
				)
			end, sky)
			local star = Court.star(0.125)
			Cut.split(shoe, function(x, y, z)
				return if y > 0.022 then -0.1 else 0.165 - sqrt((x - X) ^ 2 + (z + 0.27) ^ 2)
			end, pale)
			Lay.on(w, shoe, function(x, y, z)
				return if y > 0.022 then -0.1 else star(x - X, -z - 0.27)
			end, orange, 0.018)
		else
			Cut.split(shoe, function(x, y, z)
				return if y > 0.02 then -0.1 else 0.13 - sqrt((x - X) ^ 2 + (z + 0.2) ^ 2)
			end, orange)
		end
		put(shoe, "shoe", {
			thin = if few then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					if y < 0.022 then
						return -0.2
					elseif y < 0.142 then
						return max(0.045 - y, X - 0.2 - abs(x))
					end
					return max(
						X - 0.13 - abs(x) - 0.2 * (y - 0.2),
						0.185 + 0.04 * z * z - y,
						if z > -0.3 then y - 0.44 else -0.1
					)
				end,
			},
		})

		-- ── The tongue, and the bow of the lace ──
		if not few then
			local tongue = w.Lock.make({
				path = { V(X - 0.012, 0.37, -0.4), V(X - 0.016, 0.47, -0.335), V(X - 0.018, 0.58, -0.325) },
				wide = { 0.2, 0.22, 0.235, 0.22 },
				thick = 0.2,
				out = V(0, 0.4, -1).Unit,
				rings = 6,
				round = 0.4,
				flat = true,
				across = { -1, -0.5, 0, 0.5, 1 },
				colour = sky,
			})
			Cut.split(tongue, function(x, y)
				return 0.028 - sqrt((x - X + 0.017) ^ 2 + (y - 0.535) ^ 2)
			end, white)
			put(tongue, "tongue", {
				line = 0.028,
				thin = false,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number): number
						return max(X - 0.075 - abs(x), 0.43 - y)
					end,
				},
			})
		end
		w:Cover(Field.pair(Field.column({
			{ 0, 0.3, 0.66, 0.42, X },
			{ 0.4, 0.31, 0.5, 0.39, 0.33 },
			{ 0.61, 0.3, 0.31, 0.31, 0.3 },
		}, 0.02)))
	end,
}
