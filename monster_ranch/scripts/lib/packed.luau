--!strict
-- Packed: the bytes of a built place with every block in zstd (scripts/pack says why). Every block is unpacked again and compared.
--     require("./lib/packed")(place) -> string

local serde = require("@lune/serde")

-- One bare block of LZ4 (Lune reads only whole LZ4 files): literals, then a piece of what is there already, again and again.
local function unlz4(data: string, size: number): string
	local source, out = buffer.fromstring(data), buffer.create(size)
	local at, to, last = 0, 0, #data
	local function long(count: number): number
		if count == 15 then
			repeat
				local more = buffer.readu8(source, at)
				at += 1
				count += more
			until more < 255
		end
		return count
	end
	while at < last do
		local token = buffer.readu8(source, at)
		at += 1
		local literals = long(token // 16)
		buffer.copy(out, to, source, at, literals)
		at += literals
		to += literals
		if at >= last then
			break -- the last one has no piece
		end
		local back = buffer.readu16(source, at)
		at += 2
		local count = long(token % 16) + 4
		if back >= count then
			buffer.copy(out, to, out, to - back, count)
		else -- it repeats itself
			for i = 0, count - 1 do
				buffer.writeu8(out, to + i, buffer.readu8(out, to + i - back))
			end
		end
		to += count
	end
	assert(to == size, "a block does not unpack")
	return buffer.tostring(out)
end

local HEAD, FRAME = 32, 16
local LEVEL = 6 -- three seconds; without a number Lune takes the hardest, which takes minutes
local ZSTD = "\x28\xB5\x2F\xFD"

return function(place: string): string
	assert(string.sub(place, 1, 8) == "<roblox!", "no place in the binary format")
	local out = { string.sub(place, 1, HEAD) }
	local at = HEAD + 1
	while at <= #place do
		local packed, size = string.unpack("<I4I4", place, at + 4)
		local data = string.sub(place, at + FRAME, at + FRAME + (if packed > 0 then packed else size) - 1)
		local best = data
		if packed > 0 and string.sub(data, 1, 4) ~= ZSTD then
			local plain = unlz4(data, size)
			local small = serde.compress("zstd", plain, LEVEL)
			if #small < #data then
				assert(serde.decompress("zstd", small) == plain, "a block came back different")
				best = small
			end
		end
		table.insert(out, string.sub(place, at, at + 3))
		table.insert(out, string.pack("<I4I4I4", if packed > 0 then #best else 0, size, 0))
		table.insert(out, best)
		at += FRAME + #data
	end
	return table.concat(out)
end
