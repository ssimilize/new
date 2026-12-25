--!strict
--[[
	Sneeze: a Hill asleep, and its nose itches. Kittens who run about under it while it breathes in tickle it; after three breaths its head
	is high up, and for two seconds everybody chooses a size. Then it sneezes, and the size decides: a kitten flies over the land, a horse
	tumbles, a house stands and catches what comes out of the fur, whoever hides behind a house feels nothing, and a Hill blows it all back.

		Sneeze.breath(step, age) -> "in" | "out", share 0..1       age = seconds since this step began; faster with every step
		Sneeze.wind(right, ahead) -> 0..1                          how hard it blows there, in the frame of the nose
		Sneeze.judge(bodies) -> { [key] = "fly" "roll" "stand" "safe" "back" }, back       bodies = { { key, x, z, size } }; back = a Hill
		                                                           stood in it: nobody else is blown away. Who is not in the wind is not in it
		Sneeze.throw(right, ahead, what) -> up, right, ahead       studs a second
		Sneeze.land(seed) -> right, ahead                          where the print lies on which a kitten comes down best
	now = { seed, step = 0..3, fill = 0..4 quarters, since, at = when it sneezes | false, ends = false | { at, who = { [u<id>] = what }, back },
	        landed = { [u<id>] = true }, who = { [u<id>] = true }, shut = nil | until when it turns its nose away }
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

type Body = { key: string, x: number, z: number, size: number }

local Sneeze = {}

Sneeze.STEPS = 3
Sneeze.REACH = 15 -- studs round the nose in which one tickles
Sneeze.RUN = 5 -- studs a second: whoever only stands there does not tickle
Sneeze.TICKLE = 1.7 -- seconds of one kitten; two are as quick again, more are not
Sneeze.WARN = 2.4 -- seconds to choose
Sneeze.AFTER = 6 -- seconds until everybody is down again and it is over
Sneeze.FAR = 110
Sneeze.PRINT = 14 -- studs beside the print still count
local IN, OUT, QUICKER = 2.6, 1.5, 0.86

function Sneeze.breath(step: number, age: number): (string, number)
	local pace = QUICKER ^ step
	local t = math.max(0, age) / pace % (IN + OUT)
	return if t < IN then "in" else "out", if t < IN then t / IN else (t - IN) / OUT
end

function Sneeze.wind(right: number, ahead: number): number
	if ahead < -8 or ahead > Sneeze.FAR or math.abs(right) > 18 + math.max(0, ahead) * 0.5 then
		return 0
	end
	return 1 - 0.5 * math.max(0, ahead) / Sneeze.FAR
end

function Sneeze.judge(bodies: { Body }): ({ [string]: string }, boolean)
	local what, back = {} :: { [string]: string }, false
	for _, body in bodies do
		back = back or body.size == 3 and Sneeze.wind(body.x, body.z) > 0
	end
	for _, body in bodies do
		if Sneeze.wind(body.x, body.z) <= 0 then
			continue
		end
		local safe = back
		for _, wall in bodies do
			if wall.key ~= body.key and wall.size >= 2 and wall.size > body.size and wall.z < body.z then
				safe = safe or Sneeze.wind(wall.x, wall.z) > 0 and math.abs(wall.x - body.x) < 15
			end
		end
		what[body.key] = if body.size == 3
			then "back"
			elseif safe then "safe"
			elseif body.size == 0 then "fly"
			elseif body.size == 1 then "roll"
			else "stand"
	end
	return what, back
end

function Sneeze.throw(right: number, ahead: number, what: string): (number, number, number)
	local hard = math.max(0.5, Sneeze.wind(right, ahead))
	-- away from a point behind the nose: whoever stands to the left flies to the left
	local z = math.max(0, ahead) + 26
	local far = math.sqrt(right * right + z * z)
	local speed = if what == "fly" then 60 + 24 * hard else 44 * hard
	return if what == "fly" then 100 + 45 * hard else 38, right / far * speed, z / far * speed
end

function Sneeze.land(seed: number): (number, number)
	local rng = Rng.new(seed)
	local side = math.floor(rng:Next() * 3) - 1
	return side * (45 + rng:Next() * 20), 140 + rng:Next() * 30
end

return Sneeze
