--!native
--!optimize 2
--[[
	Ice: what lies on frozen water, as a mesh a square at a time: snow along the bank, as far out as the wind has blown it, and cracks, each a
	star that somebody heavy has made. The sheet itself is the water of the terrain, pale, matt and still (client/Sky).

		Ice.SIZE                       studs of a square
		Ice.tile(cx, cz, rest) -> tile | nil      for client/Mesh, x and z from its middle, y from the surface of the water; nil: no water there
]]

local Ground = require(script.Parent.Ground)
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local noise = math.noise

local SIZE, CELL = 96, 6
local SNOW, SHADOW = Color3.fromRGB(255, 255, 255), Color3.fromRGB(196, 221, 244)
local CRACK = Color3.fromRGB(246, 252, 255)
local OVER = 0.1 -- studs over the water; the cracks lie a little lower than the snow
local STAR = 32 -- studs from one crack to the next, more or less
local DEEP = -1.2 -- where the ground is so low there is water enough for a crack

local Ice = { SIZE = SIZE }

function Ice.tile(cx: number, cz: number, rest: () -> ()): any
	local x0, z0, half = cx * SIZE, cz * SIZE, SIZE / 2
	local many = SIZE / CELL
	-- how much snow: above 0 it lies, and where the ground stands over the water nobody sees it
	local snow, any = {}, false
	for i = 0, many do
		snow[i] = {}
		for j = 0, many do
			local x, z = x0 + i * CELL, z0 + j * CELL
			local h = Ground.Height(x, z)
			any = any or h < -0.3
			snow[i][j] = if h > 3
				then -1 -- far up the bank: no need to lie there
				else h + 2.1 + 2.4 * noise(x / 23, z / 23, 4.4) + 0.9 * noise(x / 8, z / 8, 1.3)
		end
		rest()
	end
	if not any then
		return nil
	end
	local places, normals, paints, faces = {}, {}, {}, {}
	local n = 0
	local up = Vector3.yAxis
	local low, high = Vector3.one * 1e5, Vector3.one * -1e5
	local function put(x: number, y: number, z: number, paint: Color3): number
		n += 1
		local p = Vector3.new(x - x0 - half, y, z - z0 - half)
		low, high = low:Min(p), high:Max(p)
		places[n], normals[n], paints[n] = p, up, paint
		return n
	end

	for i = 0, many - 1 do
		for j = 0, many - 1 do
			-- the corners in turn, and where the edge of the snow cuts a side
			local ring = {}
			local corners = { { i, j }, { i, j + 1 }, { i + 1, j + 1 }, { i + 1, j } }
			for k = 1, 4 do
				local a, b = corners[k], corners[k % 4 + 1]
				local va, vb = snow[a[1]][a[2]], snow[b[1]][b[2]]
				if va > 0 then
					table.insert(ring, put(x0 + a[1] * CELL, OVER, z0 + a[2] * CELL, SNOW))
				end
				if (va > 0) ~= (vb > 0) then
					local t = va / (va - vb)
					table.insert(
						ring,
						put(
							x0 + (a[1] + (b[1] - a[1]) * t) * CELL,
							OVER * 0.4,
							z0 + (a[2] + (b[2] - a[2]) * t) * CELL,
							SHADOW
						)
					)
				end
			end
			for k = 3, #ring do
				table.insert(faces, { ring[1], ring[k - 1], ring[k] })
			end
		end
		rest()
	end

	-- The stars of the squares around it as well: their arms reach over.
	local function line(ax: number, az: number, bx: number, bz: number, wa: number, wb: number)
		local mx, mz = (ax + bx) / 2, (az + bz) / 2
		if mx < x0 or mx >= x0 + SIZE or mz < z0 or mz >= z0 + SIZE or Ground.Height(mx, mz) > DEEP then
			return
		end
		local dx, dz = bx - ax, bz - az
		local long = math.max(0.01, math.sqrt(dx * dx + dz * dz))
		local sx, sz = dz / long, -dx / long
		local a = put(ax - sx * wa, OVER * 0.6, az - sz * wa, CRACK)
		local b = put(bx - sx * wb, OVER * 0.6, bz - sz * wb, CRACK)
		local c = put(bx + sx * wb, OVER * 0.6, bz + sz * wb, CRACK)
		local d = put(ax + sx * wa, OVER * 0.6, az + sz * wa, CRACK)
		table.insert(faces, { a, b, c })
		table.insert(faces, { a, c, d })
	end
	for gx = math.floor((x0 - STAR) / STAR), math.floor((x0 + SIZE + STAR) / STAR) do
		for gz = math.floor((z0 - STAR) / STAR), math.floor((z0 + SIZE + STAR) / STAR) do
			local rng = Rng.new(Rng.seed("ice", gx, gz))
			if rng:Chance(0.62) then
				local x, z = (gx + rng:Float(0.2, 0.8)) * STAR, (gz + rng:Float(0.2, 0.8)) * STAR
				local arms, turn = rng:Int(3, 5), rng:Float(0, 6.28)
				for arm = 1, arms do
					local at, px, pz = turn + arm * 6.283 / arms + rng:Float(-0.4, 0.4), x, z
					local wide = 0.3
					for piece = 1, 3 do
						local far = rng:Float(4, 9)
						local qx, qz = px + math.cos(at) * far, pz + math.sin(at) * far
						line(px, pz, qx, qz, wide, wide * 0.6)
						if piece == 2 then -- a twig
							local side = at + (if rng:Chance(0.5) then 0.9 else -0.9)
							line(px, pz, px + math.cos(side) * 4, pz + math.sin(side) * 4, wide * 0.7, 0.04)
						end
						px, pz, wide = qx, qz, wide * 0.6
						at += rng:Float(-0.6, 0.6)
					end
				end
			end
		end
	end
	if #faces == 0 then
		return nil
	end
	return {
		places = places,
		normals = normals,
		paints = paints,
		faces = faces,
		low = low,
		high = high,
	}
end

return Ice
