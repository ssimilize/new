--!native
--[[
	Coral Sash: a wide cloth wound round her hips, knotted at her left side; its two ends are always a moment behind her. At her
	right a small compass hangs from it. It points to where she looks, thinks again, and points there once more.
	Places come from the shape sketch of the set (build/tailor/grandvoyage/SKETCH.md).
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Ribbon = require(Build.Ribbon)
local Skirt = require(Build.Skirt)
local V = Vector3.new

local INK = 0.034
local abs, max, min, sqrt = math.abs, math.max, math.min, math.sqrt
local KNOT = V(-0.455, 1.9, -0.405)
local DIAL, R = V(0.2, 1.56, -0.57), 0.108

return {
	id = "coralsash",
	slot = "neck",
	name = "Coral Sash",
	set = "grandvoyage",
	tier = 2,
	channels = { "accent", "second", "metal", "glow" },
	make = function(w)
		local Field, Cut, Loft, Move, mix = w.Field, w.Cut, w.Loft, w.Move, w.Colour.mix
		local c = w.colours
		local coral, cream, brass = c.accent, c.second, c.metal
		local deep = Lay.tone(coral)
		local hang = Skirt.hang(w)

		-- ── The sash ──
		local ROWS = if w.far
			then {
				{ 1.765, 0.54, 0.455, 0.46 },
				{ 1.9, 0.585, 0.505, 0.505 },
				{ 2.04, 0.54, 0.455, 0.46 },
			}
			else {
				{ 1.755, 0.525, 0.44, 0.445 },
				{ 1.785, 0.562, 0.48, 0.485 },
				{ 1.845, 0.584, 0.504, 0.505 },
				{ 1.905, 0.58, 0.5, 0.501 },
				{ 1.965, 0.584, 0.504, 0.505 },
				{ 2.02, 0.565, 0.482, 0.486 },
				{ 2.05, 0.53, 0.445, 0.45 },
			}
		local sash = Loft.make(ROWS, {
			sides = if w.far then 14 else 28,
			bottom = false,
			top = false,
			crisp = 80,
			colour = if w.far then coral else { w.ink, coral, coral, coral, coral, w.ink },
			wave = function(degrees)
				-- Thicker where it is knotted.
				return 1 + 0.045 * math.max(0, math.cos(math.rad(degrees + 48))) ^ 3
			end,
			lift = function(degrees, i)
				local wide = 1 + 0.22 * max(0, math.cos(math.rad(degrees + 48))) ^ 2
				return (ROWS[i][1] - 1.9) * (wide - 1) + 0.014 * math.sin(math.rad(degrees * 2 + 60))
			end,
		})
		-- Folds that run round and come together at the knot.
		local function folds(x: number, y: number, z: number): number
			local a = math.atan2(x, -z)
			local off = abs(math.atan2(math.sin(a + 0.84), math.cos(a + 0.84)))
			local pull = math.clamp(off / 1.4, 0.25, 1)
			local best = -0.3
			for i, way in { { 1.965, 0.2 }, { 1.9, 1.7 }, { 1.832, 3.1 } } do
				local up = way[1] + 0.018 * math.sin(a * 2 + way[2])
				up = KNOT.Y + (up - KNOT.Y) * pull
				local own = 0.011 * math.clamp((math.sin(a * (1 + i % 2) + way[2] * 2) + 0.75) / 0.5, 0, 1)
				best = max(best, own - abs(y - up) - (if own <= 0 then 0.02 else 0))
			end
			return best
		end
		if not w.far then
			Cut.split(sash, folds, w.ink)
			Cut.split(sash, function(x, y, z)
				return 0.175 - (V(x, y, z) - KNOT).Magnitude
			end, w.ink)
		end
		w:Put(sash, {
			name = "sash",
			bind = hang,
			far = true,
			line = INK,
			thin = if w.far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local d = V(x, y, z) - KNOT
					return max(
						1.812 + 0.014 * math.sin(math.atan2(x, -z) * 2 + 1) - y,
						folds(x, y + 0.02, z) + 0.012,
						0.2 - sqrt(d.X * d.X + (d.Y + 0.03) ^ 2 + d.Z * d.Z),
						-x - 0.5
					)
				end,
			},
		})
		w:Cover(Field.column({ { 1.7, 0.58, 0.5, 0.5 }, { 2.1, 0.55, 0.47, 0.47 } }, 0.02))

		local function held(_: number, _: number, _: number, out: { number }): number
			return hang(KNOT.X, 1.9, KNOT.Z, out)
		end

		-- ── Its two ends, with a row of dots ──
		local function tail(
			path: { Vector3 },
			wide: number,
			out: Vector3,
			slant: number,
			fold: number,
			late: number
		)
			local shape, curve = Ribbon.make(w, {
				path = path,
				wide = wide,
				out = out,
				slant = slant,
				fold = fold,
				rings = if w.far then 4 else 9,
				colour = coral,
				shade = deep,
			})
			local long = 0
			for i = 2, #curve do
				long += (curve[i] - curve[i - 1]).Magnitude
			end
			if not w.far then
				Cut.split(shape, function(_, _, _, _, _, _, p, q)
					local s = p * long / 0.105
					local u = abs(s - math.floor(s) - 0.5) * 0.105
					local v = (q - 0.62) * wide / 2
					return if p < 0.3 or p > 0.97 then -0.1 else 0.024 - sqrt(u * u + v * v)
				end, cream)
			end
			local chain = w:Chain({
				name = "sash",
				kind = "cloth",
				above = "root",
				points = w.Lock.along(curve, 4),
				stiff = 0.2,
				damp = 0.42,
				heavy = 0.7,
				wind = 1.3 + late,
			})
			w:Put(shape, {
				name = "sashend",
				far = true,
				bind = chain,
				home = "waist",
				tones = false,
				thin = if w.far then false else nil,
				line = if w.far then 0.02 else INK,
			})
		end
		tail({
			V(-0.45, 1.86, -0.45),
			V(-0.46, 1.62, -0.6),
			V(-0.45, 1.34, -0.68),
			V(-0.43, 1.03, -0.7),
		}, 0.27, V(-0.35, 0, -1), -0.12, -0.35, 0)
		tail({
			V(-0.49, 1.87, -0.42),
			V(-0.62, 1.7, -0.55),
			V(-0.69, 1.5, -0.6),
			V(-0.73, 1.27, -0.6),
		}, 0.25, V(-0.75, 0, -1), 0.1, -0.2, 0.3)

		-- ── The knot: a round turn over two gathered ends ──
		local knot = w.Skin.over(
			Field.join(
				0.03,
				Field.egg(KNOT.X, KNOT.Y, KNOT.Z, 0.115, 0.135, 0.1),
				Field.rod(
					{ KNOT.X + 0.02, KNOT.Y + 0.06, KNOT.Z - 0.02 },
					{ KNOT.X + 0.13, KNOT.Y + 0.1, KNOT.Z - 0.045 },
					0.05,
					0.075
				)
			),
			{ KNOT.X - 0.2, KNOT.Y - 0.2, KNOT.Z - 0.2, KNOT.X + 0.26, KNOT.Y + 0.24, KNOT.Z + 0.2 },
			if w.far then 0.13 else 0.07,
			{ colour = coral }
		)
		if not w.far then
			local crease = Cut.strokes({
				{
					{
						V(KNOT.X - 0.02, KNOT.Y + 0.11, 0),
						V(KNOT.X + 0.02, KNOT.Y + 0.03, 0),
						V(KNOT.X + 0.0, KNOT.Y - 0.06, 0),
					},
					{ 0.003, 0.011, 0.003 },
					true,
				},
				{
					{
						V(KNOT.X - 0.07, KNOT.Y + 0.07, 0),
						V(KNOT.X - 0.045, KNOT.Y, 0),
						V(KNOT.X - 0.055, KNOT.Y - 0.07, 0),
					},
					{ 0.003, 0.009, 0.003 },
					true,
				},
			})
			Cut.split(knot, function(x, y, z)
				return if z > KNOT.Z then -0.2 else crease(x, y, 0)
			end, w.ink)
		end
		w:Put(knot, {
			name = "knot",
			far = true,
			bind = held,
			line = if w.far then 0.02 else INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(KNOT.Y - 0.05 - y + 0.3 * (x - KNOT.X), KNOT.X - 0.065 - x)
				end,
			},
		})

		-- ── The compass ──
		if not w.far then
			local out = V(0.18, 0.05, -1).Unit
			local up0: Vector3 = Vector3.yAxis
			local across = up0:Cross(out).Unit
			local place = CFrame.fromMatrix(DIAL, across, out, across:Cross(out))
			local chain = w:Chain({
				name = "compass",
				kind = "own",
				above = "root",
				points = { V(DIAL.X, 1.8, -0.5), DIAL, DIAL + out * 0.1 },
				move = function(i: number, s: any): CFrame
					local own, dt = s.own, s.dt
					if i == 1 then
						local swing = Move.spring(
							own,
							"x",
							math.clamp(s.jolt.Y * 0.05 + s.jolt.Z * 0.04, -16, 6),
							10,
							0.2,
							dt
						)
						local side = Move.spring(
							own,
							"z",
							math.clamp(s.turn * 0.06 - s.jolt.X * 0.05, -16, 16),
							8,
							0.18,
							dt
						)
						return Move.turn(min(swing, 3), 0, side + 2.5 * math.sin(s.time * 1.7))
					end
					-- The needle: north is where she looks. A curve takes it along, and it is never quite sure.
					local far = Move.spring(own, "n", math.clamp(s.turn * 0.8, -150, 150), 5, 0.13, dt)
					local doubt = 26 * Move.wave(s.time * 0.9, 1)
						+ 70 * math.max(0, math.sin(s.time * 0.55) - 0.86) / 0.14
					return CFrame.fromAxisAngle(out, math.rad(far + doubt))
				end,
			})
			local case = Loft.make({
				{ -0.03, R * 0.9 },
				{ -0.015, R },
				{ 0.018, R },
				{ 0.03, R * 0.93 },
				{ 0.024, R * 0.8 },
				{ 0.022, R * 0.74 },
			}, {
				sides = 16,
				crisp = 60,
				colour = { brass, brass, mix(brass, c.glow, 0.6), w.ink, cream },
			})
			local shape = w.Shape.new():Add(case, place)
			-- The ring it hangs on, and two links up to the sash.
			local Sweep = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Sweep)
			local ring = Sweep.make({
				path = { DIAL + V(0, R + 0.0, 0), DIAL + V(0, R + 0.07, 0.02), V(DIAL.X, 1.82, -0.5) },
				wide = { 0.02, 0.02, 0.02, 0.02, 0.02 },
				sides = 5,
				rings = 7,
				ends = { 0, 0 },
				colour = function(t)
					return if math.floor(t * 7) % 2 == 0 then brass else mix(brass, w.ink, 0.45)
				end,
			})
			-- It rides on the thigh as the sash does: a lifted knee takes it along just so far that it lies on top.
			local lap = Skirt.hang(w, nil, 0.34)
			local function ride(bone: number): any
				return function(_: number, _: number, _: number, to: { number }): number
					lap(DIAL.X, DIAL.Y, DIAL.Z, to)
					to[1], to[2] = bone, to[2] + to[4]
					to[3], to[4], to[5], to[6] = to[5], to[6], to[7], to[8]
					return 3
				end
			end
			local pull = ride(chain.bones[1])
			w:Put(
				ring,
				{ name = "chain", bind = pull, line = 0.018, tones = false, thin = false, home = "waist" }
			)
			w:Put(
				shape,
				{ name = "compass", bind = pull, line = 0.028, tones = false, thin = false, home = "waist" }
			)
			local needle = w.Shape.new()
			local owner = needle:Part("ball")
			local function point(u: number, v: number, n: number): number
				local p = (place * CFrame.new(0, 0.034, 0)) * V(u, n, v)
				return needle:Vertex(p.X, p.Y, p.Z)
			end
			-- Up on the dial is the way she looks: -Z of the place is up or down, whichever is higher.
			local up = if (place * V(0, 0, 1)).Y > DIAL.Y then 1 else -1
			local a, b = point(-0.024, 0, 0), point(0.024, 0, 0)
			local n, s2 = point(0, 0.074 * up, 0), point(0, -0.074 * up, 0)
			local red, dark = mix(coral, 0xC22A2A, 0.6), mix(w.ink, 0x000000, 0.1)
			for _, one in { { a, b, n, red }, { a, b, s2, dark } } do
				needle:Triangle(one[1], one[2], one[3], one[4], -1, owner)
				needle:Triangle(one[1], one[3], one[2], one[4], -1, owner)
			end
			needle:Touch()
			w:Put(needle, {
				name = "needle",
				bind = ride(chain.bones[2]),
				line = false,
				tones = false,
				thin = false,
				home = "waist",
			})
		end
	end,
}
