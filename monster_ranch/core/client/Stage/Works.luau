--[[
	Works: the workplaces at home are heard as one rhythm. Whoever works strikes on the grid of the song, each place in a pattern of
	its own that fits between the others: the press is the drum, the mill the brush, the garden and the letters are the tune. One
	place is a tick in a quiet garden; twelve are a band. NOBODY HAS HEARD IT YET.

		Stage.Works:Set({ { place = "garden", at = part }, ... })     who works now and where; again whenever that changes; {}: none
		Works.List                                                    place -> two bars of sixteen sixteenths

	The places are those of content/Powers (`work`). The six nearest are played, within 70 studs, a few sixteenths of a second ahead.
]]

local Where = require(script.Parent.Where)

local NEAR, MOST = 70, 6
local AHEAD = 0.15
local BEATS = 0.25 -- of a sixteenth

local List: { [string]: { string } } = {
	press = { "x.......x.......", "x.......x.....x." }, -- the drum
	oven = { "....x.......x...", "....x.......x..." }, -- and what answers it
	mill = { "..x...x...x...x.", "..x...x...x...x." }, -- the brush
	fetch = { "x.x.....x.x.....", "x.x.....x.x.x.x." }, -- sticks, stacked
	garden = { "x..x..x.........", "x..x..x...x....." }, -- the tune, in threes
	post = { "..........x..x..", "..........x..x.x" }, -- which it finishes
	copier = { "......x.......x.", "......x.......x." },
	tower = { "x...............", "........x......." },
	rain = { ".....x.....x....", ".....x.......x.." },
	dye = { "............x...", "....x..........." },
	dynamo = { "........xx......", "........xx.xx..." },
	collector = { "...............x", ".......x.......x" }, -- a breath before the one
}

local Works = {}
Works.__index = Works
Works.List = List

function Works.new(beat: any, sound: any)
	return setmetatable({ _beat = beat, _sound = sound, _all = {}, _next = 0, _look = 0, _near = {} }, Works)
end

function Works:Set(all: { any })
	self._all = all
	self._look = 0
end

-- The six nearest; looked for twice a second.
function Works:_nearest(now: number): { any }
	if now < self._look then
		return self._near
	end
	self._look = now + 0.5
	local near = {}
	for _, one in self._all do
		local ok, studs = pcall(Where.distance, one.at)
		if List[one.place] and ok and studs < NEAR then
			table.insert(near, { place = one.place, at = one.at, studs = studs })
		end
	end
	table.sort(near, function(a, b)
		return a.studs < b.studs
	end)
	local taken = {} -- two gardens are one voice
	self._near = {}
	for _, one in near do
		if not taken[one.place] and #self._near < MOST then
			taken[one.place] = true
			table.insert(self._near, one)
		end
	end
	return self._near
end

function Works:Step(now: number)
	local beat = self._beat
	local place = beat:Exact() / BEATS
	if #self._all == 0 then
		self._next = math.ceil(place)
		return
	end
	local last = place + AHEAD * 8 / beat:Stretch()
	if self._next < place - 4 then
		self._next = math.ceil(place) -- after a pause
	end
	while self._next <= last do
		local step = self._next
		self._next += 1
		for _, one in self:_nearest(now) do
			local pattern = List[one.place][step // 16 % 2 + 1]
			local at = step % 16 + 1
			if string.sub(pattern, at, at) == "x" then
				local count = 0
				for index = 1, at do
					count += if string.sub(pattern, index, index) == "x" then 1 else 0
				end
				self._sound:Play("work", {
					place = one.place,
					count = count,
					at = one.at,
					delay = math.max(0.001, beat:At(step * BEATS) - now),
				})
			end
		end
	end
end

return Works
