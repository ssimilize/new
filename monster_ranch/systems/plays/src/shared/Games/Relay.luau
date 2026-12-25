--!strict
--[[
	Relay of lights: once round the lawn, four times, each lap larger than the one before: a kitten through the thistles, a house over the hurdles,
	a horse over the puddles, a hill through the towers of blocks. The baton is the Big itself: it goes over when two of a team touch, while
	both are running. Two teams start opposite each other and run the same way round: one always sees whom one is chasing.

		Relay.at(angle, r) -> x, z                studs from the middle; angle 0 is the flag of team 1, pi that of team 2
		Relay.gate(team) -> angle
		Relay.ahead(from, to) -> -pi .. pi        how far `to` lies before `from`, in the way they run
		Relay.things(lap, seed) -> { { a, r } }   what lies in the way on this lap: a = how far from the own flag
		Relay.KINDS[lap] = { size, half, high, jump, good }    high: over it one is free; good: running into it is what one wants
		Relay.pace(size, push) -> studs a second  push = "fast" | "slow" | false

	now (row.now) = { teams = { [1 | 2] = { lap = 1 .. 5, run = key | false, next = key | false, push = "fast" | "slow" | false, till,
	                                       since, hit = { [n as text] = true }, back = the lap is done, he may give it,
	                                       off = the first runner has been at his flag and is under way } }, seed, won = team | false }
]]
local Relay: any = {
	ROUNDS = 3,
	FOLK = 4,
	LONG = 75, -- longer than a race takes
	LAPS = 4,
	R = 41, -- of the track, WIDE to both sides
	WIDE = 9,
	INSIDE = 27, -- whoever is nearer to the middle does not get on
	TOUCH = 2.6, -- studs beside the bodies
	RUNS = 11, -- studs a second: so fast the next one has to be, that it goes over in full flight
	FAST = 1.6,
	SLOW = 0.9,
	SHOW = 3.4,
	PACE = { 17, 27, 22, 20 },
	KINDS = {
		{ size = 0, half = 1.7, high = 3, name = "thistle" },
		{ size = 1, half = 1.2, high = 1.6, wide = true, jump = true, name = "hurdle" },
		{ size = 2, half = 5, high = 0.8, jump = true, name = "puddle" },
		{ size = 3, half = 4, high = 99, good = true, name = "blocks" },
	},
}

local TAU = 2 * math.pi

function Relay.at(angle: number, r: number): (number, number)
	return math.sin(angle) * r, math.cos(angle) * r
end

function Relay.gate(team: number): number
	return if team == 1 then 0 else math.pi
end

function Relay.ahead(from: number, to: number): number
	return (to - from + math.pi) % TAU - math.pi
end

-- Three thistles beside each other leave one gap; hurdles lie right across.
function Relay.things(lap: number, seed: number): { { a: number, r: number } }
	local list = {}
	local kind = Relay.KINDS[lap]
	local places = if lap == 1 then 5 elseif lap == 4 then 5 else 4
	for n = 1, places do
		local a = 0.75 + (n - 1) * (TAU - 1.5) / (places - 1)
		local roll = (seed * 7 + n * 13 + lap * 5) % 11
		if lap == 1 then
			for k = -1, 1 do
				if k ~= roll % 3 - 1 then
					table.insert(list, { a = a, r = Relay.R + k * 5.5 })
				end
			end
		elseif kind.wide then
			table.insert(list, { a = a, r = Relay.R })
		else
			table.insert(list, { a = a, r = Relay.R + (roll % 3 - 1) * (if lap == 3 then 4 else 5) })
		end
	end
	return list
end

function Relay.pace(size: number, push: any): number
	return Relay.PACE[size + 1] * (if push == "fast" then 1.18 elseif push == "slow" then 0.45 else 1)
end

return Relay
