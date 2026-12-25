--!strict
--[[
	Rounds: joining in at a workplace, 20 to 40 seconds with whoever works there (design/wild/home/WORK.md 5). Pure: what the hands do and
	when it counts. Nothing can be lost: a slip is a joke and costs the time it takes.

	  garden   hold to pull a root, let go when it squeaks. Too long, and a mole hangs on it and waves: that counts as well
	  mill     sit on a sail, jump off at the top into the flour
	  oven     she tosses the dough, one steers under it with the tray; higher every time

	Every toy has the same tempo for one size of the worker: a kitten quick and light, a hill one slow boom (TEMPO).
	A round is worth something once a game day at each place: Rounds.day.
]]
local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

local Rounds = {
	OPEN = { garden = true, mill = true, oven = true },
	TEMPO = { 0.85, 1, 1.2, 1.45 },
	LEAST = 6, -- seconds: nobody is quicker
	MOST = 50, -- then it is done, however many there are: she has played along
	HELPS = 3, -- hours one can take off one great work
	NEAR = 40,
	turns = { garden = 5, mill = 4, oven = 4 },
	GRACE = 0.65, -- garden: so long it squeaks before the mole comes
	SPIN = 3.4, -- mill: seconds once round
	HALF = 0.12, -- share of a turn to both sides of the top
	TRAY = 2.1, -- oven: studs from the middle of the tray
	WIDE = 6.5, -- studs to each side she can run
}

local function noise(seed: number, n: number): number
	local v = math.sin(seed * 12.9898 + n * 78.233) * 43758.5453
	return v - math.floor(v)
end

function Rounds.day(now: number): number
	return now // Lands.DAY
end

function Rounds.tempo(size: number): number
	return Rounds.TEMPO[math.clamp(size, 0, 3) + 1]
end

-- Garden: how long this root has to be pulled.
function Rounds.ripe(seed: number, n: number, size: number): number
	return (0.8 + 0.9 * noise(seed, n)) * Rounds.tempo(size)
end

function Rounds.pulled(held: number, ripe: number): string
	return if held < ripe then "early" elseif held <= ripe + Rounds.GRACE then "good" else "late"
end

-- Mill: angle of the sail one sits on, 0 = at the top.
function Rounds.top(angle: number): boolean
	local share = angle / (2 * math.pi)
	return math.abs(share - math.round(share)) <= Rounds.HALF
end

-- Oven: where the dough comes down, how high it flies and for how long.
function Rounds.dough(seed: number, n: number, size: number): (number, number, number)
	local side = if n % 2 == 0 then 1 else -1
	return side * (0.35 + 0.6 * noise(seed, n)) * Rounds.WIDE,
		6 + 2.5 * n,
		(1.35 + 0.2 * n) * Rounds.tempo(size)
end

function Rounds.caught(tray: number, dough: number): boolean
	return math.abs(tray - dough) <= Rounds.TRAY
end

return Rounds
