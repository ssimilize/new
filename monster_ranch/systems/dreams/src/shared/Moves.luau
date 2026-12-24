--[[
	Moves: what a trouble (and a sleeper's call) does to a body that moves, as numbers for Ground: pure, the same for my device and for the
	bot in the specs. What changes sizes (bolt, bloom, echo, slam) is the server's.

	  Moves.at(what, seconds, body) -> { lift, light, slow, wx, wz, up }
	      what = { troubles = { id }, power = id | nil }      seconds = since the floor began
	      body = { x, y, z, size, still = seconds without moving, covered = under a shelter, back = { x, z } towards the last hem,
	               hole = { x, z } the middle of the room, fore = { x, z } the next hem, was = seconds of the last call }
	      lift light slow   0 to 1, as riding knows them      wx wz   studs a second that carry her along
	      up                thrown upwards now, studs a second; 0 = no
	  Moves.every(id) -> seconds from one act to the next, 0 = it is always there
	  Moves.warns(id, seconds) -> 0..1        how near the next act is: what shows itself before it happens
]]

local Troubles = require(script.Parent.Troubles)

local Moves = {}

local WARN = 1.4 -- seconds a trouble announces itself

-- Did a beat of `every` seconds fall between two moments? The first one comes after a whole turn.
local function fell(every: number, was: number, now: number): boolean
	return math.floor(now / every) > math.floor(was / every) and now >= every
end

function Moves.warns(id: string, seconds: number): number
	local every = Troubles.ById[id].every
	if every < 3 then
		return 0
	end
	local left = every - seconds % every
	return if left < WARN then 1 - left / WARN else 0
end

function Moves.every(id: string): number
	return Troubles.ById[id].every
end

local function toward(out: any, x: number, z: number, speed: number)
	local d = math.sqrt(x * x + z * z)
	if d > 1 then
		out.wx += x / d * speed
		out.wz += z / d * speed
	end
end

local ACT: { [string]: (any, number, any) -> () } = {
	-- Hic. Everybody is thrown up a little, the big ones less.
	updraft = function(out, now, body)
		if fell(Troubles.ById.updraft.every, body.was, now) then
			out.up = ({ 84, 84, 60, 40 })[body.size + 1]
		end
	end,
	-- The ground is hot: who stands still hops from one foot to the other.
	comet = function(out, now, body)
		if body.still > 0.9 and fell(1, body.was, now) then
			out.up = ({ 22, 26, 24, 20 })[body.size + 1]
		end
	end,
	-- A kitten in a soap bubble rises for a second and a half and comes down softly.
	bubble = function(out, now, body)
		if body.size <= 1 and now >= 5 and now % Troubles.ById.bubble.every < 1.5 then
			out.lift = if body.size == 0 then 0.32 else 0.2
		end
		out.light = math.max(out.light, 0.3)
	end,
	float = function(out)
		out.light = 0.75
	end,
	-- A button hole opens in the middle of the room and wants to be buttoned up; it only reaches those who are light.
	blackhole = function(out, now, body)
		if now >= 7 and now % Troubles.ById.blackhole.every < 2.2 then
			toward(out, body.hole.x - body.x, body.hole.z - body.z, ({ 12, 14, 5, 0 })[body.size + 1])
		end
	end,
	-- The rope pulls back towards where one came from, in short tugs.
	lasso = function(out, now, body)
		if now >= 5 and now % Troubles.ById.lasso.every < 1.1 then
			toward(out, body.back.x - body.x, body.back.z - body.z, ({ 0, 34, 14, 0 })[body.size + 1])
		end
	end,
	-- The one who was me walks where I was three seconds ago. Whoever dawdles is hugged, and hugged all the way back a bit.
	copy = function(out, now, body)
		if body.still > 2.6 and body.size <= 1 and now >= 4 then
			toward(out, body.back.x - body.x, body.back.z - body.z, 30)
		end
	end,
	-- Monday morning: everybody is slow, whoever is big most of all.
	cloud = function(out, _, body)
		out.slow = ({ 0.3, 0.45, 0.6, 0.6 })[body.size + 1]
	end,
}

-- A call is the same power, asked for: strong, and only for good.
local CALL: { [string]: (any, any) -> () } = {
	updraft = function(out, body)
		out.lift = ({ 1, 0.9, 0.5, 0 })[body.size + 1]
	end,
	bubble = function(out, body)
		out.lift = math.max(out.lift, ({ 0.6, 0.5, 0, 0 })[body.size + 1])
		out.light = 1
	end,
	float = function(out)
		out.light = 1
	end,
	comet = function(out)
		out.slow = -0.6 -- faster
	end,
	bolt = function(out)
		out.slow = -0.6
	end,
	-- The rope carries her through the air to the next hem.
	lasso = function(out, body)
		local pull = ({ 44, 44, 34, 20 })[body.size + 1]
		toward(out, body.fore.x - body.x, body.fore.z - body.z, pull)
		out.lift = ({ 0.5, 0.45, 0.3, 0 })[body.size + 1]
		out.light = 1
	end,
	echo = function(out)
		out.light = 0.8 -- every leap twice as long
	end,
}

function Moves.at(what: any, seconds: number, body: any): any
	local out = { lift = 0, light = 0, slow = 0, wx = 0, wz = 0, up = 0 }
	if not body.covered then
		for _, id in what.troubles do
			if ACT[id] then
				ACT[id](out, seconds, body)
			end
		end
	end
	if what.power and CALL[what.power] then
		CALL[what.power](out, body)
	end
	return out
end

return Moves
