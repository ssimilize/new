--!native
--[[
	Wallpaper: old wallpaper as cloth, and the colours of whoever wanders through its rooms (set yellowrooms).

		Wallpaper.tints(w) -> { cloth, stripe, petal, heart, leaf, leather, strap, brass, gold, knit }     all from w.colours
		Wallpaper.stripes(w, shape, many, wide, x, z, only?)     thin upright stripes, so many around the axis x, z; they follow the
		                                                         form and stand closer where it is narrow
		Wallpaper.flower(w, shape, flat, size?)     one faded flower on a stem with two leaves, painted without ink:
		                                            flat(x, y, z) -> u, v, studs from its heart, or nil where it is not
		Wallpaper.stud(w, list, options)            large brass buttons (Stud) with their light, one shape: list of { at, out, r, high };
		                                            options: bind, line, disc = height of a disc of ink under each, on cloth that moves
]]
local Seat = require(game:GetService("ReplicatedStorage").Packages.Wear).Seat
local Lay = require(script.Parent.Lay)
local Stud = require(script.Parent.Stud)

local Wallpaper = {}

local abs, max, min, sqrt, atan2 = math.abs, math.max, math.min, math.sqrt, math.atan2

function Wallpaper.tints(w: any): any
	local c, mix = w.colours, w.Colour.mix
	local cloth = c.main
	local bright = w.Colour.bright(cloth)
	-- On black paper the print is light, on white and yellow paper dark.
	local dark = bright < 0.35
	local stripe = if dark then mix(cloth, c.accent, 0.38) else mix(cloth, mix(c.metal, 0x8A5A14, 0.5), 0.52)
	-- Paper and print in the colours of skin, not a strong yellow: then the print is ink, so that nobody takes her coat for skin
	-- from behind (Wear.Seat).
	local r, g, b = w.Colour.split(cloth)
	if Seat.near(stripe) and max(r, g, b) - min(r, g, b) < 134 then
		stripe = w.ink
	end
	return {
		cloth = cloth,
		stripe = stripe,
		petal = mix(mix(c.accent, 0xA8484E, 0.42), cloth, 0.12),
		heart = mix(c.metal, c.glow, 0.45),
		leaf = mix(mix(c.metal, 0x3F6A45, 0.72), cloth, 0.12),
		leather = mix(mix(c.metal, w.ink, 0.6), 0x5C3B34, 0.8),
		strap = mix(mix(c.metal, w.ink, 0.6), 0x6E493F, 0.8),
		brass = mix(c.metal, 0xCFA95A, 0.4),
		gold = mix(c.metal, 0xFFB400, 0.72),
		knit = mix(mix(c.metal, w.ink, 0.7), 0x36513A, 0.82),
	}
end

function Wallpaper.stripes(w: any, shape: any, many: number, wide: number, x0: number, z0: number, only: any?)
	if w.far then
		many, wide = many / 2, wide * 1.7
	end
	local tint = Wallpaper.tints(w).stripe
	w.Cut.split(shape, function(x: number, y: number, z: number): number
		local a, b = x - x0, z - z0
		local u = atan2(a, -b) / (2 * math.pi) * many
		local far = abs(u - math.floor(u) - 0.5) / many * 2 * math.pi * sqrt(a * a + b * b)
		return min(wide / 2 - far, if only then only(x, y, z) else 1)
	end, tint)
end

function Wallpaper.flower(w: any, shape: any, flat: any, size: number?)
	local k = size or 1
	local t = Wallpaper.tints(w)
	local function at(rule: any): any
		return function(x: number, y: number, z: number): number
			local u, v = flat(x, y, z)
			if not u or abs(u) > 0.3 * k or v > 0.3 * k or v < -0.45 * k then
				return -0.3
			end
			return rule(u / k, v / k) * k
		end
	end
	local function egg(u: number, v: number, turn: number, a: number, b: number): number
		local c, s = math.cos(turn), math.sin(turn)
		local p, q = u * c + v * s, v * c - u * s
		return (1 - sqrt((p / a) ^ 2 + (q / b) ^ 2)) * min(a, b)
	end
	if not w.far then
		w.Cut.split(
			shape,
			at(function(u, v)
				return min(0.0085 - abs(u + 0.02 * v), -0.05 - v, v + 0.33)
			end),
			t.leaf
		)
		w.Cut.split(
			shape,
			at(function(u, v)
				return egg(abs(u) - 0.066, v + 0.2, 0.6, 0.066, 0.034)
			end),
			t.leaf
		)
	end
	w.Cut.split(
		shape,
		at(function(u, v)
			local best = 0.045 - sqrt(u * u + v * v)
			for i = 0, 4 do
				local a = i / 5 * 2 * math.pi
				best = max(best, 0.054 - sqrt((u - 0.074 * math.sin(a)) ^ 2 + (v - 0.074 * math.cos(a)) ^ 2))
			end
			return best
		end),
		t.petal
	)
	w.Cut.split(
		shape,
		at(function(u, v)
			return 0.033 - sqrt(u * u + v * v)
		end),
		t.heart
	)
end

function Wallpaper.stud(w: any, list: { any }, options: any)
	local brass = Wallpaper.tints(w).brass
	local pale = w.Colour.mix(brass, 0xFFFBE0, 0.78)
	local shape = Stud.make(w, list, { colour = brass, sides = if w.far then 6 else 12 })
	-- One round light at the upper left of each, as the sheet paints them (left as one sees it from the front).
	local function off(x: number, y: number, dx: number, dy: number): (number, number)
		local best, r = 9, 0.1
		for _, one in list do
			local far = sqrt((x - one.at.X - dx) ^ 2 + (y - one.at.Y - dy) ^ 2)
			if far < best then
				best, r = far, one.r
			end
		end
		return best, r
	end
	if not w.far then
		w.Cut.split(shape, function(x, y)
			local far, r = off(x, y, 0.022, 0.032)
			return r * 0.34 - far
		end, pale)
	end
	local put = table.clone(options)
	local bind = options.bind
	if type(bind) == "function" then
		-- A button is hard: all of it goes with the place where it is sewn on.
		put.bind = function(x: number, y: number, _: number, out: { number }): number
			local near, best = list[1], 9
			for _, one in list do
				local far = (x - one.at.X) ^ 2 + (y - one.at.Y) ^ 2
				if far < best then
					near, best = one, far
				end
			end
			return bind(near.at.X, near.at.Y, near.at.Z, out)
		end
	end
	put.disc = nil
	put.name, put.line, put.far, put.thin = "button", options.line or 0.034, true, false
	put.tones = {
		tint = Lay.tone,
		drawn = function(x: number, y: number): number
			local far, r = off(x, y, 0.02, 0.034)
			return far - r * 0.86
		end,
	}
	w:Put(shape, put)
	-- On cloth that moves its ink is a disc of its own: painted on the cloth, it was drawn out to a long blot when she ran.
	if options.disc and not w.far then
		local discs = w.Shape.new()
		for _, one in list do
			local up = one.out.Unit
			local across = (Vector3.yAxis):Cross(up).Unit
			local r = one.r + 0.027
			discs:Add(
				w.Loft.make(
					{ { -0.02, r }, { options.disc, r * 0.98 } },
					{ sides = 12, bottom = false, crisp = 100, colour = w.ink }
				),
				CFrame.fromMatrix(one.at, across, up, across:Cross(up))
			)
		end
		w:Put(
			discs,
			{ name = "disc", bind = put.bind, line = false, tones = false, far = false, thin = false }
		)
	end
end

return Wallpaper
