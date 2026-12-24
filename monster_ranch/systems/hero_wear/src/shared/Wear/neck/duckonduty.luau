--!native
--[[
	Duck on Duty: a swim ring, orange and white in turn, with the head of a white duck at her left front. Nobody has found the pool of
	these rooms yet, but one is prepared. It hangs loosely round her hips over the coat (two of its buttons go through it), so it bobs
	when she walks and the duck nods a little later. At her sides it is pressed flat: there her arms hang, outside of it.
	All places are read off the sheet (tools/cells.py yellowrooms grid 3.4 0).
]]
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local Wallpaper = require(script.Parent.Parent.Parent.Build.Wallpaper)
local V = Vector3.new

local INK = 0.034
-- The middle of the tube, and how thick it is: at her sides, in front and behind, up.
local MIDDLE, SIDE, FRONT, BACK = 1.6, 0.605, 0.7, 0.69
local FLAT, THICK, HIGH = 0.105, 0.225, 0.225
-- The duck: its head, where it looks (degrees to her left).
local HEAD, R, LOOK = V(-0.43, 2.065, -0.8), 0.247, 37

return {
	id = "duckonduty",
	slot = "neck",
	name = "Duck on Duty",
	set = "yellowrooms",
	tier = 3,
	channels = { "second", "accent", "metal" },
	make = function(w)
		local Field, Cut, Loft, Move, mix = w.Field, w.Cut, w.Loft, w.Move, w.Colour.mix
		local abs, max, sqrt, atan2 = math.abs, math.max, math.sqrt, math.atan2
		local c, t = w.colours, Wallpaper.tints(w)
		local white, orange = mix(c.second, 0xFFFFFF, 0.25), c.accent
		local chain = w:Chain({
			name = "swimring",
			kind = "own",
			above = "root",
			points = { V(0, MIDDLE, 0), V(-0.36, 1.78, -0.62), HEAD },
			from = { 0, 1 },
			move = function(i: number, s: any): CFrame
				local own, dt = s.own, s.dt
				local walk = math.clamp(s.speed / 16, 0, 1) * (1 - s.flat)
				if i == 1 then
					local bob =
						Move.spring(own, "bob", math.clamp(-s.jolt.Y * 0.0016, -0.05, 0.05), 13, 0.25, dt)
					local lean = Move.spring(own, "lean", math.clamp(s.turn * 0.03, -4, 4), 9, 0.35, dt)
					return CFrame.new(0, bob + 0.028 * math.sin(s.time * 10.5) * walk, 0)
						* Move.turn(
							2.4 * math.sin(s.time * 10.5 - 0.6) * walk
								+ 0.7 * math.sin(s.time * 1.5) * (1 - s.flat),
							0,
							lean + 1.6 * math.sin(s.time * 5.25) * walk
						)
				end
				-- The duck looks about a little, and nods after every step.
				local nod = Move.spring(
					own,
					"nod",
					math.clamp(s.jolt.Z * 0.05 + s.jolt.Y * 0.05, -9, 9),
					11,
					0.22,
					dt
				)
				return Move.turn(
					nod + 3 * math.sin(s.time * 10.5 - 1.5) * walk,
					5 * Move.wave(s.time * 0.8, 2),
					0
				)
			end,
		})
		local bones, soft = chain.bones, w.Bind.soft
		-- It rides on the coat: where a lifted thigh takes the cloth up, the ring goes along, all else hangs on its own bone.
		local cloth = Skirt.hang(w)
		local function ride(x: number, y: number, z: number, out: { number }): number
			-- As the coat right behind it does, or that would go up more than the ring and come through it.
			cloth(x * 0.8, y, z * 0.74, out)
			out[1], out[2], out[3], out[4] = bones[1], out[2] + out[4], out[5], out[6]
			out[5], out[6] = out[7], out[8]
			return 3
		end
		-- The duck is one piece and goes with the ring where it grows out, but less: her knee pushed it up behind the lamp.
		local function perch(_: number, y: number, _: number, out: { number }): number
			ride(-0.33, 1.68, -0.64, out)
			out[4] *= 0.5
			out[6] *= 0.5
			out[2] = 1 - out[4] - out[6]
			local head = soft(1.76, 1.95, y)
			out[7], out[8] = bones[2], out[2] * head
			out[2] *= 1 - head
			return 4
		end

		-- ── The ring: a tube, its seam inside against the coat ──
		local rows, many = {}, if w.far then 6 else 10
		-- (Its inner side is one flat wall: the coat hides it, and outside it gets rounder for that.)
		for i = 0, many do
			local a = math.rad(if i == many then 128 else 128 - i / (many - 1) * 256)
			local out, up = math.cos(a), -math.sin(a)
			rows[i + 1] =
				{ MIDDLE + HIGH * up, SIDE + FLAT * out, FRONT + THICK * out, BACK + THICK * out, 0, 0, 2.15 }
		end
		local ring = Loft.make(rows, {
			sides = if w.far then 12 else 26,
			bottom = false,
			top = false,
			crisp = 100,
			colour = white,
		})
		-- Ten fields: orange in front, white behind.
		local function around(x: number, z: number): number
			return atan2(x / SIDE, -z / FRONT) / (2 * math.pi) * 10
		end
		Cut.split(ring, function(x, _, z)
			local u = (around(x, z) + 0.5) % 2
			return (0.5 - abs(u - 0.5)) * 0.42
		end, orange)
		if not w.far then
			-- The line of the opening goes on from button to button.
			Cut.split(ring, function(x, y, z)
				return if z > 0 then -0.3 else math.min(0.014 - abs(x), y - 1.4)
			end, w.ink)
		end
		w:Put(ring, {
			name = "ring",
			bind = ride,
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- Below, and what the duck throws.
					local duck = 0.27 - sqrt((x - HEAD.X - 0.02) ^ 2 + (z + 0.66) ^ 2 + (y - 1.74) ^ 2)
					return max(1.515 + 0.03 * (x + 0.4) - y, duck)
				end,
			},
		})

		-- ── The duck ──
		local dir = V(-math.sin(math.rad(LOOK)), 0, -math.cos(math.rad(LOOK)))
		local side = V(-dir.Z, 0, dir.X)
		local neck = Field.rod({ -0.31, 1.58, -0.52 }, { HEAD.X + 0.02, 1.94, HEAD.Z + 0.03 }, 0.235, 0.2)
		local duck = w.Skin.over(
			Field.join(0.09, Field.egg(HEAD.X, HEAD.Y, HEAD.Z, R, R * 0.98, R), neck),
			{ -0.72, 1.6, -1.1, -0.12, 2.34, -0.4 },
			if w.far then 0.15 else 0.122,
			{
				colour = white,
				keep = function(_, y, _)
					return y > 1.64
				end,
			}
		)
		local EYES = {}
		for n = 1, -1, -2 do
			local way = dir * math.cos(math.rad(56)) + side * (n * math.sin(math.rad(56)))
			EYES[#EYES + 1] = HEAD + way * R + V(0, 0.03, 0)
		end
		local function eye(wide: number, high: number, up: number): any
			return function(x, y, z)
				local best = -0.3
				for _, e in EYES do
					local h = sqrt((x - e.X) ^ 2 + (z - e.Z) ^ 2)
					best = max(best, (1 - sqrt((h / wide) ^ 2 + ((y - e.Y - up) / high) ^ 2)) * wide)
				end
				return best
			end
		end
		Cut.split(duck, eye(0.036, 0.062, 0), mix(w.ink, 0x000000, 0.3))
		if not w.far then
			Cut.split(duck, eye(0.011, 0.013, 0.034), 0xFFFFFF)
			-- Where the beak grows out.
			local root = HEAD + dir * (R - 0.01) + V(0, -0.045, 0)
			Cut.split(duck, function(x, y, z)
				local d = V(x, y, z) - root
				return (1 - sqrt((d:Dot(side) / 0.16) ^ 2 + (d.Y / 0.122) ^ 2 + (d:Dot(dir) / 0.12) ^ 2))
					* 0.1
			end, w.ink)
		end
		w:Put(duck, {
			name = "duck",
			thin = if w.far then false else nil,
			bind = perch,
			line = INK,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- Under the cheek, a crescent on the side away from the light.
					local far =
						sqrt((x - HEAD.X - 0.05) ^ 2 + (y - HEAD.Y - 0.05) ^ 2 + (z - HEAD.Z - 0.02) ^ 2)
					return math.min(far - 0.302, max(HEAD.X + 0.05 - x, y - 1.9))
				end,
			},
		})
		-- The beak: broad, a little turned up at its end.
		local beak = t.gold
		local shape = w.Shape.new():Add(
			Loft.make({
				{ 0, 0.118, 0.092, 0.088 },
				{ 0.08, 0.14, 0.09, 0.09 },
				{ 0.18, 0.135, 0.073, 0.072, 0, 0.006 },
				{ 0.265, 0.1, 0.046, 0.046, 0, 0.018 },
				{ 0.3, 0.05, 0.022, 0.022, 0, 0.024 },
			}, {
				sides = if w.far then 6 else 12,
				bottom = false,
				crisp = 100,
				colour = beak,
			}),
			CFrame.fromMatrix(HEAD + dir * (R - 0.035) + V(0, -0.045, 0), side, dir, side:Cross(dir))
		)
		local function mouth(x: number, y: number, z: number): number
			local far = (V(x, y, z) - HEAD):Dot(dir)
			return y - (HEAD.Y - 0.072 + 0.8 * (far - 0.33) ^ 2)
		end
		if not w.far then
			Cut.split(shape, function(x, y, z)
				return 0.008 - abs(mouth(x, y, z))
			end, mix(beak, w.ink, 0.72))
		end
		w:Put(shape, {
			name = "beak",
			bind = perch,
			line = 0.03,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return -mouth(x, y, z)
				end,
			},
		})

		-- ── Two buttons of the coat go through it ──
		local list = {}
		for _, y in { 1.758, 1.442 } do
			local up = (y - MIDDLE) / HIGH
			table.insert(list, {
				at = V(0, y, -(FRONT + THICK * sqrt(1 - up * up)) + 0.02),
				out = V(0, up * 0.35, -1),
				r = 0.095,
				high = 0.095,
			})
		end
		Wallpaper.stud(w, list, { bind = ride, disc = 0.052 })
	end,
}
