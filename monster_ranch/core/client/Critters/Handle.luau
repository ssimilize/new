--[[
	Handle: what WalkTo, Do and Evolve give back.
		handle.Done      true when it is over
		handle.Cut       true when it ended because something else began
		handle:Then(fn)  fn(handle) when it is over, or at once if it is
		handle:Wait()    waits until it is over
		handle:Stop()    ends it now, softly
]]

local Handle = {}
Handle.__index = Handle

function Handle.new(stop: (() -> ())?)
	return setmetatable({ Done = false, Cut = false, _stop = stop }, Handle)
end

function Handle:_finish(cut: boolean?)
	if self.Done then
		return
	end
	self.Done, self.Cut = true, cut == true
	local after = self._after
	self._after = nil
	for _, fn in after or {} do
		task.spawn(fn, self)
	end
end

function Handle:Then(fn)
	if self.Done then
		task.spawn(fn, self)
	else
		self._after = self._after or {}
		table.insert(self._after, fn)
	end
	return self
end

function Handle:Wait()
	while not self.Done do
		task.wait()
	end
	return self
end

function Handle:Stop()
	if not self.Done and self._stop then
		self._stop()
	end
	self:_finish(true)
end

return Handle
