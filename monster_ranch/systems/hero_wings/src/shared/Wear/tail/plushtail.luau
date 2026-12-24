--!native
--[[
	Dinner Plate: the thick tail of a monster made of fleece, with three round felt plates. It is stuffed too well: it wags
	like one piece, comes to rest late, and every step makes it wobble. In the flight it swims.
]]
local Build = script.Parent.Parent.Parent.Build
local Sweep = require(Build.Sweep)
local Tint = require(Build.Tint)

local V = Vector3.new

local PATH = {
	V(0, 1.45, 0.4),
	V(0, 1.0, 0.88),
	V(0, 0.67, 1.4),
	V(0, 0.55, 1.88),
	V(0, 0.6, 2.32),
	V(0, 0.71, 2.64),
}
local WIDE = { 0.48, 0.58, 0.53, 0.43, 0.32, 0.2 }
local PLATES = { { 0.36, 0.7, 0.32 }, { 0.61, 0.56, 0.27 }, { 0.83, 0.36, 0.19 } } -- share, height, half its width

return {
	id = "plushtail",
	slot = "tail",
	name = "Dinner Plate",
	set = "tinyterror",
	tier = 3,
	channels = { "main", "accent" },
	make = function(w)
		local c, Move = w.colours, w.Move
		Tint.paint(w)
		local points = { PATH[1], PATH[2], PATH[3], PATH[4], PATH[6] + V(0, 0.1, 0.12) }
		local chain = w:Chain({
			name = "plush",
			kind = "own",
			above = "waist",
			points = points,
			move = function(i: number, s: any): CFrame
				local own, t, flat, dt = s.own, s.time, s.flat, s.dt
				local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
				local late = i * 0.7
				local walk = math.clamp(s.speed / 8, 0, 1) * (1 - flat)
				local stroke = Move.beat(s.phase - 0.5 - late) * s.beat / 24 * flat * (1 - dive)
				local wag = math.sin(t * (1.5 + 5.5 * walk) - late) * (2.2 + 1.6 * i) * (1 + 0.6 * walk)
				local side = Move.spring(own, "side", math.clamp(-s.turn * 0.12, -16, 16), 8 - i, 0.25, dt)
				local drop = Move.spring(own, "drop", math.clamp(s.jolt.Y * 0.07, -12, 14), 9 - i, 0.18, dt)
				if i == 1 then
					local tilt = Move.spring(own, "tilt", flat * (22 + 38 * dive), 7, 0.45, dt)
					return Move.turn(tilt - 0.4 * drop + 5 * stroke, wag * 0.8 + side, 0)
				end
				return Move.turn(10 * stroke - 0.7 * drop + 7 * flat, wag * (1 - 0.5 * flat) + side, 0)
			end,
		})
		local where =
			w.Bind.chain({ bones = chain.bones, points = points, above = w.Figure.INDEX.waist }, 0.16)
		local shape, line = Sweep.make({
			path = PATH,
			wide = WIDE,
			deep = { 0.48, 0.56, 0.5, 0.41, 0.31, 0.2 },
			sides = if w.far then 8 else 14,
			rings = if w.far then 10 else 14,
			ends = { 0.3, 1 },
			colour = c.main,
		})
		w:Put(shape, {
			name = "tail",
			finish = "matt",
			bind = where,
			far = true,
			after = function(body)
				-- The seams of the cushion, sewn round it.
				local from, way = V(0, 0.82, 1.16), V(0, -0.5, 0.86).Unit
				local x0, y0, z0 = way.X, way.Y, way.Z
				local d0 = from:Dot(way)
				w.Cut.split(body, function(x, y, z)
					return 0.012 - math.abs(x * x0 + y * y0 + z * z0 - d0 - 0.05 * math.sin(x * 5))
				end, w.Cut.shade(c.main, 1))
			end,
		})
		local sum = { 0 }
		for i = 2, #line do
			sum[i] = sum[i - 1] + (line[i] - line[i - 1]).Magnitude
		end
		local function at(share: number): Vector3
			local goal, i = share * sum[#line], 1
			while i < #line - 1 and sum[i + 1] < goal do
				i += 1
			end
			return line[i]:Lerp(line[i + 1], math.clamp((goal - sum[i]) / (sum[i + 1] - sum[i]), 0, 1))
		end
		for _, one in PLATES do
			local p = at(one[1])
			local along = (at(one[1] + 0.06) - at(one[1] - 0.06)).Unit
			local way = V(0, along.Z, -along.Y).Unit
			local n = one[1] * (#WIDE - 1)
			local r = WIDE[n // 1 + 1] + (WIDE[n // 1 + 2] - WIDE[n // 1 + 1]) * (n % 1)
			local high, half = one[2], one[3]
			local foot = p + way * (r * 0.96 - 0.12)
			w:Put(
				Sweep.make({
					path = {
						foot,
						foot + way * (high + 0.12) * 0.5,
						foot + way * (high + 0.12) + along * high * 0.16,
					},
					wide = { half * 0.86, half, half * 0.92, half * 0.58 },
					deep = { half * 0.6, half * 0.66, half * 0.56, half * 0.3 },
					out = along,
					sides = if w.far then 7 else 13,
					rings = if w.far then 5 else 7,
					ends = { 0, 1 },
					colour = c.accent,
				}),
				{
					name = "plate",
					finish = "matt",
					thin = if w.far then false else 0.4,
					tones = { level = -0.12, depth = 0.7 },
					bind = where,
					far = true,
				}
			)
			if not w.far then
				-- The line where it stands on the fleece: ink of its own, it follows the round of the tail.
				local ring = {}
				for j = 0, 10 do
					local a = j / 10 * 2 * math.pi
					local x, y = math.cos(a) * (half * 0.96 + 0.015), math.sin(a) * (half * 0.66 + 0.02)
					local share = one[1] + y / sum[#line]
					local m = share * (#WIDE - 1)
					local round = WIDE[m // 1 + 1] + (WIDE[m // 1 + 2] - WIDE[m // 1 + 1]) * (m % 1)
					ring[j + 1] = at(share) + V(x, 0, 0) + way * (math.sqrt(round * round - x * x) + 0.004)
				end
				w:Put(
					Sweep.make({
						path = ring,
						wide = 0.02,
						sides = 4,
						rings = 14,
						ends = { 0, 0 },
						colour = 0x241A3A,
					}),
					{ name = "seam", finish = "ink", bind = where }
				)
			end
		end
	end,
}
