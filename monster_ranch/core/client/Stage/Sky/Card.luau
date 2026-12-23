--[[
	Card: a piece of a world's painted sky as a small picture for the interface, 213 x 98 pixels. Painted once, small
	and one after another, 2 ms of a frame; kept as long as the game runs (80 KB each).

		Card.Get(paint, look, az, done) -> stop   paint = Sky.Paint; done(content) now or later, never when pictures may not be made
		                                        az: where in the sky, degrees to the right from the front
]]

local Picture = require(script.Parent.Parent.Picture)

local SIDE = 192 -- the sky it is cut from is four times as wide
local UNIT = SIDE * 4 / 360 -- pixels a degree
local HIGH, LOW = 38, -8 -- degrees of elevation
local WIDE = 100
local SLICE = 0.002

local Card = {}

local kept: { [string]: any } = {}
local waiting: { any } = {}
local busy = false

function Card.Cut(canvas: any, az: number): (buffer, number, number)
	local wide, high = WIDE * UNIT // 1, (HIGH - LOW) * UNIT // 1
	local from, top = ((az - WIDE / 2) % 360) * UNIT // 1, (90 - HIGH) * UNIT // 1
	local source, out = canvas:Pixels(), buffer.create(wide * high * 4)
	local first = math.min(wide, canvas.Wide - from)
	for y = 0, high - 1 do
		local row = (top + y) * canvas.Wide * 4
		buffer.copy(out, y * wide * 4, source, row + from * 4, first * 4)
		if first < wide then
			buffer.copy(out, (y * wide + first) * 4, source, row, (wide - first) * 4)
		end
	end
	return out, wide, high
end

local function work(paint: (any, number, () -> ()) -> any)
	busy = true
	local started = os.clock()
	local function pause()
		if os.clock() - started > SLICE then
			task.wait()
			started = os.clock()
		end
	end
	while #waiting > 0 do
		local one = table.remove(waiting, 1)
		if one.gone then
			continue
		end
		if kept[one.key] == nil then
			local ok, content = pcall(function()
				local canvas = paint(one.look, SIDE, pause)
				local pixels, wide, high = Card.Cut(canvas, one.az)
				canvas:Destroy()
				return Picture.from(pixels, wide, high)
			end)
			if not ok then
				warn("[Stage] the card of " .. one.look.id .. ": " .. tostring(content))
			end
			kept[one.key] = if ok then content or false else false
		end
		if kept[one.key] and not one.gone then
			one.done(kept[one.key])
		end
		pause()
	end
	busy = false
end

function Card.Get(paint: any, look: any, az: number, done: (any) -> ()): () -> ()
	local key = look.id .. " " .. az
	if kept[key] ~= nil then
		if kept[key] then
			done(kept[key])
		end
		return function() end
	end
	local one = { key = key, look = look, az = az, done = done, gone = false }
	table.insert(waiting, one)
	if not busy then
		task.spawn(work, paint)
	end
	return function()
		one.gone = true
	end
end

return Card
