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
		put(sole, "sole", 0.034)
		if not far then
			-- In flight nobody sees more of her than her soles: there each weight pulls a face, because it pulls and she flies all the same.
			-- Eyes pressed shut (> <), a mouth like a wave, red cheeks; its chin is at the toes.
			local own = {
				name = "face",
				pair = true,
				on = "leg",
				at = home,
				bind = bind,
				line = false,
				thin = false,
				tones = false,
			}
			w:Put(
				Foot.mark(w, {
					at = X,
					colour = mix(c.second, c.main, 0.6),
					dots = { { -0.18, -0.13, 0.055 }, { 0.18, -0.13, 0.055 } },
				}),
				table.clone(own)
			)
			local strokes = {}
			for side = 1, -1, -2 do
				table.insert(strokes, { 0.18 * side, 0.09, 0.06 * side, 0.02 })
				table.insert(strokes, { 0.06 * side, 0.02, 0.18 * side, -0.05 })
				table.insert(strokes, { 0, -0.24, 0.05 * side, -0.2 })
				table.insert(strokes, { 0.05 * side, -0.2, 0.1 * side, -0.24 })
			end
			w:Put(Foot.mark(w, { at = X, colour = w.ink, wide = 0.036, strokes = strokes }), own)
		end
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
