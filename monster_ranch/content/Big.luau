--!strict
--[[
	Big: the one rule under the open world (design/wild/DESIGN.md 2, NUMBERS.md 1 and 3). A light is 1 Big. Everything that
	has a size has one of four, 0 to 3.

		Big.SIZES[size + 1]     the row of a size            Big.cost(size) -> lights
		Big.sizeOf(lights)      the largest size they fill   Big.pool(grants) -> a player's own lights, 12 at most
		Big.over(grants) -> what was granted beyond those: it burns at home
		Big.holds(memories, start?) -> the largest size a monster with so many memories holds for good
		Big.clash(a, b)         1 when a wins, -1 when b wins, 0 at the same size

	studs = height of the body; speed = studs a second; hero = height of the hero on it, 1 = normal; beat = seconds of a
	beat in the ring while the foe can still be this big
]]

export type Size = {
	id: string,
	name: string,
	cost: number,
	studs: number,
	speed: number,
	hero: number,
	beat: number,
}

local Big = {}

Big.SIZES = {
	{ id = "kitten", name = "Kitten", cost = 0, studs = 2, speed = 20, hero = 0.25, beat = 1.8 },
	{ id = "horse", name = "Horse", cost = 1, studs = 8, speed = 60, hero = 1, beat = 2 },
	{ id = "house", name = "House", cost = 3, studs = 26, speed = 36, hero = 1, beat = 2.2 },
	{ id = "hill", name = "Hill", cost = 8, studs = 96, speed = 44, hero = 1, beat = 2.4 },
} :: { Size }

Big.OLD_STUDS = 150 -- a Hill that sleeps in the land
Big.BORROW = 8 -- lights from others in one hand, at most
Big.BACK = 90 -- seconds until borrowed lights fly home
Big.HILLS = 1 -- own monsters as big as a hill at the same time
Big.MOST = 12
Big.START = 1
-- What makes the own pool grow, each once and for ever: the first new friend, then the Hill of each land (its id), and what one
-- does at home and with others: steps of the home, pages of the book, champions of the lands.
Big.GRANTS = {
	friend = 2,
	toon = 1,
	jelly = 1,
	clay = 1,
	plush = 1,
	foil = 1,
	painted = 1,
	film = 1,
	fluff = 1,
	moon = 1,
	step_3 = 1,
	step_7 = 1,
	step_9 = 1,
	pages_25 = 1,
	pages_50 = 1,
	pages_75 = 1,
	champions_9 = 1,
	champions_18 = 1,
	champions_27 = 1,
} :: { [string]: number }
Big.MEMORIES = { 3, 8, 20 } -- so many different memories and it holds a horse, a house, a hill for good; it can be each of them at once
Big.DIZZY = 12 -- seconds it holds a body that it has not lived enough for
Big.CUPS = { small = 3, great = 8 }

function Big.cost(size: number): number
	return Big.SIZES[size + 1].cost
end

function Big.sizeOf(lights: number): number
	for size = 3, 1, -1 do
		if lights >= Big.cost(size) then
			return size
		end
	end
	return 0
end

local function granted(grants: { [string]: boolean }): number
	local sum = Big.START
	for reason, lights in Big.GRANTS do
		if grants[reason] then
			sum += lights
		end
	end
	return sum
end

function Big.pool(grants: { [string]: boolean }): number
	return math.min(granted(grants), Big.MOST)
end

function Big.over(grants: { [string]: boolean }): number
	return math.max(granted(grants) - Big.MOST, 0)
end

function Big.holds(memories: number, start: number?): number
	local size = 0
	for step, count in Big.MEMORIES do
		if memories >= count then
			size = step
		end
	end
	return math.max(size, start or 0)
end

-- Bigger wins, but a kitten tickles giants: it beats house and hill, and only a horse catches it.
function Big.clash(a: number, b: number): number
	if a == b then
		return 0
	elseif a == 0 then
		return if b >= 2 then 1 else -1
	elseif b == 0 then
		return if a >= 2 then -1 else 1
	end
	return if a > b then 1 else -1
end

return Big
