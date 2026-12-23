--!native
-- A pyjama hood that is the head of a monster: felt teeth around the face, two sleepy eyes on top, soft plates down the back.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Hood = require(Build.Hood)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)

return {
	id = "terrorhood",
	slot = "hat",
	name = "Sleepy Monster Hood",
	set = "tinyterror",
	tier = 3,
	channels = { "main", "second", "accent" },
	make = function(w)
		Painted(w)
		local c, head = w.colours, w.M.head
		local form = w.Field.join(
			0.5,
			w.Field.egg(0, 0.3, 0.02, 1.36, 1.2, 1.36),
			w.Field.egg(0, -0.44, 0.08, 1.58, 0.66, 1.22)
		)
		Press(w, function(a, b, z)
			if z < -0.55 then
				-- The fringe makes room for the teeth.
				return if b > 0.58 then math.sqrt(a * a + b * b + z * z) - 1.13 else -1
			end
			return form(a, b, z) + 0.16
		end)
		local dusk = w.Colour.mix(c.main, 0x1C8A78, 0.42)
		local shape, rim = Hood.make(w, {
			form = form,
			from = { 0, -0.08, 0.1 },
			open = function(way)
				-- High over the brows, narrow under the chin.
				local k = math.cos(math.rad(way))
				return if k > 0 then 57 - 11 * k else 57 - 4 * k * k
			end,
			columns = 24,
			rows = 6,
			lining = 0.34,
			thick = 0.12,
			colour = c.main,
			inner = w.Colour.mix(c.main, 0x14504E, 0.62),
		})
		w.Cut.split(shape, function(x, y, z, nx, ny)
			-- Folds of plush: shade below, and dents at the cheeks.
			local a, b = math.abs(x - head.X), y - head.Y
			local low = (-0.8 * ny - 0.3 * nx - 0.34) * 0.5
			local dent = 0.02
				- math.abs(a - 1.12 - 0.28 * math.sin((b + 0.9) * 2.2))
				- math.max(b + 0.12, 0)
				- math.max(-0.95 - b, 0)
			return math.max(low, if z > 0.2 then dent else -1)
		end, dusk)
		w:Put(
			shape,
			{ name = "hood", bind = "neck", home = "neck", finish = "matt", line = 0.032, far = true }
		)
		-- Teeth of felt: little cushions, their points to the middle.
		local outline = {
			{ -0.1, 0.13 },
			{ -0.17, 0.02 },
			{ -0.12, -0.12 },
			{ 0, -0.2 },
			{ 0.12, -0.12 },
			{ 0.17, 0.02 },
			{ 0.1, 0.13 },
			{ 0, 0.16 },
		}
		local tooth = Small.plate(w, outline, {
			rings = 2,
			middle = { 0, 0 },
			colour = c.second,
			back = false,
			front = function(s)
				return -0.15 * (1 - s ^ 2.2) ^ 0.5
			end,
		})
		local cream = w.Colour.mix(c.second, 0xC89A7A, 0.42)
		local WAYS = { -56, -34, -12, 11, 33, 56, 78, 100, 121, 142, 163, 184, 205, 226, 247, 268, 287 }
		for i, way in WAYS do
			local at = rim(way, 0.02)
			local a = math.rad(way)
			local size = 0.96 + 0.12 * math.sin(i * 2.7)
			local own = w.Shape.new():Place(tooth, size, w.Shape.components(CFrame.identity))
			-- Shade on the side that looks down, wherever that is after the turn.
			w.Cut.split(own, function(x, y)
				return -(y * math.cos(a) - x * math.sin(a)) - 0.4 * (x * math.cos(a) + y * math.sin(a)) - 0.1
			end, cream)
			local place = Small.at(
				w,
				at - head - V(math.sin(a), math.cos(a), 0) * 0.07,
				CFrame.Angles(0, 0, -a) * CFrame.Angles(math.rad(-14), 0, 0)
			)
			place.name, place.finish, place.tones, place.line = "teeth", "matt", false, 0.024
			w:Put(own, place)
		end
		-- The eyes: half asleep.
		local eye = Small.ball(w, 0.38, c.second, { sides = 11, rows = 6, front = 0.96 })
		w.Cut.split(eye, function(x, y, z)
			return if z > 0 then -0.2 else 0.17 - math.sqrt((x + 0.05) ^ 2 * 0.8 + (y - 0.02) ^ 2)
		end, 0x1C1626)
		w.Cut.split(eye, function(_, y, z)
			-- The lid hangs half over it, all behind is fur too.
			return math.max(y - 0.035, z - 0.06)
		end, c.main)
		w.Cut.split(eye, function(_, y, z)
			return if z > 0.06 then -0.2 else 0.016 - math.abs(y - 0.03)
		end, w.Colour.mix(c.main, 0x10303A, 0.8))
		for s = -1, 1, 2 do
			local place = Small.at(
				w,
				V(0.66 * s, 1.3, -0.52),
				CFrame.Angles(math.rad(-8), math.rad(-14 * s), math.rad(-7 * s))
			)
			place.name, place.finish, place.line, place.far = "eye", "matt", 0.03, true
			w:Put(eye, place)
		end
		-- Soft plates from the crown down the back: eggs of felt.
		local one = Small.ball(w, 0.4, c.accent, { sides = 8, rows = 6, flat = 1.35, front = 0.9 })
		w.Cut.split(one, function(x, y)
			return -0.1 - x * 0.7 - y * 0.55
		end, w.Colour.mix(c.accent, 0xE0601C, 0.7))
		for i, up in { 74, 45, 17, -11 } do
			local e = math.rad(up)
			local way = V(0, math.sin(e), math.cos(e))
			local r = 1.6
			for _ = 1, 30 do
				r -= form(0, way.Y * r, 0.1 + way.Z * r) * 0.8
			end
			-- It stands in the middle plane: its broad side looks to the side.
			local at = V(0, way.Y * (r + 0.12), 0.1 + way.Z * (r + 0.12))
			local place = Small.at(w, at, CFrame.fromMatrix(Vector3.zero, V(0, -way.Z, way.Y), way))
			local size = 1.12 - 0.09 * i
			place.name, place.finish, place.line, place.far = "plate", "matt", 0.03, i < 3
			w:Put(w.Shape.new():Place(one, size, w.Shape.components(CFrame.identity)), place)
		end
	end,
}
