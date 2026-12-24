--!native
--[[
	Express: the Sheep Express on the back of the dog of Toon Meadows, from his neck to his rump and back, by the clock: everybody sees
	it in the same place, and nothing is sent. 24 seconds each way, six seconds at each end; back it goes tail first, and
	the sheep turn round.

		Express.now(now) -> way, forward, waits      studs of the engine from the neck; seconds it still stands (0: it drives)
		Express.car(now, index) -> CFrame            0 = the engine, 1 to CARS the wagons; front +z, its wheels on the rails
		Express.rail(way) -> x, y, z                 the middle between the rails
		Express.LONG, CARS, SCALE, SPEED
]]
local Dog = require(script.Parent.Dog)

local Express = {}

local FROM, TILL = 0.045, 0.955 -- of Dog.line
local SWEEP = Dog.RADIUS * Dog.WAY
local DRIVE, WAIT, EASE = 24, 6, 3
local GAP = 13.4 -- from wagon to wagon
local FIRST = 15.2 -- from the engine to the first
local HIGH = 0.75 -- top of a rail over his fur

Express.CARS = 4
Express.SCALE = 0.72
Express.LONG = SWEEP * (TILL - FROM)
local BEHIND = FIRST + GAP * (Express.CARS - 1) + 7 -- how much of the train is behind the middle of the engine
local AHEAD = 9
local RUN = Express.LONG - BEHIND - AHEAD
Express.SPEED = RUN / (DRIVE - EASE)
Express.ROUND = 2 * (DRIVE + WAIT)

function Express.rail(way: number): (number, number, number)
	local t = FROM + way / SWEEP
	local x, y, z = Dog.skin(t, 0.5)
	return x, y + HIGH, z
end

-- Slowly off, evenly, slowly to a stop: 0 to 1.
local function glide(t: number): number
	local v = 1 / (DRIVE - EASE)
	if t < EASE then
		return v * t * t / (2 * EASE)
	elseif t > DRIVE - EASE then
		return 1 - v * (DRIVE - t) ^ 2 / (2 * EASE)
	end
	return v * (t - EASE / 2)
end

function Express.now(now: number): (number, boolean, number)
	local t = now % Express.ROUND
	if t < WAIT then
		return BEHIND, true, WAIT - t
	elseif t < WAIT + DRIVE then
		return BEHIND + RUN * glide(t - WAIT), true, 0
	elseif t < 2 * WAIT + DRIVE then
		return BEHIND + RUN, false, 2 * WAIT + DRIVE - t
	end
	return BEHIND + RUN * (1 - glide(t - 2 * WAIT - DRIVE)), false, 0
end

function Express.car(now: number, index: number): CFrame
	local way = Express.now(now) - (if index > 0 then FIRST + GAP * (index - 1) else 0)
	local ax, ay, az = Express.rail(way + 4)
	local bx, by, bz = Express.rail(way - 4)
	local a, b = Vector3.new(ax, ay, az), Vector3.new(bx, by, bz)
	local middle = (a + b) / 2
	return CFrame.lookAt(middle, middle + (b - a)) -- its front is +z
end

return Express
