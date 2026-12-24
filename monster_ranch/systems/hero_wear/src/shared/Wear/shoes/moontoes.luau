--!native
-- Moon Toes: a witch's ankle boots: a pointed toe, a small heel, the top turned down, a silver crescent on the instep.
-- All places are read off the sheet (tools/cells.py moonwitch grid 6 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Leaf = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Leaf)
local V = Vector3.new

local INK = 0.034
-- The crescent: two circles and where they meet.
local ROUND, BITE, OFF = 0.16, 0.105, 0.068
local MEET = (ROUND * ROUND - BITE * BITE + OFF * OFF) / (2 * OFF)
local HIGH = math.sqrt(ROUND * ROUND - MEET * MEET)
local HORN, BITTEN = math.atan2(HIGH, MEET), math.atan2(HIGH, MEET - OFF)

return {
	id = "moontoes",
	slot = "shoes",
	name = "Moon Toes",
	set = "moonwitch",
	tier = 3,
	channels = { "main", "metal" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local cloth, done = Lay.night(w, c.main)
		local X = 0.305
		local worn = { on = "leg", at = w.Figure.bind("righthip"):Inverse(), bind = "limb", line = INK }
		local function put(shape: any, name: string, tones: any, more: any?)
			local o: any = table.clone(worn)
			o.name, o.tones = name, tones
			for key, value in more or {} do
				o[key] = value
			end
			w:Put(shape, o)
		end

		-- ── The foot: long and pointed, its tip a little off the ground ──
		local ROWS = {
			{ 0.01, 0.08, 0.3, 0.15, X },
			{ 0.01, 0.15, 0.52, 0.215, X },
			{ 0.014, 0.185, 0.61, 0.255, X },
			{ 0.045, 0.215, 0.65, 0.285, X },
			{ 0.1, 0.238, 0.61, 0.302, X },
			{ 0.165, 0.25, 0.53, 0.31, X },
			{ 0.24, 0.255, 0.445, 0.308, X },
			{ 0.315, 0.248, 0.375, 0.3, X },
			{ 0.39, 0.236, 0.32, 0.285, X },
			{ 0.47, 0.226, 0.262, 0.268, X },
			{ 0.56, 0.21, 0.235, 0.245, X },
		}
		local rows = ROWS
		if w.far then
			rows = { ROWS[2], ROWS[4], ROWS[6], ROWS[8], ROWS[10], ROWS[11] }
		end
		local boot =
			Loft.make(rows, { sides = if w.far then 12 else 20, top = false, crisp = 60, colour = cloth })
		for i = 1, #boot.x do
			local t = math.clamp((-boot.z[i] - 0.15) / 0.48, 0, 1)
			boot.x[i] = X + (boot.x[i] - X) * (1 - 0.45 * t * (1 - math.clamp(boot.y[i] / 0.4, 0, 1)))
			boot.y[i] += 0.05 * t * t
		end
		boot:Touch()
		-- The gap before the heel; under it, seen in the flight, a small moon.
		Cut.split(boot, function(x, y, z)
			return if math.abs(x - X) < 0.17 then -1 else 0.055 - y - 1.1 * math.abs(z - 0.02)
		end, w.ink)
		if not w.far then
			Cut.split(boot, function(_, y, z)
				return if y > 0.035 then -0.4 else 0.02 - math.abs(z - 0.02)
			end, w.ink)
			Cut.split(boot, function(x, y, z)
				return if y > 0.05
					then -0.4
					else math.min(
						0.12 - math.sqrt((x - X) ^ 2 + (z + 0.24) ^ 2),
						math.sqrt((x - X - 0.05) ^ 2 + (z + 0.27) ^ 2) - 0.095
					)
			end, c.metal)
		end
		put(boot, "boot", {
			tint = Lay.tone,
			drawn = function(x: number, y: number, z: number): number
				-- Under the turned top, along the sole, the side away from the light.
				return math.max(
					y - 0.375,
					if y < 0.04 then -1 else 0.085 - y,
					X - 0.15 - x - 0.25 * math.max(0, -z - 0.25)
				)
			end,
		})
		w:Cover(Field.pair(Field.grow(Field.column(ROWS, 0.05), 0.03)))

		-- ── The top, turned down ──
		local cuff = Loft.make({
			{ 0.52, 0.2, 0.225, 0.23, X },
			{ 0.435, 0.236, 0.262, 0.268, X },
			{ 0.43, 0.258, 0.29, 0.292, X },
			{ 0.47, 0.266, 0.312, 0.312, X },
			{ 0.58, 0.262, 0.318, 0.318, X },
			{ 0.68, 0.268, 0.33, 0.328, X },
			{ 0.725, 0.262, 0.318, 0.32, X },
			{ 0.735, 0.236, 0.275, 0.275, X },
			{ 0.62, 0.198, 0.22, 0.22, X },
		}, {
			sides = if w.far then 10 else 18,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { cloth, cloth, cloth, cloth, cloth, cloth, cloth, Lay.tone(cloth) },
			lift = function(degrees, row)
				-- In front it dips.
				return if row < 5 then 0 else -0.035 * math.max(math.cos(math.rad(degrees)), 0) ^ 4
			end,
		})
		put(cuff, "cuff", {
			tint = Lay.tone,
			drawn = function(x: number, y: number, _: number): number
				return math.max(X - 0.15 - x - 0.35 * (y - 0.44), 0.475 - y)
			end,
		}, { far = false })

		-- ── The crescent: open to her left on both feet, so it is no pair ──
		if not w.far then
			local silver = w.Colour.mix(c.metal, 0xFFFFFF, 0.3)
			for _, side in { 1, -1 } do
				local at = CFrame.new(V(X * side, 0.415, -0.395))
					* CFrame.Angles(math.rad(30), 0, 0)
					* CFrame.Angles(0, math.pi, 0)
					* CFrame.Angles(0, 0, math.rad(12))
				local moon = w.Shape.new():Add(
					Leaf.make({
						-- Between two circles; its horns end where they meet.
						at = function(u, v)
							local a = HORN + (2 * math.pi - 2 * HORN) * u
							local p = V(math.cos(a), math.sin(a), 0) * ROUND
							local b = BITTEN + (2 * math.pi - 2 * BITTEN) * u
							return p:Lerp(V(OFF + math.cos(b) * BITE, math.sin(b) * BITE, 0), v)
						end,
						cells = { 12, 2 },
						thick = function(u, v)
							return 0.045 + 0.045 * math.sin(math.pi * u) * math.sin(math.pi * v)
						end,
						crisp = 60,
						colour = silver,
					}),
					at
				)
				w:Put(moon, {
					name = "crescent",
					bind = w.Bind.limb("leg", side),
					line = 0.03,
					tones = {
						tint = Lay.tone,
						drawn = function(x: number, y: number): number
							return 0.35 - y + 0.25 * (x - X * side)
						end,
					},
				})
			end
		end
		done()
	end,
}
