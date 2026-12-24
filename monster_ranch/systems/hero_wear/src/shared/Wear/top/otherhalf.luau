--!native
--[[
	The Other Half: a coat that is moon at her right and night at her left. Three gold buttons: waxing, half, full. Its hem and its cuffs
	have been turned up like bowls, as if they had fallen upwards, broken golden at the edge, and crumbs of them float above.
	Page: design/hero/lands/moon.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Lunar = require(Build.Lunar)
local Skirt = require(Build.Skirt)
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)
local Torso = require(Build.Torso)
local V = Vector3.new
local rad, sin, cos, abs, max, sqrt, clamp =
	math.rad, math.sin, math.cos, math.abs, math.max, math.sqrt, math.clamp

return {
	id = "otherhalf",
	slot = "top",
	name = "The Other Half",
	set = "fallsup",
	tier = 5,
	channels = { "main", "second", "accent", "glow" },
	make = function(w)
		local c, mix, far, Move = w.colours, w.Colour.mix, w.far, w.Move
		local k = Lunar.colours(w)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = {
				name = name,
				bind = bind,
				line = 0.032,
				thin = false,
				far = true,
				finish = "matt",
				tones = false,
			}
			for key, v in more or {} do
				(own :: any)[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The trunk ──
		local BODY = {
			{ 1.9, 0.49, 0.42, 0.42 },
			{ 2.1, 0.5, 0.44, 0.43 },
			{ 2.46, 0.565, 0.5, 0.48 },
			{ 2.8, 0.53, 0.45, 0.45 },
			{ 2.97, 0.42, 0.37, 0.38 },
			{ 3.04, 0.33, 0.3, 0.32 },
		}
		local trunk = w.Loft.make(BODY, {
			sides = if far then 10 else 24,
			crisp = 180,
			colour = function(_, degrees)
				return if degrees % 360 < 180 then k.day else k.night
			end,
			bottom = false,
			top = false,
		})
		if not far then
			Lunar.on(w, trunk, {
				size = 0.42,
				seed = 3,
				first = function(x, _, z)
					-- The edge that is buttoned over, down the front.
					return if z < 0 and abs(x - 0.115) < 0.011 then w.ink else nil
				end,
			})
		end
		put(trunk, "trunk", Torso.bind(w))
		w:Cover(function(x, y, z)
			return max(w.Field.column(BODY, 0.02)(x, y, z) - 0.03, y - 3.04, 1.9 - y)
		end)

		-- ── The collar: a crescent that lies around her neck, its two horns stand up beside her chin ──
		local collar = w.Loft.make({
			{ 2.93, 0.4, 0.36, 0.36 },
			{ 2.96, 0.53, 0.47, 0.47 },
			{ 3.05, 0.61, 0.54, 0.52 },
			{ 3.09, 0.63, 0.56, 0.53 },
			{ 3.07, 0.56, 0.49, 0.47 },
			{ 3.0, 0.44, 0.39, 0.39 },
		}, {
			sides = if far then 8 else 22,
			crisp = 60,
			from = 24,
			to = 336,
			bottom = false,
			top = false,
			lift = function(degrees, row)
				-- Low behind, high at its ends.
				local a = abs((degrees % 360) - 180) / 156
				return (if row >= 3 and row <= 5 then 1 elseif row == 2 or row == 6 then 0.35 else 0)
					* 0.25
					* a ^ 2.4
			end,
			colour = function(row, degrees)
				return if row == 3 or row == 4 then k.crust elseif degrees % 360 < 180 then k.day else k.night
			end,
		})
		if not far then
			Lunar.on(w, collar, {
				size = 0.3,
				seed = 5,
				first = function(x, y, z, _, _, _, old)
					return if old == k.crust then Lunar.crust(w, x, y, z) else nil
				end,
			})
		end
		put(collar, "collar", "waist", { line = 0.028 })

		-- ── The hem: a bowl. It fell, thought better of it, and went up again ──
		local hang = Skirt.hang(w, nil, 0.33)
		local HEM = {
			{ 1.98, 0.5, 0.44, 0.43 },
			{ 1.78, 0.62, 0.53, 0.54 },
			{ 1.6, 0.77, 0.64, 0.68 },
			{ 1.56, 0.87, 0.72, 0.78 },
			{ 1.63, 0.955, 0.79, 0.865 },
			{ 1.77, 0.985, 0.82, 0.9 },
			{ 1.8, 0.93, 0.77, 0.845 },
			{ 1.7, 0.86, 0.71, 0.775 },
			{ 1.68, 0.74, 0.61, 0.65 },
			{ 1.86, 0.54, 0.47, 0.47 },
		}
		local bowl = w.Loft.make(HEM, {
			sides = if far then 11 else 30,
			crisp = 60,
			bottom = false,
			top = false,
			lift = function(degrees, row)
				return if row == 6 or row == 7
					then 0.05 * Lunar.rough(degrees, 3) + 0.05 * -cos(rad(degrees))
					elseif row == 5 or row == 8 then 0.02 * Lunar.rough(degrees, 3)
					else 0
			end,
			colour = function(row, degrees)
				return if row == 6 then k.crust elseif degrees % 360 < 180 then k.day else k.night
			end,
		})
		if not far then
			Lunar.on(w, bowl, {
				size = 0.42,
				seed = 3,
				first = function(x, y, z, _, _, _, old)
					if old == k.crust then
						return Lunar.crust(w, x, y, z)
					end
					return nil
				end,
			})
		end
		put(bowl, "hem", hang)

		-- ── The sleeves: wide above, for even they would rather be up there; the cuffs are bowls as well ──
		local SLEEVE = {
			{ -0.97, 0.16 },
			{ -0.95, 0.205 },
			{ -0.72, 0.225 },
			{ -0.42, 0.285 },
			{ -0.14, 0.335 },
			{ 0.05, 0.305 },
			{ 0.16, 0.2 },
			{ 0.2, 0.06 },
		}
		local CUFF = {
			{ -0.9, 0.2 },
			{ -1.0, 0.235 },
			{ -1.03, 0.29 },
			{ -0.98, 0.36 },
			{ -0.85, 0.405 },
			{ -0.82, 0.375 },
			{ -0.89, 0.31 },
			{ -0.86, 0.2 },
		}
		for side = 1, -1, -2 do
			local arm = w.Figure.bind((if side > 0 then "right" else "left") .. "shoulder")
			local bind = w.Bind.limb("arm", side, 0.5)
			local plain = if side > 0 then k.day else k.night
			local function place(shape: any): any
				return w.Shape.new():Add(shape, arm)
			end
			local sleeve = place(w.Loft.make(SLEEVE, {
				sides = if far then 7 else 14,
				crisp = 180,
				colour = plain,
				bottom = false,
			}))
			local cuff = place(w.Loft.make(CUFF, {
				sides = if far then 6 else 15,
				crisp = 60,
				bottom = false,
				top = false,
				lift = function(degrees, row)
					return if row == 5 or row == 6 then 0.03 * Lunar.rough(degrees, 7 + side) else 0
				end,
				colour = function(row)
					return if row == 5 then k.crust else plain
				end,
			}))
			if not far then
				Lunar.on(w, sleeve, { side = side, size = 0.34, seed = 9 + side })
				Lunar.on(w, cuff, {
					side = side,
					size = 0.3,
					seed = 12 + side,
					first = function(x, y, z, _, _, _, old)
						return if old == k.crust then Lunar.crust(w, x, y, z) else nil
					end,
				})
			end
			put(sleeve, "sleeve", bind)
			put(cuff, "cuff", bind, { line = 0.028 })
			if not far then
				-- What came off it did not come far.
				for i, one in { { 0.33, -0.66, -0.1, 0.05 }, { 0.36, -0.52, 0.1, 0.034 } } do
					put(
						place(
							w.Shape.new():Add(
								Lunar.crumb(w, one[4], { seed = i + 4 * side, side = side }),
								CFrame.new(one[1] * side, one[2], one[3])
							)
						),
						"crumb",
						bind,
						{ line = 0.016 }
					)
				end
			end
		end
		w:Cover(
			w.Field.pair(
				w.Field.put(
					w.Field.rod({ 0, 0.02, 0 }, { 0, -0.98, 0 }, 0.27, 0.19),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── The buttons: the moon on its way ──
		for i, y in { 2.76, 2.45, 2.14 } do
			local r = 0.085
			local out = {}
			local many = if far then 5 else 12
			for n = 0, many - 1 do
				local a = 2 * math.pi * n / many
				out[n + 1] = { sin(a) * r, cos(a) * r }
			end
			local button = Small.slab(w, out, {
				thick = 0.06,
				rim = 0.2,
				side = k.gold,
				border = k.gold,
				face = k.gold,
			})
			if not far then
				w.Cut.split(button, function(x, yy, z)
					if z > 0 or i == 3 then
						return -0.1
					end
					-- What is not yet there: a dark disc that moves out of the way.
					local p = x - (if i == 1 then -0.035 else -r)
					local dark = if i == 1 then r * 0.92 - sqrt(p * p + yy * yy) else -x
					return math.min(dark, r * 0.86 - sqrt(x * x + yy * yy))
				end, mix(k.gold, c.second, 0.78))
			end
			local z = -(if y > 2.6 then 0.47 elseif y > 2.3 then 0.51 else 0.46)
			put(
				w.Shape.new():Add(button, CFrame.new(0.0, y, z)),
				"button",
				Torso.bind(w),
				{ finish = "gold", line = 0.022 }
			)
		end

		-- ── Crumbs over the hem: they stand in the air, rise a little and come back late ──
		local CRUMBS = {
			-- turn, height, how far out, how large, which bone
			{ 62, 2.06, 0.9, 0.085, 1 },
			{ 128, 2.12, 0.94, 0.066, 1 },
			{ 236, 2.08, 0.92, 0.078, 2 },
			{ 300, 2.1, 0.86, 0.06, 2 },
		}
		local chain = w:Chain({
			name = "crumbs",
			kind = "own",
			above = "hips",
			points = { V(0.6, 2.1, 0), V(-0.6, 2.1, 0), V(0, 2.6, 0) },
			from = { 0, 0, 0 },
			move = function(i, s)
				if i > 2 then
					return CFrame.identity
				end
				local own, dt = s.own, s.dt
				local side = if i == 1 then 1 else -1
				local up = Move.spring(own, "u" .. i, clamp(-s.jolt.Y * 0.004, -0.1, 0.34), 4.5, 0.2, dt)
				local back = Move.spring(own, "b" .. i, clamp(s.air.Z * 0.012, -0.1, 0.24), 5, 0.4, dt)
				return CFrame.new(0.03 * side, up + 0.05 * sin(s.time * 1.1 + i * 2) + 0.3 * s.lift, back)
					* CFrame.Angles(0.1 * sin(s.time * 0.7 + i), 0.14 * sin(s.time * 0.5 + i * 3), 0)
			end,
		})
		if not far then
			for i, one in CRUMBS do
				local a = rad(one[1])
				local x = sin(a) * one[3]
				put(
					w.Shape.new():Add(
						Lunar.crumb(w, one[4], { seed = i * 3, side = if x > 0 then 1 else -1 }),
						CFrame.new(x, one[2], -cos(a) * one[3] * 0.9) * CFrame.Angles(i, i * 2, 0)
					),
					"crumb",
					w.Hair.pin(chain, one[5]),
					{ line = 0.018 }
				)
			end
		end
	end,
}
