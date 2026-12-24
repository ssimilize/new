--[[
	Beat: the one clock, 120 beats a minute except in a fight. It counts on the mixer's clock, so what blinks on it and what sounds
	on it stay together for hours. What the eye gets (Now) moves smoothly from frame to frame, stands still while
	the picture is held (Stage.Freeze) and then catches up.

		beat:Now()             beats since the start; the fraction is the place inside the beat
		beat:On(fn, every?)    fn(number) on every beat, or every 2, 4 or 0.5 beats -> function that ends it
		beat:Until(every)      seconds to the next grid line (0.5 = eighth), never less than 0
		beat:At(beats)         the mixer time of a beat
		beat:Mark() -> beats   this instant is the first beat of a bar: the count jumps forward to the next multiple
		                       of 4 and runs on from there (the plank snaps up, and the whole climb hangs on that)
		beat:Exact()           the beat right now by the mixer: for scheduling, not for the eye
		beat:Steer(closes, length) -> jumped    the next bar line falls so many seconds from now, and from there on a bar lasts `length`
		                       seconds: the clock of a fight (Ring.luau). It bends the rest of this bar; only when that would sound
		                       wrong it jumps, and says so. Without numbers: 2 seconds a bar again, from the next bar line on
		beat:Share(clock, give)    one clock for everybody in a land: the bar lines go to those of `clock` (seconds, the same for
		                       all: the server's), as fast as give() allows: 0.04 = 4 % faster or slower, 0 = not now (a fight, a
		                       flight). The first time it jumps
		beat:Shared() -> beats of that clock, the same number for everybody; on the server workspace:GetServerTimeNow() * 2.
		                       Whatever comes every 8 or 16 beats counts with this one
		beat:Stretch()         how much longer than usual a beat lasts now: 1.2 in a bar of 2.4 seconds

	When no frame came for a while (a phone put away, a window dragged) the clock waited too: the song goes on where
	it was.
]]

local PER_SECOND = 2 -- beats, when nobody steers
local ASLEEP = 0.75 -- a longer gap between two frames is a pause, not a slow frame

local Beat = {}
Beat.__index = Beat

function Beat.new(now: () -> number)
	return setmetatable({
		_now = now,
		_origin = now() + 0.1,
		_rate = PER_SECOND,
		_turn = nil :: any, -- { beat, at, rate }: from this bar line on another pace
		_last = now(),
		_shown = 0,
		_listeners = {},
	}, Beat)
end

function Beat:Now(): number
	return self._shown
end

function Beat:At(beats: number): number
	local turn = self._turn
	if turn and beats >= turn.beat then
		return turn.at + (beats - turn.beat) / turn.rate
	end
	return self._origin + beats / self._rate
end

function Beat:Exact(): number
	return self:_beats(self._now())
end

function Beat:_beats(now: number): number
	local turn = self._turn
	if turn and now >= turn.at then
		self._rate, self._origin = turn.rate, turn.at - turn.beat / turn.rate
		self._turn = nil
	end
	return (now - self._origin) * self._rate
end

function Beat:Stretch(): number
	return PER_SECOND / self._rate
end

function Beat:Steer(closes: number?, length: number?): boolean
	local now = self._now()
	local beat = math.max(0, self:_beats(now))
	local line = (beat // 4 + 1) * 4
	if not closes or not length then
		if self._rate ~= PER_SECOND or self._turn then
			self._turn = { beat = line, at = self._origin + line / self._rate, rate = PER_SECOND }
		end
		return false
	end
	local pace = 4 / length
	closes = math.max(closes, 0.02)
	-- Told a little before the line of the last clash or a little after it: the line that fits better.
	local function off(to: number): number
		return math.abs(math.log((to - beat) / closes / pace))
	end
	if off(line + 4) < off(line) then
		line += 4
	end
	if off(line) <= math.log(1.3) or line - beat < 0.3 and closes < 0.3 then
		self._rate = (line - beat) / closes
		self._origin = now - beat / self._rate
		self._turn = { beat = line, at = now + closes, rate = pace }
		return false
	end
	local count = math.ceil(math.max(beat, self._shown) / 4) * 4 + math.max(0, 4 - closes * pace)
	self._rate, self._turn = pace, nil
	self._origin = now - count / pace
	self._shown = math.max(self._shown, count)
	return true
end

function Beat:Until(every: number): number
	local beat = self:Exact()
	return self:At(math.ceil(beat / every - 1e-6) * every) - self._now()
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
	local count = math.max(0, math.ceil(self:_beats(now) / 4 - 1e-6) * 4)
	if count < self._shown then
		count = math.ceil(self._shown / 4) * 4
	end
	self._rate, self._turn = PER_SECOND, nil
	self._origin = now - count / PER_SECOND
	self._last = now
	self._shown = count
	return count -- listeners hear it once, in the next step, and then the beats after it
end

function Beat:Share(clock: () -> number, give: () -> number)
	self._clock, self._give, self._joined = clock, give, false
end

function Beat:Shared(): number
	local clock = self._clock
	return if clock then clock() * PER_SECOND else self:_beats(self._now())
end

function Beat:_follow(dt: number)
	if not self._clock or self._turn or self._rate ~= PER_SECOND then
		return
	end
	local give = self._give()
	if give <= 0 then
		return
	end
	local off = (self:Shared() - self:_beats(self._now()) + 2) % 4 - 2 -- to the nearest bar line of the others
	if self._joined then
		local most = dt * PER_SECOND * give
		off = math.clamp(off, -most, most)
	else
		self._joined = true
		off %= 4 -- never back
	end
	self._origin -= off / PER_SECOND
end

function Beat:Step(dt: number, held: boolean)
	local now = self._now()
	local gap = now - self._last
	self._last = now
	if gap > ASLEEP then
		self._origin += gap - 1 / 60
		if self._turn then
			self._turn.at += gap - 1 / 60
		end
	end
	self:_follow(dt)
	if held then
		return
	end
	local behind = math.max(0, self:_beats(now)) - self._shown
	if behind > 0 then
		-- In step: just the clock. Behind after a freeze: a little faster until it is there.
		local stride = dt * self._rate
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
