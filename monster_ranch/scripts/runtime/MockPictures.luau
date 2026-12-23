--[[
	MockPictures: AssetService:CreateEditableImageAsync for uploaded pictures. Like the engine it refuses a picture the
	game may not read, and that is every picture until somebody asks for one of these:

		AssetService:SetAttribute("Pictures", "grey")     a spec: 16 x 16 steps of grey, enough for rules
		PET_PICTURES="C:/.../art/export|cometkit,emberlynx" python tools/shot.py <scene>
		                                                  a scene: the textures of these forms, <folder>/<form>.png
		                                                  (8 bits a colour, not interlaced)

	The files are read when this module loads, because a file read inside a game thread never comes back to it.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local MeshAssets = require("./MeshAssets")

local MockPictures = {}

local function decode(file: string): (number, number, buffer)
	local width, height, channels = 0, 0, 0
	local parts = {}
	local at = 9
	while at < #file do
		local length = string.unpack(">I4", file, at)
		local kind = string.sub(file, at + 4, at + 7)
		if kind == "IHDR" then
			local depth, colour, _, _, interlaced
			width, height, depth, colour, _, _, interlaced = string.unpack(">I4I4BBBBB", file, at + 8)
			channels = if colour == 6 then 4 elseif colour == 2 then 3 else 0
			assert(
				depth == 8 and channels > 0 and interlaced == 0,
				"MockPictures cannot read this kind of PNG"
			)
		elseif kind == "IDAT" then
			table.insert(parts, string.sub(file, at + 8, at + 7 + length))
		end
		at += 12 + length
	end
	local raw = buffer.fromstring(serde.decompress("zlib", table.concat(parts)))
	local out = buffer.create(width * height * 4)
	local line = width * channels
	local before, now = buffer.create(line), buffer.create(line)
	for y = 0, height - 1 do
		local from = y * (line + 1)
		local filter = buffer.readu8(raw, from)
		for x = 0, line - 1 do
			local value = buffer.readu8(raw, from + 1 + x)
			local left = if x >= channels then buffer.readu8(now, x - channels) else 0
			local up = buffer.readu8(before, x)
			if filter == 1 then
				value += left
			elseif filter == 2 then
				value += up
			elseif filter == 3 then
				value += (left + up) // 2
			elseif filter == 4 then
				local corner = if x >= channels then buffer.readu8(before, x - channels) else 0
				local p = left + up - corner
				local a, b, c = math.abs(p - left), math.abs(p - up), math.abs(p - corner)
				value += if a <= b and a <= c then left elseif b <= c then up else corner
			end
			buffer.writeu8(now, x, value % 256)
		end
		for x = 0, width - 1 do
			local to = (y * width + x) * 4
			for c = 0, 2 do
				buffer.writeu8(out, to + c, buffer.readu8(now, x * channels + c))
			end
			buffer.writeu8(out, to + 3, if channels == 4 then buffer.readu8(now, x * 4 + 3) else 255)
		end
		before, now = now, before
	end
	return width, height, out
end

local read = {} -- [form] = { width, height, pixels }
do
	local folder, forms = string.match(process.env.PET_PICTURES or "", "^(.-)|(.+)$")
	for _, form in if forms then string.split(forms, ",") else {} do
		read[form] = { decode(fs.readFile(folder .. "/" .. form .. ".png")) }
	end
end

function MockPictures.install(mock)
	mock.define("AssetService", {
		methods = {
			CreateEditableImageAsync = function(self, content)
				local id = string.match(content.Uri or "", "%d+$")
				assert(id, "CreateEditableImageAsync expects the content of an uploaded picture")
				local asset = MeshAssets[id]
				local width, height, pixels
				if asset and read[asset[1]] then
					width, height, pixels = table.unpack(read[asset[1]])
				elseif self:GetAttribute("Pictures") == "grey" then
					width, height, pixels = 16, 16, buffer.create(16 * 16 * 4)
					for i = 0, 255 do
						buffer.writeu32(pixels, i * 4, i * 0x010101 + 0xFF000000)
					end
				else
					error("The experience does not have permission to read this picture", 2)
				end
				local image = self:CreateEditableImage({ Size = roblox.Vector2.new(width, height) })
				image:WritePixelsBuffer(roblox.Vector2.zero, roblox.Vector2.new(width, height), pixels)
				return image
			end,
		},
	})
end

return MockPictures
