--!native
--!optimize 2
--[[
	Skin: one smooth skin over balls and limbs, for faces and bodies that must look sculpted, not folded.

	  Skin.field(bodies, blend) -> f(x, y, z)   how far a point is from the skin (below 0: inside). A body is { x, y, z, r } or
	                                            { x, y, z, r, x2, y2, z2, r2 }, a limb that gets thinner. A negative r presses
	                                            a dent into what stands before it in the list
	  Skin.make(Shape, field, { detail, centre, reach, fine, colour }) -> shape   seen from `centre` every ray must meet the
	                                            skin once. fine = the longest edge
	  Skin.matte(recipes, wet) -> recipes       their smooth plastic becomes dull
	  Skin.smooth(shape, field, near)           gives every vertex on the skin the normal of the field. Call it again after a
	                                            craft: Split puts new vertices in, and their own normals show every facet
]]

type Any = any
type Field = (number, number, number) -> number

local Skin = {}

local sqrt, exp, log, clamp = math.sqrt, math.exp, math.log, math.clamp

function Skin.field(bodies: { { number } }, blend: number): Field
	local count = #bodies
	return function(x, y, z)
		local sum = 0
		local dent = 0
		for i = 1, count do
			local b = bodies[i]
			local dx, dy, dz = x - b[1], y - b[2], z - b[3]
			local r = b[4]
			if b[8] then
				local ux, uy, uz = b[5] - b[1], b[6] - b[2], b[7] - b[3]
				local t = clamp((dx * ux + dy * uy + dz * uz) / (ux * ux + uy * uy + uz * uz), 0, 1)
				dx, dy, dz = dx - ux * t, dy - uy * t, dz - uz * t
				r += (b[8] - r) * t
			end
			local far = sqrt(dx * dx + dy * dy + dz * dz)
			if r < 0 then
				dent += math.max(0, 1 + far / r) ^ 2 * -r * 0.35
			else
				sum += exp((r - far) / blend)
			end
		end
		return -blend * log(math.max(sum, 1e-30)) + dent
	end
end

local function normal(field: Field, x: number, y: number, z: number, e: number): (number, number, number)
	local a = field(x + e, y, z) - field(x - e, y, z)
	local b = field(x, y + e, z) - field(x, y - e, z)
	local c = field(x, y, z + e) - field(x, y, z - e)
	local size = sqrt(a * a + b * b + c * c) + 1e-9
	return a / size, b / size, c / size
end

function Skin.smooth(shape: Any, field: Field, near: number?): Any
	local count = #shape.x
	if not shape.u then
		shape.u, shape.v, shape.w = table.create(count, 0), table.create(count, 0), table.create(count, 0)
	end
	local tolerance = near or 0.2
	local x, y, z, u, v, w = shape.x, shape.y, shape.z, shape.u, shape.v, shape.w
	for n = 1, count do
		if u[n] == 0 and v[n] == 0 and w[n] == 0 and math.abs(field(x[n], y[n], z[n])) < tolerance then
			u[n], v[n], w[n] = normal(field, x[n], y[n], z[n], tolerance * 2)
		end
	end
	return shape:Touch()
end

function Skin.make(Shape: Any, field: Field, options: Any): Any
	local cx, cy, cz = 0, 0, 0
	if options.centre then
		cx, cy, cz = options.centre[1], options.centre[2], options.centre[3]
	end
	local reach = options.reach or 40
	local shape = Shape.ball(2, options.detail or 6):Warp(function(x, y, z)
		local size = sqrt(x * x + y * y + z * z)
		x, y, z = x / size, y / size, z / size
		local far = reach
		for _ = 1, 48 do
			local d = field(cx + x * far, cy + y * far, cz + z * far)
			far -= d * 0.9
			if math.abs(d) < 0.01 then
				break
			end
		end
		return cx + x * far, cy + y * far, cz + z * far
	end)
	if options.fine then
		shape:Fine(options.fine):Warp(function(x, y, z)
			for _ = 1, 3 do
				local d = field(x, y, z)
				local a, b, c = normal(field, x, y, z, 0.2)
				x, y, z = x - a * d, y - b * d, z - c * d
			end
			return x, y, z
		end)
	end
	shape:Paint(options.colour or 0xFFFFFF):Plain("ball"):Soft(180)
	return Skin.smooth(shape, field, options.near)
end

-- Large things of this world are dull as chalk: on smooth plastic the low sun burns white spots into them. Takes a whole
-- list of recipes; those named in `wet` keep their shine.
function Skin.matte(list: { [string]: any }, wet: { [string]: boolean }?): { [string]: any }
	for name, recipe in list do
		if wet and wet[name] then
			continue
		end
		local make = if type(recipe) == "table" then recipe.make else recipe
		local function dull(...)
			local pieces = make(...)
			for _, piece in pieces do
				if piece.material == "SmoothPlastic" then
					piece.material = "Plaster"
				end
			end
			return pieces
		end
		if type(recipe) == "table" then
			recipe.make = dull
		else
			list[name] = dull
		end
	end
	return list
end

return Skin
