--!native
--!optimize 2
--[[
	Normals: which way the surface looks, worked out from the triangles when somebody asks.
	  shape:Smooth()   -> nx, ny, nz per vertex, as if every edge were soft
	  shape:Corners()  -> { x, y, z = one entry per different normal, v = its vertex, id = which one a corner uses }
	Both are remembered until the form changes.
]]

type Any = any

return function(Shape: Any)
	-- Per corner a weighted face normal: |cross| / (lengths of both edges squared), exact on a sphere however
	-- uneven the triangles are.
	local function weights(self: Any): ({ number }, { number }, { number }, { number })
		local x, y, z, f = self.x, self.y, self.z, self.f
		local count = #f
		local fx, fy, fz = table.create(count // 3), table.create(count // 3), table.create(count // 3)
		local weight = table.create(count)
		local t = 0
		for i = 1, count, 3 do
			t += 1
			local a, b, c = f[i], f[i + 1], f[i + 2]
			local ax, ay, az = x[a], y[a], z[a]
			local ux, uy, uz = x[b] - ax, y[b] - ay, z[b] - az
			local vx, vy, vz = x[c] - ax, y[c] - ay, z[c] - az
			local wx, wy, wz = vx - ux, vy - uy, vz - uz
			local nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
			local uu = ux * ux + uy * uy + uz * uz + 1e-12
			local vv = vx * vx + vy * vy + vz * vz + 1e-12
			local ww = wx * wx + wy * wy + wz * wz + 1e-12
			local size = math.sqrt(nx * nx + ny * ny + nz * nz)
			if size > 1e-12 then
				fx[t], fy[t], fz[t] = nx / size, ny / size, nz / size
			else
				fx[t], fy[t], fz[t] = 0, 0, 0
			end
			weight[i], weight[i + 1], weight[i + 2] = size / (uu * vv), size / (uu * ww), size / (vv * ww)
		end
		return fx, fy, fz, weight
	end

	function Shape.Smooth(self: Any): ({ number }, { number }, { number })
		local known = self._smooth
		if known then
			return known[1], known[2], known[3]
		end
		local count = #self.x
		local nx, ny, nz = table.create(count, 0), table.create(count, 0), table.create(count, 0)
		local fx, fy, fz, weight = weights(self)
		local f = self.f
		for i = 1, #f do
			local n, t, w = f[i], (i + 2) // 3, weight[i]
			nx[n] += fx[t] * w
			ny[n] += fy[t] * w
			nz[n] += fz[t] * w
		end
		for n = 1, count do
			local a, b, c = nx[n], ny[n], nz[n]
			local size = math.sqrt(a * a + b * b + c * c)
			if size > 1e-12 then
				nx[n], ny[n], nz[n] = a / size, b / size, c / size
			else
				nx[n], ny[n], nz[n] = 0, 1, 0
			end
		end
		self._smooth = { nx, ny, nz }
		return nx, ny, nz
	end

	function Shape.Corners(self: Any): Any
		if self._corners then
			return self._corners
		end
		Shape.Rest()
		local fx, fy, fz, weight = weights(self)
		local f, k = self.f, self.k
		local corners, vertices = #f, #self.x
		-- The corners around each vertex, one after another.
		local first = table.create(vertices + 1, 0)
		for i = 1, corners do
			first[f[i]] += 1
		end
		local sum = 1
		for n = 1, vertices do
			local many = first[n]
			first[n] = sum
			sum += many
		end
		first[vertices + 1] = sum
		local place = table.clone(first)
		local around = table.create(corners, 0)
		for i = 1, corners do
			local n = f[i]
			around[place[n]] = i
			place[n] += 1
		end

		local gu, gv, gw = self.u, self.v, self.w
		local nx, ny, nz, of, id = {}, {}, {}, {}, table.create(corners, 0)
		local made = 0
		for n = 1, vertices do
			local from, to = first[n], first[n + 1] - 1
			if to < from then
				continue
			end
			local start = made
			if gu and gu[n] * gu[n] + gv[n] * gv[n] + gw[n] * gw[n] > 0.01 then
				made += 1
				nx[made], ny[made], nz[made], of[made] = gu[n], gv[n], gw[n], n
				for at = from, to do
					id[around[at]] = made
				end
				continue
			end
			-- All of them as one, when no triangle leans away from the middle by more than half its limit.
			local sx, sy, sz = 0, 0, 0
			for at = from, to do
				local i = around[at]
				local t, w = (i + 2) // 3, weight[i]
				sx += fx[t] * w
				sy += fy[t] * w
				sz += fz[t] * w
			end
			local size = math.sqrt(sx * sx + sy * sy + sz * sz)
			local soft = size > 1e-12
			if soft then
				sx, sy, sz = sx / size, sy / size, sz / size
				for at = from, to do
					local t = (around[at] + 2) // 3
					local limit = math.sqrt(math.max(0, (1 + k[t]) / 2))
					if fx[t] * sx + fy[t] * sy + fz[t] * sz < limit then
						soft = false
						break
					end
				end
			end
			if soft then
				made += 1
				nx[made], ny[made], nz[made], of[made] = sx, sy, sz, n
				for at = from, to do
					id[around[at]] = made
				end
				continue
			end
			for at = from, to do
				local i = around[at]
				local t = (i + 2) // 3
				local ax, ay, az, limit = fx[t], fy[t], fz[t], k[t]
				sx, sy, sz = 0, 0, 0
				for other = from, to do
					local j = around[other]
					local s = (j + 2) // 3
					if s == t or ax * fx[s] + ay * fy[s] + az * fz[s] >= limit then
						local w = weight[j]
						sx += fx[s] * w
						sy += fy[s] * w
						sz += fz[s] * w
					end
				end
				size = math.sqrt(sx * sx + sy * sy + sz * sz)
				if size > 1e-12 then
					sx, sy, sz = sx / size, sy / size, sz / size
				else
					sx, sy, sz = 0, 1, 0
				end
				local found = 0
				for m = start + 1, made do
					if nx[m] * sx + ny[m] * sy + nz[m] * sz > 0.9995 then
						found = m
						break
					end
				end
				if found == 0 then
					made += 1
					found = made
					nx[made], ny[made], nz[made], of[made] = sx, sy, sz, n
				end
				id[i] = found
			end
		end
		self._corners = { x = nx, y = ny, z = nz, v = of, id = id }
		return self._corners
	end
end
