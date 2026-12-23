--!native
--!optimize 2
--[[
	Ride: what is laid on the hair, whatever hair that is: a wreath, a bow, a clip. A hat is made before the hair and presses it
	down; this waits until the hair is on, feels where its outside is and lies on it. On a bald head it lies on the skin.

		Ride(w, function(top) ... end)      called in `make`, after Painted(w); all Puts go in there
			top(way: Vector3, least?, most?) -> studs from the middle of the head to the outside of the hair in that direction
]]

local EMPTY = {}

return function(w: any, work: (top: (Vector3, number?, number?) -> number) -> ())
	local HEAD, near = w.M.head, w.Head.near
	local piece, sheet, cut = w.piece, w.sheet, w.Cut
	local before = w.Make
	local done = false
	local tris: { number } = EMPTY :: any

	local function top(way: Vector3, least: number?, most: number?): number
		way = way.Unit
		local wx, wy, wz = way.X, way.Y, way.Z
		-- The skin first.
		local best = 1.4
		for _ = 1, 24 do
			best = math.max(best - near(wx * best, wy * best, wz * best) * 0.9, 0.2)
		end
		for i = 1, #tris, 9 do
			local ax, ay, az = tris[i], tris[i + 1], tris[i + 2]
			local ux, uy, uz = tris[i + 3], tris[i + 4], tris[i + 5]
			local vx, vy, vz = tris[i + 6], tris[i + 7], tris[i + 8]
			local px, py, pz = wy * vz - wz * vy, wz * vx - wx * vz, wx * vy - wy * vx
			local det = ux * px + uy * py + uz * pz
			if det > 1e-9 or det < -1e-9 then
				local u = -(ax * px + ay * py + az * pz) / det
				if u >= 0 and u <= 1 then
					local qx, qy, qz = az * uy - ay * uz, ax * uz - az * ux, ay * ux - ax * uy
					local v = (wx * qx + wy * qy + wz * qz) / det
					if v >= 0 and u + v <= 1 then
						local t = (vx * qx + vy * qy + vz * qz) / det
						if t > best then
							best = t
						end
					end
				end
			end
		end
		return math.clamp(best, least or 0, most or 9)
	end

	local function lay(self: any)
		done = true
		local p, s, c = self.piece, self.sheet, self.Cut
		self.piece, self.sheet, self.Cut = piece, sheet, cut
		work(top)
		self.piece, self.sheet, self.Cut = p, s, c
	end

	w.Make = function(self: any, one: any, look: any, back: any)
		if done or not one.front then
			return before(self, one, look, back)
		end
		local had = {}
		for _, group in self._order do
			had[group] = #group.face
		end
		before(self, one, look, back)
		-- All that this hair has brought, near the head: corner and two sides of every triangle.
		tris = {}
		for _, group in self._order do
			local v, f = group.vertices, group.face
			for k = (had[group] or 0) + 1, #f, 3 do
				local a, b, d = f[k] * 3, f[k + 1] * 3, f[k + 2] * 3
				local x, y, z = v[a - 2] - HEAD.X, v[a - 1] - HEAD.Y, v[a] - HEAD.Z
				if y > -0.6 and x * x + y * y + z * z < 9 then
					local n = #tris
					tris[n + 1], tris[n + 2], tris[n + 3] = x, y, z
					tris[n + 4], tris[n + 5], tris[n + 6] =
						v[b - 2] - HEAD.X - x, v[b - 1] - HEAD.Y - y, v[b] - HEAD.Z - z
					tris[n + 7], tris[n + 8], tris[n + 9] =
						v[d - 2] - HEAD.X - x, v[d - 1] - HEAD.Y - y, v[d] - HEAD.Z - z
				end
			end
		end
		lay(self)
		tris = EMPTY :: any
		return nil
	end
	local finish = w.Finish
	w.Finish = function(self: any)
		if not done then
			lay(self)
		end
		return finish(self)
	end
end
