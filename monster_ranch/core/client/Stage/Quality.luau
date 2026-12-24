--[[
	Quality: watches how long frames take and moves Prefs.Quality while Prefs.Auto is true: down after 5 bad seconds
	(2 very bad ones), up after 20 good ones. A level that failed is not tried again for 3 minutes, so a phone does
	not swing between two. What is slow in the first seconds may be the loading and not the machine: behind the cover
	nothing counts, and a level that failed right after it is tried again as soon as it runs well.

		quality:Frame(dt, covered)     every frame, real time       quality.Rate   frames a second of the last window
]]

local WINDOW = 5
local SLOW, AWFUL = 1 / 45, 1 / 24 -- average seconds a frame
local SMOOTH = 1 / 57
local GOOD = 4 -- good windows in a row before going up
local GRUDGE = 180
local START, SOON = 45, 2 -- seconds of the start, and the good windows it takes then

local Quality = {}
Quality.__index = Quality

function Quality.new(prefs: any)
	return setmetatable({
		Rate = 60,
		_prefs = prefs,
		_time = 0,
		_frames = 0,
		_good = 0,
		_age = 0,
		_failed = {}, -- [level] = when it was too much
	}, Quality)
end

function Quality:Frame(dt: number, covered: boolean?)
	if dt > 0.5 then -- the window was away
		return
	end
	if covered then -- there long frames are allowed (Cover.Share)
		self._time, self._frames = 0, 0
		return
	end
	self._age += dt
	self._time += dt
	self._frames += 1
	local average = self._time / self._frames
	if self._time < WINDOW and not (self._time > 2 and average > AWFUL) then
		return
	end
	self.Rate = 1 / average
	self._time, self._frames = 0, 0
	self._good = if average < SMOOTH then self._good + 1 else 0
	local prefs = self._prefs
	if not prefs.Auto() then
		return
	end
	local level = prefs.Quality()
	local start = self._age < START
	if average > SLOW and level > (prefs.Least or 1) then
		self._failed[level] = if start then nil else os.clock()
		prefs.Quality(level - 1)
	elseif
		self._good >= (if start then SOON else GOOD)
		and level < 3
		and os.clock() - (self._failed[level + 1] or -math.huge) > GRUDGE
	then
		self._good = 0
		prefs.Quality(level + 1)
	end
end

return Quality
