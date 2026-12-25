--!native
--[[
	Keep Me Down: the weights one ties balloons to, one for each foot: something heavy, wrapped in silver foil, gathered at the ankle with
	a frill above it, a heart on the toe. The only heavy thing on her. Page: design/hero/lands/foil.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Foil = require(Build.Foil)
local Foot = require(Build.Foot)
local V = Vector3.new
local rad, abs, atan2 = math.rad, math.abs, math.atan2

return {
	id = "keepmedown",
	slot = "shoes",
	name = "Keep Me Down",
	set = "dontletgo",
	tier = 3,
	channels = { "metal", "main", "second", "glow" },
	make = function(w)
		local Field, mix = w.Field, w.Colour.mix
		local c = w.colours
		local far = w.far
		local X, TIE = 0.385, 0.47
		local silver = mix(c.metal, 0xFFFFFF, 0.12)
		local home = w.Figure.bind("righthip"):Inverse()
		local bind = Foot.bind(w, { ankle = 0.6, soft = 0.1, toe = 0.4 })
		local function put(shape: any, name: string, line: number, at: CFrame?)
			w:Put(shape, {
				name = name,
				pair = true,
				on = "leg",
				at = home * (at or CFrame.identity),
				bind = bind,
				line = line,
				thin = false,
				tones = false,
				far = true,
			})
		end
		local sole = w.Loft.make({
			{ 0, 0.27, 0.5, 0.33, X, 0, 2.4 },
			{ 0.015, 0.29, 0.53, 0.36, X, 0, 2.4 },
			{ 0.075, 0.29, 0.53, 0.36, X, 0, 2.4 },
			{ 0.09, 0.27, 0.5, 0.34, X, 0, 2.4 },
		}, { sides = if far then 6 else 14, crisp = 60, colour = c.second, bottom = true, top = false })
		if not far then
			-- In flight nobody sees more of her than her soles: there each weight pulls a face, because it pulls and she flies all the same.
			-- Eyes pressed shut (> <), a mouth like a wave, red cheeks; its chin is at the toes.
			local Cut = w.Cut
			local function under(field: (number, number) -> number): any
				return function(x: number, y: number, z: number): number
					return if y > 0.01 then -0.1 else field(x - X, z)
				end
			end
			Cut.split(
				sole,
				under(function(x, z)
					return 0.052 - math.sqrt((abs(x) - 0.175) ^ 2 + ((z + 0.12) * 1.3) ^ 2)
				end),
				mix(c.second, c.main, 0.6)
			)
			Cut.split(
				sole,
				under(function(x, z)
					local a = abs(x) - 0.12 -- from the middle of an eye outwards
					if a < -0.075 or a > 0.075 then
						return -0.02
					end
					return 0.021 - abs(abs(z - 0.03) - (a + 0.065) * 0.55) * 0.85
				end),
				w.ink
			)
			Cut.split(
				sole,
				under(function(x, z)
					return if abs(x) > 0.105 then -0.02 else 0.02 - abs(z + 0.215 - 0.024 * math.cos(x * 45))
				end),
				w.ink
			)
		end
		put(sole, "sole", 0.034)
		local bag = w.Loft.make({
			{ 0.08, 0.25, 0.48, 0.32, X, 0, 2.3 },
			{ 0.13, 0.3, 0.55, 0.37, X, 0, 2.2 },
			{ 0.22, 0.31, 0.56, 0.38, X, 0, 2.1 },
			{ 0.32, 0.295, 0.48, 0.355, X },
			{ 0.41, 0.255, 0.33, 0.3, X },
			{ TIE, 0.225, 0.24, 0.245, X },
		}, { sides = if far then 7 else 17, crisp = 180, colour = silver, bottom = false, top = false })
		Foil.mirror(w, bag, silver, {
			reach = 0.16,
			step = 0.105,
			seam = 0,
			weld = function(x: number, y: number, z: number): (number, number)
				return TIE - y, atan2(x - X, -z) * 0.3
			end,
		})
		put(bag, "weight", 0.034)

		-- ── The frill above the string ──
		local frill = Foil.gores(w, {
			many = if far then 5 else 10,
			puff = 0.075,
			rows = {
				{ 0.69, 0.31, 0.35, 0.35 },
				{ 0.6, 0.285, 0.3, 0.3 },
				{ TIE - 0.01, 0.215, 0.225, 0.23 },
			},
		})
		local own = {
			name = "frill",
			pair = true,
			on = "leg",
			at = home * CFrame.new(X, 0, 0),
			bind = bind,
			line = 0.03,
			thin = false,
			tones = false,
			far = true,
		}
		frill:Shell(
			own,
			{ colour = silver, rows = 2, across = { -1, -0.3, 0.3 }, inside = mix(c.main, w.ink, 0.25) }
		)
		local ring, n = {}, if far then 5 else 10
		for i = 0, n - 1 do
			local a = 2 * math.pi * i / n
			ring[i + 1] = V(X + math.sin(a) * 0.225, TIE, -math.cos(a) * 0.24)
		end
		put(
			Clay.roll(w, ring, 0.04, { closed = true, colour = c.main, uneven = 0, sides = 4 }),
			"string",
			0.024
		)

		-- ── A heart on the toe ──
		local heart = Foil.pillow(w, Foil.heart, 0.085, {
			size = 0.175,
			many = 14,
			few = 7,
			rings = { 0.55, 1 },
			colour = c.main,
			weld = 0.018,
			edge = mix(c.main, w.ink, 0.35),
			step = 0.09,
			reach = 0.04,
		})
		put(heart, "heart", 0.026, CFrame.new(X, 0.355, -0.43) * CFrame.Angles(rad(58), 0, 0))
		w:Cover(Field.pair(function(x: number, y: number, z: number): number
			return math.max(abs(x - X) - 0.27, abs(z + 0.08) - 0.44, y - TIE)
		end))
	end,
}
