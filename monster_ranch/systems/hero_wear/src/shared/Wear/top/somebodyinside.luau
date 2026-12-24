--!native
--[[
	Somebody Inside: a cuddly toy to put on, stuffed fat, its zip open to the belly. In the opening, up to its chin in stuffing, hides
	the smallest rabbit of the land, a paw before each eye: who sees nobody is seen by nobody. Only one paw always slips. When it
	flies both are up, when she cheers both are down. Page: design/hero/lands/plush.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Plush = require(Build.Plush)
local Torso = require(Build.Torso)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt, atan2 =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt, math.atan2

local INK = 0.034
local TOP, SHUT, LOW = 3.0, 2.12, 1.99 -- of the zip: its upper end, where the slider stands, its lower end
local WIDE = 0.33 -- half the opening where it is widest
local PEEPS = { cheer = 1.8, star = 1.4, love = 2, laugh = 1.6, gift = 2, use = 1.2 }
local AT = V(0.01, 2.6, -0.5) -- the rabbit
local LARGE = 1.62 -- so much larger than it was drawn: one has to see it from across the meadow

return {
	id = "somebodyinside",
	slot = "top",
	name = "Somebody Inside",
	set = "readyornot",
	tier = 4,
	channels = { "main", "second", "accent", "metal", "hair" },
	make = function(w)
		local Field, Cut, Move = w.Field, w.Cut, w.Move
		local c, mix = w.colours, w.Colour.mix
		local far = w.far
		local tones = { tint = Plush.tone }

		-- ── The body ──
		local trunk = Field.column({
			{ 1.93, 0.47, 0.42, 0.41 },
			{ 2.06, 0.575, 0.53, 0.5 },
			{ 2.36, 0.635, 0.6, 0.545 },
			{ 2.66, 0.615, 0.56, 0.52 },
			{ 2.88, 0.5, 0.43, 0.445 },
			{ 3.03, 0.36, 0.325, 0.345 },
		}, 0.08)
		local function gap(y: number): number -- half the opening of the zip
			-- (Like a mouth: widest where the rabbit sits, drawn together again under the collar.)
			local t = (y - SHUT) / (TOP - SHUT)
			return if t <= 0 then 0 else WIDE * sin(math.pi * 0.8 * min(t, 1.1) ^ 0.8) ^ 0.6
		end
		local function opening(x: number, y: number, z: number): number -- above 0 in it
			return if z > -0.1 then -0.2 else min(gap(y) - abs(x), (y - SHUT) * 0.5, (3.02 - y) * 0.6)
		end
		local plush = Plush.new(w, {
			thread = c.accent,
			seams = {
				-- Down her back, and around both arms; at the sides the back half meets the front half.
				{
					across = function(x, _, _)
						return x
					end,
					along = function(_, y, _)
						return y
					end,
					on = function(_, y, z)
						return min(z - 0.1, y - 1.98)
					end,
					deep = 0.06,
					wide = 0.13,
				},
				{
					across = function(_, _, z)
						return z - 0.03
					end,
					along = function(_, y, _)
						return y
					end,
					on = function(x, y, _)
						return min(abs(x) - 0.3, 2.62 - y)
					end,
					deep = 0.05,
					skip = { [13] = true },
				},
			},
		})
		local soft = plush:Form(trunk)
		local function form(x: number, y: number, z: number): number
			local one = soft(x, y, z)
			local open = opening(x, y, z)
			if open > -0.1 then
				-- Where it is open one sees into it: a hollow with round edges, and beside it the cloth stands up.
				one += 0.19 * math.clamp((open + 0.02) / 0.1, 0, 1)
			end
			return one
		end
		local body = w.Skin.over(
			form,
			{ -0.76, 1.88, -0.7, 0.76, 3.12, 0.66 },
			if far then 0.2 else 0.132,
			{ colour = c.main, rim = 1.35 }
		)
		plush:Paint(body, c.main, {
			nap = function(x, y, z)
				if abs(x) < 0.1 and z < 0 or (abs(x) < 0.09 and z > 0) or y > 2.92 then
					return nil :: any, 0
				end
				return atan2(x, -z) * 0.58, y
			end,
		})
		if not far then
			-- The lining: raspberry, so that whoever sits in there is seen from afar; in its depth it is dark.
			Cut.split(body, function(x, y, z)
				return opening(x, y, z) + 0.012
			end, c.hair)
			Cut.split(body, function(x, y, z)
				return opening(x, y, z) - 0.07 - 0.02 * sin(y * 23)
			end, mix(c.hair, w.ink, 0.42))
		end
		w:Put(body, { name = "suit", bind = Torso.bind(w, 2.42, 2.8), line = INK, tones = tones })
		w:Cover(function(x, y, z)
			return max(trunk(x, y, z) - 0.03, y - 3.05, 1.96 - y)
		end)

		-- ── The zip ──
		local function front(q: Vector3): Vector3
			local low, high = -0.8, -0.1
			for _ = 1, 9 do
				local z = (low + high) / 2
				if trunk(q.X, q.Y, z) > 0 then
					low = z
				else
					high = z
				end
			end
			return V(q.X, q.Y, low - 0.008)
		end
		local places, outs = {}, {}
		for i = 0, 8 do
			local y = TOP + (LOW - TOP) * i / 8
			places[i + 1] = front(V(0, y, 0))
			outs[i + 1] = V(0, (y - 2.4) * 0.5, -1).Unit
		end
		local torso = Torso.bind(w)
		if not far then
			local tape, teeth = Plush.zip(w, places, outs, {
				size = 0.105,
				gap = function(t)
					return gap(TOP + (LOW - TOP) * t)
				end,
				brass = c.metal,
				tape = mix(c.main, w.ink, 0.62),
				onto = front,
			})
			w:Put(tape, { name = "tape", bind = torso, line = false, tones = false, thin = false })
			w:Put(
				teeth,
				{ name = "teeth", bind = torso, line = false, tones = false, finish = "gold", thin = false }
			)
		end
		local slide = CFrame.new(front(V(0, SHUT, 0)) + V(0, 0, -0.05)) * CFrame.Angles(rad(-3), 0, 0)
		local pull = w:Chain({
			name = "zip",
			kind = "own",
			above = "waist",
			points = { slide.Position, slide.Position - V(0, 0.15, 0) },
			move = function(_, s)
				local own, dt = s.own, s.dt
				local side = Move.spring(
					own,
					"side",
					math.clamp(s.jolt.X * 0.09 - s.turn * 0.12, -50, 50),
					13,
					0.16,
					dt
				)
				local out =
					Move.spring(own, "out", math.clamp(-s.jolt.Y * 0.05, 0, 40) + 14 * s.flat, 12, 0.2, dt)
				return CFrame.Angles(rad(-out), 0, rad(side + 3 * sin(s.time * 2.1)))
			end,
		})
		local here = w.Figure.bind("waist"):Inverse()
		local slider, tab = Plush.slider(w, 0.14, c.metal, c.accent)
		w:Put(slider, {
			name = "slider",
			at = here * slide,
			on = "waist",
			bind = torso,
			line = 0.022,
			finish = "gold",
			thin = false,
			far = true,
		})
		w:Put(tab, {
			name = "tab",
			at = here * slide * CFrame.new(0, 0, -0.035),
			on = "waist",
			bind = w.Hair.pin(pull, 1),
			line = 0.022,
			thin = false,
			far = true,
		})

		-- ── What it sits in: stuffing, which comes out at the lower end ──
		if not far then
			local wads = {}
			for i, one in
				{ { -0.17, 2.4, 0.05 }, { 0.19, 2.43, 0.05 }, { 0.04, 2.33, 0.02 }, { -0.05, 2.21, 0.0 } }
			do
				wads[i] = front(V(one[1], one[2], 0)) + V(0, 0, one[3])
			end
			w:Put(
				Plush.stuffing(w, wads, 0.105, mix(c.second, 0xFFFFFF, 0.7)),
				{ name = "stuffing", bind = torso, line = 0.024, tones = tones, thin = false }
			)
		end

		-- ── Who is inside ──
		local paw = V(0.072, 0.03, -0.125) * LARGE
		local rabbit = w:Chain({
			name = "rabbit",
			kind = "own",
			above = "waist",
			points = {
				AT - V(0, 0.16, 0) * LARGE,
				AT + paw * V(1, 1, 1) - V(0, 0.09, 0) * LARGE,
				AT + paw * V(-1, 1, 1) - V(0, 0.09, 0) * LARGE,
				AT + V(0.07, 0.1, 0) * LARGE,
				AT + V(-0.07, 0.1, 0) * LARGE,
				AT + V(0, 0.5, 0),
			},
			from = { 0, 1, 1, 1, 1 },
			move = function(i, s)
				local own, dt, t = s.own, s.dt, s.time
				local joy = PEEPS[s.event]
				-- It cannot stand it and looks out over one paw. (Taken away altogether it was a rabbit that waves.)
				-- Now and then it remembers that this is not how one hides.
				local own_way = (t * 0.11) % 1
				local all = joy and s.since < joy
				local peep = if all then 1 elseif own_way < 0.7 and s.flat < 0.5 then 0.4 else 0
				-- In the air, and when she lands hard, it ducks.
				local duck = math.clamp(0.7 * s.flat + abs(s.jolt.Y) * 0.012, 0, 1) * (if all then 0 else 1)
				if i == 1 then
					local up = Move.spring(own, "up", (if all then 0.07 else 0) - 0.07 * duck, 14, 0.24, dt)
					local lean = Move.spring(
						own,
						"lean",
						math.clamp(-s.turn * 0.06 + s.jolt.X * 0.05, -16, 16),
						9,
						0.2,
						dt
					)
					return CFrame.new(0, up + 0.008 * sin(t * 3.1), 0)
						* CFrame.Angles(0, rad(7 * sin(t * 0.8)), rad(lean + 3 * sin(t * 1.7)))
				elseif i < 4 then
					local side = if i == 2 then 1 else -1
					local mine = if side < 0 or all then peep else 0
					local down = Move.spring(own, "paw" .. i, mine, 16, 0.3, dt)
					-- (Pressed on tighter with every breath.)
					return CFrame.new(0.11 * side * down, -0.25 * down, 0.02 * down)
						* CFrame.Angles(rad(-20 * down), 0, rad(-34 * side * down + 2 * sin(t * 3.1 + 1)))
				end
				local side = if i == 4 then 1 else -1
				local ear = Move.spring(
					own,
					"ear" .. i,
					((if all then -8 else 5) + 26 * duck + math.clamp(s.jolt.Y * 0.06, -22, 30)) * -side,
					8,
					0.14,
					dt
				)
				return CFrame.Angles(0, 0, rad(ear + 3 * sin(t * 2.3 + side)))
			end,
		})
		local pin = w.Hair.pin
		local cream, blush = mix(c.second, 0xFFFFFF, 0.25), mix(c.second, c.tip, 0.75)
		local function grown(shape: any): any
			for i = 1, #shape.x do
				shape.x[i] *= LARGE
				shape.y[i] *= LARGE
				shape.z[i] *= LARGE
			end
			-- (What is painted on it was measured on the small one.)
			for _, rule in shape.rules or {} do
				local field = rule.field
				rule.field = function(x: number, y: number, z: number, ...): number
					return field(x / LARGE, y / LARGE, z / LARGE, ...) * LARGE
				end
			end
			local hull = shape._hull
			if hull then
				shape._hull = function(line: number): any
					return grown(hull(line / LARGE))
				end
			end
			return shape
		end
		local function lay(shape: any, name: string, bone: number, more: any?)
			local own = {
				name = name,
				on = "waist",
				at = here * CFrame.new(AT),
				bind = pin(rabbit, bone),
				line = 0.022,
				tones = tones,
				thin = false,
				far = true,
			}
			for k, v in more or {} do
				(own :: any)[k] = v
			end
			w:Put(grown(shape), own)
		end
		local head = w.Loft.make({
			{ -0.15, 0.06 },
			{ -0.1, 0.125, 0.105, 0.1 },
			{ -0.02, 0.155, 0.13, 0.11 },
			{ 0.06, 0.142, 0.115, 0.1 },
			{ 0.12, 0.09, 0.075, 0.07 },
			{ 0.142, 0.03 },
		}, { sides = if far then 6 else 12, crisp = 180, colour = cream })
		if not far then
			local function dot(px: number, py: number, r: number, high: number?): any
				return function(x: number, y: number, z: number): number
					return if z > 0 then -0.1 else r - sqrt((abs(x) - px) ^ 2 + ((y - py) / (high or 1)) ^ 2)
				end
			end
			Cut.split(head, dot(0.108, -0.045, 0.03, 0.7), blush)
			Cut.split(head, dot(0.066, 0.028, 0.034, 1.35), w.ink)
			Cut.split(head, dot(0.058, 0.047, 0.013), 0xFFFFFF)
			Cut.split(head, dot(0, -0.022, 0.022, 0.72), c.hair)
			Cut.split(head, function(x, y, z)
				return if z > 0
					then -0.1
					else 0.006 - abs(sqrt((abs(x) - 0.022) ^ 2 + (y + 0.045) ^ 2) - 0.022) - max(
						0,
						y + 0.045
					)
			end, w.ink)
		end
		lay(head, "rabbit", 1)
		for side = 1, -1, -2 do
			-- Ears of felt, too long for a hiding place: they stand out at the top, and one has a kink.
			local kink = side < 0
			local ear = Clay.roll(w, {
				V(0.055 * side, 0.1, 0.01),
				V(0.08 * side, 0.18, -0.005),
				V(0.105 * side, 0.265, -0.02),
				if kink then V(0.165 * side, 0.3, -0.055) else V(0.115 * side, 0.34, -0.035),
				if kink then V(0.215 * side, 0.215, -0.085) else V(0.11 * side, 0.4, -0.045),
			}, function(t)
				return 0.026 + 0.03 * sin(math.pi * min(t * 0.9 + 0.1, 1))
			end, { colour = cream, sides = 6, ink = 4, uneven = 0, ends = 0.8 })
			if not far then
				Cut.split(ear, function(x, y, z)
					if z > -0.02 - 0.03 * y / 0.2 or y < 0.13 or (kink and abs(x) > 0.13) then
						return -0.02
					end
					return 0.022 - abs(abs(x) - 0.075 - (y - 0.14) * 0.17)
				end, blush)
			end
			lay(ear, "ear", if side > 0 then 4 else 5)
			lay(
				w.Loft.make({
					{ -0.11, 0.032, 0.034, 0.032 },
					{ -0.03, 0.046, 0.04, 0.036 },
					{ 0.03, 0.062, 0.044, 0.04 },
					{ 0.078, 0.024 },
				}, { sides = if far then 4 else 6, crisp = 180, colour = mix(cream, blush, 0.3) }),
				"paw",
				if side > 0 then 2 else 3,
				{
					at = here
						* CFrame.new(AT + paw * V(side, 1, 1))
						* CFrame.Angles(rad(10), 0, rad(20 * side)),
				}
			)
		end

		-- ── The arms: two sausages each, a cuff out of which the stuffing comes ──
		local arm = Plush.new(w, {
			thread = c.accent,
			seams = {
				{
					across = function(_, y, _)
						return y + 0.6
					end,
					along = function(x, _, z)
						return atan2(x, -z) * 0.24
					end,
					step = 0.151,
				},
				{
					across = function(_, _, z)
						return z
					end,
					along = function(_, y, _)
						return y + 0.03
					end,
					on = function(x, y, _)
						return min(x - 0.1, -0.08 - y, 0.05 + abs(y + 0.6) - 0.12)
					end,
				},
			},
		})
		local sleeve = w.Loft.make({
			{ -1.03, 0.18 },
			{ -0.97, 0.226 },
			{ -0.84, 0.272 },
			{ -0.7, 0.262 },
			{ -0.6, 0.226 },
			{ -0.5, 0.268 },
			{ -0.33, 0.302 },
			{ -0.13, 0.288 },
			{ 0.02, 0.205 },
			{ 0.07, 0.1 },
		}, { sides = if far then 6 else 13, crisp = 180, colour = c.main })
		arm:Paint(sleeve, c.main, {
			nap = Plush.wrap(0, 0, 0.27),
		})
		w:Put(sleeve, { name = "sleeve", on = "arm", bind = "limb", line = INK, tones = tones, far = true })
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, -0.04, 0 }, { 0, -0.98, 0 }, 0.27, 0.25),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		local cuff = {}
		local MANY = if far then 6 else 9
		for i = 1, MANY do
			local a = 2 * math.pi * i / MANY
			cuff[i] = V(sin(a) * 0.178, -1.035, -cos(a) * 0.178)
		end
		w:Put(
			Clay.roll(
				w,
				cuff,
				0.078,
				{ closed = true, colour = c.second, uneven = 0.26, seed = 4, sides = 5 }
			),
			{
				name = "cuff",
				on = "arm",
				bind = "limb",
				line = 0.026,
				tones = tones,
				thin = false,
				far = true,
			}
		)

		-- ── Collar and label ──
		local ring = {}
		local AROUND = if far then 6 else 13
		for i = 0, AROUND do
			local a = rad(38 + 284 * i / AROUND)
			ring[i + 1] =
				V(sin(a) * 0.37, 3.015 + 0.012 * sin(a * 3), -cos(a) * (if cos(a) > 0 then 0.345 else 0.36))
		end
		w:Put(
			Clay.roll(w, ring, 0.078, { colour = c.second, uneven = 0.2, seed = 9, sides = 6, ends = 0.8 }),
			{
				name = "collar",
				line = 0.026,
				tones = tones,
				thin = false,
				far = true,
			}
		)
		if not far then
			w:Put(Plush.label(w, 0xFFFDF6), {
				name = "label",
				on = "waist",
				at = here * CFrame.new(-0.575, 2.2, 0.03) * CFrame.Angles(0, rad(-12), rad(-82)),
				bind = torso,
				line = 0.018,
				tones = false,
				thin = false,
			})
		end
	end,
}
