-- Bolster asleep, the first Hill of Toon Meadows. All: front +z, the ground at 0, 1 = 1 stud (Forms.luau puts the parts together).
local Form = require(script.Parent.Parent.Form)
local Forms = require(script.Parent.Parent.Forms)
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local GRASS, FRESH, DEEP, TRAIL = 0x63C945, 0x8FE055, 0x45AE40, 0xE8D49A
local FUR, CREAM, ROOT, PINK, STORM = 0xFFC038, 0xF8E3D2, 0xE8A02A, 0xE59AC8, 0x8463E0

local soft, toon = Skin.soft, Skin.toon

-- How far a place is from the middle of the path on his tail, in studs.
local function path(points: { { number } }, x: number, z: number): number
	local best = math.huge
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local dx, dz = b[1] - a[1], b[3] - a[3]
		local t = math.clamp(((x - a[1]) * dx + (z - a[3]) * dz) / (dx * dx + dz * dz), 0, 1)
		best = math.min(best, math.sqrt((x - a[1] - dx * t) ^ 2 + (z - a[3] - dz * t) ^ 2))
	end
	return best
end

-- asleep: both eyes shut. Otherwise he opens one.
local function head(lids: { number }, look: { number }?)
	return {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local skull = Shape.puff({
				{ 0, 30, 0, 36 },
				{ -26, 24, 8, 29 },
				{ 26, 24, 8, 29 },
				{ 0, 19, 27, 21 },
			}, { detail = 6, blend = 0.5, colour = FUR })
			-- Grass has grown over his head down to the brows, and moss down his cheeks; the muzzle is pale.
			skull:Split(function(x, y, z)
				return y
					- 50
					- math.max(0, z) * 0.1
					+ 4 * soft(x, z, 15, 3)
					+ math.max(0, math.abs(x) - 26) * 0.9
			end, GRASS)
			skull:Split(function(x, y, z)
				return if z < 14 then -1 else 1 - math.sqrt((x / 22) ^ 2 + ((y - 9) / 14) ^ 2)
			end, CREAM)
			-- The marks of the storm on his brow, as he wears them on his feet: three bolts, laid on the skin.
			local plain = skull:Clone()
			for _, side in { -1, 0, 1 } do
				local points = {}
				for i, bend in { 0, 2.6, -1.2, 1.4 } do
					local y = 37 + i * 4.2
					local x = side * (8.5 + i * 1.1) + (if side == 0 then 1 else side) * bend
					local z = plain:Front(x, y)
					if z then
						table.insert(points, { x, y, z - 0.6 })
					end
				end
				if #points > 2 then
					skull:Add(Shape.tube(points, function(t)
						return 1 + 1.3 * t
					end, { sides = 4, colour = STORM }))
				end
			end
			-- His hair: tall grass that stands up between the ears.
			for i, spike in
				{
					{ -17, 55, 6, 24, 30 },
					{ -7, 60, 12, 30, 12 },
					{ 4, 61, 10, 34, -6 },
					{ 15, 57, 7, 26, -26 },
					{ -12, 58, -8, 24, 18 },
					{ 9, 59, -10, 28, -16 },
				}
			do
				local blade = Shape.lathe(
					{ { 0, spike[4], true }, { 4.4, spike[4] * 0.4 }, { 7.6, -3 }, { 0, -7 } },
					{ sides = 6, smooth = 1, colour = if i % 2 == 0 then FRESH else GRASS }
				)
				skull:Add(blade:Turn(12, 0, spike[5]), spike[1], spike[2], spike[3])
			end
			return toon(make, skull, 70, 0.7, {
				y = 28,
				size = 19,
				apart = 1.02,
				mouth = "smile",
				wide = 0.95,
				nose = { colour = 0xFF8FA8, wide = 0.6, tall = 0.5, deep = 0.55 },
				cute = true,
				iris = 0xF2A21E,
				lid = lids[1],
				one = { lid = lids[2] },
				look = look,
				cheeks = 0xFF9E7A,
				skin = FUR,
				cell = 1.2,
			}, function(x, y, z, colour) -- his lip belongs to the muzzle
				local low = y < 24 and z > 14 and (x / 23) ^ 2 + ((y - 9) / 15) ^ 2 < 1
				return if low and colour == FUR then CREAM else nil
			end)
		end,
	}
end

return {
	["toon/bolster_body"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local form = Forms.bolster :: Any
			local Colour = Shape.Colour
			local tail = form.ridges[1]
			local body = Form.mesh(Shape, form, {
				x = form.middle[1],
				z = form.middle[2],
				rings = 16,
				sides = 50,
				colour = function(_, y)
					return if y > 34
						then Colour.mix(GRASS, FRESH, math.clamp((y - 50) / 70, 0, 0.6))
						else GRASS
				end,
			})
			body:Split(function(x, y, z)
				return math.min(soft(x + z * 0.4, z, 34, 2) - 0.36, y - 24)
			end, DEEP)
			-- Where the blanket of grass ends his fur looks out, with scallops like a cloth.
			body:Split(function(x, y, z)
				return 18 + 4 * soft(x, z, 24, 8) + 5 * Skin.scallop(x, z, 5) - y
			end, FUR)
			-- And the zigzag he wears round his chest runs round his foot.
			body:Split(function(x, y, z)
				local saw = math.abs((math.atan2(z, x) / math.pi * 11) % 2 - 1)
				return 3 + 7 * saw - y
			end, STORM)
			body:Split(function(x, y, z)
				return math.min(z - 46, x - 40, 40 - y) -- the tip of his tail has none
			end, CREAM)
			body:Split(function(x, _, z)
				return 4.6 + soft(x, z, 11, 5) - path(tail.points, x, z)
			end, TRAIL)
			return toon(make, body, 120, 0.7)
		end,
	},
	["toon/bolster_head"] = head({ 1, 1 }),
	["toon/bolster_head_peek"] = head({ 0.1, 1 }, { 0.3, -0.2 }),
	["toon/bolster_head_awake"] = head({ 0.05, 0.05 }),
	-- Its root at the origin, so that it can turn there.
	["toon/bolster_ear"] = function(make: Any)
		local Shape = make.Shape
		local ear = Shape.lathe(
			{ { 0, 44, true }, { 9, 28 }, { 18, 8 }, { 20, -5 }, { 0, -12 } },
			{ sides = 10, smooth = 2, colour = GRASS }
		)
		ear:Scale(1.1, 1, 0.6)
		ear:Split(function(_, y)
			return y - 31
		end, ROOT)
		local inner = Shape.lathe(
			{ { 0, 34, true }, { 6, 21 }, { 12, 4 }, { 0, -4 } },
			{ sides = 10, smooth = 1, colour = PINK }
		)
		ear:Add(inner:Scale(1.05, 1, 0.5), 0, 0, 6)
		return toon(make, ear, 40, 0.7)
	end,
	["toon/bolster_paw"] = function(make: Any)
		local Shape = make.Shape
		local paw = Shape.ball(Vector3.new(36, 24, 50), 4, 2.4):Paint(FUR):Move(0, 11, 0)
		for i = -1, 1 do
			paw:Add(Shape.ball(Vector3.new(13, 14, 15), 3):Paint(CREAM), i * 11, 8, 20 - math.abs(i) * 3)
		end
		return toon(make, paw, 40, 0.7)
	end,
	-- Fur that stands up where it itches, 10 high; as many as are left say how much there is to do.
	["toon/bolster_tuft"] = function(make: Any)
		local Shape = make.Shape
		local tuft = Shape.new()
		for i, blade in { { 0, 10, 0 }, { -2.4, 7.4, 24 }, { 2.4, 7.8, -22 }, { 0.6, 6, 6 } } do
			local one = Shape.lathe(
				{ { 0, blade[2], true }, { 1.3, blade[2] * 0.45 }, { 1.7, -1 }, { 0, -1.4 } },
				{ sides = 5, smooth = 1, colour = FUR }
			)
			one:Split(function(_, y)
				return y - blade[2] * 0.62
			end, if i == 1 then STORM else CREAM)
			tuft:Add(one:Turn(if i == 4 then 24 else 0, 0, blade[3]), blade[1], 0, if i == 4 then 1.6 else 0)
		end
		return toon(make, tuft, 10, 0.4)
	end,
	-- What lived in his trees. 7 from tip to tip, front +z.
	["toon/bolster_bird"] = function(make: Any)
		local Shape = make.Shape
		local bird = Shape.ball(Vector3.new(1.7, 1.6, 2.8), 2):Paint(0xFFFFFF)
		for _, side in { -1, 1 } do
			local wing = Shape.slab(
				{ { 0, -0.9 }, { 3.4, -0.3 }, { 3.2, 0.5 }, { 0, 1 } },
				0.3,
				{ colour = 0x8FD8FF }
			)
			bird:Add(wing:Turn(-90, 0, 0):Scale(side, 1, 1):Turn(0, 0, side * 24), side * 0.5, 0.3, 0)
		end
		bird:Add(
			Shape.lathe({ { 0, 1, true }, { 0.35, 0 } }, { sides = 5, colour = 0xFFA63D }):Turn(90, 0, 0),
			0,
			0,
			1.3
		)
		return toon(make, bird, 6, 0.16)
	end,
	-- What is left where a Hill lay: earth, roots, and a rim of torn grass.
	["toon/hill_hole"] = function(make: Any)
		local Shape = make.Shape
		local hole = Shape.lathe(
			{ { 0, 0.5 }, { 40, 0.6 }, { 66, 1 }, { 78, 5 }, { 88, 3.4 }, { 96, -1 } },
			{ sides = 26, colour = 0xA8683A }
		)
		hole:Split(function(x, y, z)
			return y - 3.2 + soft(x, z, 13, 4) * 1.4
		end, GRASS)
		hole:Split(function(x, _, z)
			return soft(x, z, 17, 9) - 0.4 - math.max(0, math.sqrt(x * x + z * z) - 60)
		end, 0x8A5230)
		for i = 0, 6 do
			local a = i * 0.9 + 0.3
			local c, s = math.cos(a), math.sin(a)
			hole:Add(Shape.tube({
				{ c * 80, 3, s * 80 },
				{ c * 66, 5, s * 66 },
				{ c * 54, 1.5, s * 54 + 5 },
				{ c * 46, 0, s * 46 },
			}, function(t)
				return 2.6 - t * 2
			end, { sides = 5, smooth = 2, colour = 0xD9A066 }))
		end
		return toon(make, hole, 90, 0.6)
	end,
}
