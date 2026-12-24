--!native
--[[
	Zip Grin: the belly of a patched toy, rose and mint, and across it a golden zip that stands open like a grin. Two friendly
	eyes look out of it. All places are read off the sheet (tools/cells.py stitches grid).
]]
local HeroWings = game:GetService("ReplicatedStorage").Systems.HeroWings
local Egg = require(script.Parent.Parent.Parent.Build.Egg)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local Sleeve = require(script.Parent.Parent.Parent.Build.Sleeve)
local Stitch = require(script.Parent.Parent.Parent.Build.Stitch)
local Sweep = require(HeroWings.Build.Sweep)
local V = Vector3.new

local INK = 0.036
local LOW = -1.08
local SLEEVE = {
	{ LOW + 0.07, 0.16, 0.25, 0.25 },
	{ LOW + 0.005, 0.185, 0.33, 0.33 },
	{ LOW + 0.02, 0.215, 0.375, 0.375 },
	{ LOW + 0.12, 0.235, 0.4, 0.4 },
	{ LOW + 0.3, 0.24, 0.395, 0.39 },
	{ -0.5, 0.24, 0.36, 0.35 },
	{ -0.24, 0.235, 0.32, 0.31 },
	{ -0.02, 0.215, 0.27, 0.265 },
	{ 0.1, 0.165, 0.2, 0.2 },
	{ 0.18, 0.07, 0.1, 0.1 },
}
local COLLAR = {
	{ 2.85, 0.44, 0.43, 0.42 },
	{ 2.755, 0.58, 0.54, 0.5 },
	{ 2.75, 0.68, 0.62, 0.57 },
	{ 2.82, 0.75, 0.69, 0.62 },
	{ 2.93, 0.77, 0.71, 0.635 },
	{ 3.04, 0.745, 0.685, 0.615 },
	{ 3.11, 0.67, 0.61, 0.56 },
	{ 3.12, 0.57, 0.52, 0.48 },
	{ 3.05, 0.46, 0.43, 0.42 },
}

return {
	id = "zipgrin",
	slot = "top",
	name = "Zip Grin",
	set = "stitches",
	tier = 4,
	channels = { "main", "second", "metal", "glow", "accent" },
	make = function(w)
		local Field, Cut, Loft, Colour = w.Field, w.Cut, w.Loft, w.Colour
		local c = w.colours
		local rose, mint, gold = c.main, c.second, c.metal
		local thread = Colour.mix(c.glow, 0xFFFFFF, 0.78)
		local dark = Colour.mix(c.accent, w.ink, 0.72)

		-- ── The belly: a bag, stuffed well; behind it hangs over the legs ──
		local rows = {
			{ 1.17, 0.42, 0.3, 0.38 },
			{ 1.175, 0.6, 0.41, 0.545 },
			{ 1.24, 0.685, 0.475, 0.625 },
			{ 1.38, 0.735, 0.575, 0.665 },
			{ 1.56, 0.765, 0.75, 0.69 },
			{ 1.74, 0.78, 0.85, 0.695 },
			{ 1.95, 0.77, 0.87, 0.685 },
			{ 2.15, 0.735, 0.85, 0.655 },
			{ 2.36, 0.68, 0.785, 0.615 },
			{ 2.56, 0.61, 0.68, 0.555 },
			{ 2.74, 0.53, 0.56, 0.49 },
			{ 2.88, 0.42, 0.44, 0.42 },
		}
		local function size(y: number): (number, number)
			local n = 2
			while n < #rows and rows[n][1] < y do
				n += 1
			end
			local a, b = rows[n - 1], rows[n]
			local t = math.clamp((y - a[1]) / (b[1] - a[1]), 0, 1)
			return a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t
		end
		local body = Loft.make(rows, {
			sides = if w.far then 16 else 30,
			bottom = false,
			top = false,
			crisp = 80,
			colour = rose,
		})
		-- Four pieces of plush: what is rose above the zip is mint below it, and behind they change once more.
		local function patch(x: number, y: number, z: number): number
			if z > 0.1 then
				return if x > 0 then math.min(x, z - 0.1) else x
			elseif y > 2.05 then
				return if x < 0 then -x else math.max(-x, z - 0.1)
			end
			return x
		end
		Cut.split(body, patch, mint)
		-- The lines round the sleeves, under the collar and below the hem lie on the bag: forms that touch show none.
		if not w.far then
			Sleeve.line(w, body, SLEEVE)
			local roll = Field.column({ COLLAR[2], COLLAR[3], COLLAR[4], COLLAR[5] }, 0.02)
			Cut.split(body, function(x, y, z)
				return math.max(
					if y > 2.6 then 0.03 - roll(x, y, z) else -0.1,
					if z > 0 then 0.02 - math.abs(y - 1.2) else -0.1
				)
			end, w.ink)
		end
		-- The grin: share of the way from its middle to its corner; its upper and its lower edge.
		local WIDE, CORNER, UP, DOWN, LIP = math.rad(73), 2.13, 0.235, 0.485, 0.14
		local function grin(x: number, y: number, z: number): (number, number, number)
			local wide, front = size(y)
			local u = math.clamp(math.atan2(x / wide, -z / front) / WIDE, -1.4, 1.4)
			local k = 1 - u * u
			return u, CORNER + UP * k, CORNER - DOWN * k
		end
		local function mouth(x: number, y: number, z: number): number
			if z > 0.1 then
				return -0.3
			end
			local _, high, low = grin(x, y, z)
			return math.min(high - y, y - low) - LIP * 0.45
		end
		Stitch.seam(w, body, function(x, y, z)
			return if z > 0 or y > 2.3 or y < 1.7 then x else 0.3
		end)
		Cut.split(body, mouth, dark)
		for s = -1, 1, 2 do
			local function eye(wide: number, high: number): any
				return function(x: number, y: number, z: number): number
					return if z > 0
						then -0.3
						else (1 - math.sqrt(((x - 0.185 * s) / wide) ^ 2 + ((y - 2.03) / high) ^ 2)) * wide
				end
			end
			Cut.split(body, eye(0.09, 0.128), Colour.mix(c.glow, gold, 0.45))
			Cut.split(body, eye(0.062, 0.098), Colour.mix(c.glow, 0xFFFFFF, 0.8))
		end
		local function behind(x: number, y: number, z: number): (number?, number?)
			if z < 0 then
				return nil, nil
			end
			return x, y
		end
		Stitch.paint(w, body, { { 0, 2.55 } }, thread)
		Stitch.paint(w, body, {
			{ 0, 2.62, 4 },
			{ 0.01, 2.3, -3, 0.125 },
			{ -0.01, 2.14, 3, 0.125 },
			{ 0, 1.86, 0, 0.135, 0.055 },
			{ 0, 1.48, 2, 0.135, 0.055 },
		}, thread, behind)
		local bind = Skirt.close(w)
		w:Put(body, {
			name = "bag",
			bind = bind,
			-- In front the legs go on where the bag ends: no line there.
			line = function(_, y, z)
				return INK * math.clamp(math.max((z + 0.25) / 0.2, (y - 1.32) / 0.1), 0, 1)
			end,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					if mouth(x, y, z) > 0 then
						return -0.2
					end
					local collar = y - 2.64 - 0.03 * math.cos(x * 6)
					local pit = math.abs(x) - 0.6 - (if z < 0 then 0.1 else 0.13) * math.max(2.8 - y, -0.2)
					local a = math.atan2(x, -z)
					if z > 0 then
						return math.max(collar, 1.36 + 0.02 * math.cos(a * 8) - y, -x - 0.56)
					end
					-- Under the zip, and where the belly turns down.
					local _, _, low = grin(x, y, z)
					return math.max(
						collar,
						if y > 2.1 then pit else -x - 0.62,
						math.min(y - low + 0.07, 0.4 - math.abs(x)),
						1.4 - y
					)
				end,
			},
		})
		local under = {}
		for n = 2, #rows do
			under[n - 1] = rows[n]
		end
		w:Cover(Field.grow(Field.column(under, 0.02), 0.06))

		-- ── The zip: two golden lips and the slider on its own bone ──
		for _, one in { { CORNER, UP, -LIP / 2 }, { CORNER, -DOWN, LIP / 2 } } do
			local path = {}
			local MANY = 8
			for i = -MANY, MANY do
				local u = i / MANY
				local y = one[1] + one[2] * (1 - u * u) + one[3] * math.min(1, 3 * (1 - math.abs(u)))
				local wide, front = size(y)
				local a = u * WIDE
				local at = V(math.sin(a) * wide, y, -math.cos(a) * front)
				path[i + MANY + 1] = at + V(at.X / wide ^ 2, 0, at.Z / front ^ 2).Unit * 0.018
			end
			local first = path[1]
			local lip = Sweep.make({
				path = path,
				wide = LIP / 2,
				deep = 0.05,
				out = V(first.X, 0, first.Z).Unit,
				sides = if w.far then 4 else 6,
				rings = if w.far then 9 else 17,
				ends = { 0.4, 0.4 },
				colour = gold,
				place = true,
			})
			local TEETH = 17
			if not w.far then
				Cut.split(lip, function(_, _, _, _, _, _, t, q)
					local off = math.abs((t * TEETH) % 1 - 0.5) / TEETH * 1.75
					return math.min(0.0085 - off, 0.05 - q * 0.07 * (if one[2] > 0 then 1 else -1))
				end, w.ink)
			end
			w:Put(lip, {
				name = "zip",
				bind = bind,
				line = 0.03,
				thin = false,
				finish = "satin",
				tones = { tint = Lay.tone, depth = 0.8 },
			})
		end
		local FRONT = -0.905
		local swing = w:Chain({
			name = "slider",
			kind = "own",
			above = "waist",
			points = { V(0, 1.8, FRONT), V(0, 1.38, FRONT - 0.02) },
			from = { 0 },
			move = function(_: number, s: any): CFrame
				local side = w.Move.spring(
					s.own,
					"side",
					math.clamp(-s.turn * 0.15 - s.jolt.X * 0.3, -32, 32),
					8,
					0.12,
					s.dt
				)
				local nod = w.Move.spring(
					s.own,
					"nod",
					math.clamp(s.jolt.Z * 0.2 + s.jolt.Y * 0.12, -2, 40),
					9,
					0.15,
					s.dt
				)
				return w.Move.turn(nod, 0, side + 2 * math.sin(s.time * 1.7))
			end,
		})
		local tab = Loft.make({
			{ 1.36, 0.12, 0.028, 0.02, 0, FRONT, 12 },
			{ 1.375, 0.155, 0.028, 0.02, 0, FRONT, 12 },
			{ 1.44, 0.165, 0.028, 0.02, 0, FRONT, 12 },
			{ 1.7, 0.108, 0.028, 0.02, 0, FRONT, 12 },
			{ 1.8, 0.09, 0.028, 0.02, 0, FRONT, 12 },
		}, { sides = 8, crisp = 40, colour = gold })
		Lay.on(w, tab, function(x, y)
			return math.min(0.062 - math.abs(x), 0.042 - math.abs(y - 1.485))
		end, dark, 0.02)
		w:Put(tab, {
			name = "tab",
			bind = w.Bind.bone(swing.bones[1]),
			line = 0.03,
			thin = false,
			finish = "satin",
			tones = false,
		})
		local slider = Loft.make({
			{ 1.665, 0.055, 0.06, 0.05, 0, FRONT + 0.02, 5 },
			{ 1.7, 0.09, 0.075, 0.05, 0, FRONT + 0.02, 5 },
			{ 1.86, 0.105, 0.075, 0.05, 0, FRONT + 0.02, 5 },
			{ 1.89, 0.08, 0.05, 0.05, 0, FRONT + 0.02, 5 },
		}, { sides = 10, crisp = 50, colour = Colour.mix(gold, thread, 0.18) })
		Cut.split(slider, function(x, y, z)
			return if z < FRONT then 0.011 - math.abs(math.abs(x) - 0.045) - math.max(y - 1.85, 0) else -0.1
		end, w.ink)
		w:Put(
			slider,
			{ name = "slider", bind = bind, line = 0.03, thin = false, finish = "satin", tones = false }
		)

		-- ── Four stitches hold the bag to the legs behind ──
		if not w.far then
			local list = {}
			for n, x in { -0.5, -0.29, 0.34, 0.5 } do
				local wide, _ = size(1.24)
				local z = 0.635 * math.sqrt(1 - (x / wide) ^ 2)
				list[n] = {
					at = V(x, 1.23 - 0.02 * (n % 2), z),
					r = { 0.045, 0.12, 0.05 },
					turn = CFrame.Angles(math.rad(16), 0, math.rad(({ 6, -10, 8, -6 })[n])),
				}
			end
			w:Put(
				Egg.make(w, list, { colour = thread, sides = 6, rings = 4 }),
				{ name = "thread", bind = bind, line = 0.022, thin = false, tones = false }
			)
		end

		-- ── Sleeves, each of two old ones ──
		for side = 1, -1, -2 do
			local front, back = mint, rose
			if side < 0 then
				front, back = rose, mint
			end
			local sleeve = Loft.make(SLEEVE, {
				sides = if w.far then 10 else 18,
				bottom = false,
				crisp = 70,
				colour = front,
			})
			local function seam(_: number, _: number, z: number): number
				return z - 0.12
			end
			Cut.split(sleeve, seam, back)
			Stitch.seam(w, sleeve, seam)
			Stitch.paint(
				w,
				sleeve,
				{ { 0.12, -0.42, 5, 0.1, 0.042 }, { 0.12, -0.74, -4, 0.1, 0.042 } },
				thread,
				function(x, y, z)
					if x * side < 0 then
						return nil, nil
					end
					return z, y
				end
			)
			w:Put(sleeve, {
				name = "sleeve",
				on = "arm",
				side = side,
				bind = "limb",
				line = INK,
				tones = {
					tint = Lay.tone,
					drawn = Lay.own(w, "arm", function(x, y, z)
						return math.max(
							-x - 0.12 - 0.05 * (y - LOW),
							LOW + 0.13 + 0.03 * math.sin(z * 10) - y
						)
					end),
				},
			})
		end
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, -1.22, 0 }, 0.31, 0.26),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── The collar: a stuffed roll ──
		local collar = Loft.make(COLLAR, {
			sides = if w.far then 14 else 26,
			bottom = false,
			top = false,
			crisp = 100,
			colour = rose,
		})
		local function half(x: number, _: number, z: number): number
			return if z > 0 then math.min(x, z) else (if x > 0 then -x else math.min(-x, -z))
		end
		Cut.split(collar, half, mint)
		Stitch.seam(w, collar, function(x, _, z)
			return if math.abs(x) < math.abs(z) then x else z
		end)
		Stitch.paint(
			w,
			collar,
			{ { 0, 2.99, 2, 0.1, 0.042 }, { 0.01, 2.87, -3, 0.11, 0.042 }, { -0.42, 2.9, 80, 0.08, 0.036 } },
			thread
		)
		w:Put(collar, {
			name = "collar",
			bind = bind,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return math.max(2.86 - y, -x - 0.62)
				end,
			},
		})
	end,
}
