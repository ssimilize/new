--!native
-- A hood of polished tin that is a toaster: two slices have just popped up, and look like ears.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Hood = require(Build.Hood)
local Painted = require(Build.Painted)
local Small = require(Build.Small)
local Tube = require(Build.Tube)

-- The slices sink, slowly, and pop: up into the air, one a little later than the other.
local SLOT = { { 0.6, -9 }, { -0.6, 9 } }
local POP = {
	{ 0, 0 },
	{ 0.4, 0 },
	{ 5.2, -0.74 },
	{ 5.9, -0.74 },
	{ 6.08, 0.62 },
	{ 6.36, -0.1 },
	{ 6.5, 0.12 },
	{ 6.66, 0 },
}
local function slice(which: number): (any, any) -> CFrame
	local lean = SLOT[which][2]
	return function(s, own)
		local late = if which == 1 then 0 else 0.07
		local up = Act.keys((s.time - late) % 9, POP)
		local got = Act.felt(s, "star", "launch", "gift", "bump")
		if got and got < 1 then
			up = Act.keys(
				got - late,
				{ { 0, up }, { 0.16, 0.95 }, { 0.46, -0.14 }, { 0.6, 0.14 }, { 0.8, up } }
			)
		end
		-- In the wind and when power comes they are ears.
		local fast = math.clamp((s.speed - 14) / 20, 0, 1)
		up *= 1 - math.max(fast, s.lift)
		local flap = Act.spring(
			own,
			which,
			math.clamp(s.jolt.X * 0.05 - s.turn * 0.05, -12, 12),
			12,
			0.2,
			s.dt
		) + fast * 5 * math.sin(s.time * 24 + which) + s.lift * 12 * math.sin(s.time * 7 + which * math.pi)
		local tilt = CFrame.Angles(0, 0, math.rad(lean))
		return tilt
			* CFrame.new(0, up, 0)
			* tilt:Inverse()
			* CFrame.Angles(math.rad(-9 * fast), 0, math.rad(flap))
	end
end

local ACTS = {
	{ "hat", V(0, 0, 0.1), Act.loose({ much = 0.5 }) },
	{ "right", V(0.6, 1.0, 0.08), slice(1), "hat" },
	{ "left", V(-0.6, 1.0, 0.08), slice(2), "hat" },
}

return {
	id = "toasterhood",
	slot = "hat",
	name = "Pop-Up Toaster Hood",
	set = "toasted",
	tier = 3,
	channels = { "main", "second", "accent" },
	live = require(Live.Cue)({
		spot = "slot",
		every = 9,
		at = { 5.92 },
		sprite = "crumb",
		colour = { 0xE8A95A, 0x9A5A26 },
		n = 6,
		size = 0.22,
		speed = { 2, 4 },
		steam = 0xFFFFFF,
		sound = "toast",
		much = 0.3,
		felt = { "star", "launch", "gift", "bump" },
		late = 0.1,
	}),
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local c, head = w.colours, w.M.head
		local mix = w.Colour.mix
		local form = w.Field.join(
			0.4,
			w.Field.egg(0, 0.32, 0.16, 1.55, 1.34, 1.5),
			w.Field.egg(0, -0.2, 0.16, 1.4, 0.9, 1.26)
		)
		local function open(way: number): number
			local k = math.cos(math.rad(way))
			return if k > 0 then 57 - 9 * k ^ 1.6 else 57 - 2 * k * k
		end
		local from = { 0, -0.02, 0.1 }
		Hood.press(w, { form = form, from = from, open = open, room = 1.2 })
		local shape, rim = Hood.make(w, {
			form = form,
			from = from,
			open = open,
			columns = 32,
			rows = 12,
			lining = 0.3,
			thick = 0.12,
			colour = c.main,
			inner = mix(c.main, 0x3A3C5C, 0.55),
		})
		-- Tin: a broad shade below with a line of light under it, a long light above.
		local dusk = mix(c.main, 0x5C6090, 0.42)
		w.Cut.split(shape, function(x, y, z)
			local a, b, k = x - head.X, y - head.Y, z - head.Z
			return (-0.66 * b - 0.22 * a - 0.02 * k - 0.1 + 0.16 * math.sqrt(a * a + 0.12)) * 0.7
		end, dusk)
		local function streak(x: number, y: number, z: number, side: number): number
			local a, b, k = (x - head.X) * side, y - head.Y, z - head.Z
			-- On a band of one height, from the side to the front, thin at both ends.
			local along = math.deg(math.atan2(a, -k))
			local s = (along - 88) / 56
			-- Broad behind, where it runs down the side a little.
			local fat = 0.13 + 0.09 * math.clamp(s, -1, 1)
			return if a < 0
				then -0.1
				else fat * (1 - s * s) - math.abs(b - 1.0 - 0.16 * (1 - s * s) + 0.14 * math.max(s, 0))
		end
		w.Cut.split(shape, function(x, y, z)
			return streak(x, y, z, 1)
		end, mix(c.main, 0xFFFFFF, 0.86))
		w.Cut.split(shape, function(x, y, z)
			local a, b, k = x - head.X, y - head.Y, z - head.Z
			local along = math.deg(math.atan2(a, k)) -- 0 = behind
			local s = (along + 36) / 40
			return if k < 0 then -0.1 else 0.13 * (1 - s * s) - math.abs(b - 0.98 - 0.16 * (1 - s * s))
		end, mix(c.main, 0xFFFFFF, 0.8))
		for _, one in SLOT do
			w:Spot("slot", "neck", head + V(one[1], 1.62, 0.08))
		end
		-- The slots the bread came out of.
		w.Cut.split(shape, function(x, y, z)
			local a, b, k = x - head.X, y - head.Y, z - head.Z
			local q = math.max(math.abs(math.abs(a) - 0.6) - 0.47, math.abs(k - 0.08) - 0.2)
			return if b < 0.8 then -0.2 else -q
		end, mix(c.main, 0x1E1C2E, 0.82))
		w:Put(shape, {
			name = "hood",
			bind = "neck",
			home = "neck",
			finish = "matt",
			tones = false,
			line = 0.034,
			far = true,
		})
		if not w.far then
			-- A round edge around the face.
			local path = {}
			for i = 0, 24 do
				path[i + 1] = (rim(i * 15, 0.03))
			end
			local edge = Tube.make(
				w,
				{ path = path, wide = 0.095, sides = 7, rings = 30, colour = c.main, up = V(0, 0, 1) }
			)
			w.Cut.split(edge, function(_, _, _, nx, ny)
				return (-0.8 * ny - 0.3 * nx - 0.25) * 0.1
			end, dusk)
			w:Put(edge, {
				name = "rim",
				bind = "neck",
				home = "neck",
				finish = "matt",
				tones = false,
				line = 0.024,
				far = false,
			})
		end
		-- The slices.
		local outline = Small.smooth({
			{ -0.37, -0.35, true },
			{ -0.38, 0.5 },
			{ -0.5, 0.72 },
			{ -0.46, 1.02 },
			{ -0.2, 1.16 },
			{ 0.2, 1.16 },
			{ 0.46, 1.02 },
			{ 0.5, 0.72 },
			{ 0.38, 0.5 },
			{ 0.37, -0.35, true },
		}, if w.far then 1 else 2)
		local crumb = mix(c.second, 0xFFF3C4, 0.62)
		local toast = Small.slab(w, outline, {
			thick = 0.34,
			rim = 0.17,
			side = mix(c.accent, 0x7A3C10, 0.18),
			border = c.accent,
			face = crumb,
			middle = { 0, 0.5 },
		})
		for _, one in SLOT do
			local place = Small.at(
				w,
				V(one[1], 1.2, 0.08),
				CFrame.Angles(0, math.rad(one[2] * 1.6), 0) * CFrame.Angles(math.rad(3), 0, math.rad(one[2]))
			)
			place.name, place.finish, place.tones, place.line, place.far = "toast", "matt", false, 0.032, true
			place.bind = if one[1] > 0 then act.right else act.left
			w:Put(toast, place)
		end
	end,
}
