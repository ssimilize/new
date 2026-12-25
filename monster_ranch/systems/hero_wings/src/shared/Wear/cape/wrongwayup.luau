--!native
--[[
	Wrong Way Up: a bat of thick wool that has hung itself by its feet on a stick across her shoulders, the wings half round her like a
	cloak. Below, out of a collar of white fleece, its head looks out at the hem, ears down, fangs up, and is quite sure that it is the
	others who hang. In the air the wings open and beat, and for once everybody is the right way round.
	For whoever beats Sir Dangle. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Clay = require(Systems.HeroWear.Build.Clay)
local Fluff = require(Systems.HeroWear.Build.Fluff)
local Small = require(Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, clamp, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.clamp, math.sqrt

local FEET = V(0, 2.86, 0.66)
local NECK = V(0, 1.42, 0.86)
local ARM, WRIST = V(0.16, 1.95, 0.78), V(0.94, 1.8, 0.78)
-- The right wing, open: from the shoulder, which is below, over the wrist to the three points and back to the foot.
local WING = {
	{ 0.12, 1.42 },
	{ 0.52, 1.3 },
	{ 0.96, 1.12, true },
	{ 1.42, 1.34 },
	{ 1.8, 1.82, true },
	{ 1.52, 1.94 },
	{ 1.48, 2.4, true },
	{ 1.12, 2.3 },
	{ 0.86, 2.74, true },
	{ 0.62, 2.46 },
	{ 0.14, 2.62 },
}
local TIPS = { { 1.8, 1.82 }, { 1.48, 2.4 }, { 0.86, 2.74 } }

return {
	id = "wrongwayup",
	slot = "cape",
	name = "Wrong Way Up",
	tier = 4,
	channels = {},
	make = function(w)
		local far, mix, Cut, Move, Bind = w.far, w.Colour.mix, w.Cut, w.Move, w.Bind
		local wool, skin, light, dark = 0x6A4FB0, 0x9B7AE0, 0xC4ABF7, 0x3B2A70
		local fleece, shade, pink, amber, wood = 0xFFF4E4, 0xDCCBEF, 0xFF9DB8, 0xFFD94F, 0xC98A4E

		-- ── Bones: the bat on its feet, its head, on either side the wing and its outer half ──
		local points = { FEET, NECK, ARM, WRIST, ARM * V(-1, 1, 1), WRIST * V(-1, 1, 1) }
		table.insert(points, WRIST * V(-1, 1, 1) + V(0, 0.1, 0))
		local chain = w:Chain({
			name = "bat",
			kind = "own",
			above = "waist",
			points = points,
			from = { 0, 1, 1, 3, 1, 5 },
			move = function(i, s)
				local own, dt, flat, t = s.own, s.dt, s.flat, s.time
				local dive = clamp((s.sweep - 26) / 16, 0, 1) * flat
				local much = s.beat / 24 * flat * (1 - dive)
				if i == 1 then
					local out = Move.spring(
						own,
						"out",
						clamp(-s.high.Z, 0, 1) * 30 * (1 - flat)
							+ clamp(s.speed / 12, 0, 1.4) * 8 * (1 - flat)
							+ clamp(abs(s.jolt.Y) * 0.05, 0, 14)
							+ 7 * flat,
						8,
						0.2,
						dt
					)
					local side =
						Move.spring(own, "side", clamp(s.jolt.X * 0.06 - s.turn * 0.06, -14, 14), 7, 0.14, dt)
					return Move.turn(
						-out - sin(t * 1.3) * (1 - flat),
						0,
						side + 1.5 * sin(t * 0.9) * (1 - flat)
					)
				elseif i == 2 then
					-- It looks round, now to one side, now to the other; in the air ahead.
					local look = 20 * sin(t * 0.7) * clamp(3 * sin(t * 0.35), -1, 1) * (1 - flat)
					local nod =
						Move.spring(own, "nod", clamp(s.jolt.Y * -0.05, -14, 14) + 12 * flat, 9, 0.16, dt)
					return Move.turn(-nod, look, 3 * sin(t * 1.7))
				end
				local side, outer = if i > 4 then -1 else 1, i % 2 == 0
				-- Half round her when it hangs; it draws them a little closer now and then, for it is cold up there.
				local cold = clamp(sin(t * 0.8) * 4 - 3, 0, 1) * 9 * sin(t * 24) * 0.12
				local rest = (if outer then 34 else 27) + cold + clamp(s.jolt.Y * -0.05, -16, 8) - 16 * s.lift
				local beat = Move.beat(s.phase - (if outer then 0.8 else 0))
					* much
					* (if outer then 21 else 25)
				local y = Move.spring(
					own,
					"y" .. i,
					rest * (1 - flat) + beat - 4 * much - (if outer then 6 else 20) * dive,
					if outer then 9 else 11,
					0.3,
					dt
				)
				return Move.turn(0, y * side, (if outer then 5 else 3) * side * sin(t * 1.1 - i) * (1 - flat))
			end,
		})
		local function pin(n: number): any
			return w.Hair.pin(chain, n)
		end
		local function tint(colour: number): number
			return mix(Cut.shade(colour, 0.9), dark, 0.32)
		end
		local function put(shape: any, name: string, bind: any, place: CFrame?, more: any?)
			local own = {
				name = name,
				bind = bind,
				home = "waist",
				far = true,
				line = 0.036,
				thin = false,
				finish = "matt",
				tones = { tint = tint },
			} :: any
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(if place then Small.move(w, shape, place) else shape, own)
		end
		local ink = w.ink
		w.ink = mix(dark, ink, 0.55) -- wool has no black line

		-- ── The wings: skin of light wool between three fingers, a thick roll of fleece along the edge ──
		for side = 1, -1, -2 do
			local inner, outer = pin(if side > 0 then 3 else 5), pin(if side > 0 then 4 else 6)
			local fold = Bind.mix(inner, outer, function(x)
				return clamp((abs(x) - 0.74) / 0.42, 0, 1)
			end)
			local root = Bind.mix(pin(1), fold, function(x)
				return clamp((abs(x) - 0.06) / 0.2, 0, 1)
			end)
			local outline = Small.smooth(WING, if far then 1 else 2)
			local turned = {}
			for n = 1, #outline do
				local p = if side > 0 then outline[#outline + 1 - n] else outline[n]
				turned[n] = { p[1] * side, p[2] }
			end
			local leaf = Small.plate(w, turned, {
				thick = 0.12,
				rings = 2,
				middle = { 0.82 * side, 1.86 },
				colour = skin,
			})
			if not far then
				-- Knitted across, row on row.
				Cut.split(leaf, function(x, y)
					local d = sqrt((x * side - 0.96) ^ 2 + (y - 1.12) ^ 2)
					local k = (d / 0.135) % 1 - 0.5
					return 0.017 + 0.007 * sin(x * 22 + y * 17) - abs(k) * 0.135
				end, mix(skin, wool, 0.62))
				Cut.split(leaf, function(x, y)
					local best = -1
					for _, tip in TIPS do
						-- A finger from the wrist to its point.
						local ax, ay = tip[1] - 0.96, tip[2] - 1.12
						local long = sqrt(ax * ax + ay * ay)
						local px, py = x * side - 0.96, y - 1.12
						local along = clamp((px * ax + py * ay) / long, 0, long)
						local off = sqrt((px - ax * along / long) ^ 2 + (py - ay * along / long) ^ 2)
						best = max(best, 0.055 - 0.022 * along / long - off)
					end
					return best
				end, wool)
			end
			put(leaf, "wing", root, CFrame.new(0, 0, 0.78))
			-- The upper arm is the edge that lies below: wool, as thick as an arm; at the wrist a claw.
			local path = {}
			for n, p in
				{
					{ 0.1, 1.44 },
					{ 0.36, 1.34 },
					{ 0.66, 1.24 },
					{ 0.98, 1.12 },
					{ 1.4, 1.36 },
					{ 1.78, 1.8 },
				}
			do
				path[n] = V(p[1] * side, p[2], 0.78)
			end
			put(
				Clay.roll(w, path, function(t)
					local puff = if far then 0 else 0.022 * abs(sin(t * 5 * math.pi))
					return 0.13 - 0.075 * t + puff
				end, { colour = wool, sides = if far then 3 else 6, uneven = 0, ends = 0.8 }),
				"arm",
				root,
				nil,
				{ line = 0.032 }
			)
			if not far then
				local claw = w.Loft.make(
					{ { 0, 0.06 }, { 0.1, 0.045 }, { 0.2, 0.008 } },
					{ sides = 5, colour = fleece }
				)
				put(
					claw,
					"claw",
					fold,
					CFrame.new(0.98 * side, 1.04, 0.78) * CFrame.Angles(0, 0, rad(180 + 14 * side)),
					{ line = 0.022 }
				)
			end
		end

		-- ── The body: a heap of wool, and the feet that hold on ──
		local body = Fluff.new(w, {
			{ 1.3, 0.2, 0.18, 0.2 },
			{ 1.46, 0.31, 0.22, 0.29 },
			{ 1.8, 0.35, 0.22, 0.33 },
			{ 2.2, 0.31, 0.2, 0.29 },
			{ 2.52, 0.2, 0.15, 0.19 },
			{ 2.68, 0.06, 0.05, 0.06 },
		}, { size = 0.27, seed = 4, deep = 0.045 })
		local heap = body:Loft({ sides = if far then 5 else 12, colour = wool, bottom = false, top = false })
		body:Paint(heap, { colour = wool, shade = mix(wool, dark, 0.45), line = dark, light = skin })
		put(heap, "body", pin(1), CFrame.new(0, 0, 0.82))
		for side = -1, 1, 2 do
			if not far then
				put(
					Clay.roll(w, {
						V(0.1 * side, 2.56, 0.8),
						V(0.17 * side, 2.76, 0.83),
						V(0.18 * side, 2.96, 0.72),
						V(0.18 * side, 2.94, 0.58),
						V(0.18 * side, 2.82, 0.55),
					}, 0.052, { colour = amber, sides = 5, uneven = 0, ends = 0.4 }),
					"foot",
					pin(1),
					nil,
					{ line = 0.024 }
				)
			end
		end

		-- ── The head, upside down: collar of fleece, ears to the ground ──
		local collar = {}
		local many = if far then 5 else 10
		for n = 1, many do
			local a = 2 * math.pi * n / many
			collar[n] = V(sin(a) * 0.27, 1.37 + 0.02 * sin(a * 3), 0.85 + cos(a) * 0.23)
		end
		put(
			Clay.roll(w, collar, function(t)
				return 0.105 + (if far then 0 else 0.03 * ((t * many) % 2))
			end, { closed = true, colour = fleece, sides = if far then 4 else 6, uneven = 0 }),
			"collar",
			pin(2),
			nil,
			{ line = 0.03, tones = {
				tint = function()
					return shade
				end,
			} }
		)
		local rows = {}
		local steps = if far then 4 else 7
		for n = 0, steps do
			local a = math.pi * n / steps
			rows[n + 1] = {
				-0.27 * cos(a),
				max(0.34 * sin(a), 0.01),
				max(0.27 * sin(a), 0.01),
				max(0.3 * sin(a), 0.01),
			}
		end
		local head = w.Loft.make(rows, {
			sides = if far then 6 else 12,
			crisp = 180,
			colour = wool,
			bottom = false,
			top = false,
		})
		if not far then
			-- (Written the right way up and turned over afterwards: y counts downwards.)
			local function face(fn: (number, number) -> number): (number, number, number) -> number
				return function(x, y, z)
					return if z < 0.02 then -1 else fn(x, -y)
				end
			end
			Cut.split(
				head,
				face(function(x, y)
					-- A lighter mask, as a heart.
					local dx = abs(x) - 0.12
					return max(
						0.15 - sqrt(dx * dx + (y - 0.03) ^ 2),
						0.17 - sqrt(x * x * 1.2 + (y + 0.09) ^ 2)
					)
				end),
				light
			)
			Cut.split(
				head,
				face(function(x, y)
					return 0.078 - sqrt((abs(x) - 0.13) ^ 2 + (y - 0.04) ^ 2)
				end),
				amber
			)
			Cut.split(
				head,
				face(function(x, y)
					local ring = abs(sqrt((abs(x) - 0.13) ^ 2 + (y - 0.04) ^ 2) - 0.082)
					return max(0.013 - ring, 0.04 - sqrt((abs(x) - 0.118) ^ 2 + (y - 0.035) ^ 2))
				end),
				dark
			)
			Cut.split(
				head,
				face(function(x, y)
					local mouth = 0.016 - abs(y + 0.1 - 0.9 * x * x)
					local nose = 0.03 - sqrt(x * x * 0.6 + (y + 0.035) ^ 2)
					return max(if abs(x) < 0.13 then mouth else -1, nose)
				end),
				dark
			)
		end
		put(head, "head", pin(2), CFrame.new(0, 1.12, 0.9))
		for side = -1, 1, 2 do
			local ear = Small.plate(
				w,
				{ { -0.14, 0.02 }, { 0.14, 0.02 }, { 0.15, -0.18 }, { 0.02, -0.42 }, { -0.12, -0.2 } },
				{ thick = 0.12, rings = if far then 1 else 2, middle = { 0.01, -0.14 }, colour = wool }
			)
			if not far then
				Cut.split(ear, function(x, y, z)
					return if z > 0
						then -1
						else min(0.085 - abs(x - 0.01) - 0.28 * max(0, -y - 0.1), y + 0.33, -0.02 - y)
				end, pink)
			end
			put(
				ear,
				"ear",
				pin(2),
				CFrame.new(0.2 * side, 0.97, 0.88)
					* CFrame.Angles(0, math.pi, 0)
					* CFrame.Angles(0, 0, rad(-20 * side)),
				{ line = 0.03 }
			)
			if not far then
				put(
					w.Loft.make({ { 0, 0.032 }, { 0.09, 0.004 } }, { sides = 4, colour = 0xFFFFFF }),
					"fang",
					pin(2),
					CFrame.new(0.07 * side, 1.215, 1.17) * CFrame.Angles(rad(-10), 0, 0),
					{ line = 0.016 }
				)
			end
		end

		-- ── The stick it hangs on: it lies across her shoulders, a loop of wool round each end goes under her arm ──
		put(
			w.Loft.make({
				{ -0.86, 0.045 },
				{ -0.84, 0.066 },
				{ -0.2, 0.056 },
				{ 0.3, 0.062 },
				{ 0.84, 0.054 },
				{ 0.87, 0.03 },
			}, { sides = if far then 3 else 6, crisp = 60, colour = wood }),
			"stick",
			"body",
			CFrame.new(0, 2.88, 0.6) * CFrame.Angles(0, 0, rad(88)),
			{ line = 0.028 }
		)
		local cord = {}
		for n = 0, if far then 4 else 7 do
			local a = rad(-126 + 252 * n / (if far then 4 else 7))
			cord[n + 1] = V(sin(a) * 0.64, 2.94 - 0.09 * (1 - cos(a)) / 2, 0.05 + cos(a) * 0.51)
		end
		put(
			Clay.roll(
				w,
				cord,
				0.07,
				{ colour = fleece, sides = if far then 3 else 4, uneven = 0, ends = 0.8 }
			),
			"cord",
			"body",
			nil,
			{ line = 0.028 }
		)
		w.ink = ink
	end,
}
