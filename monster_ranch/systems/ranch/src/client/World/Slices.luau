--[[
	Slices: work that may take its time, a little of it in every frame, so that nothing ever stutters.

		local slices = Slices.new()
		slices:Add(owner, fn)        fn() runs in one of the next frames; the order stays
		slices:First(owner, fn)      the same, but before all that waits
		slices:Drop(owner)           forgets what this owner still has in the line
		slices:Step(share?)          every frame: at most `share` seconds, else SLICE seconds or MOST pieces
		slices:Flush()               everything at once (specs, and before a picture)
]]

local Slices = {}
Slices.__index = Slices

local SLICE = 0.001 -- one piece can be heavier than thought: together they stay under 1.5 ms
local MOST = 5

function Slices.new()
	return setmetatable({ _line = {}, _first = 1 }, Slices)
end

function Slices:Add(owner: any, fn: () -> ())
	table.insert(self._line, { owner = owner, fn = fn })
end

-- Before everything that waits: what the first picture cannot do without.
function Slices:First(owner: any, fn: () -> ())
	table.insert(self._line, self._first, { owner = owner, fn = fn })
end

function Slices:Drop(owner: any)
	for index = self._first, #self._line do
		if self._line[index].owner == owner then
			self._line[index].owner = nil
			self._line[index].fn = nil
		end
	end
end

function Slices:Busy(): boolean
	return self._first <= #self._line
end

function Slices:_one()
	local one = self._line[self._first]
	self._first += 1
	if one.fn then
		one.fn()
	end
	if self._first > #self._line then
		self._line, self._first = {}, 1
	end
end

function Slices:Step(share: number?)
	if self._first > #self._line then
		return
	end
	local till = os.clock() + (share or SLICE)
	for _ = 1, if share then 200 else MOST do
		self:_one()
		if self._first > #self._line or os.clock() >= till then
			return
		end
	end
end

function Slices:Flush()
	while self._first <= #self._line do
		self:_one()
	end
end

return Slices
