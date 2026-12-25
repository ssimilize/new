--[[
	Cover: does the cover of the first seconds (boot/first) still lie over the screen? Behind it nobody sees a long frame, so
	whoever builds in slices may take more of each: the game is there sooner, and what is heavy lies behind the player.
	Only until the game says Ready, though: then she opens her eyes, and that has to run smoothly.

		Cover.Closed() -> boolean
		Cover.Share(seconds, closed) -> seconds     a slice: `seconds` in the game, `closed` while she sleeps
		Cover.Work(seconds, closed) -> more()       the purse: ALL who load, bake, paint or build share 4 ms of a frame, 2 ms while
		                                            frames are long. more() is asked before every piece of work: false = this frame
		                                            is full, for you (`seconds` at most) or for all. Ask for a new `more` in the
		                                            next frame. Everybody gets something: nobody waits for ever behind the others.
		                                            Frames longer than 33 ms give more in the same measure (three times at most):
		                                            else a game of 11 frames a second never gets its bodies (bus 3 filmed that)
		    local more = Cover.Work(0.003, 0.012)               local more = Cover.Work(0.002)
		    while #todo > 0 and more() do ... end               if not more() then task.wait() more = Cover.Work(0.002) end
		Cover.Work(seconds, closed, true)           the same, and it takes all that is left: for who makes the others wait meanwhile,
		                                            or a part of every frame would lie idle
		Cover.Now(seconds, closed) -> more()        so many seconds of this frame whatever the others took and however long frames
		                                            are: only for the one thing she looks at and that is not there yet
		Cover.Rest()                                between two pieces of the start: lets a frame pass when this one is full
]]

local ReplicatedFirst = game:GetService("ReplicatedFirst")

local Cover = { Clock = os.clock, Count = 0 } -- specs put a clock of their own here; Count: the number of this frame

local FRAME = 0.025 -- seconds of work in one frame of the start: she still breathes, and little time is lost

local PURSE, POOR, LONG = 0.004, 0.002, 1 / 40 -- seconds a frame for all who load; for frames longer than LONG
local CLOSED = 0.024 -- the same while she sleeps
local MOST = 3 -- so many times the share in very long frames: a slow machine loads as much in a second as a fast one
local LEAST = 0.00025 -- so much everybody gets, however late in the frame

local started: number? = nil
local left = PURSE
local more = 1 -- the measure of this frame

function Cover.Closed(): boolean
	return ReplicatedFirst:GetAttribute("Covered") == true
end

function Cover.Share(seconds: number, closed: number): number
	return if Cover.Closed() and ReplicatedFirst:GetAttribute("Ready") == nil then closed else seconds
end

-- A new frame begins (Steps says it, before all jobs).
function Cover.Frame(dt: number)
	Cover.Count += 1
	more = math.clamp(dt * 30, 1, MOST)
	left = Cover.Share((if dt > LONG then POOR else PURSE) * more, CLOSED)
end

local function purse(mine: number): () -> boolean
	local last = Cover.Clock()
	return function(): boolean
		local now = Cover.Clock()
		local spent = now - last
		last = now
		mine -= spent
		left -= spent
		return mine > 0
	end
end

function Cover.Work(seconds: number, closed: number?, all: boolean?): () -> boolean
	local mine = if closed then Cover.Share(seconds * more, closed) else seconds * more
	-- Never all that is left: there may be somebody behind you.
	return purse(math.max(math.min(mine, left * (if all then 1 else 0.7)), LEAST))
end

function Cover.Now(seconds: number, closed: number): () -> boolean
	return purse(Cover.Share(seconds * more, closed))
end

function Cover.Rest()
	started = started or os.clock()
	if os.clock() - (started :: number) > FRAME then
		task.wait()
		started = os.clock()
	end
end

return Cover
