--[[
	Ask: a question that is asked again until somebody answers. The first real answer counts.
	ask(ctx, action, args, tries?) -> ok (nil = nobody ever answered), answer.  Yields.
]]

local AGAIN = 0.55
local LOST = {
	["Connection problem. Try again."] = true,
	TooFast = true,
	NotReady = true,
	Busy = true,
}

return function(ctx: any, action: string, args: any, tries: number?): (boolean?, any)
	local settled, fine, said = false, nil :: boolean?, nil
	for try = 1, tries or 6 do
		task.spawn(function()
			local ok, answer = ctx.Net:Request(action, args)
			if not settled and (ok or not LOST[answer]) then
				settled, fine, said = true, ok, answer
			end
		end)
		local patience = os.clock() + if try == (tries or 6) then 3 else AGAIN
		repeat
			task.wait(0.03)
			if settled then
				return fine, said
			end
		until os.clock() >= patience
	end
	return nil, nil
end
