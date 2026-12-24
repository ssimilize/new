--!native
-- A bunny hood sewn from two old ones: rose and mint, one ear hanging, the other torn and patched, a button for an eye.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Hood = require(Build.Hood)
local Painted = require(Build.Painted)
local Small = require(Build.Small)
local Tube = require(Build.Tube)

local TWITCH = { { 0, 0 }, { 0.07, 14 }, { 0.16, -5 }, { 0.25, 11 }, { 0.42, 0 } }
local ACTS = {
	{ "hat", Vector3.new(0, 0, 0.1), Act.loose({ much = 0.5 }) },
	{
		-- It hears everything.
		"stub",
		Vector3.new(-0.74, 1.3, 0.12),
		function(s)
			local t = s.time
			local z = 2 * math.sin(t * 1.3) + Act.keys(t % 5.3 - 2, TWITCH) + Act.keys(t % 13 - 9.4, TWITCH)
			local heard = Act.felt(s, "star", "fright", "pet", "gift", "bump")
			if heard then
				z += Act.keys(
					heard,
					{ { 0, 0 }, { 0.08, -24 }, { 0.7, -20 }, { 0.8, -6 }, { 0.9, -20 }, { 1.6, 0 } }
				)
			end
			local fast = math.clamp((s.speed - 14) / 20, 0, 1)
			return CFrame.Angles(
				math.rad(-34 * fast + 6 * fast * math.sin(t * 21)),
				0,
				math.rad(z - 14 * s.lift)
			)
		end,
		"hat",
	},
	{
		-- The button hangs by a thread.
		"button",
		(Vector3.new(0.52, 0.86, -0.66).Unit * 1.62) + Vector3.new(0, 0.42, 0),
		function(s, own)
			local swing = math.clamp(s.jolt.X * 0.3 - s.turn * 0.12, -46, 46)
			local z = Act.spring(own, "button", swing, 9, 0.12, s.dt)
			return CFrame.Angles(
				math.rad(-3 * math.abs(math.sin(math.rad(z)))),
				0,
				math.rad(z + 3 * math.sin(s.time * 2.1))
			)
		end,
		"hat",
	},
}

return {
	id = "patchbunny",
	slot = "hat",
	name = "Patched Bunny Hood",
	set = "stitches",
	tier = 3,
	channels = { "main", "second", "accent" },
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local c, head = w.colours, w.M.head
		local mix = w.Colour.mix
		local form = w.Field.join(
			0.36,
			w.Field.egg(0, 0.42, 0.16, 1.54, 1.42, 1.5),
			w.Field.egg(0, -0.18, 0.16, 1.5, 0.94, 1.34)
		)
		local function open(way: number): number
			local k = math.cos(math.rad(way))
			return if k > 0 then 58 - 15 * k ^ 1.5 else 58 - 2 * k * k
		end
		local from = { 0, -0.02, 0.1 }
		Hood.press(w, { form = form, from = from, open = open, room = 1.18 })
		local rose, mint, thread, ink = c.main, c.second, 0xFFF3DC, mix(c.accent, 0x2A1230, 0.62)
		local shape = Hood.make(w, {
			form = form,
			from = from,
			open = open,
			columns = 32,
			rows = 9,
			lining = 0.3,
			thick = 0.16,
			colour = rose,
			inner = mix(rose, 0x7A2A5C, 0.5),
		})
		local cut = w.Cut.split
		local function place(x: number, y: number, z: number): (number, number, number)
			return x - head.X, y - head.Y, z - head.Z
		end
		-- Mint on her right side, with a patch of rose below her cheek.
		local function mintAt(x: number, y: number, z: number): number
			local a, b, k = place(x, y, z)
			local low = b + 0.36 + 0.1 * math.sin(a * 5 + k * 4)
			return math.min(a, if k < 0.5 then low else 1)
		end
		cut(shape, mintAt, mint)
		-- Shade under the curve of the cloth, in the colour of each half.
		local function dusk(x: number, y: number, z: number): number
			local a, b, k = place(x, y, z)
			return (-0.66 * b - 0.3 * a - 0.08 * k - 0.36) * 0.7
		end
		cut(shape, dusk, mix(rose, 0xB23A7C, 0.42))
		cut(shape, function(x, y, z)
			return math.min(dusk(x, y, z), mintAt(x, y, z))
		end, mix(mint, 0x5E9A92, 0.5))
		-- The seam, and its stitches from the brow over the crown to the neck.
		local function round(b: number, k: number): number
			return math.deg(math.atan2(b - 0.2, -(k - 0.16))) % 360 -- 0 in front, 90 above, 180 behind
		end
		cut(shape, function(x, y, z)
			local a = place(x, y, z)
			return 0.016 - math.abs(a)
		end, ink)
		local function bars(x: number, y: number, z: number, more: number): number
			local a, b, k = place(x, y, z)
			local s = round(b, k)
			if s > 300 then
				return -0.1
			end
			-- Sewn by hand: each bar lies a little differently.
			local n = math.floor((s + 6) / 24)
			local off = math.abs((s + 6) % 24 - 12) * 0.026
			off = math.abs(off * (if (s + 6) % 24 < 12 then -1 else 1) + a * 0.2 * math.sin(n * 2.3))
			return math.min(0.06 + more - off, 0.19 + more - math.abs(a))
		end
		cut(shape, function(x, y, z)
			return bars(x, y, z, 0.026)
		end, ink)
		cut(shape, function(x, y, z)
			return bars(x, y, z, 0)
		end, thread)
		-- The eye that is lost: a cross of thread.
		cut(shape, function(x, y, z)
			local a, b, k = place(x, y, z)
			if k > 0 then
				return -0.1
			end
			local u, v = a + 0.62, b - 1.3
			local one = math.max(math.abs(u * 0.77 + v * 0.64) - 0.03, math.abs(u * 0.64 - v * 0.77) - 0.2)
			local two = math.max(math.abs(u * 0.77 - v * 0.64) - 0.03, math.abs(u * 0.64 + v * 0.77) - 0.2)
			return -math.min(one, two)
		end, ink)
		w:Put(shape, {
			name = "hood",
			bind = "neck",
			home = "neck",
			finish = "matt",
			tones = false,
			line = 0.034,
			far = true,
		})
		-- The button.
		local button = Small.disc(w, {
			{ 0.06, 0.32 },
			{ -0.05, 0.345 },
			{ -0.11, 0.31 },
			{ -0.1, 0.23 },
			{ -0.06, 0.21 },
			{ -0.06, 0 },
		}, mix(ink, 0x5A4668, 0.3), 16)
		cut(button, function(x, y, z)
			return if z > -0.07 then 0.232 - math.sqrt(x * x + y * y) else -0.1
		end, ink)
		cut(button, function(x, y)
			local one = math.max(math.abs(x * 0.77 + y * 0.64) - 0.032, math.abs(x * 0.64 - y * 0.77) - 0.17)
			local two = math.max(math.abs(x * 0.77 - y * 0.64) - 0.032, math.abs(x * 0.64 + y * 0.77) - 0.17)
			return -math.min(one, two)
		end, thread)
		do
			local out = V(0.52, 0.86, -0.66).Unit
			local r = 2
			for _ = 1, 40 do
				r -= form(out.X * r, out.Y * r + 0.2, out.Z * r) * 0.8
			end
			local at = Small.at(w, out * (r + 0.01) + V(0, 0.2, 0), CFrame.lookAt(Vector3.zero, out))
			at.name, at.finish, at.tones, at.line, at.far = "button", "matt", false, 0.026, true
			at.bind = act.button
			w:Put(button, at)
		end
		-- The long ear hangs over her right side.
		local own = { bind = "neck", home = "neck", finish = "matt", tones = false, line = 0.034, far = true }
		local function put(name: string, one: any, o: any?)
			local options = table.clone(own)
			options.name = name
			for k, v in o or {} do
				options[k] = v
			end
			w:Put(one, options)
		end
		local way = {
			head + V(0.6, 1.36, 0.12),
			head + V(1.12, 1.6, 0.12),
			head + V(1.64, 1.36, 0.12),
			head + V(2, 0.72, 0.14),
			head + V(2.2, -0.04, 0.15),
			head + V(2.26, -0.74, 0.14),
			head + V(2.2, -0.96, 0.12),
		}
		local flop = Act.swing(
			w,
			{ path = way, name = "ear", bones = 3, from = 0.12, stiff = 0.34, damp = 0.3, heavy = 0.6 }
		)
		local long = Tube.make(w, {
			path = way,
			wide = { 0.24, 0.33, 0.42, 0.5, 0.58, 0.58, 0.5 },
			flat = 0.98,
			sides = 12,
			rings = 12,
			blunt = true,
			colour = rose,
			up = V(0, 0, 1),
		})
		cut(long, function(_, _, _, nx, ny)
			return (-0.72 * nx - 0.7 * ny - 0.36) * 0.16
		end, mix(rose, 0xB23A7C, 0.42))
		for i, at in { V(2.02, 0.36, 0), V(2.12, -0.26, 0) } do
			for k, more in { 0.026, 0 } do
				cut(long, function(x, y, z, nx)
					-- On its front, its back and, seen from the side, on its outside.
					local u, v = if nx > 0.72 then z - head.Z - 0.14 else x - head.X - at.X, y - head.Y - at.Y
					local tilt = 0.12 * (if i == 1 then 1 else -1)
					u, v = u + v * tilt, v - u * tilt
					local bar = math.max(math.abs(v) - 0.05, math.abs(u) - 0.17)
					local post = math.max(math.abs(u) - 0.045, math.abs(v) - 0.17)
					return more - math.min(bar, post)
				end, if k == 1 then ink else thread)
			end
		end
		put("ear", long, { bind = flop })
		-- The torn one stands, and ends in a scrap of mint.
		local stub = Tube.make(w, {
			path = { head + V(-0.74, 1.34, 0.12), head + V(-0.94, 1.72, 0.12), head + V(-1.12, 2.08, 0.12) },
			wide = { 0.3, 0.32, 0.36 },
			flat = 0.66,
			sides = 10,
			rings = 5,
			blunt = true,
			colour = rose,
			up = V(0, 0, 1),
		})
		cut(stub, function(_, _, _, nx, ny)
			return (-0.72 * nx - 0.7 * ny - 0.3) * 0.16
		end, mix(rose, 0xB23A7C, 0.42))
		put("stub", stub, { bind = act.stub })
		local torn = { 0.1, -0.09, 0.05, -0.12, 0.08, -0.05, 0.11, -0.08, 0.04, -0.1, 0.09, -0.06 }
		local scrap = w.Loft.make({
			{ -0.16, 0.3, 0.2 },
			{ -0.08, 0.38, 0.26 },
			{ 0.2, 0.4, 0.27 },
			{ 0.5, 0.37, 0.25 },
			{ 0.44, 0.27, 0.16 },
			{ 0.22, 0.01, 0.01 },
		}, {
			sides = 12,
			colour = function(r)
				return if r >= 4 then mix(mint, 0x3E6E6C, 0.6) else mint
			end,
			crisp = 60,
			bottom = false,
			top = false,
			lift = function(degrees, r)
				return if r == 4 or r == 5 then torn[math.floor(degrees / 30 + 0.5) % 12 + 1] else 0
			end,
		})
		cut(scrap, function(x, y, _, nx)
			return if y > 0.42 then -0.1 else (-0.8 * nx - 0.42) * 0.14 + 0 * x
		end, mix(mint, 0x5E9A92, 0.5))
		local lie = CFrame.new(-1.16, 2.06, 0.12) * CFrame.Angles(0, 0, math.rad(62))
		local at = Small.at(w, V(0, 0, 0), lie)
		at.name, at.finish, at.tones, at.line, at.far = "scrap", "matt", false, 0.03, true
		at.bind = act.stub
		w:Put(scrap, at)
		local stitch = Small.bead(w, 0.055, thread, { sides = 5, rows = 3 })
		if not w.far then
			for i = -1, 1 do
				local p = Small.at(w, V(0, 0, 0), lie * CFrame.new(i * 0.2, -0.04, -0.27 + 0.03 * i * i))
				p.name, p.finish, p.tones, p.line, p.far = "stitch", "matt", false, 0.016, false
				p.bind = act.stub
				w:Put(w.Shape.new():Add(stitch, CFrame.identity):Scale(0.8, 2.2, 0.6), p)
			end
		end
	end,
}
