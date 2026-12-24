--[[
	Film: stop motion. A figure that exists as several finished models, of which one is on the picture and the others wait
	in the drawer. Nothing is baked or made while it moves.

		local film = Film.new(place, { "clay/bird_up", "clay/bird_down" }, scale)
		film:Show(2, cframe)      this model, here; film:Show(nil) = nobody
		Film.Picture(seconds)     the time of the last picture: twelve a second
]]

type Any = any

local DRAWER = CFrame.new(0, 0, 40000)

local Film = {}
Film.__index = Film

function Film.new(place: Any, names: { string }, scale: number?): Any
	local list = {}
	for index, name in names do
		list[index] = place:Put(name, DRAWER, { scale = scale or 1, shadow = false })
	end
	return setmetatable({ _list = list, _at = nil :: number? }, Film)
end

function Film:Show(index: number?, cframe: CFrame?)
	if self._at and self._at ~= index then
		self._list[self._at]:PivotTo(DRAWER)
	end
	self._at = index
	if index and cframe then
		self._list[index]:PivotTo(cframe)
	end
end

function Film.Picture(seconds: number): number
	return math.floor(seconds * 12) / 12
end

return Film
