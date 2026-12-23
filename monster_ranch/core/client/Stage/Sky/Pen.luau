--[[
	Pen: draws the small crisp pictures of a sky (its sun) into an image of its own, with round strokes.

		local pen = Pen.new(384, pause?)      pixels; the picture goes from -1 to 1 in both directions, y up
		pen:Dot(x, y, radius, colour, alpha?)
		pen:Line({ x, y, x, y, ... }, width, colour, widthAtTheEnd?)
		pen:Arc(x, y, radius, from, to, width, colour, widthAtTheEnd?)       degrees, against the clock from the right
		pen:Box(x, y, wide, high, colour, alpha?)
		pen:Ball(x, y, radius, colour, light, steps?)                        lighter towards the upper left
		pen:Done() -> content                 for ImageContent, or nil where pictures may not be made
]]

local Picture = require(script.Parent.Parent.Picture)

local Pen = {}
Pen.__index = Pen

local cos, sin, rad, sqrt, max, ceil = math.cos, math.sin, math.rad, math.sqrt, math.max, math.ceil
local OVER, INSTEAD = (Enum :: any).ImageCombineType.BlendSourceOver, Enum.ImageCombineType.Overwrite

-- pause() is called after every dot; it may wait.
function Pen.new(pixels: number, pause: (() -> ())?)
	return setmetatable({
		_image = Picture.new(pixels),
		_half = pixels / 2,
		_pause = pause or function() end,
	}, Pen)
end

function Pen:Dot(x: number, y: number, radius: number, colour: Color3, alpha: number?)
	if self._image then
		local half = self._half
		self._image:DrawCircle(
			Vector2.new((x + 1) * half, (1 - y) * half),
			math.max(1, math.round(radius * half)),
			colour,
			1 - (alpha or 1),
			OVER
		)
		self._pause()
	end
end

function Pen:Box(x: number, y: number, wide: number, high: number, colour: Color3, alpha: number?)
	if self._image then
		local half = self._half
		self._image:DrawRectangle(
			Vector2.new(math.round((x - wide / 2 + 1) * half), math.round((1 - y - high / 2) * half)),
			Vector2.new(max(1, math.round(wide * half)), max(1, math.round(high * half))),
			colour,
			1 - (alpha or 1),
			if alpha then OVER else INSTEAD
		)
	end
end

function Pen:Line(points: { number }, width: number, colour: Color3, last: number?)
	local total = 0
	for i = 1, #points - 3, 2 do
		total += sqrt((points[i + 2] - points[i]) ^ 2 + (points[i + 3] - points[i + 1]) ^ 2)
	end
	local gone, ending = 0, last or width
	for i = 1, #points - 3, 2 do
		local ax, ay, bx, by = points[i], points[i + 1], points[i + 2], points[i + 3]
		local long = sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
		local steps = max(1, ceil(long / max(width, ending) * 7))
		for k = 0, steps do
			local t = k / steps
			local share = (gone + long * t) / max(total, 1e-6)
			self:Dot(ax + (bx - ax) * t, ay + (by - ay) * t, (width + (ending - width) * share) / 2, colour)
		end
		gone += long
	end
end

function Pen:Arc(
	x: number,
	y: number,
	radius: number,
	from: number,
	to: number,
	width: number,
	colour: Color3,
	last: number?
)
	local points = {}
	local steps = max(4, ceil(math.abs(to - from) / 9))
	for i = 0, steps do
		local a = rad(from + (to - from) * i / steps)
		table.insert(points, x + cos(a) * radius)
		table.insert(points, y + sin(a) * radius)
	end
	self:Line(points, width, colour, last)
end

function Pen:Ball(x: number, y: number, radius: number, colour: Color3, light: Color3, steps: number?)
	local count = steps or 14
	for i = 0, count - 1 do
		local t = i / count
		self:Dot(
			x - radius * t * 0.26,
			y + radius * t * 0.3,
			radius * (1 - t * 0.86),
			colour:Lerp(light, t ^ 0.85)
		)
	end
end

function Pen:Done(): any
	local image = self._image
	if not image then
		return nil
	end
	self._image = nil
	return Picture.keep(image)
end

return Pen
