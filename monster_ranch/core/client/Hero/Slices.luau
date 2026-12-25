--[[
	Slices: a hero is made in small pieces; between two of them the frame gets its turn. All who load share one purse (Cover.Work), so that
	nobody's clothes cost somebody else's frame.

		Slices.new(seconds?) -> rest()      paid from the purse; at most so much of a frame (3 ms)
		Slices.first() -> rest()            I am not to be seen at all yet, and nothing is as urgent as that: 8 ms of a frame on top of the
		                                    purse, for the quarter of a second of work my light version takes
		Slices.none()                       at once, in this frame
]]

local RunService = game:GetService("RunService")
local Cover = require(script.Parent.Parent.Cover)

local Slices = {}

local SHARE, COVERED = 0.003, 0.014 -- seconds of a frame; behind the cover nobody sees a long one
local FIRST, HIDDEN = 0.008, 0.024

function Slices.new(seconds: number?): () -> ()
	local share = seconds or SHARE
	local more: (() -> boolean)? = nil -- only from the first piece on: whoever waits in between for something else does not pay for that
	return function()
		if more and not more() then
			RunService.Heartbeat:Wait()
			more = nil
		end
		more = more or Cover.Work(share, COVERED)
	end
end

function Slices.first(): () -> ()
	local began = Cover.Clock()
	return function()
		if Cover.Clock() - began > Cover.Share(FIRST, HIDDEN) then
			RunService.Heartbeat:Wait()
			began = Cover.Clock()
		end
	end
end

function Slices.none() end

return Slices
