--!native
--!optimize 2
-- A PNG from RGBA bytes, for the quick looks of the workshop.
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local crcs = table.create(256, 0)
for n = 0, 255 do
	local c = n
	for _ = 1, 8 do
		c = if bit32.band(c, 1) == 1 then bit32.bxor(0xEDB88320, bit32.rshift(c, 1)) else bit32.rshift(c, 1)
	end
	crcs[n + 1] = c
end

local function chunk(kind: string, data: string): string
	local body = kind .. data
	local bytes = buffer.fromstring(body)
	local c = 0xFFFFFFFF
	for i = 0, buffer.len(bytes) - 1 do
		c = bit32.bxor(crcs[bit32.band(bit32.bxor(c, buffer.readu8(bytes, i)), 255) + 1], bit32.rshift(c, 8))
	end
	return string.pack(">I4", #data) .. body .. string.pack(">I4", bit32.bxor(c, 0xFFFFFFFF))
end

return function(path: string, pixels: buffer, wide: number, tall: number)
	local rows = buffer.create((wide * 4 + 1) * tall)
	for y = 0, tall - 1 do
		buffer.copy(rows, y * (wide * 4 + 1) + 1, pixels, y * wide * 4, wide * 4)
	end
	fs.writeFile(
		path,
		"\137PNG\r\n\26\n"
			.. chunk("IHDR", string.pack(">I4I4BBBBB", wide, tall, 8, 6, 0, 0, 0))
			.. chunk("IDAT", serde.compress("zlib", buffer.tostring(rows)))
			.. chunk("IEND", "")
	)
end
