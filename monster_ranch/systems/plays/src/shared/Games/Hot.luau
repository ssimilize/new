--!strict
--[[
	Hot Big: a ball of light sits on somebody's head. Whoever has it grows a size every three seconds, scores 1, 2, 4, 8 a second, and gets
	slower. Touch her and it is yours. The ball has a cold: some time between 9 and 21 seconds it sneezes, and then whoever has it flies.

		Hot.size(held) -> 0 .. 3               how large one is after so many seconds with it
		Hot.points(held) -> n                  what they have brought, whole seconds only
		Hot.breath(seed, n) -> seconds         until the n-th ball of a round sneezes. Only the server asks
		Hot.pace(size, holds) -> studs a second
		Hot.lands(lawn, seed, x, z) -> n       the cushion on which whoever flies off from there comes down
		Hot.flight(fly, now) -> x, y, z, share, turn       fly = { x, y, z, tx, ty, tz, at, till }: high, slow at the top; turn in full circles
		Hot.jump(jump, now, hx, hy, hz) -> x, y, z, share  the ball on its way to a head

	now (row.now of the lawn) = {
		n = which ball of this round, born = when it began to breathe,
		hold = false | { key, since, sneeze = false | when: known only when its ears are back },
		safe = false | { key, till },
		jump = false | { x, y, z, to = key, at, till },
		fly = false | { key, x, y, z, tx, ty, tz, at, till, size = how large it was, lost = points } }
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)
local Rules = require(script.Parent.Parent.Rules)
local Config = require(script.Parent.Parent.Config)

local Hot: any = {
	ROUNDS = 3,
	LONG = 34, -- seconds of a round: the first sneeze after that ends it
	FOLK = 4, -- so many play at least
	GROW = 3, -- seconds a size
	RATE = { 1, 2, 4, 8 },
	WARN = 1.5, -- the ears fold back
	SAFE = 1.5, -- whoever has lost it cannot get it back at once
	FRESH = 1, -- and whoever has got it has a moment to run
	REACH = 2.2, -- studs between two bodies that touch
	FLY = 3.3, -- seconds in the air
	HIGH = 46, -- studs over the place where she took off
	JUMP = 1.5, -- seconds of the ball to its first head,
	DROP = 2.6, -- and to the next one after a sneeze: everybody watches who flies
	BLOW = 34, -- studs: so far the sneeze blows everybody over
}

-- The first moments with it are a gallop, then it gets heavy. Mount knows these speeds by World's air (client Games/Hot).
local PACE = { 20, 30, 20, 22 }
Hot.FREE = 17 -- whoever has not got it
Hot.FOLKS = { f_greedy = 1.04, f_timid = 0.96, f_fan = 0.94 } -- their share of a player's speed

function Hot.size(held: number): number
	return math.clamp(math.floor(held / Hot.GROW), 0, 3)
end

function Hot.points(held: number): number
	local sum = 0
	for second = 1, math.floor(held) do
		sum += Hot.RATE[Hot.size(second - 1) + 1]
	end
	return sum
end

function Hot.breath(seed: number, n: number): number
	return 9 + Rng.new(seed * 31 + n * 7 + 5):Next() * 12
end

function Hot.pace(size: number, holds: boolean): number
	return if holds then PACE[size + 1] else Hot.FREE
end

function Hot.lands(lawn: any, seed: number, x: number, z: number): number
	local rng = Rng.new(seed)
	local best, far = 1, -1
	for n = 1, Config.CUSHIONS do
		local cx, cz = Rules.cushion(lawn, n)
		local d = math.sqrt((cx - x) ^ 2 + (cz - z) ^ 2)
		local worth = math.min(d, 70) + rng:Next() * 45 -- never the nearest one: it is a flight
		if worth > far then
			best, far = n, worth
		end
	end
	return best
end

function Hot.flight(fly: any, now: number): (number, number, number, number, number)
	local t = math.clamp((now - fly.at) / (fly.till - fly.at), 0, 1)
	-- Time itself is slower up there: fast off, nearly still at the top, fast down.
	local s = t + 0.72 * math.sin(2 * math.pi * t) / (2 * math.pi)
	local top = math.max(fly.y, fly.ty) + Hot.HIGH
	-- up to the top in the first half, down from it in the second, both like a throw
	local y = if s < 0.5
		then fly.y + (top - fly.y) * (1 - (1 - 2 * s) ^ 2)
		else fly.ty + (top - fly.ty) * (1 - (2 * s - 1) ^ 2)
	return fly.x + (fly.tx - fly.x) * s, y, fly.z + (fly.tz - fly.z) * s, t, s * 2
end

function Hot.jump(
	jump: any,
	now: number,
	hx: number,
	hy: number,
	hz: number
): (number, number, number, number)
	local t = math.clamp((now - jump.at) / (jump.till - jump.at), 0, 1)
	local s = t * t * (3 - 2 * t)
	local up = 4 * t * (1 - t) * (10 + math.max(hy - jump.y, 0) * 0.3)
	return jump.x + (hx - jump.x) * s, jump.y + (hy - jump.y) * s + up, jump.z + (hz - jump.z) * s, t
end

return Hot
