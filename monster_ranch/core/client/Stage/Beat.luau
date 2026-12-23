--[[
	Beat: the one clock of 120 beats a minute. It counts on the mixer's clock, so what blinks on it and what sounds
	on it stay together for hours. What the eye gets (Now) moves smoothly from frame to frame, stands still while
	the picture is held (Stage.Freeze) and then catches up.

		beat:Now()             beats since the start; the fraction is the place inside the beat
		beat:On(fn, every?)    fn(number) on every beat, or every 2, 4 or 0.5 beats -> function that ends it
		beat:Until(every)      seconds to the next grid line (0.5 = eighth), never less than 0
		beat:At(beats)         the mixer time of a beat
		beat:Mark() -> beats   this instant is the first beat of a bar: the count jumps forward to the next multiple
		                       of 4 and runs on from there (the plank snaps up, and the whole climb hangs on that)
		beat:Exact()           the beat right now by the mixer: for scheduling, not for the eye

	When no frame came for a while (a phone put away, a window dragged) the clock waited too: the song goes on where
	it was.
]]

local PER_SECOND = 2
local ASLEEP = 0.75 -- a longer gap between two frames is a pause, not a slow frame

local Beat = {}
Beat.__index = Beat

function Beat.new(now: () -> number)
	return setmetatable({
		_now = now,
		_origin = now() + 0.1,
		_last = now(),
		_shown = 0,
		_listeners = {},
	}, Beat)
end

function Beat:Now(): number
	return self._shown
end

function Beat:At(beats: number): number
	return self._origin + beats / PER_SECOND
end

function Beat:Exact(): number
	return (self._now() - self._origin) * PER_SECOND
end

function Beat:Until(every: number): number
	local beat = self:Exact()
	return (math.ceil(beat / every - 1e-6) * every - beat) / PER_SECOND
end

function Beat:On(fn: (number) -> (), every: number?): () -> ()
	local grid = every or 1
	local listener = { fn = fn, every = grid, last = self._shown // grid }
	table.insert(self._listeners, listener)
	return function()
		local index = table.find(self._listeners, listener)
		if index then
			table.remove(self._listeners, index)
		end
	end
end

function Beat:Mark(): number
	local now = self._now()
	local count = math.max(0, math.ceil((now - self._origin) * PER_SECOND / 4 - 1e-6) * 4)
	if count < self._shown then
		count = math.ceil(self._shown / 4) * 4
	end
	self._origin = now - count / PER_SECOND
	self._last = now
	self._shown = count
	return count -- listeners hear it once, in the next step, and then the beats after it
end

function Beat:Step(dt: number, held: boolean)
	local now = self._now()
	local gap = now - self._last
	self._last = now
	if gap > ASLEEP then
		self._origin += gap - 1 / 60
	end
	if held then
		return
	end
	local behind = math.max(0, (now - self._origin) * PER_SECOND) - self._shown
	if behind > 0 then
		-- In step: just the clock. Behind after a freeze: a little faster until it is there.
		local stride = dt * PER_SECOND
		self._shown += if behind <= stride * 1.5
			then behind
			else stride + (behind - stride) * math.min(1, dt * 12)
	end
	if #self._listeners == 0 then
		return
	end
	for _, listener in table.clone(self._listeners) do
		local count = self._shown // listener.every
		if count > listener.last then
			listener.last = count
			local ok, err = pcall(listener.fn, count * listener.every)
			if not ok then
				warn("[Stage] OnBeat: " .. tostring(err))
			end
		end
	end
end

return Beat
