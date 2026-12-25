--!native
--[[
	Live: the pictures of a hero that glow by themselves. The engine lights a picture on a part like plastic, on Neon as well:
	painted at 0.56 she was grey in the shade. A surface with a glow map of strength 3 looks as it was painted, in shade and
	sun and at every quality level (measured in Studio, 23 December 2026: design/engine-facts.md). It is smooth as well: on a
	rough surface the shine of a low sun spreads over all of her, and she stood in a white fog every evening.

		Live.image(side, near, spare?) -> EditableImage | nil     nil: no memory for it, or over the budget. spare: a picture
		                                                  of that size must still fit beside it (her face; every bake takes one)
		Live.room(side) -> bool                           is there memory for one more, for as long as a bake takes?
		Live.surface(image, share?) -> SurfaceAppearance  yields. Clone it for the next part. share: its paint is multiplied
		                                                  with it, for a picture painted in full colour
		Live.free(image)                                  when no part shows it any more: a clone that still did turns to glass
		Live.kept() -> pictures, bytes
		Live.side() -> 1024 or 512                        how large her own sheets are on this screen
		Live.strength() -> number                         how strongly she glows in the light of this moment. One place to tune

	A live game takes only live pictures in a surface, 4 bytes a texel, and they last as long as anybody shows them.
]]

local AssetService = game:GetService("AssetService") :: any
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

type Any = any

local Live = {
	DAY = 2.6, -- EmissiveStrength; belongs to paint at 0.56 (Craft.Glow), to a smooth surface and to the light of Stage/Measure
	NIGHT = 2.4, -- measured with a board of painted squares, 24 December (labs/pitch/board.luau): she stands out, but is no lamp
	-- The own hero is 13 MB at the most. Three times that: what she wears, what the studio tries on, what is being made.
	NEAR = 42 * 1048576,
	ALL = 64 * 1048576, -- a PC gave 80 for everything in the game
}

local held: { [Any]: { bytes: number, near: boolean } } = {}
local bytes, nearBytes = 0, 0
local white: Any, black: Any = nil, nil -- the glow map and the one that makes her smooth: one for all heroes; they stay

local function content(image: Any): Any
	return (Content :: Any).fromObject(image)
end

-- Off (the switch for editable pictures of the game), refused and out of memory are all the same here: there is none.
local function open(side: number): Any
	local fine, image = pcall(function()
		return AssetService:CreateEditableImage({ Size = Vector2.new(side, side) })
	end)
	return if fine then image else nil
end

-- One small picture of one grey.
local function plain(grey: number): Any
	local image = open(8)
	if image then
		local pixels = buffer.create(8 * 8 * 4)
		for texel = 0, 63 do
			buffer.writeu32(pixels, texel * 4, 0xFF000000 + grey * 0x010101)
		end
		image:WritePixelsBuffer(Vector2.zero, Vector2.new(8, 8), pixels)
	end
	return image
end

function Live.room(side: number): boolean
	local image = open(side)
	if image then
		image:Destroy()
	end
	return image ~= nil
end

function Live.image(side: number, near: boolean, spare: number?): Any
	white = white or plain(255)
	black = black or plain(0)
	if not white or not black then
		return nil
	end
	local size = side * side * 4
	if bytes + size > Live.ALL or near and nearBytes + size > Live.NEAR then
		return nil
	end
	local image = open(side)
	if image and spare and not Live.room(spare) then
		image:Destroy()
		image = nil
	end
	if image then
		held[image] = { bytes = size, near = near }
		bytes += size
		nearBytes += if near then size else 0
	end
	return image
end

function Live.free(image: Any)
	local one = held[image]
	if one then
		held[image] = nil
		bytes -= one.bytes
		nearBytes -= if one.near then one.bytes else 0
		image:Destroy()
	end
end

function Live.kept(): (number, number)
	local count = 0
	for _ in held do
		count += 1
	end
	return count, bytes
end

function Live.surface(image: Any, share: number?): SurfaceAppearance
	local surface = AssetService:CreateSurfaceAppearanceAsync({
		ColorMap = content(image),
		EmissiveMask = content(white),
		RoughnessMap = content(black),
	})
	surface.Name = "Glow"
	surface.EmissiveStrength = Live.strength()
	if share then
		surface.Color = Color3.new(share, share, share)
	end
	return surface
end

function Live.side(): number
	local camera = Workspace.CurrentCamera
	-- On a phone she is 250 points tall: 40 a stud, and a sheet of 512 has as many.
	return if camera and camera.ViewportSize.Y < 600 then 512 else 1024
end

--[[
	How light it is around her: the colour of the shade, and the sun, as Stage/Measure writes them: a day has 0.7 to 0.9
	(Toon Meadows at noon 0.77), the night on the ranch 0.6, the one of the Deep Sky 0.55. Whoever turns the sun of Measure has to look here. The exposure is not in it: it dims the whole picture, and her with it.
]]
local DARK, LIGHT = 0.57, 0.75
local last, asked = Live.DAY, -1

function Live.strength(): number
	local now = os.clock()
	if now - asked > 0.1 or now < asked then
		asked = now
		local shade = Lighting.OutdoorAmbient
		local light = 0.3 * shade.R + 0.6 * shade.G + 0.1 * shade.B + 0.25 * Lighting.Brightness
		local share = math.clamp((light - DARK) / (LIGHT - DARK), 0, 1)
		last = math.round((Live.NIGHT + (Live.DAY - Live.NIGHT) * share) * 50) / 50
	end
	return last
end

return Live
