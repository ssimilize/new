--!native
--[[
	Both Feet In: two tins of paint. She has stepped into them, one coral, one yellow, and has decided that these are shoes. The
	paint has come over the rim, the handles rattle behind her, and under each tin is the print of a bare foot. Page: design/hero/lands/painted.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Foot = require(Build.Foot)
local Paint = require(Build.Paint)
local V = Vector3.new
local rad, sin, cos, atan2, abs, min, max, floor =
	math.rad, math.sin, math.cos, math.atan2, math.abs, math.min, math.max, math.floor

local X, Z, R = 0.41, -0.07, 0.355 -- the middle of a tin, how wide
local RIM = 0.655
-- Where it has run over: { degrees around (0 = ahead), how far down, half as broad }
local RUNS = {
	{ -38, 0.3, 0.075 },
	{ 14, 0.17, 0.055 },
	{ 74, 0.36, 0.08 },
	{ 150, 0.27, 0.075 },
	{ 196, 0.42, 0.085 },
	{ 262, 0.2, 0.06 },
}

return {
	id = "bothfeetin",
	slot = "shoes",
	name = "Both Feet In",
	set = "nearlydone",
	tier = 3,
	channels = { "metal", "accent", "second", "glow", "main" },
	make = function(w)
		local Field, Cut, Move = w.Field, w.Cut, w.Move
		local c, mix, far = w.colours, w.Colour.mix, w.far
		local here = w.Figure.bind("waist"):Inverse()
		local tin, dark = c.metal, mix(c.metal, w.ink, 0.4)
		for side = 1, -1, -2 do
			local colour = if side > 0 then c.accent else c.second
			local ankle = (if side > 0 then "right" else "left") .. "ankle"
			local cx = X * side
			local function put(shape: any, name: string, more: any?)
				local own = {
					name = name,
					on = "waist",
					at = here,
					bind = ankle,
					line = 0.034,
					thin = false,
					far = true,
					finish = "satin",
				}
				for k, v in more or {} do
					(own :: any)[k] = v
				end
				w:Put(shape, own)
			end
			local function ring(y: number, r: number): { number }
				return { y, r, r, r, cx, Z }
			end
			local can = w.Loft.make({
				ring(0.02, R - 0.02),
				ring(0.05, R + 0.01),
				ring(0.1, R - 0.02),
				ring(0.55, R - 0.02),
				ring(0.585, R + 0.015),
				ring(RIM - 0.02, R + 0.015),
				ring(RIM, R - 0.02),
				ring(RIM - 0.05, R - 0.045),
				ring(RIM - 0.055, 0.02),
			}, {
				sides = if far then 8 else 20,
				crisp = 60,
				top = false,
				colour = function(row)
					return if row >= 7 then colour else tin
				end,
			})
			if not far then
				local function around(x: number, z: number): number
					return atan2((x - cx) * side, -(z - Z))
				end
				local function outside(x: number, z: number): number
					return (x - cx) ^ 2 + (z - Z) ^ 2 - (R - 0.035) ^ 2
				end
				-- The label: linen, and on it a stroke of what is inside, ahead and behind.
				Cut.split(can, function(x, y, z)
					return min(0.165 - abs(y - 0.325), outside(x, z) * 5)
				end, mix(c.glow, w.ink, 0.62))
				Cut.split(can, function(x, y, z)
					return min(0.15 - abs(y - 0.325), outside(x, z) * 5)
				end, c.glow)
				Cut.split(can, function(x, y, z)
					if outside(x, z) < 0 then
						return -0.1
					end
					local a = around(x, z)
					a = (a + math.pi / 2) % math.pi - math.pi / 2
					local u, v = a * R, y - 0.335
					local hair = floor((v + 0.1) / 0.03)
					return min(0.095 - abs(v - u * 0.18), u + 0.17, 0.16 + 0.05 * sin(hair * 2.4) - u)
				end, Paint.mix(w, colour, c.main, 0.12))
				-- One bright side, one dark, as tin has them.
				local function strip(at: number, wide: number, tone: number)
					Cut.split(can, function(x, y, z)
						if outside(x, z) < 0 or abs(y - 0.325) < 0.165 then
							return -0.1
						end
						return wide - abs(around(x, z) * side - at) * R
					end, tone)
				end
				strip(-0.75, 0.035, 0xFFFFFF)
				strip(0.9, 0.08, dark)
				strip(2.5, 0.03, 0xFFFFFF)
				-- The paint that came over the rim: the whole edge is wet, and six tongues run down from it.
				local function over(grow: number): any
					return function(x: number, y: number, z: number): number
						local a = around(x, z)
						local best = y - (RIM - 0.03) + 0.012 * sin(a * 5) + grow
						for _, one in RUNS do
							local d = a - rad(one[1])
							d = abs((d + math.pi) % (2 * math.pi) - math.pi) * R
							local low = RIM - one[2]
							local up = (y - low) / one[2]
							-- Heavy at its end, thin above, broad where it leaves the rim.
							local broad = one[3] * (0.62 + 0.5 * max(up - 0.6, 0) ^ 2 * 6)
							local ball = one[3] - math.sqrt(d * d + (y - low - one[3]) ^ 2)
							best = max(best, ball + grow, min(broad - d, y - low - one[3]) + grow)
						end
						return best
					end
				end
				Cut.split(can, over(0.014), Paint.tone(colour))
				Cut.split(can, over(0), colour)
				Cut.split(can, function(x, y, z)
					local a, best = around(x, z), -0.1
					for _, one in RUNS do
						local d = a - rad(one[1]) + 0.07
						d = abs((d + math.pi) % (2 * math.pi) - math.pi) * R
						local low = RIM - one[2] + one[3] * 1.3
						best = max(best, 0.014 - math.sqrt(d * d + (max(abs(y - low - 0.03) - 0.03, 0)) ^ 2))
					end
					return best
				end, 0xFFFFFF)
			end
			put(can, "tin")
			if not far then
				-- Under it a print of the bare foot that went in, in its paint: in flight nobody sees more of her than her soles. (Toes to
				-- the toes, the large one inside.)
				local foot = {
					{ 0.01 * side, -0.05, 0.13 },
					{ 0.035 * side, 0.05, 0.1 },
					{ 0.02 * side, 0.17, 0.095 },
					{ -0.105 * side, -0.215, 0.055 },
					{ -0.02 * side, -0.25, 0.04 },
					{ 0.055 * side, -0.232, 0.036 },
					{ 0.118 * side, -0.19, 0.032 },
					{ 0.165 * side, -0.135, 0.028 },
				}
				for _, one in foot do
					one[2] += Z
				end
				put(
					Foot.mark(w, { at = cx, y = 0.02, colour = colour, dots = foot }),
					"print",
					{ line = false, tones = false, far = false }
				)
			end
			if not far then
				-- The heaviest three stand out from the wall.
				for i, one in RUNS do
					if i % 2 == 1 then
						local a = rad(one[1]) * side
						local r = R - 0.03
						put(
							Paint.drop(
								w,
								V(cx + sin(a) * r, RIM - one[2] + 0.17, Z - cos(a) * r),
								0.2,
								one[3] * 0.72,
								colour
							),
							"run",
							{ line = 0.02, tones = false }
						)
					end
				end
			end

			-- ── The handle: it has fallen back, and rattles ──
			local hinge = V(cx, 0.52, Z)
			local swing = w:Chain({
				name = "handle" .. side,
				kind = "own",
				above = ankle,
				points = { hinge, hinge + V(0, -0.3, 0.2) },
				move = function(_, s)
					local own, dt = s.own, s.dt
					local up = math.clamp(-s.jolt.Y * 0.08 + s.jolt.Z * 0.05 + s.air.Z * 1.2, -6, 58)
					return CFrame.Angles(rad(-Move.spring(own, "up", up, 17, 0.09, dt)), 0, 0)
				end,
			})
			local wire = {}
			local MANY = if far then 4 else 9
			for i = 0, MANY do
				local a = math.pi * i / MANY
				local out = sin(a)
				wire[i + 1] = hinge + V(cos(a) * (R + 0.035), -0.27 * out, 0.41 * out ^ 0.7)
			end
			put(
				Clay.roll(w, wire, 0.024, { colour = dark, uneven = 0, sides = 5, ink = 3, ends = 1 }),
				"handle",
				{
					bind = w.Hair.pin(swing, 1),
					line = 0.02,
				}
			)
		end
		w:Cover(Field.pair(Field.column({
			{ -0.1, R - 0.06, R - 0.06, R - 0.06, X, Z },
			{ RIM - 0.07, R - 0.06, R - 0.06, R - 0.06, X, Z },
		}, 0.02)))
	end,
}
