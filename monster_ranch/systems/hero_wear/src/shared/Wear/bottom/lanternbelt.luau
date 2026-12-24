--!native
-- Paper Lantern Belt: grey travelling trousers, tucked into the boots, a wide belt and a rope with a knot. From the rope hangs a round
-- paper lantern: it swings by itself, and when she flies it hangs down to the ground.
-- All places are read off the sheet (tools/cells.py lanternmoth grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local Sweep = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Sweep)
local V = Vector3.new

local INK = 0.034

return {
	id = "lanternbelt",
	slot = "bottom",
	name = "Lantern Trail",
	set = "lanternmoth",
	tier = 3,
	channels = { "second", "metal", "accent", "glow" },
	make = function(w)
		local Field, Cut, Loft, Move = w.Field, w.Cut, w.Loft, w.Move
		local c, mix = w.colours, w.Colour.mix
		local grey = mix(c.second, 0x1B2D48, 0.6)
		local belt = mix(c.metal, 0x7A4A3C, 0.15)
		local rope = mix(c.metal, 0xC98C62, 0.45)
		local knot = mix(rope, c.second, 0.5)

		-- ── The trousers ──
		local X = 0.3
		local hips = Field.column({
			{ 1.36, 0.2, 0.2, 0.2 },
			{ 1.5, 0.44, 0.33, 0.35 },
			{ 1.66, 0.49, 0.365, 0.4 },
			{ 1.85, 0.485, 0.365, 0.4 },
			{ 2.0, 0.455, 0.35, 0.375 },
			{ 2.1, 0.43, 0.335, 0.35 },
		}, 0.1)
		-- They puff out over the boots and turn in under them.
		local leg = Field.column({
			{ 0.62, 0.17, 0.2, 0.2, X },
			{ 0.7, 0.215, 0.25, 0.25, X },
			{ 0.77, 0.262, 0.295, 0.305, X + 0.005 },
			{ 0.86, 0.282, 0.315, 0.33, X + 0.01 },
			{ 0.98, 0.28, 0.31, 0.325, X + 0.005 },
			{ 1.2, 0.265, 0.3, 0.31, X },
			{ 1.45, 0.262, 0.31, 0.32, X - 0.005 },
			{ 1.6, 0.25, 0.33, 0.33, X - 0.02 },
			{ 1.8, 0.2, 0.3, 0.3, X - 0.03 },
		}, 0.04)
		local halved = Field.both(0.03, Field.join(0.06, hips, leg), Field.plane(-1, 0, 0, -0.012))
		local cloth = w.Skin.over(halved, { -0.06, 0.58, -0.55, 0.85, 2.1, 0.6 }, 0.17, { colour = grey })
		-- The folds: soft strokes at the hem and beside the knee, as drawn.
		local folds = Cut.strokes({
			{ { V(0.08, 0.95, 0), V(0.17, 0.875, 0), V(0.34, 0.855, 0) }, { 0.006, 0.026, 0.004 } },
			{ { V(0.56, 1.06, 0), V(0.5, 0.98, 0), V(0.36, 0.94, 0) }, { 0.004, 0.022, 0.004 } },
			{ { V(0.05, 1.5, 0), V(0.15, 1.56, 0), V(0.3, 1.66, 0) }, { 0.02, 0.018, 0.005 } },
		})
		w:Put(cloth, {
			name = "trousers",
			pair = true,
			bind = "half",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, _: number): number
					local fold = if w.far then -1 else folds(x, y, 0)
					-- What the coat throws at the sides, the inner side of each leg, the puff over the boot.
					local low = 0.79 + 0.02 * math.sin(x * 17) - y
					return math.max(
						fold,
						low,
						0.07 - x + 0.02 * math.sin(y * 6),
						y - 1.86,
						x - 0.47 + 0.02 * math.sin(y * 7)
					)
				end,
			},
		})
		-- (The shorts under them are wider than such slim legs.)
		w:Cover(Field.grow(Field.join(0.1, hips, Field.pair(leg)), 0.14))
		w:Cover(Field.both(0, Field.grow(hips, 0.13), Field.plane(0, 1, 0, 2.03)))

		-- ── The belt, the rope around it, its knot and two ends ──
		local round = if w.far then 14 else 26
		local waist = Loft.ring(
			{ y = 2.09, wide = 0.44, front = 0.41, back = 0.37, high = 0.2, thick = 0.04 },
			{ sides = round, colour = belt, bottom = false, top = false }
		)
		Lay.on(w, waist, function(_, y)
			return 0.03 - math.abs(y - 2.105)
		end, rope, 0.022)
		w:Put(waist, { name = "belt", bind = "root", line = INK, far = false, tones = { tint = Lay.tone } })
		if not w.far then
			-- The knot: one turn upright, one askew.
			for i, o in
				{
					{ { V(-0.09, 2.075, -0.5), V(-0.01, 2.105, -0.535), V(0.07, 2.15, -0.505) }, 0.045 },
					{ { V(0.012, 2.185, -0.5), V(-0.01, 2.115, -0.565), V(0.02, 2.03, -0.5) }, 0.045 },
				}
			do
				w:Put(
					Sweep.make({
						path = o[1],
						wide = o[2],
						deep = 0.04,
						sides = 5,
						rings = 6,
						ends = { 0.7, 0.7 },
						colour = knot,
					}),
					{
						name = "knot" .. i,
						bind = "root",
						line = 0.03,
						far = false,
						tones = { tint = Lay.tone },
					}
				)
			end
			-- To her left it carries the lantern, and lies over the edge of the coat.
			w:Put(
				Sweep.make({
					path = {
						V(-0.03, 2.11, -0.52),
						V(-0.2, 2.145, -0.575),
						V(-0.33, 2.185, -0.65),
						V(-0.43, 2.215, -0.69),
					},
					wide = 0.03,
					sides = 5,
					rings = 9,
					ends = { 0.5, 1 },
					colour = rope,
				}),
				{ name = "line", bind = "root", line = 0.03, far = false, tones = { tint = Lay.tone } }
			)
			for i, o in
				{
					{
						{
							V(0.0, 2.09, -0.51),
							V(0.085, 1.98, -0.515),
							V(0.125, 1.8, -0.475),
							V(0.115, 1.62, -0.455),
						},
						0.034,
					},
					{
						{
							V(0.02, 2.09, -0.5),
							V(0.14, 1.99, -0.49),
							V(0.2, 1.75, -0.465),
							V(0.19, 1.5, -0.455),
						},
						0.042,
					},
				}
			do
				w:Put(
					Sweep.make({
						path = o[1],
						wide = { o[2] * 0.75, o[2], o[2] * 1.15 },
						deep = 0.024,
						sides = 5,
						rings = 7,
						ends = { 0.3, 0.3 },
						colour = if i == 1 then rope else mix(rope, belt, 0.5),
					}),
					{
						name = "end" .. i,
						bind = Skirt.bind(w, 2.0, 1.4, 0.8),
						line = 0.03,
						far = false,
						tones = { tint = Lay.tone },
					}
				)
			end
		end

		-- ── The lantern ──
		local HOOK = V(-0.42, 2.2, -0.685)
		local LX, LZ = -0.44, -0.775
		local chain = w:Chain({
			name = "lantern",
			kind = "own",
			above = "root",
			points = { HOOK, V(LX, 1.6, LZ) },
			move = function(_, s: any): CFrame
				-- What hangs shows where the ground is; the wind of the flight holds it back a little.
				local own, dt, high = s.own, s.dt, s.high
				local down = if high.Y < -0.2
					then 85
					else math.deg(math.atan2(math.max(high.Z, 0), math.max(high.Y, 0.05)))
				down = math.min(down, 85) * (1 - 0.4 * math.min(s.speed / 30, 1))
				local nod =
					Move.spring(own, "nod", down + math.clamp(s.jolt.Z * -0.08, -4, 14), 6.5, 0.16, dt)
				local roll = Move.spring(
					own,
					"roll",
					math.clamp(high.X * -30 + s.jolt.X * 0.08 + s.turn * 0.04, -24, 24),
					6,
					0.14,
					dt
				)
				return Move.turn(
					math.max(nod, -3) + 1.2 * math.sin(s.time * 1.7),
					0,
					roll + 2.2 * math.sin(s.time * 1.25 + 0.6)
				)
			end,
		})
		local own = w.Bind.bone(chain.bones[1])
		local wood = mix(c.metal, 0x7A4A3C, 0.2)
		local warm = mix(c.glow, 0xF0B04A, 0.12)
		local paper = mix(c.accent, 0xFFFFFF, 0.12)
		local rib = mix(mix(c.glow, c.metal, 0.22), 0xE08A3C, 0.4)
		local R, MID, TALL = 0.3, 1.595, 0.265
		local rows = {
			{ 1.27, 0.13, 0.13, 0.13, LX, LZ },
			{ 1.27, 0.175, 0.175, 0.175, LX, LZ },
			{ 1.335, 0.185, 0.185, 0.185, LX, LZ },
			{ 1.35, 0.16, 0.16, 0.16, LX, LZ },
		}
		local tints = { wood, wood, wood }
		local steps = if w.far then 4 else 8
		for i = 0, steps do
			local a = math.rad(-66 + 132 * i / steps)
			local r = R * math.cos(a) ^ 0.8
			table.insert(rows, { MID + TALL * math.sin(a) / math.sin(math.rad(66)) * 0.93, r, r, r, LX, LZ })
			table.insert(tints, if i == 0 then w.ink else paper)
		end
		table.insert(tints, w.ink)
		for _, o in
			{
				{ 1.85, 0.175 },
				{ 1.862, 0.205 },
				{ 1.915, 0.205 },
				{ 1.93, 0.17 },
				{ 1.985, 0.135 },
				{ 1.99, 0.02 },
			}
		do
			table.insert(rows, { o[1], o[2], o[2], o[2], LX, LZ })
			table.insert(tints, wood)
		end
		local lamp = Loft.make(rows, {
			sides = if w.far then 8 else 22,
			crisp = 50,
			colour = function(row)
				return tints[row]
			end,
		})
		if not w.far then
			local function on(rule: any): any
				return function(x, y, z)
					return if y < 1.37 or y > 1.83 then -0.4 else rule(x - LX, y, z - LZ)
				end
			end
			-- Lit from inside: brightest in the middle, warm at the rim, from every side the same (no light on it but its own).
			Cut.split(
				lamp,
				on(function(x, y, z)
					-- (From the front: a round light with a warm rim.)
					return math.sqrt((x * 1.05) ^ 2 + ((y - MID) * 1.2) ^ 2)
						- 0.19
						+ 0.6 * math.max(0, z + 0.05)
				end),
				warm
			)
			for k = -1, 1 do
				Cut.split(
					lamp,
					on(function(_, y)
						return 0.007 - math.abs(y - MID - k * 0.105)
					end),
					rib
				)
			end
			Cut.split(
				lamp,
				on(function(x, _, z)
					local a = math.deg(math.atan2(x, -z)) + 18
					local r = math.sqrt(x * x + z * z)
					return 0.011 - math.abs((a + 20) % 40 - 20) * math.pi / 180 * r
				end),
				rib
			)
		end
		w:Put(lamp, {
			name = "lantern",
			bind = own,
			line = INK,
			far = true,
			thin = if w.far then false else nil,
			tones = false,
		})
		if not w.far then
			-- Its handle, and the ring that holds it to the rope.
			local bow = {}
			for i = 0, 6 do
				local a = math.rad(180 * i / 6)
				bow[i + 1] = V(LX + 0.135 * math.cos(a), 1.93 + 0.225 * math.sin(a), LZ + 0.085 * math.sin(a))
			end
			w:Put(
				Sweep.make({ path = bow, wide = 0.024, sides = 5, rings = 11, ends = { 0, 0 }, colour = rope }),
				{ name = "handle", bind = own, line = 0.03, far = false, tones = { tint = Lay.tone } }
			)
			local ring = {}
			for i = 0, 8 do
				local a = math.rad(360 * i / 8 + 90)
				ring[i + 1] = HOOK + V(0.052 * math.cos(a), 0.055 * math.sin(a) - 0.005, -0.03)
			end
			w:Put(
				Sweep.make({
					path = ring,
					wide = 0.022,
					sides = 4,
					rings = 11,
					ends = { 0, 0 },
					colour = knot,
				}),
				{ name = "ring", bind = "root", line = 0.028, far = false, tones = { tint = Lay.tone } }
			)
		end
	end,
}
