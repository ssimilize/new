--!native
--!optimize 2
--[[
	Form: methods that move the vertices of a shape. All of them change it and return it.

	  Move(x, y, z) or Move(Vector3)       Turn(x, y, z)  degrees around each axis, x first
	  Scale(s) or Scale(x, y, z)           Mirror("x"|"y"|"z")
	  Bend(degrees, toward)   the top leans over until it looks that many degrees away from up; toward = the
	                          direction it leans to, in degrees around y (0 = +x, 90 = +z)
	  Twist(degrees)          the top is turned that far against the bottom
	  Taper(top, bottom)      width as a factor at both ends (bottom default 1)
	  Warp(fn)                fn(x, y, z) -> x, y, z for every vertex
	  Inflate(studs)          outwards along the normals (negative: thinner)
	  Lumps(amount, size, seed)   soft unevenness: at most `amount` studs, waves of about `size` studs
	  Dents(count, radius, depth, seed, rim)   round hollows with a raised rim (rim = share of the depth, default
	                          0.35): thumbprints, craters
	  Flat(y)                 presses what is below y up to it: something that stands on the ground
]]

type Any = any

return function(Shape: Any)
	local function three(a: any, b: number?, c: number?): (number, number, number)
		if type(a) == "number" then
			return a, b or 0, c or 0
		end
		return a.X, a.Y, a.Z
	end

	function Shape.Move(self: Any, dx: any, dy: number?, dz: number?): Any
		local ax, ay, az = three(dx, dy, dz)
		local x, y, z = self.x, self.y, self.z
		for n = 1, #x do
			x[n] += ax
			y[n] += ay
			z[n] += az
		end
		self._fit = nil -- the normals stay
		return self
	end

	-- m: nine numbers, row by row
	local function linear(self: Any, m: { number })
		local a, b, c, d, e, f, g, h, i = table.unpack(m)
		local x, y, z = self.x, self.y, self.z
		for n = 1, #x do
			local vx, vy, vz = x[n], y[n], z[n]
			x[n], y[n], z[n] = a * vx + b * vy + c * vz, d * vx + e * vy + f * vz, g * vx + h * vy + i * vz
		end
	end

	local function normalise(r: { number })
		-- Gram-Schmidt on the columns, y first: it is the long axis of a rod.
		local yx, yy, yz = r[2], r[5], r[8]
		local size = math.max(math.sqrt(yx * yx + yy * yy + yz * yz), 1e-9)
		yx, yy, yz = yx / size, yy / size, yz / size
		local xx, xy, xz = r[1], r[4], r[7]
		local d = xx * yx + xy * yy + xz * yz
		xx, xy, xz = xx - yx * d, xy - yy * d, xz - yz * d
		size = math.sqrt(xx * xx + xy * xy + xz * xz)
		if size < 1e-6 then
			xx, xy, xz = yy, -yx, 0
			size = math.max(math.sqrt(xx * xx + xy * xy), 1e-6)
		end
		xx, xy, xz = xx / size, xy / size, xz / size
		r[1], r[4], r[7] = xx, xy, xz
		r[2], r[5], r[8] = yx, yy, yz
		r[3], r[6], r[9] = xy * yz - xz * yy, xz * yx - xx * yz, xx * yy - xy * yx
	end

	local function turnParts(self: Any, m: { number })
		for _, part in self.parts do
			local r = part.r
			local out = {}
			for row = 0, 2 do
				for column = 1, 3 do
					out[row * 3 + column] = m[row * 3 + 1] * r[column]
						+ m[row * 3 + 2] * r[column + 3]
						+ m[row * 3 + 3] * r[column + 6]
				end
			end
			normalise(out)
			part.r = out
		end
	end

	function Shape.Turn(self: Any, rx: number, ry: number?, rz: number?): Any
		local a, b, c = math.rad(rx), math.rad(ry or 0), math.rad(rz or 0)
		local sa, ca, sb, cb, sc, cc =
			math.sin(a), math.cos(a), math.sin(b), math.cos(b), math.sin(c), math.cos(c)
		-- Rz * Ry * Rx
		local m = {
			cc * cb,
			cc * sb * sa - sc * ca,
			cc * sb * ca + sc * sa,
			sc * cb,
			sc * sb * sa + cc * ca,
			sc * sb * ca - cc * sa,
			-sb,
			cb * sa,
			cb * ca,
		}
		linear(self, m)
		if self.u then
			linear({ x = self.u, y = self.v, z = self.w }, m)
		end
		turnParts(self, m)
		return self:Touch()
	end

	function Shape.Scale(self: Any, sx: any, sy: number?, sz: number?): Any
		local ax, ay, az
		if type(sx) == "number" and sy == nil then
			ax, ay, az = sx, sx, sx
		else
			ax, ay, az = three(sx, sy, sz)
		end
		local m = { ax, 0, 0, 0, ay, 0, 0, 0, az }
		linear(self, m)
		if ax ~= ay or ay ~= az then
			turnParts(self, m)
		end
		self:Touch()
		return if ax * ay * az < 0 then self:Flip() else self
	end

	function Shape.Mirror(self: Any, axis: string): Any
		return self:Scale(
			if axis == "x" then -1 else 1,
			if axis == "y" then -1 else 1,
			if axis == "z" then -1 else 1
		)
	end

	function Shape.Warp(self: Any, fn: (number, number, number) -> (number, number, number)): Any
		-- The plain parts turn the way the space around their middle does.
		local fitted = if #self.parts > 0 then self:Fit() else {}
		local x, y, z = self.x, self.y, self.z
		for index, part in self.parts do
			local place = fitted[index]
			if place then
				local px, py, pz = place.x, place.y, place.z
				local ox, oy, oz = fn(px, py, pz)
				local r, out = part.r, {}
				for column = 1, 3 do
					local step = 0.02
					local qx, qy, qz =
						fn(px + r[column] * step, py + r[column + 3] * step, pz + r[column + 6] * step)
					out[column], out[column + 3], out[column + 6] =
						(qx - ox) / step, (qy - oy) / step, (qz - oz) / step
				end
				normalise(out)
				part.r = out
			end
		end
		for n = 1, #x do
			x[n], y[n], z[n] = fn(x[n], y[n], z[n])
		end
		return self:Touch()
	end

	function Shape.Bend(self: Any, degrees: number, toward: number?): Any
		local _, low, _, _, high = self:Bounds()
		local tall = high - low
		if tall < 1e-6 or math.abs(degrees) < 0.01 then
			return self
		end
		local turn = math.rad(degrees)
		local radius = tall / turn
		local c, s = math.cos(math.rad(toward or 0)), math.sin(math.rad(toward or 0))
		return self:Warp(function(x, y, z)
			local along, side = x * c + z * s, -x * s + z * c
			local angle = (y - low) / tall * turn
			local out = radius - along
			along = radius - out * math.cos(angle)
			return along * c - side * s, low + out * math.sin(angle), along * s + side * c
		end)
	end

	function Shape.Twist(self: Any, degrees: number): Any
		local _, low, _, _, high = self:Bounds()
		local each = math.rad(degrees) / math.max(high - low, 1e-6)
		return self:Warp(function(x, y, z)
			local angle = (y - low) * each
			local c, s = math.cos(angle), math.sin(angle)
			return x * c + z * s, y, -x * s + z * c
		end)
	end

	function Shape.Taper(self: Any, top: number, bottom: number?): Any
		local _, low, _, _, high = self:Bounds()
		local from, tall = bottom or 1, math.max(high - low, 1e-6)
		local x, y, z = self.x, self.y, self.z
		for n = 1, #x do
			local size = from + (top - from) * (y[n] - low) / tall
			x[n] *= size
			z[n] *= size
		end
		return self:Touch()
	end

	function Shape.Inflate(self: Any, studs: number): Any
		local nx, ny, nz = self:Smooth()
		local x, y, z = self.x, self.y, self.z
		for n = 1, #x do
			x[n] += nx[n] * studs
			y[n] += ny[n] * studs
			z[n] += nz[n] * studs
		end
		return self:Touch()
	end

	function Shape.Lumps(self: Any, amount: number, size: number, seed: number?): Any
		Shape.Rest()
		local nx, ny, nz = self:Smooth()
		local x, y, z = self.x, self.y, self.z
		local s = (seed or 1) * 17.31 + 0.27
		local each, noise = 1 / math.max(size, 1e-3), math.noise
		for n = 1, #x do
			local a, b, c = x[n] * each, y[n] * each, z[n] * each
			local lift = (noise(a + s, b, c) + 0.35 * noise(a * 2.3, b * 2.3 + s, c * 2.3)) * 1.35 * amount
			x[n] += nx[n] * lift
			y[n] += ny[n] * lift
			z[n] += nz[n] * lift
		end
		return self:Touch()
	end

	-- count may also be a list of places { x, y, z, size } on the surface.
	function Shape.Dents(
		self: Any,
		count: any,
		radius: number,
		depth: number,
		seed: number?,
		rim: number?
	): Any
		Shape.Rest()
		local spots = if type(count) == "table"
			then count
			else self:Spots(count, seed or 1, { apart = radius * 1.5 })
		local given = type(count) == "table" -- then a fourth number is its size as a factor
		local nx, ny, nz = self:Smooth()
		local x, y, z = self.x, self.y, self.z
		local edge = rim or 0.35
		local reach = radius * 1.6
		for i, spot in spots do
			local sx, sy, sz = spot[1], spot[2], spot[3]
			local size = radius
				* (if given then (if #spot == 4 then spot[4] else 1) else 0.75 + 0.5 * ((i * 0.618) % 1))
			for n = 1, #x do
				local a, b, c = x[n] - sx, y[n] - sy, z[n] - sz
				if a < reach and a > -reach and b < reach and b > -reach and c < reach and c > -reach then
					local far = math.sqrt(a * a + b * b + c * c) / size
					if far < 1.6 then
						-- A bowl, then a rim that runs out.
						local lift = if far < 0.8
							then -(1 - (far / 0.8) ^ 2.4) * depth
							else edge * depth * math.sin((far - 0.8) / 0.8 * math.pi) ^ 1.5
						x[n] += nx[n] * lift
						y[n] += ny[n] * lift
						z[n] += nz[n] * lift
					end
				end
			end
		end
		return self:Touch()
	end

	function Shape.Flat(self: Any, level: number): Any
		local y = self.y
		for n = 1, #y do
			if y[n] < level then
				y[n] = level - (level - y[n]) * 0.02
			end
		end
		return self:Touch()
	end
end
