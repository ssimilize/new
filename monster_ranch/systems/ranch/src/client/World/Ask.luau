--[[
	Ask: a request that does not give up. Asks again and again until somebody answers, and does not wait for a call that hangs
	before it sends the next. Only for actions that may arrive twice.

		local ok, answer = Ask(ctx, "Collect", nil)          ok = nil: nobody ever answered. Yields.
]]

local LOST = { ["Connection problem. Try again."] = true, TooFast = true, NotReady = true, Busy = true }
local TRIES = 12
local AGAIN = 1.05 -- the server takes one a second of ours
local LAST = 3

return function(ctx: any, action: string, args: any?): (boolean?, any)
	local settled, fine, said = false, nil, nil
	for try = 1, TRIES do
		task.spawn(function()
			local ok, answer = ctx.Net:Request(action, args)
			if not settled and (ok or not LOST[answer]) then
				settled, fine, said = true, ok, answer
			end
		end)
		local till = os.clock() + if try == TRIES then LAST else AGAIN
		repeat
			task.wait(0.05)
			if settled then
				return fine, said
			end
		until os.clock() >= till
	end
	return nil, nil
end
