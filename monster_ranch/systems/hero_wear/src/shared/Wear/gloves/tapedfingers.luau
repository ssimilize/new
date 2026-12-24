--!native
--[[
	Taped Fingers: her own hands, with white tape round the three fingers of the right one (two windings each) and round her left wrist,
	where one end has come loose. She has blocked a lot of balls today.
	Measures: design/hero/anime/setpoint.md. The fingers are those of packages/Wear/Hand: the tape gets bones of the same kind as they
	have, so it closes with them, and a second one for the mitten of the hand at rest.
]]
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local V = Vector3.new

local abs, min = math.abs, math.min
-- As in Hand: where each finger begins and ends beside the middle one, how long, half as wide as it is.
local FINGERS = {
	{ -0.135, -0.18, 0.325, 0.081 },
	{ 0.012, 0.008, 0.37, 0.085 },
	{ 0.15, 0.2, 0.29, 0.074 },
}

return {
	id = "tapedfingers",
	slot = "gloves",
	name = "Taped Fingers",
	set = "setpoint",
	tier = 1,
	channels = { "second" },
	make = function(w)
		local Cut, Loft, Hand, Figure, mix = w.Cut, w.Loft, w.Hand, w.Figure, w.Colour.mix
		local few = w.far
		local white = mix(w.colours.second, 0xFFFFFF, 0.4)
		local edge = mix(Lay.tone(white), w.ink, 0.55)
		local W = -w.M.upper - w.M.fore

		-- ── The left wrist ──
		local wrist = CFrame.new(0, W + 0.1, 0)
		local band = Loft.make(
			if few
				then { { -0.07, 0.2, 0.2, 0.2 }, { 0.07, 0.212, 0.212, 0.212 } }
				else {
					{ -0.066, 0.172, 0.172, 0.172 },
					{ -0.064, 0.196, 0.196, 0.196 },
					{ 0, 0.204, 0.204, 0.204 },
					{ 0.068, 0.207, 0.207, 0.207 },
					{ 0.07, 0.18, 0.18, 0.18 },
				},
			{ sides = if few then 7 else 16, bottom = false, top = false, crisp = 80, colour = white }
		)
		if not few then
			-- Three slanting windings.
			Cut.split(band, function(x, y, z)
				local a = math.atan2(z, x) / (2 * math.pi)
				local s = (y + 0.066) / 0.045 + a
				return 0.0052 - abs(s - math.floor(s + 0.5)) * 0.045
			end, edge)
		end
		local shape = w.Shape.new():Add(band, CFrame.identity)
		shape.rules = band.rules
		local how = {
			name = "wrist",
			on = "arm",
			side = -1,
			at = wrist,
			bind = "limb",
			far = true,
			line = 0.026,
			thin = false,
			tones = { tint = Lay.tone, drawn = nil, level = -0.1 },
		}
		w:Put(shape, how)
		if few then
			-- From afar only the tape on the hand.
			w:Put(
				Loft.make({ { W - 0.33, 0.152, 0.195, 0.192 }, { W - 0.21, 0.176, 0.214, 0.21 } }, {
					sides = 7,
					bottom = false,
					top = false,
					colour = white,
				}),
				{
					name = "tape",
					on = "arm",
					side = 1,
					at = CFrame.Angles(0, math.rad(24), 0),
					bind = "limb",
					far = true,
					line = false,
					thin = false,
					tones = false,
				}
			)
			return
		end
		-- The loose end.
		w:Put(
			w.Lock.make({
				path = {
					V(-0.13, 0.02, -0.15),
					V(-0.2, -0.02, -0.19),
					V(-0.235, -0.1, -0.2),
					V(-0.29, -0.15, -0.19),
				},
				wide = { 0.06, 0.062, 0.06, 0.058 },
				thick = 0.28,
				out = V(-0.7, 0.4, -0.6).Unit,
				rings = 6,
				flat = true,
				across = { -1, 1 },
				colour = white,
			}),
			{
				name = "end",
				on = "arm",
				side = -1,
				at = wrist,
				bind = "limb",
				line = 0.022,
				thin = false,
				tones = false,
			}
		)

		-- ── Bones like those of her own fingers (Hand, chains): the same places, the same way to close ──
		local at = Figure.bind("rightshoulder") * Hand.TURN
		local PLACES = { V(0, W - 0.235, 0), V(-0.012, W - 0.375, 0), V(-0.03, W - 0.53, 0) }
		local CLOSED = { V(-0.74, -0.67, 0), V(-0.14, 0.99, 0) }
		local wristAt = Figure.bind("rightshoulder") * V(0, W, 0)
		local function chain(part: string, points: { Vector3 }, closed: { Vector3 }): any
			local turns, places, sum = {}, {}, CFrame.identity
			for i, goal in closed do
				local from = (points[i + 1] - points[i]).Unit
				local to = sum:VectorToObjectSpace(goal.Unit)
				local axis = from:Cross(to).Unit
				local angle = math.acos(math.clamp(from:Dot(to), -1, 1))
				turns[i] = { at:VectorToWorldSpace(axis), angle }
				sum *= CFrame.fromAxisAngle(axis, angle)
			end
			for i, p in points do
				places[i] = at * p
			end
			return w:Chain({
				name = part,
				kind = "hand",
				part = part,
				above = "rightwrist",
				side = 1,
				points = places,
				turns = turns,
				hide = w.M.head - wristAt,
				held = w.holds == true,
			})
		end
		local front, last = chain("front", PLACES, CLOSED), chain("last", PLACES, CLOSED)
		local rest = chain("mitt", { V(0, W, 0), V(0, W - 0.25, 0) }, {})

		local function winding(r: number, high: number, flat: number?): any
			local d = r * (flat or 1)
			return Loft.make({
				{ -high / 2, r * 0.86, d * 0.86 },
				{ -high / 2, r, d },
				{ high / 2, r * 1.01, d * 1.01 },
				{ high / 2, r * 0.86, d * 0.86 },
			}, { sides = 9, bottom = false, top = false, crisp = 60, colour = white })
		end
		for i, f in FINGERS do
			local long, r = f[3], f[4]
			local a = V(0.004, W - 0.17, f[1])
			local b = V(0.008, W - 0.24 - long * 0.36, (f[1] + f[2]) / 2 + 0.01 * (i - 2))
			local d = V(-0.028, W - 0.23 - long, f[2])
			local own = if i == 3 then last else front
			for n = 1, 2 do
				local p = if n == 1 then a:Lerp(b, 0.72) else b:Lerp(d, 0.42)
				local way = if n == 1 then b - a else d - b
				local place = w.Move.to(way) :: CFrame
				w:Put(w.Shape.new():Add(winding(r * 1.09, 0.062), CFrame.new(p) * place), {
					name = "tape",
					on = "arm",
					side = 1,
					at = Hand.TURN,
					bind = w.Bind.bone(own.bones[n]),
					line = 0.02,
					thin = false,
					tones = false,
				})
			end
		end
		-- The mitten: two windings over all three, the gaps between the fingers drawn.
		for n, row in { { W - 0.232, 0.176, 0.212, 0.21 }, { W - 0.312, 0.158, 0.194, 0.191 } } do
			local h = 0.03
			local ring = Loft.make({
				{ row[1] - h, row[2] * 0.86, row[3] * 0.86, row[4] * 0.86, -0.012 },
				{ row[1] - h, row[2] * 0.965, row[3] * 0.965, row[4] * 0.965, -0.012 },
				{ row[1] + h, row[2] * 1.01, row[3] * 1.01, row[4] * 1.01, -0.01 },
				{ row[1] + h, row[2] * 0.86, row[3] * 0.86, row[4] * 0.86, -0.01 },
			}, { sides = 14, bottom = false, top = false, crisp = 60, colour = white })
			Cut.split(ring, function(x, _, z)
				return if abs(x) < 0.08 then -0.1 else 0.006 - min(abs(z - 0.068), abs(z + 0.068))
			end, edge)
			w:Put(ring, {
				name = "tape",
				on = "arm",
				side = 1,
				at = CFrame.Angles(0, math.rad(24), 0),
				bind = w.Bind.bone(rest.bones[1]),
				line = 0.02,
				thin = false,
				tones = if n == 1 then false else { tint = Lay.tone, level = -0.2 },
			})
		end
	end,
}
