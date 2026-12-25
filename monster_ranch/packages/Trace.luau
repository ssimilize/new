--[[
	Trace: what xpcall gets for whatever goes wrong: the words and the way there.

		local ok, err = xpcall(fn, Trace, ...)

	debug.traceback by itself takes only words: with anything else that is thrown (a table, a fault of the engine's own type) the log
	says "error in error handling" and nothing of the fault.
]]

return function(err: any): string
	return debug.traceback(tostring(err), 2)
end
