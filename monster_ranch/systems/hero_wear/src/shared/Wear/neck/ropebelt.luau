--!native
--[[
	Rope Belt: a thick twisted rope round the hips instead of a belt, a big knot in front, two ends with tassels that swing on their own.
	Measures: design/hero/anime/limitbreaker.md. It lies on the jacket of the set (Build/Dojo).
]]
local Build = script.Parent.Parent.Parent.Build
local Dojo = require(Build.Dojo)
local Lay = require(Build.Lay)
local Sweep = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Sweep)
local V = Vector3.new

local INK = 0.034
local THICK = 0.08
local abs, sin, cos, rad = math.abs, math.sin, math.cos, math.rad

return {
	id = "ropebelt",
	slot = "neck",
	name = "Rope Belt",
	set = "limitbreaker",
	tier = 2,
	channels = { "second" },
	make = function(w)
		local mix = w.Colour.mix
		local far = w.far
		local rope = mix(w.colours.second, 0xB98A4E, 0.2)
		local groove = mix(rope, w.ink, 0.72)
		local index = w.Figure.INDEX
		-- Three strands: a groove every third of a turn, `long` studs of rope with a groove every 0.13 studs.
		local function strands(shape: any, long: number, step: number?)
			if far then
				return
			end
			local s = step or 0.125
			w.Cut.split(shape, function(_, _, _, _, _, _, p, q, h)
				local a = math.atan2(h, q) / (2 * math.pi) * 3
				local t = p * long / s - a
				return 0.0085 - abs(t - math.floor(t + 0.5)) * s
			end, groove)
		end
		local tones = { tint = Lay.tone }

		-- ── Around her ──
		local path = {}
		local COUNT = 14
		for i = 0, COUNT do
			local a = rad(13 + (360 - 26) * i / COUNT)
			local k = if cos(a) > 0 then 0.44 else 0.42
			local r = 0.052
			table.insert(
				path,
				V((0.5 + r) * sin(a), Dojo.WAIST + 0.022 * sin(a * 2 + 0.6), -(k + r) * cos(a))
			)
		end
		local LONG = 2.95
		local belt = Sweep.make({
			path = path,
			wide = THICK,
			out = Vector3.yAxis,
			sides = if far then 5 else 7,
			rings = if far then 14 else 32,
			ends = { 0, 0 },
			colour = rope,
			place = true,
		})
		strands(belt, LONG)
		local function trunk(_: number, y: number, _: number, out: { number }): number
			local chest = w.Bind.soft(1.88, 2.36, y)
			out[1], out[2], out[3], out[4] = index.root, 1 - chest, index.waist, chest
			return 2
		end
		w:Put(belt, {
			name = "rope",
			bind = trunk,
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return math.max(Dojo.WAIST - 0.022 - y, -x - 0.46)
				end,
			},
		})

		-- ── The knot: two bights that hold each other ──
		local Y, Z = Dojo.WAIST - 0.01, -0.53
		for side = 1, -1, -2 do
			local near, deep = if side > 0 then -0.035 else 0.02, if side > 0 then 0.03 else -0.045
			local bight = Sweep.make({
				path = {
					V(0.17 * side, Y + 0.05, Z + 0.05),
					V(0.05 * side, Y + 0.085, Z + deep),
					V(-0.09 * side, Y + 0.075, Z + near),
					V(-0.125 * side, Y - 0.005, Z + near - 0.01),
					V(-0.08 * side, Y - 0.085, Z + near),
					V(0.03 * side, Y - 0.09, Z + deep),
					V(0.1 * side, Y - 0.17, Z + 0.01),
				},
				wide = { 0.066, 0.07, 0.07, 0.07, 0.066 },
				sides = if far then 5 else 6,
				rings = if far then 6 else 11,
				ends = { 0, 0 },
				colour = rope,
				place = true,
			})
			strands(bight, 0.6)
			w:Put(bight, {
				name = "knot",
				bind = "root",
				line = if far then 0.026 else INK,
				far = true,
				thin = false,
				tones = tones,
			})
		end

		-- ── Its ends ──
		local hang = Dojo.hang(w)
		for side = 1, -1, -2 do
			local long = if side > 0 then 0.45 else 0.38
			local top = V(0.095 * side, Y - 0.13, Z + 0.005)
			local low = V(0.17 * side, top.Y - long * 0.62, Z - 0.09)
			local tip = low + V(0.035 * side, -0.2, -0.015)
			local chain = w:Chain({
				name = "ropeend",
				kind = "cloth",
				side = side,
				above = "root",
				points = { top, top:Lerp(low, 0.6), tip },
				stiff = 0.3,
				damp = 0.4,
				heavy = 0.8,
				wind = 0.45,
				most = 40,
			})
			-- They lie on her thigh when it comes up: the place where they hang goes with the cloth under them.
			local function ride(_: number, y: number, _: number, out: { number }): number
				hang(low.X, 1.62, -0.55, out)
				local s = w.Bind.soft(top.Y - 0.1, top.Y - 0.26, y)
				local free = out[2] + out[4]
				local legs = w.Bind.soft(top.Y + 0.02, top.Y - 0.3, y)
				free += (1 - free) * (1 - legs)
				local right, left = out[6] * legs, out[8] * legs
				out[1], out[2] = chain.bones[1], free * (1 - s)
				out[3], out[4] = chain.bones[2], free * s
				out[5], out[6] = index.righthip, right
				out[7], out[8] = index.lefthip, left
				return 4
			end
			local cord = Sweep.make({
				path = { top, top:Lerp(low, 0.5) + V(0.02 * side, 0, -0.012), low },
				wide = 0.058,
				sides = if far then 4 else 6,
				rings = if far then 3 else 6,
				ends = { 0, 0 },
				colour = rope,
				place = true,
			})
			strands(cord, long * 0.65, 0.105)
			w:Put(cord, {
				name = "end",
				bind = ride,
				line = if far then 0.026 else 0.03,
				far = true,
				thin = false,
				tones = tones,
			})
			-- The tassel: bound with a thread, then the rope opens into its strands.
			local tassel = Sweep.make({
				path = { low + V(0, 0.03, 0), low:Lerp(tip, 0.5), tip },
				wide = { 0.062, 0.05, 0.075, 0.092, 0.098 },
				sides = if far then 5 else 8,
				rings = if far then 3 else 6,
				ends = { 0.4, 0 },
				colour = rope,
				place = true,
				wave = function(t, degrees)
					return if t > 0.4 and not far then 1 + 0.12 * cos(rad(degrees * 3)) else 1
				end,
			})
			if not far then
				w.Cut.split(tassel, function(_, _, _, _, _, _, p, q, h)
					local bound = 0.05 - abs(p - 0.23)
					local a = math.atan2(h, q) / (2 * math.pi) * 7
					local thread = 0.1 - abs(a - math.floor(a + 0.5)) - 0.12 * math.max(0, 0.75 - p)
					return math.max(bound * 0.2, if p > 0.42 then thread * 0.08 else -0.1)
				end, groove)
			end
			w:Put(tassel, {
				name = "tassel",
				bind = ride,
				line = if far then 0.026 else 0.03,
				far = true,
				thin = false,
				tones = tones,
			})
		end
	end,
}
