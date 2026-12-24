--!native
--[[
	Unpack: what tools/pets.py packed -> the numbers a mesh and a picture are made of.

		Unpack.open({ StringValue }) -> buffer                     base64 and zstd undone
		Unpack.inflate(buffer) -> buffer                           only zstd
		Unpack.parts(data, rest?, lift?, thin?) -> { part }        in the order they lie in the file; lift: see Unpack.lit; thin: the
		                                                           ink line is so many times as thick as it was packed (1)
		    part = { name, rigid, width, pixels (RGBA), places, normals, uvs, faces, bones, weights, low, high, triangles }
		    places normals uvs   one entry a corner: Vector3, Vector3, Vector2;  1 = body height
		    faces                { a, b, c } numbers of corners;  the ink comes after the skin, with corners of its own
		    bones, weights       one list a corner: numbers of the rig's bones, shares that add up to 1 (nil for a rigid part)

		Unpack.lit(r, g, b, lift) -> number                        a colour (0 to 255 each) with light of its own, as a pixel:
		                                                           `lift` times as bright, the same hue, never quite white
	rest() is called every few hundred corners and may yield: a form is unpacked a little per frame.
	The format is written down in tools/pets.py.
]]

local EncodingService = game:GetService("EncodingService") :: any

local Unpack = {}

local readu8, readu16, readf32 = buffer.readu8, buffer.readu16, buffer.readf32
local band, rshift, lshift = bit32.band, bit32.rshift, bit32.lshift
local v3 = Vector3.new
local SOME = 400

function Unpack.open(pieces: { any }): buffer
	table.sort(pieces, function(a, b)
		return a.Name < b.Name
	end)
	local text = table.create(#pieces)
	for i, piece in pieces do
		text[i] = piece.Value
	end
	return Unpack.inflate(EncodingService:Base64Decode(buffer.fromstring(table.concat(text))))
end

function Unpack.inflate(packed: buffer): buffer
	return EncodingService:DecompressBuffer(packed, (Enum :: any).CompressionAlgorithm.Zstd)
end

-- How bright each byte of a picture is.
local BRIGHT = table.create(256)
for i = 0, 255 do
	BRIGHT[i + 1] = if i <= 10 then i / 255 / 12.92 else ((i / 255 + 0.055) / 1.055) ^ 2.4
end
local KNEE = 0.75 -- from here on it rises less and less: a pale coat in the sun keeps its folds

local function byte(bright: number): number
	local v = if bright <= 0.0031308 then bright * 12.92 else 1.055 * bright ^ (1 / 2.4) - 0.055
	return math.clamp(math.floor(v * 255 + 0.5), 0, 255)
end

function Unpack.lit(r: number, g: number, b: number, lift: number): number
	if lift ~= 1 then
		local x, y, z = BRIGHT[r + 1], BRIGHT[g + 1], BRIGHT[b + 1]
		local most = math.max(x, y, z)
		local goal = most * lift
		if goal > KNEE then
			goal = math.max(most, KNEE + (1 - KNEE) * (1 - math.exp((KNEE - goal) / (1 - KNEE))))
		end
		local k = if most > 0 then goal / most else 1
		r, g, b = byte(x * k), byte(y * k), byte(z * k)
	end
	return r + g * 256 + b * 65536 + 255 * 16777216
end

local function nothing() end

function Unpack.parts(data: buffer, rest: (() -> ())?, lift: number?, thin: number?): { any }
	local pause: () -> () = rest or nothing
	local at = 0

	-- One row of numbers below 128^n, seven bits at a time.
	local function row(count: number): { number }
		local out = table.create(count)
		local p = at
		for i = 1, count do
			local byte = readu8(data, p)
			p += 1
			if byte > 127 then
				local value, shift = band(byte, 127), 7
				repeat
					byte = readu8(data, p)
					p += 1
					value += lshift(band(byte, 127), shift)
					shift += 7
				until byte < 128
				byte = value
			end
			out[i] = byte
		end
		at = p
		pause()
		return out
	end

	-- The same with a sign.
	local function signed(count: number): { number }
		local out = row(count)
		for i = 1, count do
			local value = out[i]
			out[i] = if band(value, 1) == 0 then rshift(value, 1) else -rshift(value + 1, 1)
		end
		return out
	end

	-- Signed bytes, each added to the one before (or to a base), wrapped at 256.
	local function bytes(count: number, base: { number }?, of: { number }?): { number }
		local out, last = table.create(count), 0
		for i = 1, count do
			local value = (if base and of then base[of[i]] else last) + readu8(data, at + i - 1)
			value = band(value + 128, 255) - 128
			out[i], last = value, value
		end
		at += count
		return out
	end

	local function direction(x: number, y: number): Vector3
		x /= 127
		y /= 127
		local z = 1 - math.abs(x) - math.abs(y)
		if z < 0 then
			x, y =
				(1 - math.abs(y)) * (if x >= 0 then 1 else -1), (1 - math.abs(x)) * (if y >= 0 then 1 else -1)
		end
		return v3(x, y, z).Unit
	end

	local parts = {}
	local count = readu8(data, 0)
	at = 1
	for index = 1, count do
		local length = readu8(data, at)
		local name = buffer.readstring(data, at + 1, length)
		at += 1 + length
		local rigid = readu8(data, at) == 1
		local shell, ink = readu16(data, at + 1), readu16(data, at + 3)
		local skin, inked = readu16(data, at + 5), readu16(data, at + 7)
		local low = v3(readf32(data, at + 9), readf32(data, at + 13), readf32(data, at + 17))
		local step = readf32(data, at + 21)
		local width, colours = readu16(data, at + 25), readu16(data, at + 27)
		at += 29

		-- The faces, and with them the places: a new corner lies near the ones its triangle already has.
		local codes = row(skin * 3)
		local dx, dy, dz = signed(shell), signed(shell), signed(shell)
		local qx, qy, qz = table.create(shell + ink), table.create(shell + ink), table.create(shell + ink)
		local faces = table.create(skin + inked)
		local seen = 0
		local lx, ly, lz = 0, 0, 0
		for t = 0, skin - 1 do
			local face = table.create(3) :: { number }
			local had = seen
			local newest = seen
			for c = 1, 3 do
				local code = codes[t * 3 + c]
				if code == 0 then
					newest += 1
					face[c] = newest
				else
					face[c] = newest - code + 1
				end
			end
			for c = 1, 3 do
				local v = face[c]
				if v > had and v == seen + 1 then
					local n, x, y, z = 0, 0, 0, 0
					for o = 1, 3 do
						local q = face[o]
						if q <= seen then
							n += 1
							x += qx[q]
							y += qy[q]
							z += qz[q]
						end
					end
					if n > 0 then
						lx, ly, lz = x // n, y // n, z // n
					end
					lx += dx[v]
					ly += dy[v]
					lz += dz[v]
					qx[v], qy[v], qz[v] = lx, ly, lz
					seen = v
				end
			end
			faces[t + 1] = face
			if t % SOME == 0 then
				pause()
			end
		end

		local nx, ny = bytes(shell), bytes(shell)
		local du, dv = signed(shell), signed(shell)
		local uvs = table.create(shell + ink)
		local u, v = 0, 0
		for i = 1, shell do
			u += du[i]
			v += dv[i]
			uvs[i] = Vector2.new(u / (width * 2), v / (width * 2))
		end
		pause()

		if inked > 0 then
			local over, newest = row(shell), 0
			local under = table.create(ink)
			for i = 1, shell do
				local code = over[i]
				if code == 0 then
					newest += 1
					under[newest] = i
					over[i] = newest
				else
					over[i] = newest - code + 1
				end
			end
			local ex, ey, ez = signed(ink), signed(ink), signed(ink)
			local k = thin or 1
			for i = 1, ink do
				local base = under[i]
				qx[shell + i], qy[shell + i], qz[shell + i] =
					qx[base] + ex[i] * k, qy[base] + ey[i] * k, qz[base] + ez[i] * k
			end
			table.move(bytes(ink, nx, under), 1, ink, shell + 1, nx)
			table.move(bytes(ink, ny, under), 1, ink, shell + 1, ny)
			local spot = Vector2.new(readu16(data, at) / (width * 2), readu16(data, at + 2) / (width * 2))
			at += 4
			for i = 1, ink do
				uvs[shell + i] = spot
			end
			for t = 1, skin do -- the same net, inside out
				local face = faces[t]
				faces[skin + t] = { shell + over[face[1]], shell + over[face[3]], shell + over[face[2]] }
				if t % (SOME * 2) == 0 then
					pause()
				end
			end
		end

		local all = shell + ink
		local places, normals = table.create(all), table.create(all)
		local least, most = v3(math.huge, math.huge, math.huge), v3(-math.huge, -math.huge, -math.huge)
		for i = 1, all do
			local place = low + v3(qx[i], qy[i], qz[i]) * step
			places[i], normals[i] = place, direction(nx[i], ny[i])
			least, most = least:Min(place), most:Max(place)
			if i % (SOME * 2) == 0 then
				pause()
			end
		end

		local bones, weights
		if not rigid then
			bones, weights = table.create(all), table.create(all)
			local total = 0
			for i = 0, all - 1 do
				total += readu8(data, at + i)
			end
			local b, w = at + all, at + all + total
			local known = {} -- most corners share their list with a neighbour: one table for all of them
			for i = 1, all do
				local n = readu8(data, at + i - 1)
				local key = n
				for k = 0, n - 1 do
					key = key * 128 + readu8(data, b + k)
				end
				local list = known[key]
				if not list then
					list = table.create(n)
					for k = 0, n - 1 do
						list[k + 1] = readu8(data, b + k) + 1
					end
					known[key] = list
				end
				local share = table.create(n)
				for k = 0, n - 1 do
					share[k + 1] = readu8(data, w + k) / 63
				end
				bones[i], weights[i] = list, share
				b += n
				w += n
				if i % (SOME * 2) == 0 then
					pause()
				end
			end
			at = w
		end

		local palette = table.create(colours)
		for i = 0, colours - 1 do
			palette[i] = Unpack.lit(readu8(data, at), readu8(data, at + 1), readu8(data, at + 2), lift or 1)
			at += 3
		end
		local pixels = buffer.create(width * width * 4)
		for y = 0, width - 1 do
			for i = y * width, y * width + width - 1 do
				buffer.writeu32(pixels, i * 4, palette[readu8(data, at + i)])
			end
			if y % 32 == 31 then
				pause()
			end
		end
		at += width * width

		parts[index] = {
			name = name,
			rigid = rigid,
			width = width,
			pixels = pixels,
			places = places,
			normals = normals,
			uvs = uvs,
			faces = faces,
			bones = bones,
			weights = weights,
			low = least,
			high = most,
			triangles = skin + inked,
		}
	end
	return parts
end

return Unpack
