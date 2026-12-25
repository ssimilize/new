--!strict
--[[
	Together: a disk answers many questions at once much faster than one after the other.
		together(items, function(item) ... end, 16)      comes back when all are through; the first error counts. Yields.
]]

local task = require("@lune/task")

return function(items: { any }, fn: (any) -> (), many: number?)
	local next, running, fault = 1, 0, nil :: string?
	local asks, waits = coroutine.running(), false
	for _ = 1, math.min(many or 16, #items) do
		running += 1
		task.spawn(function()
			while next <= #items and not fault do
				local item = items[next]
				next += 1
				local ok, err = pcall(fn, item)
				fault = fault or if ok then nil else tostring(err)
			end
			running -= 1
			if running == 0 and waits then
				task.spawn(asks)
			end
		end)
	end
	if running > 0 then
		waits = true
		coroutine.yield()
	end
	if fault then
		error(fault, 0)
	end
end
