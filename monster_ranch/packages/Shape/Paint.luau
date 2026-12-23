--!native
--!optimize 2
--[[
	Paint: colour on the corners of the triangles. Soft where it changes from vertex to vertex; for a crisp edge cut
	the triangles first (Split, Raise).

	  Paint(what, where)   what: a colour, or function(x, y, z, nx, ny, nz, colour) -> colour. where: nil, or a function with
	                       the same arguments that gives how much of it (true, false or 0 to 1)
	  Shade{ top, bottom, hollow, contact, whole, edge, fall, warm, under }   the light that is painted in, each 0 to 1:
	      top      0.14  warm light on what looks up and to the front left, like the sun of the game
	      bottom   0.14  darker what looks down. Gentle: players see islands from below for a whole climb
	      hollow   0.4   dark creases
	      contact  0.32  dark where another body of the shape is close: a trunk in its crown, a lamp on its foot
	      whole    false the balls of one puff throw no contact shade on each other (for a craft with one colour a tuft)
	      edge     0.08  lighter ridges
	      fall     0.10  a little darker towards the foot of the whole shape
	      warm     0     0 = violet shade, 1 = brown shade
	      under    0.35  what looks down brighter and warmer: only the sky lights it, and that is dim and blue
	  Dark(options) -> dark, light   the same as numbers, for a craft that draws them with a hard edge: each a list by
	                       corner number, the last argument of a field
]]

type Any = any

return function(Shape: Any)
	local Colour = Shape.Colour

	function Shape.Paint(self: Any, what: any, where: any): Any
		Shape.Rest()
		local c = self.c
		if type(what) ~= "function" and where == nil then
			local colour = Colour.of(what)
			for i = 1, #c do
				c[i] = colour
			end
			return self
		end
		local corners = self:Corners()
		local x, y, z, f = self.x, self.y, self.z, self.f
		local id, nx, ny, nz = corners.id, corners.x, corners.y, corners.z
		local fixed = if type(what) == "function" then nil else Colour.of(what)
		for i = 1, #f do
			local n, m = f[i], id[i]
			local share = 1
			if where then
				local got = where(x[n], y[n], z[n], nx[m], ny[m], nz[m])
				share = if got == true then 1 elseif not got then 0 else math.clamp(got, 0, 1)
			end
			if share > 0 then
				local old = c[i]
				local new = fixed or Colour.of(what(x[n], y[n], z[n], nx[m], ny[m], nz[m], old))
				c[i] = if share >= 1 then new else Colour.mix(old, new, share)
			end
		end
		return self
	end

	local LX, LY, LZ = -0.36, 0.84, 0.41 -- where the painted light comes from; z towards the viewer
	Shape.LIGHT = { LX, LY, LZ }

	-- How dark and how light every corner should be: two lists by corner (see Corners).
	function Shape.Dark(self: Any, options: any): ({ number }, { number })
		Shape.Rest()
		options = options or {}
		local top, bottom = options.top or 0.14, options.bottom or 0.14
		local hollow, contact = options.hollow or 0.4, options.contact or 0.32
		local edge, fall = options.edge or 0.08, options.fall or 0.1
		local x, y, z, f, o = self.x, self.y, self.z, self.f, self.o
		local corners = self:Corners()
		local id, of, cx, cy, cz = corners.id, corners.v, corners.x, corners.y, corners.z
		local vertices = #x

		-- How hollow the skin is at a vertex: neighbours that lie above its plane.
		local bowl = table.create(vertices, 0)
		if hollow > 0 or edge > 0 then
			local nx, ny, nz = self:Smooth()
			local many = table.create(vertices, 0)
			for i = 1, #f do
				local a = f[i]
				local b = f[if i % 3 == 0 then i - 2 else i + 1]
				local dx, dy, dz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
				local long = math.sqrt(dx * dx + dy * dy + dz * dz) + 1e-9
				bowl[a] += (dx * nx[a] + dy * ny[a] + dz * nz[a]) / long
				bowl[b] -= (dx * nx[b] + dy * ny[b] + dz * nz[b]) / long
				many[a] += 1
				many[b] += 1
			end
			for n = 1, vertices do
				bowl[n] /= math.max(many[n], 1)
			end
			-- Once around the neighbours: a crease is a soft band, not a row of dots.
			local soft = table.clone(bowl)
			for i = 1, #f do
				local a = f[i]
				local b = f[if i % 3 == 0 then i - 2 else i + 1]
				soft[a] += bowl[b] * 0.5
				soft[b] += bowl[a] * 0.5
			end
			for n = 1, vertices do
				bowl[n] = soft[n] / (1 + many[n] * 0.5)
			end
		end

		-- The bodies that can throw contact shade: the plain parts, biggest first.
		local bodies = {}
		if contact > 0 and #self.parts > 1 then
			for index, part in self:Fit() do
				table.insert(bodies, { index = index, part = part })
			end
			table.sort(bodies, function(a, b)
				return if a.part.volume ~= b.part.volume
					then a.part.volume > b.part.volume
					else a.index < b.index
			end)
			for index = #bodies, 21, -1 do
				bodies[index] = nil
			end
		end
		local owner = {}
		if #bodies > 0 then
			for i = 1, #f do
				owner[id[i]] = o[(i + 2) // 3]
			end
		end

		local _, low, _, _, high = self:Bounds()
		local tall = math.max(high - low, 1e-6)
		local dark, light = table.create(#of, 0), table.create(#of, 0)
		for m = 1, #of do
			local n = of[m]
			local ax, ay, az = cx[m], cy[m], cz[m]
			local px, py, pz = x[n], y[n], z[n]
			local left = 1 - bottom * math.max(0, -ay * 0.8 + 0.1)
			left *= 1 - fall * (1 - (py - low) / tall)
			left *= 1 - hollow * math.clamp(bowl[n] * 2.6 - 0.05, 0, 1)
			for _, body in bodies do
				local own = self.parts[owner[m]]
				local mass = options.whole and own and own.mass
				if body.index ~= owner[m] and not (mass and mass == self.parts[body.index].mass) then
					local part = body.part
					local r = part.r
					local dx, dy, dz = px - part.x, py - part.y, pz - part.z
					-- Into the axes of the body, then to the nearest point inside it.
					local a = dx * r[1] + dy * r[4] + dz * r[7]
					local b = dx * r[2] + dy * r[5] + dz * r[8]
					local c = dx * r[3] + dy * r[6] + dz * r[9]
					local hx, hy, hz = part.sx * 0.42, part.sy * 0.45, part.sz * 0.42
					a -= math.clamp(a, -hx, hx)
					b -= math.clamp(b, -hy, hy)
					c -= math.clamp(c, -hz, hz)
					local far = math.sqrt(a * a + b * b + c * c)
					local reach = 0.4 * math.min(part.sx, part.sy, part.sz)
						+ 0.12 * math.max(part.sx, part.sz)
					if far < reach then
						local facing = 1
						if far > 1e-6 then
							local ox = a * r[1] + b * r[2] + c * r[3]
							local oy = a * r[4] + b * r[5] + c * r[6]
							local oz = a * r[7] + b * r[8] + c * r[9]
							facing = math.clamp(0.45 - 0.75 * (ax * ox + ay * oy + az * oz) / far, 0, 1)
						end
						left *= 1 - contact * facing * (1 - far / reach) ^ 0.8
					end
				end
			end
			dark[m] = 1 - left
			light[m] = top * math.max(0, ax * LX + ay * LY + az * LZ) ^ 1.4
				+ edge * math.clamp(-bowl[n] * 2.2 - 0.35, 0, 1)
		end
		return dark, light
	end

	function Shape.Shade(self: Any, options: any): Any
		local dark, light = self:Dark(options)
		local warm = options and options.warm or 0
		local under = options and options.under or 0.35
		local corners = self:Corners()
		local c, o, id, ny = self.c, self.o, corners.id, corners.y
		for i = 1, #c do
			if o[(i + 2) // 3] ~= -1 then
				local m = id[i]
				local value, k, l = c[i], dark[m], light[m]
				local r, g, b = value // 65536, value // 256 % 256, value % 256
				-- Like Colour.dark and Colour.light, in one go.
				r *= 1 - k * (0.92 - 0.32 * warm)
				g *= 1 - k
				b *= 1 - k * (0.55 + 0.5 * warm)
				local up = under * math.max(0, -ny[m])
				if up > 0 then
					r, g, b =
						math.min(255, r * (1 + 0.95 * up)),
						math.min(255, g * (1 + 0.62 * up)),
						math.min(255, b * (1 + 0.3 * up))
				end
				r += (255 - r) * l
				g += (251 - g) * l
				b += (238 - b) * l
				c[i] = (r + 0.5) // 1 * 65536 + (g + 0.5) // 1 * 256 + (b + 0.5) // 1
			end
		end
		return self
	end
end
