--[[
	Paint: draws the kit's icons and materials into images on the player's device, once each, a few milliseconds a
	frame, so the game needs no uploads. (EditableImage: the owner has to switch on "Mesh / Image APIs".)

		Paint.picture(name) -> { content, size, at = { Vector2, Vector2, Vector2 } }, or nil
		Paint.tile(name) -> Content, size, or nil             a material from Tiles.luau
		Paint.On                                              false when this device gives no images: then icons are
		                                                      put together from frames and materials stay plain
	Memory: a page of 16 icons is 1 MB and is made when its first icon is needed; a material is 16 to 64 KB.
]]

local AssetService = game:GetService("AssetService")

local Cover = require(script.Parent.Parent.Cover)
local Pictures = require(script.Parent.Pictures)
local Shapes = require(script.Parent.Shapes)
local Tiles = require(script.Parent.Tiles)

local Paint = { On = true, Cell = 72, Line = 8 }

local PAGE = 512
local PER_ROW = PAGE // Paint.Cell
local PER_PAGE = PER_ROW * PER_ROW // 3 -- three pictures an icon: own colour, second colour, lines

local pages: { any } = {}
local used = 0
local pictures: { [string]: any } = {}
local tiles: { [string]: any } = {}
local queue: { () -> () } = {}
local worker: thread? = nil

local function newImage(width: number, height: number): any
	if not Paint.On then
		return nil
	end
	local ok, image = pcall(function()
		return (AssetService :: any):CreateEditableImage({ Size = Vector2.new(width, height) })
	end)
	if not ok or not image then
		Paint.On = false -- switched off for this game, or no memory left: once is enough to know
		return nil
	end
	return image
end

local function content(image: any): any
	return (Content :: any).fromObject(image)
end

function Paint.picture(name: string): any
	local known = pictures[name]
	if known ~= nil then
		return known or nil
	end
	local drawing = (Pictures :: any)[name]
	assert(drawing, "UI.Icon: there is no icon called " .. tostring(name))
	local page = used // PER_PAGE + 1
	if not pages[page] then
		local image = newImage(PAGE, PAGE)
		if not image then
			return nil
		end
		pages[page] = { image = image, content = content(image) }
	end
	local first = used % PER_PAGE * 3
	used += 1
	local size = Paint.Cell
	local at = {}
	for index = 0, 2 do
		local cell = first + index
		at[index + 1] = Vector2.new(cell % PER_ROW * size, cell // PER_ROW * size)
	end
	local picture = { content = pages[page].content, size = Vector2.new(size, size), at = at }
	pictures[name] = picture
	local image = pages[page].image
	table.insert(queue, function()
		local layers = { Shapes.raster(drawing[2], size, Paint.Line, coroutine.yield :: any) }
		for index, pixels in layers do
			image:WritePixelsBuffer(at[index], picture.size, pixels)
		end
	end)
	return picture
end

function Paint.tile(name: string): (any, Vector2?)
	local known = tiles[name]
	if known then
		return known.content, known.size
	end
	local recipe = (Tiles :: any)[name]
	assert(recipe, "UI: there is no material called " .. tostring(name))
	local size = Vector2.new(recipe.width, recipe.height)
	local image = newImage(recipe.width, recipe.height)
	if not image then
		return nil
	end
	tiles[name] = { content = content(image), size = size }
	table.insert(queue, function()
		image:WritePixelsBuffer(Vector2.zero, size, recipe.draw(recipe.width, recipe.height, coroutine.yield))
	end)
	return tiles[name].content, size
end

-- One frame's share of the work. Generous behind the cover, while the game is still loading anyway.
function Paint.step(_dt: number)
	if #queue == 0 and not worker then
		return
	end
	local began = os.clock()
	local share = Cover.Share(0.002, 0.008)
	repeat
		local thread = worker
		if not thread then
			thread = coroutine.create(table.remove(queue, 1) :: any)
			worker = thread
		end
		local ok, err = coroutine.resume(thread :: thread)
		if not ok then
			warn("[UI] a picture could not be drawn: " .. tostring(err))
		end
		if coroutine.status(thread :: thread) == "dead" then
			worker = nil
		end
	until (not worker and #queue == 0) or os.clock() - began > share
end

function Paint.waiting(): number
	return #queue + (if worker then 1 else 0)
end

return Paint
