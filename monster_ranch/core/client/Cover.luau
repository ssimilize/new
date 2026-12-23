--[[
	Cover: does the cover of the first seconds (boot/first) still lie over the screen? Behind it nobody sees a long frame, so
	whoever builds in slices may take more of each: the game is there sooner, and what is heavy lies behind the player.
	Only until the game says Ready, though: then she opens her eyes, and that has to run smoothly.

		Cover.Closed() -> boolean
		Cover.Share(seconds, closed) -> seconds     a slice: `seconds` in the game, `closed` while she sleeps
		Cover.Rest()                                between two pieces of the start: lets a frame pass when this one is full
]]

local ReplicatedFirst = game:GetService("ReplicatedFirst")

local Cover = {}

local FRAME = 0.025 -- seconds of work in one frame of the start: she still breathes, and little time is lost

local started: number? = nil

function Cover.Closed(): boolean
	return ReplicatedFirst:GetAttribute("Covered") == true
end

function Cover.Share(seconds: number, closed: number): number
	return if Cover.Closed() and ReplicatedFirst:GetAttribute("Ready") == nil then closed else seconds
end

function Cover.Rest()
	started = started or os.clock()
	if os.clock() - (started :: number) > FRAME then
		task.wait()
		started = os.clock()
	end
end

return Cover
