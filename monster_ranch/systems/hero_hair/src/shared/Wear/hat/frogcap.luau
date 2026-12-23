--!native
-- A frog who fell asleep on somebody's head: two heavy lids, a wide smile, both hands over the edge.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Cap = require(Build.Cap)
local Painted = require(Build.Painted)
local Small = require(Build.Small)

return {
	id = "frogcap",
	slot = "hat",
	name = "Sleepy Frog",
	tier = 2,
	channels = {},
	make = function(w)
		Painted(w)
		local mix = w.Colour.mix
		local green, pale, deep = 0x6CC644, 0xC9EE8E, 0x3C9A48
		local ink, rose = 0x24402E, 0xFF9DAE
		local form = w.Field.egg(0, 0.48, 0.1, 1.72, 1.2, 1.62)
		local function line(turn: number): number
			return 0.3 + 0.32 * math.cos(math.rad(turn))
		end
		Cap.press(w, form, line, 0.3)
		Cap.shell(w, {
			form = form,
			line = line,
			step = 10,
			colour = green,
			shapes = {
				{
					-- Shade low on one side and behind.
					field = function(a, b, c)
						return (0.62 * a - 0.5 * (b - 0.5) + 0.36 * c - 0.98) * 0.8
					end,
					colour = deep,
				},
				{
					-- A soft light on the brow between the eyes.
					field = function(a, b, c)
						return if c > 0
							then -1
							else 0.2 - math.sqrt((a + 0.12) ^ 2 * 0.3 + (b - 1.42) ^ 2 * 2.2)
					end,
					colour = mix(green, 0xE8FFB0, 0.6),
				},
				{
					-- Cheeks.
					field = function(a, b, c)
						return if c > 0.2
							then -1
							else 0.17 - math.sqrt((math.abs(a) - 1.2) ^ 2 * 0.8 + (b - 1.0) ^ 2 * 1.7)
					end,
					colour = rose,
				},
				{
					-- Two small nostrils.
					field = function(a, b, c)
						return if c > 0
							then -1
							else 0.036 - math.sqrt((math.abs(a) - 0.13) ^ 2 + (b - 1.18) ^ 2 * 0.6)
					end,
					colour = ink,
				},
				{
					-- Where the mouth goes up at its ends.
					field = function(a, b, c)
						local x = math.abs(a) - 0.98
						return if c > 0
							then -1
							else 0.022 - math.abs(math.sqrt(x * x + (b - 0.95) ^ 2) - 0.12) - math.max(
								-0.02 - x,
								0
							) - math.max(b - 0.98, 0)
					end,
					colour = ink,
				},
			},
		})
		-- The lower lip is the rim; the smile is the line between the two.
		Cap.roll(w, {
			form = form,
			line = line,
			high = 0.17,
			lift = 0.1,
			up = 0.1,
			colour = pale,
			shade = mix(pale, 0x5FA85A, 0.5),
		})
		-- The eyes, high up, with lids that will not stay open.
		for hand = 1, -1, -2 do
			local r = 0.45
			local eye = Small.ball(w, r, green, { sides = 14, rows = 8 })
			local cut = w.Cut.split
			-- A lid has its edge a little lower on the outside.
			local function lid(x: number, y: number): number
				return -0.03 - 0.26 * x * hand - y
			end
			cut(eye, function(x, y, z)
				return math.min(lid(x, y), 0.37 - math.sqrt(x * x + (y + 0.02) ^ 2), -z)
			end, 0xFFFFFF)
			cut(eye, function(x, y, z)
				return math.min(lid(x, y), 0.2 - math.sqrt((x + 0.03 * hand) ^ 2 + (y + 0.06) ^ 2), -z)
			end, ink)
			cut(eye, function(x, y, z)
				return math.min(0.022 - math.abs(lid(x, y)), 0.4 - math.sqrt(x * x + y * y), -z)
			end, ink)
			cut(eye, function(x, y, z)
				return math.min(
					0.018 - math.abs(math.sqrt(x * x + (y + 0.02) ^ 2) - 0.37),
					lid(x, y) + 0.01,
					-z
				)
			end, ink)
			cut(eye, function(x, y, z)
				-- A light on the lid.
				return if z > 0 then -1 else 0.07 - math.sqrt((x + 0.12) ^ 2 * 0.4 + (y - 0.26) ^ 2 * 1.6)
			end, mix(green, 0xE8FFB0, 0.6))
			cut(eye, function(_, _, z, nx)
				return (0.62 * nx + 0.6 * (z / r) - 0.62) * 0.3
			end, deep)
			local place =
				Small.at(w, V(0.8 * hand, 1.52, -0.52), CFrame.Angles(math.rad(6), math.rad(-14 * hand), 0))
			place.name, place.finish, place.tones, place.line, place.far = "eye", "matt", false, 0.032, true
			w:Put(eye, place)
		end
		if w.far then
			return
		end
		-- Hands that hold on to the rim.
		for hand = 1, -1, -2 do
			local paw = w.Shape.new()
			paw:Add(Small.bead(w, 0.15, green, { sides = 7, rows = 4, flat = 0.8 }), CFrame.new(0, 0.1, 0.03))
			for i = -1, 1 do
				paw:Add(
					Small.bead(w, 0.082, mix(green, pale, 0.55), { sides = 6, rows = 4, flat = 1.25 }),
					CFrame.new(i * 0.125, -0.08 + 0.03 * math.abs(i), -0.02)
						* CFrame.Angles(0, 0, math.rad(16 * i))
				)
			end
			local turn = 21 * hand
			local a = math.rad(turn)
			local high = line(turn) + 0.16
			local far = Cap.side(form, turn, high) + 0.16
			local out = V(math.sin(a), 0, -math.cos(a))
			local place = Small.at(w, out * far + V(0, high, 0), CFrame.lookAt(Vector3.zero, out))
			place.name, place.finish, place.tones, place.line, place.far = "hand", "matt", false, 0.024, false
			w:Put(paw, place)
		end
	end,
}
