--[[
	Picture: turns pixels that the client has made itself into a picture the engine draws anywhere: sky, particles, beams,
	labels. Each of them waits a frame or two. nil where pictures may not be made: then something plain must do.

		Picture.new(wide, tall?) -> image?                to draw on (an EditableImage)
		Picture.keep(image) -> content?                   the finished picture; the image itself is gone afterwards
		Picture.from(pixels, wide, tall?) -> content?     of a buffer, RGBA
]]

local AssetService = game:GetService("AssetService")

local Picture = {}

function Picture.new(wide: number, tall: number?): any
	local ok, image = pcall(function()
		return (AssetService :: any):CreateEditableImage({ Size = Vector2.new(wide, tall or wide) })
	end)
	return if ok then image else nil
end

function Picture.keep(image: any): any
	local ok, content = pcall(function()
		local result, made = (AssetService :: any):CreateDataModelContentAsync(
			(Content :: any).fromObject(image)
		)
		return if result == (Enum :: any).CreateContentResult.Success then made else nil
	end)
	image:Destroy()
	return if ok then content else nil
end

function Picture.from(pixels: buffer, wide: number, tall: number?): any
	local image = Picture.new(wide, tall)
	if not image then
		return nil
	end
	image:WritePixelsBuffer(Vector2.zero, Vector2.new(wide, tall or wide), pixels)
	return Picture.keep(image)
end

return Picture
