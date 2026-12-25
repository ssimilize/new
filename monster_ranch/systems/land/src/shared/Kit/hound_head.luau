-- The head of the dog of Toon Meadows from behind and from the side: a ruff of fat locks over the back of his skull, a cowlick, and ears that
-- hang like leaves. In the measure of his head (world_toon toon/dog_head: the ground at 0, front +z, the skull 170 across); client/Hound
-- lays them on it.
local Lock = require(script.Parent.Parent.Lock)

local BROWN = { 0xA9632F, 0xD8924E, 0x74401C, 0x86491F }
local HONEY = { 0xF3B863, 0xFFE2A6, 0xA8662F, 0xD3904A }
local CREAMY = { 0xFFC87C, 0xFFEFCB, 0xA8662F, 0xD3904A }
local MIDDLE, SKULL = Vector3.new(0, 86, 2), Vector3.new(87, 86, 88)

local function toward(up: number, around: number): Vector3
	up, around = math.rad(up), math.rad(around)
	return Vector3.new(math.sin(around) * math.cos(up), math.sin(up), -math.cos(around) * math.cos(up))
end

local function vary(a: number, b: number): number
	return math.clamp(math.noise(a * 3.71, b * 5.13, 2.6) * 1.8, -1, 1)
end

return {
	["toon/hound_ruff"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			-- { how high it begins, how far around on either side, from lock to lock, length, width, over the row below, colours }
			for n, row in
				{
					{ -8, 102, 34, 62, 62, 0, CREAMY },
					{ 26, 85, 34, 66, 62, 5, HONEY },
					{ 60, 72, 48, 74, 72, 9, BROWN },
				}
			do
				local count = math.floor(2 * row[2] / row[3] + 0.5)
				for i = 0, count do
					local v = vary(i, n)
					local around = -row[2] + i * row[3] + 3 * v
					local long, wide = row[4] * (1 + 0.1 * v), row[5] * (1 + 0.12 * vary(i + 7, n))
					if n == 1 then
						Lock.under(
							out,
							Lock.ball(
								MIDDLE,
								SKULL,
								toward(row[1], around + row[3] / 2),
								long,
								wide,
								{ fat = 1.6 }
							),
							0xDE9A50
						)
					end
					local at = Lock.ball(MIDDLE, SKULL, toward(row[1], around), long, wide, {
						fat = 1.7,
						lift = row[6],
						lean = 0.0022 * vary(i, n + 3) * long,
					})
					Lock.curl(out, at, row[7])
				end
			end
			out:Soft(62):Calm(0.75)
			-- Three tufts that no brush has ever laid down.
			for _, at in { { -18, -14, -36, 20, 15 }, { 3, -4, 6, 28, 18 }, { 21, -18, 44, 19, 14 } } do
				local x, z, way, tall, thick = at[1], at[2], math.rad(at[3]), at[4], at[5]
				local side = math.sin(way) * tall
				out:Add(Shape.tube({
					{ x, 160, z },
					{ x + side * 0.25, 160 + tall * 0.55, z - 4 },
					{ x + side * 0.8, 160 + tall * 0.95, z - tall * 0.35 },
					{ x + side * 1.35, 160 + tall * 0.9, z - tall * 0.8 },
				}, function(t)
					return thick * (1.25 - 0.8 * t) * math.min(1, math.sqrt(math.max(0.01, (1 - t) * 6)))
				end, { sides = 9, smooth = 3, colour = 0xC07A3C, soft = 180 }))
			end
			return make.Craft.toon(
				out,
				{ unit = 60, line = 1.5, strokes = 0, shine = false, shade = 0.2, treads = 0.6 }
			)
		end,
	},
	-- An ear, 156 long: hangs from 0 along -y, the side one sees +z. Narrow where it grows, broad and round where it ends.
	["toon/hound_ear"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local function broad(v: number): number -- half its width, v = 0 at its root to 1
				local neck = 22 + 27 * math.sin(math.clamp(v / 0.72, 0, 1) * math.pi / 2) ^ 1.5
				return if v < 0.72 then neck else 49 * math.sqrt(math.max(0, 1 - ((v - 0.72) / 0.28) ^ 2))
			end
			local function bow(x: number, v: number): number -- it falls outwards, and its edges roll in
				return 15 * math.sin(v * 2.6) + 34 * v ^ 4 - 0.0045 * x * x
			end
			local profile = { { 0, 9 }, { 13, 6 } }
			for i = 0, 16 do
				local v = if i < 11 then i / 11 * 0.72 else 0.72 + 0.28 * math.sin((i - 11) / 5 * math.pi / 2)
				table.insert(profile, { broad(v), -156 * v })
			end
			local ear = Shape.lathe(profile, { sides = 16, smooth = 1, soft = 180, colour = 0xB4703A })
			ear:Scale(1, 1, 0.27)
			ear:Warp(function(x, y, z)
				return x, y, z + bow(x, math.clamp(-y / 156, 0, 1))
			end)
			ear:Paint(function(_, y)
				return Shape.Colour.mix(0xA25F2E, 0xCB8447, math.clamp(-y / 150, 0, 1))
			end)
			-- three locks lie on it, one over two
			local locks = Shape.new()
			for _, at in { { 22, 74, 72, 42, 0 }, { -22, 78, 74, 42, 0 }, { 0, 26, 74, 52, 4 } } do
				Lock.curl(locks, {
					long = at[3],
					wide = at[4],
					fat = 1.15,
					lift = at[5],
					put = function(share: number, side: number, off: number): (number, number, number)
						local x, v = at[1] + side * at[4], (at[2] + share * at[3]) / 156
						local half = broad(math.clamp(v, 0, 0.995))
						local top = 0.27 * math.sqrt(math.max(0, half * half - x * x))
						return x, -156 * v, top + bow(x, v) + off
					end,
				}, { 0xB06B37, 0xD8924E, 0x74401C, 0x86491F })
			end
			ear:Add(locks:Soft(62):Calm(0.7))
			return make.Craft.toon(
				ear,
				{ unit = 60, line = 1.5, strokes = 0, shine = false, shade = 0.22, treads = 0.6 }
			)
		end,
	},
}
