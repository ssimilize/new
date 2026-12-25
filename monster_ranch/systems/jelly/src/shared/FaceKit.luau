--[[
	Medusa's features, as large as they are (shared/Face says where they stand). y is up; an eye and a lid look to +z; the mouths lie on
	her skin with the middle of the hole at the origin, chin to -z.
]]
local Face = require(script.Parent.Face)
local Goo = require(game:GetService("ReplicatedStorage").Systems.WorldJelly.Goo)

type Any = any

local V = Vector3.new
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local R = Face.R
local PINK, LIP, LASH, SHADOW = 0xFF8CCB, 0xFF7CC2, 0x7A3A8C, 0xC79CFF
local BERRY = 0x5A1048
local DUSK = 0.66 -- as her heart (world_jelly/Kit/floor): what lies on her shines at night as she does, or it would be a grey patch

-- A round piece of the skin of a ball, its middle to +z: `wide` degrees from the middle to its edge.
local function cap(Shape: Any, r: number, wide: number, colour: Any, sides: number): Any
	local rows = {} -- from the middle outwards: an open lathe has its outside there
	for k = 0, 5 do
		local a = rad(wide * k / 5)
		table.insert(rows, { sin(a) * r, cos(a) * r })
	end
	table.insert(rows, { sin(rad(wide)) * (r - 1), cos(rad(wide)) * (r - 1) })
	return Shape.lathe(rows, { sides = sides, colour = colour, soft = 180, open = true }):Turn(90, 0, 0)
end

-- Her skin around the mouth, from the middle of the hole.
local function skin(x: number, z: number): number
	return Face.skin(x, z + Face.MOUTH.Z) - Face.MOUTH.Y
end

-- The laugh: round below, a soft hollow above, the corners up. How far the rim is from the middle of the hole.
local WIDE = 32
local function laugh(a: number): number
	local dx, dz = sin(a), cos(a)
	local r = 12
	while r < 60 do
		local x, z = dx * r, dz * r
		local p = math.abs(x) / WIDE
		if p >= 1 or z > 13 + 8 * p * p or z < 21 * p ^ 4 - 25 * math.sqrt(1 - p ^ 3) then
			break
		end
		r += 0.25
	end
	return r
end
local function round(a: number): number
	return 15.5 + 0.8 * cos(2 * a)
end

-- The colour the bell has there (world_jelly/Kit/floor), so that nobody sees where one ends.
local function own(mix: Any, x: number, z: number): Any
	local y = -(z + Face.MOUTH.Z)
	local far, a = math.sqrt(x * x + y * y), math.atan2(-y, x)
	local ray = 0.5 + 0.5 * cos(a * 16)
	local tone = mix(0xFF5FB4, 0xFF9AD2, ray * math.clamp(far / 90, 0, 1) * 0.8)
	return mix(tone, 0xFFD0EA, math.clamp((far - 96) / 26, 0, 1) ^ 1.5)
end

-- A mouth: the skin swells around it like the muzzle of a kitten, a thin lip of the same jelly, the gullet, a tongue.
local function mouth(make: Any, rim: (number) -> number, corner: number, tongue: { number }): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local rims = {}
	for k = 0, 48 do -- the corners soft
		local a, sum = k / 48 * 2 * pi, 0
		for i = -2, 2 do
			sum += rim(a + i * 0.09)
		end
		rims[k] = sum / 5
	end
	local function far(u: number): number
		local k = math.clamp(u, 0, 1) * 48
		local low = math.floor(k)
		return rims[low] + (rims[math.min(low + 1, 48)] - rims[low]) * (k - low)
	end
	local function up(x: number): number
		return corner * (math.abs(x) / WIDE) ^ 3
	end
	local function ring(
		from: (number) -> number,
		to: (number) -> number,
		high: (number) -> number,
		cells: number,
		colour: Any,
		flat: boolean? -- its outer edge lies on her skin again
	): Any
		return Shape.sheet(1, 1, {
			cells = { 48, cells },
			thick = 0.8,
			colour = colour,
			at = function(u, v)
				local a, r0, r1 = -u * 2 * pi, from(1 - u), to(1 - u)
				local r = r0 + (r1 - r0) * v
				local x, z = sin(a) * r, cos(a) * r
				return x, skin(x, z) + high(v) + up(x) * (if flat then (1 - v) ^ 2 else 1), z
			end,
		}):Soft(180)
	end
	local out = ring(far, function(u)
		return far(u) + 17
	end, function(v)
		return 6.4 * (0.5 + 0.5 * cos(v * pi)) - 9 * v ^ 3 -- it goes under, into the heart: her skin is clear
	end, 10, PINK, true)
	out:Paint(function(x, _, z)
		return own(mix, x, z)
	end)
	-- Inside: a bowl of dark berry, closed, so that nobody sees through her. Round the way of the bell (radius 17) it stays over her skin.
	local throat = Shape.sheet(1, 1, {
		cells = { 48, 12 },
		thick = 0.8,
		colour = BERRY,
		at = function(u, v)
			local turn = 0.5 - u * 1.02 -- it closes over itself, under the tongue
			local a = turn * 2 * pi
			local edge = far(turn % 1)
			local r = edge * math.max(v, 0.02)
			local x, z = sin(a) * r, cos(a) * r
			local down = 4.2 * (1 - v ^ 3) + 13 * math.max(0, 1 - (r / 16.5) ^ 2) ^ 0.8 * (1 - v ^ 6)
			return x, skin(x, z) + 5.6 - down + up(x) * v * v, z
		end,
	}):Soft(180)
	throat:Paint(function(x, _, z)
		local r = math.sqrt(x * x + z * z) / far(math.atan2(-x, z) % (2 * pi) / (2 * pi))
		return mix(BERRY, 0xA02A72, math.clamp((r - 0.45) / 0.55, 0, 1) ^ 1.4)
	end)
	out:Add(throat)
	-- The tongue: a cushion, darker towards the gullet.
	local wide, long, z0 = tongue[1], tongue[2], tongue[3]
	local soft = Shape.ball(V(wide, 9, long), 4):Soft(180)
	soft:Paint(function(_, _, z)
		return mix(0xFF9CC4, 0xF0609C, math.clamp(z / long + 0.5, 0, 1) ^ 1.5)
	end)
	out:Add(soft, 0, skin(0, z0) + 0.6, z0)
	local lip = {}
	for k = 1, 48 do
		local a = (k - 1) / 48 * 2 * pi
		local r = rims[k - 1] + 0.6
		local x, z = sin(a) * r, cos(a) * r
		lip[k] = { x, skin(x, z) + 7 + up(x), z }
	end
	out:Add(Shape.tube(lip, 3.1, { closed = true, sides = 9, smooth = 1, colour = LIP, soft = 180 }))
	return out
end

return {
	["jelly/face_eye"] = function(make: Any)
		local Shape = make.Shape
		local mix = Shape.Colour.mix
		local eye = Shape.ball(R * 2, 4):Soft(180)
		eye:Paint(function(_, _, z)
			return mix(0xD9C4FF, 0xFFFFFF, math.clamp(z / R + 0.35, 0, 1))
		end)
		local iris = cap(Shape, R + 0.4, 43, 0x25C9D6, 34)
		iris:Paint(function(x, y)
			local r = math.sqrt(x * x + y * y) / (R * sin(rad(43)))
			local tone = mix(0x25C9D6, 0x9CFFE9, math.clamp(-y / R * 1.6, 0, 1))
			return mix(tone, 0x0B6FA0, math.clamp((r - 0.78) / 0.2, 0, 1))
		end)
		eye:Add(iris)
		eye:Add(cap(Shape, R + 0.8, 30, 0x3A1452, 30))
		eye:Add(cap(Shape, R + 1.3, 11.5, 0xFFFFFF, 20):Turn(-16, -14, 0))
		eye:Add(cap(Shape, R + 1.3, 5.5, 0xFFFFFF, 14):Turn(15, 14, 0))
		return { make.Craft.piece(eye, "SmoothPlastic", { reflectance = 0.08 }) }
	end,

	-- The upper lid: half a ball, its rim in the plane y = 0, five lashes at the front. At rest it lies back over the eye like a hood.
	["jelly/face_lid"] = function(make: Any)
		local Shape = make.Shape
		local mix = Shape.Colour.mix
		local r = R + 2.8
		local rows = {}
		for k = 0, 8 do
			local a = (1 - k / 8) * pi / 2
			rows[k + 1] = { cos(a) * r, sin(a) * r }
		end
		local lid = Shape.lathe(rows, { sides = 28, colour = PINK, soft = 180, open = true })
		lid:Paint(function(_, y, z)
			return mix(SHADOW, PINK, math.clamp(y / 15 + (if z < 0 then 1 else 0), 0, 1))
		end)
		local line = {}
		for k = 0, 14 do
			local a = rad(-96 + 192 * k / 14)
			line[k + 1] = { sin(a) * r, 0, cos(a) * r }
		end
		lid:Add(Shape.tube(line, function(t)
			return 0.8 + 1.4 * sin(t * pi)
		end, { sides = 6, smooth = 1, cap = "round", colour = LASH }))
		for k = -2, 2 do
			local a = rad(k * 23)
			local long = 14 - math.abs(k) * 1.5
			local dx, dz = sin(a), cos(a)
			local function at(out: number, up: number): { number }
				local b = a + rad(k * 5) * out -- they fan out
				return { dx * r + sin(b) * out * long, up * long, dz * r + cos(b) * out * long }
			end
			lid:Add(Shape.tube({ at(-0.1, 0), at(0.45, 0.08), at(0.85, 0.36), at(1.02, 0.8) }, function(t)
				return 2.7 - 1.6 * t
			end, { sides = 6, smooth = 2, cap = "round", colour = LASH }))
		end
		return { make.Craft.piece(lid, "SmoothPlastic", { reflectance = 0.06, dusk = DUSK }) }
	end,

	-- Behind an eye, where a lid that is down does not reach.
	["jelly/face_hood"] = function(make: Any)
		local Shape = make.Shape
		local rows = {}
		for k = 0, 6 do
			local a = (1 - k / 6) * pi / 2
			rows[k + 1] = { cos(a) * (R + 1.6), sin(a) * (R + 1.6) }
		end
		return {
			make.Craft.piece(
				Shape.lathe(rows, { sides = 24, colour = PINK, soft = 180, open = true }),
				"SmoothPlastic",
				{ reflectance = 0.06, dusk = DUSK }
			),
		}
	end,

	-- A cheek is no pad: a light that lies in the jelly, soft towards its edge. Eight faint skins over each other, each a little smaller.
	["jelly/face_cheek"] = function(make: Any)
		local Shape = make.Shape
		local middle = Face.CHEEKS[2]
		local pieces = {}
		for n = 0, 7 do
			local wide = 1.22 * math.acos(1 - 2 * (7.5 - n) / 8) / pi -- a bell curve, so that no edge is seen
			local spot = Shape.sheet(1, 1, {
				cells = { 24, 3 },
				thick = 0.12,
				colour = 0xFF4796,
				at = function(u, v)
					local a = -u * 2 * pi
					local x, z = sin(a) * 19 * wide * v, cos(a) * 14 * wide * v
					return x, Face.skin(x + middle.X, z + middle.Z) - middle.Y + 0.5 + n * 0.08, z
				end,
			}):Soft(180)
			pieces[n + 1] = make.Craft.piece(spot, "Neon", { transparency = 0.91 })
		end
		return pieces
	end,

	["jelly/face_nose"] = function(make: Any)
		local Shape = make.Shape
		local nose = Shape.ball(V(19, 13, 15), 4):Paint(0xFF6FB6):Soft(180)
		nose:Add(Shape.ball(V(5.4, 2, 3.6), 2):Paint(0xFFFFFF), -3.4, 5.4, -1.6)
		return { make.Craft.piece(nose, "SmoothPlastic", { reflectance = 0.06, dusk = DUSK }) }
	end,

	-- A small round O, for whatever bubble comes out of it.
	["jelly/face_o"] = function(make: Any)
		return {
			make.Craft.piece(
				mouth(make, round, 0, { 15, 10, -7 }),
				"SmoothPlastic",
				{ reflectance = 0.06, dusk = DUSK }
			),
		}
	end,

	-- She laughs, and one sees that she has one tooth.
	["jelly/face_laugh"] = function(make: Any)
		local out = mouth(make, laugh, 4, { 31, 19, -12 })
		local x, z = 6.5, 11.6
		out:Add(
			make.Shape
				.box(V(6.4, 6, 4.6), { round = 2.1, steps = 3, cells = 2, colour = Goo.CREAM })
				:Turn(0, 0, 4),
			x,
			skin(x, z) + 5.4,
			z
		)
		return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.06, dusk = DUSK }) }
	end,

	-- One of the scallops of her hem, 56 along it, to be looked into. They swell one after the other.
	["jelly/face_hem"] = function(make: Any)
		local Shape = make.Shape
		local lobe = Shape.ball(V(58, 21, 34), 4, 2.2):Soft(180)
		lobe:Paint(function(_, y, z)
			return Shape.Colour.mix(0xFF8CCB, 0xFFE3F4, math.clamp((z + 4) / 20 - y / 40, 0, 1))
		end)
		local pieces = Goo.clear(
			make,
			lobe,
			nil,
			{ unit = 40, clear = 0.45, glow = 0xFFC4E8, gloss = 2, bubbles = 3, wobble = 0 }
		)
		pieces[1].dusk = 0.5
		return pieces
	end,
}
