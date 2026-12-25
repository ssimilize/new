--[[
	What Jelly Lagoon stands on: a jellyfish as large as a village. Drawn lying on her back, so to say: her upper side looks to +z,
	her mouth is at y = -91; the place turns her over (client/Medusa.luau). From below one sees rays of light, four lit rings
	and all that hangs from her; from above her face, and the way goes through her mouth.
]]
local Goo = require(script.Parent.Parent.Goo)

local TAU = 2 * math.pi
local RIM, HIGH = 124, 30
local HOLE = { y = -91, radius = 17 } -- also in client/Medusa
local SKIN, DEEP, PALE = 0xFF5FB4, 0xB43BD8, 0xFFD0EA

-- The dome: how high the skin stands over a spot. Round over the rim and down.
local function dome(x: number, y: number): number
	local r = math.sqrt(x * x + y * y) / RIM
	return HIGH * (1 - r ^ 2.4) - 9 * math.max(0, r - 0.86) / 0.14
end

-- Scallops: her rim is a skirt.
local function edge(a: number): number
	return RIM * (1 + 0.035 * math.abs(math.sin(a * 8)))
end

local function reach(turn: number): number
	local dx, dy = math.sin(turn), math.cos(turn)
	local r = HOLE.radius
	while r < 260 do
		local x, y = dx * r, HOLE.y + dy * r
		if math.sqrt(x * x + y * y) > edge(math.atan2(y, x)) then
			break
		end
		r += 1
	end
	return r
end

-- The end of an arm goes on into a question mark: round to the side it came from, `up` of it out of the plane of the arm.
local function curl(points: { any }, wide: number, up: number)
	local last = points[#points]
	local x, y, z = last[1], last[2], last[3]
	local side = if x >= points[#points - 1][1] then -1 else 1
	local flat = math.sqrt(1 - up * up)
	for step = 1, 13 do
		local k = step * 7 / 13
		local a = k / 7 * 4.7
		local r = wide * (1 - 0.075 * k)
		local over = wide - math.cos(a) * r - 0.075 * k * wide * 0.4
		table.insert(points, { x + side * flat * over, y - math.sin(a) * r, z + up * over })
	end
end

return {
	["jelly/bell"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mix = Shape.Colour.mix
			local bell = Shape.sheet(1, 1, {
				cells = { 34, 6 },
				thick = 9,
				colour = SKIN,
				at = function(u, v)
					local turn = (u + 0.5) * TAU -- its seam runs from the mouth to the chin, not over her brow
					local far = HOLE.radius + (reach(turn) - HOLE.radius) * v ^ 1.25
					local x, y = math.sin(turn) * far, HOLE.y + math.cos(turn) * far
					return x, y, dome(x, y)
				end,
			}):Soft(180)
			bell:Paint(function(x, y, _, _, _, nz)
				local r, a = math.sqrt(x * x + y * y), math.atan2(y, x)
				if nz < 0 then
					-- Below: deep in the middle, and light towards the skirt.
					return mix(DEEP, 0xFF7FCB, math.clamp((r - 30) / 90, 0, 1) ^ 1.4)
				end
				-- Above: sixteen soft rays, her rim nearly white.
				local ray = 0.5 + 0.5 * math.cos(a * 16)
				local tone = mix(SKIN, 0xFF9AD2, ray * math.clamp(r / 90, 0, 1) * 0.8)
				return mix(tone, PALE, math.clamp((r - 96) / 26, 0, 1) ^ 1.5)
			end)
			local pieces = Goo.deep(make, bell, nil, {
				unit = 120,
				gap = 3.4,
				shift = { 0, 0, -3.4 }, -- one walks on her skin (Place.face of system jelly), the heart lies below
				glow = 0xFF9AD2,
				bubbles = 34,
				dusk = 0.66, -- she is pale and as wide as a square: more would be a lamp, less is no light at all
				wobble = 0,
				face = {
					cute = true,
					cell = 1,
					sides = 16,
					y = -40,
					size = 27,
					apart = 1.12,
					mouth = false,
					iris = 0x25C9D6,
					pupil = 0.66,
					cheeks = 0xFF3D8E,
					lid = 0.04,
					skin = SKIN,
				},
			})
			local out = pieces[1].shape
			-- Lips, wet, around the way.
			local lips = Shape.tube(
				Goo.arc(26, function()
					return HOLE.radius + 2.6
				end),
				4.4,
				{ closed = true, sides = 7, smooth = 1, colour = 0xFF2E7E, soft = 180 }
			)
			local x, y, z = lips.x, lips.y, lips.z
			for i in x do
				y[i] += HOLE.y
				z[i] += dome(x[i], y[i]) + 1
			end
			out:Add(lips)
			-- Freckles of gold.
			for i = 1, 15 do
				local a, r = i * 2.39996, 34 + 78 * ((i * 0.618) % 1) ^ 0.7
				local fx, fy = math.sin(a) * r, math.cos(a) * r
				if
					(fx * fx + (fy - HOLE.y) ^ 2 > 34 * 34)
					and not (fy < -14 and fy > -70 and math.abs(fx) < 56)
				then
					local size = 5 + 6 * ((i * 0.37) % 1)
					out:Add(
						make.Craft.Faces.lay(
							Shape.ball(Vector3.new(size, size, 2.6), 1):Paint(0xFFD84D):Soft(180),
							out,
							fx,
							fy,
							-0.4
						)
					)
				end
			end
			return pieces
		end,
	},

	-- What shines under her: sixteen rays, a ring, four horseshoes. As every jellyfish has them.
	["jelly/bell_light"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local light = Shape.new()
			local function under(x: number, y: number): number
				return dome(x, y) - 13.8
			end
			for i = 0, 15 do
				local a = i / 16 * TAU
				local points = {}
				for k = 0, 3 do
					local r = 40 + 25 * k
					local bend = a + 0.05 * math.sin(k * 2 + i)
					local x, y = math.sin(bend) * r, math.cos(bend) * r
					if x * x + (y - HOLE.y) ^ 2 < 27 * 27 then
						break
					end
					table.insert(points, { x, y, under(x, y) })
				end
				if #points > 2 then
					light:Add(Shape.tube(points, function(t)
						return 1.7 - 0.9 * t
					end, {
						sides = 4,
						smooth = 2,
						colour = if i % 2 == 0 then 0xFFE27A else 0x7DF5EA,
					}))
				end
			end
			for i = 0, 3 do
				local a = (i + 0.5) / 4 * TAU
				local points = {}
				for k = 0, 8 do
					local b = a + 0.5 + k / 8 * (TAU - 1)
					local x = math.sin(a) * 27 + math.sin(b) * 13
					local y = math.cos(a) * 27 + math.cos(b) * 13
					points[k + 1] = { x, y, under(x, y) - 1 }
				end
				light:Add(Shape.tube(points, 2.8, { sides = 4, smooth = 1, colour = 0xFFB3F0 }))
			end
			return { make.Craft.piece(light, "Neon", { light = true }) }
		end,
	},

	-- One of many that hang from her skirt: 100 long, from 0 downwards, thick and smooth, the end curled up like a question mark.
	["jelly/tentacle"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local points = {}
			for k = 0, 8 do
				local t = k / 8
				points[k + 1] = { 7 * math.sin(t * 7), -74 * t, 4 * math.sin(t * 5 + 1) }
			end
			curl(points, 10, 0.75)
			local out = Shape.tube(points, function(t)
				return 5.4 - 3 * t
			end, { sides = 7, smooth = 1, cap = "round", colour = 0xFFFFFF, soft = 180 })
			-- Light and shadow are painted: at night it shines, and light alone has no form.
			out:Paint(function(_, _, _, _, _, nz)
				return Shape.Colour.mix(0xC48CB8, 0xFFFFFF, math.clamp(nz * 0.6 + 0.55, 0, 1))
			end)
			return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.05, dusk = 0.66 }) }
		end,
	},

	-- One of her four great arms: 130 long, from 0 downwards, thick and smooth, with an edge on both sides in soft round waves like the
	-- leaf of a lettuce, and the end curled up like a question mark. A wave has eight corners: with three it was a saw.
	["jelly/ribbon"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mix = Shape.Colour.mix
			local LONG, WAVES = 112, 5
			local function middle(t: number): (number, number, number)
				return 9 * math.sin(t * 5), -LONG * t, 4 * math.sin(t * 4)
			end
			local points = {}
			for k = 0, 9 do
				local x, y, z = middle(k / 9)
				points[k + 1] = { x, y, z }
			end
			curl(points, 11, 0.8)
			local out = Shape.tube(points, function(t)
				return 6.6 - 3.8 * t
			end, { sides = 7, smooth = 1, cap = "round", colour = SKIN, soft = 180 })
			for _, side in { -1, 1 } do
				out:Add(Shape.sheet(1, 1, {
					cells = { WAVES * 8, 2 },
					thick = 1.6,
					colour = SKIN,
					at = function(u, v)
						local t = if side > 0 then u else 1 - u
						local x, y, z = middle(t * 0.97)
						-- It grows out of the arm and goes back into it.
						local full = math.sin(math.pi * math.clamp(t * 1.04, 0, 1) ^ 0.75) ^ 0.6
						local turn = t * WAVES * TAU + side * 0.8
						-- Round lobes with a soft notch between them, and each lobe lifted: a wave against its width would draw points.
						local lobe = math.sqrt(0.14 + math.sin(turn / 2) ^ 2)
						local wide = 4.6 - 3.2 * t + (5 + (6.5 - 2.5 * t) * lobe) * v * full
						return x + side * wide, y, z + full * v ^ 1.6 * (0.8 - 1.3 * math.cos(turn))
					end,
				}):Soft(180))
			end
			out:Paint(function(x, y, _, _, _, nz)
				local far = math.abs(x - (middle(math.clamp(-y / LONG, 0, 1))))
				local tone = mix(0xC4308F, 0xFF78C2, math.clamp(nz * 0.6 + 0.5, 0, 1)) -- light and shadow, for the night
				return mix(tone, PALE, math.clamp((far - 5) / 9, 0, 1) ^ 1.2 * 0.85)
			end)
			return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.05, dusk = 0.66 }) }
		end,
	},

	-- What she blows: a bubble of gum, 38 across.
	["jelly/gum"] = function(make)
		local Shape = make.Shape
		local gum = Shape.ball(38, 4):Paint(0xFF8FD0):Soft(180)
		return {
			make.Craft.jelly(
				gum,
				{ unit = 38, core = false, bubbles = 0, gloss = 4, clear = 0.24, glow = 0xFFE3F4 }
			)[1],
		}
	end,

	-- Her lids, for the moment in which somebody flies through her mouth. Same frame as the bell.
	["jelly/bell_lids"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			for _, side in { -1, 1 } do
				local lid = Shape.ball(Vector3.new(36, 34, 24), 3):Paint(0xFF7FC4):Soft(180)
				lid:Add(
					Shape.tube(
						{ { -14, 5, 9.4 }, { -6, -1, 12.4 }, { 6, -1, 12.4 }, { 14, 5, 9.4 } },
						function(t)
							return 1.4 + 0.9 * math.sin(t * math.pi)
						end,
						{ sides = 5, smooth = 2, cap = "round", colour = 0x5A1658 }
					)
				)
				local x, y = side * 30.2, -40
				out:Add(lid:Turn(18, side * 14, 0), x, y, dome(x, y) - 1)
			end
			return { make.Craft.piece(out:Shade(), "SmoothPlastic", { reflectance = 0.06 }) }
		end,
	},
}
