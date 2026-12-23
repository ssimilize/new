--!native
--!optimize 2
--[[
	Front: what of the head lies in the picture of the face besides the face. Under a glowing surface the paint of a corner
	counts for nothing, so the shade under the jaw, and the skin and shade from the temples back, must be in the picture too.

		Front.flat(group, colour) -> index       while the head is put on: the place of a flat colour in its uvs. The fields lie
		                                         below the chin, where nothing of the face is; Face.paint leaves plain skin
		                                         there, so with painted corners (a baked picture) it looks the same as before
		Front.new(group, side, rest) -> front    which texel is in the shade: once for all faces of a template
		front(pixels) -> pixels                  lays it over a picture of Face.paint, in place
]]

local Front = {}

type Any = any

local floor, ceil, max, min = math.floor, math.ceil, math.max, math.min

local WIDE = 0.03 -- of the picture: one field
local FIELDS = 30

local function place(number: number): (number, number)
	return (number - 0.5) * WIDE + 0.03, 1 - WIDE / 2
end

function Front.flat(group: Any, colour: number): number
	local flats = group.flats
	if not flats then
		flats = {}
		group.flats = flats
	end
	for _, one in flats do
		if one.colour == colour then
			return one.slot
		end
	end
	if #flats == FIELDS then
		return flats[1].slot -- never yet: a head has two or three
	end
	local uvs = group.uvs
	local slot = #uvs // 2 + 1
	uvs[slot * 2 - 1], uvs[slot * 2] = place(#flats + 1)
	table.insert(flats, { colour = colour, slot = slot })
	return slot
end

function Front.new(group: Any, side: number, rest: () -> ()): (buffer) -> buffer
	local uvs, face, faceUv, faceColour, colours =
		group.uvs, group.face, group.faceUv, group.faceColour, group.colours
	local flat = {}
	for _, one in group.flats or {} do
		flat[one.slot] = true
	end
	-- Per texel the paint that lies on it, 0 = nothing of the head. What looks back is covered by what looks ahead.
	local over = buffer.create(side * side * 2)
	for turn = 1, 2 do
		for t = 1, #face, 3 do
			if flat[faceUv[t]] then
				continue
			end
			local a, b, c = faceUv[t], faceUv[t + 1], faceUv[t + 2]
			local ax, ay = uvs[a * 2 - 1] * side, uvs[a * 2] * side
			local bx, by = uvs[b * 2 - 1] * side, uvs[b * 2] * side
			local cx, cy = uvs[c * 2 - 1] * side, uvs[c * 2] * side
			local area = (bx - ax) * (cy - ay) - (cx - ax) * (by - ay)
			if (area > 0) ~= (turn == 1) or math.abs(area) < 1e-6 then
				continue
			end
			local paint = faceColour[t]
			for y = max(floor(min(ay, by, cy) - 0.5), 0), min(ceil(max(ay, by, cy)), side - 1) do
				local v = y + 0.5
				for x = max(floor(min(ax, bx, cx) - 0.5), 0), min(ceil(max(ax, bx, cx)), side - 1) do
					local u = x + 0.5
					local p = ((bx - u) * (cy - v) - (cx - u) * (by - v)) / area
					local q = ((cx - u) * (ay - v) - (ax - u) * (cy - v)) / area
					if p >= -1e-4 and q >= -1e-4 and p + q <= 1.0001 then
						buffer.writeu16(over, (y * side + x) * 2, paint)
					end
				end
			end
			if t % 60 == 1 then
				rest()
			end
		end
	end
	-- Two texels further out than the head goes: between texels nothing else may shine in at its rim.
	for _ = 1, 2 do
		local more = {}
		for y = 1, side - 2 do
			for x = 1, side - 2 do
				local at = (y * side + x) * 2
				if buffer.readu16(over, at) == 0 then
					local near = max(
						buffer.readu16(over, at - 2),
						buffer.readu16(over, at + 2),
						buffer.readu16(over, at - side * 2),
						buffer.readu16(over, at + side * 2)
					)
					if near > 0 then
						table.insert(more, at)
						table.insert(more, near)
					end
				end
			end
			if y % 32 == 0 then
				rest()
			end
		end
		for i = 1, #more, 2 do
			buffer.writeu16(over, more[i], more[i + 1])
		end
	end
	-- What is painted on, and where.
	local places, shares = {}, {}
	for i = 0, side * side - 1 do
		local paint = buffer.readu16(over, i * 2)
		if paint > 0 then
			local colour = colours[paint] % 16777216
			if colour ~= 0xFFFFFF then
				table.insert(places, i * 4)
				table.insert(shares, colour)
			end
		end
		if i % 16384 == 0 then
			rest()
		end
	end
	local fields = group.flats or {}
	local wide = floor(WIDE * side)
	return function(pixels: buffer): buffer
		for i, at in places do
			local share = shares[i]
			buffer.writeu8(pixels, at, buffer.readu8(pixels, at) * (share // 65536) / 255)
			buffer.writeu8(pixels, at + 1, buffer.readu8(pixels, at + 1) * (share // 256 % 256) / 255)
			buffer.writeu8(pixels, at + 2, buffer.readu8(pixels, at + 2) * (share % 256) / 255)
		end
		for number, one in fields do
			local u, v = place(number)
			local colour = one.colour
			local word = colour // 65536 + colour // 256 % 256 * 256 + colour % 256 * 65536 + 4278190080
			for y = max(floor(v * side - wide / 2), 0), side - 1 do
				for x = floor(u * side - wide / 2), floor(u * side - wide / 2) + wide - 1 do
					buffer.writeu32(pixels, (y * side + x) * 4, word)
				end
			end
		end
		return pixels
	end
end

return Front
