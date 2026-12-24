--!strict
--[[
	Glad: four that answer. The pudding trembles because of the last spoon: whoever is a house leans on it, it falls, he is glad until
	it stands again. Eight bears throw her from paw to paw. The octopus juggles, one ball more for every landing in time on his head.

	  Glad.leans(dx, dz, tall) -> boolean           somebody so tall, so far from the foot of the spoon, pushes it over
	  Glad.spoon(t) -> 0..1                         t = seconds since the push: 1 = it lies; 0 = it stands
	  Glad.happy(t) -> boolean                      and so long he is glad
	  Glad.paws() -> run
	  Glad.paw(run, n, tapped) -> to | nil          she comes down on bear n: the one she is thrown to, OVER = all eight have had her, up
	                                                and into the middle; nil: he only bounces her
	  Glad.balls(count, since) -> n                 how many are in the air: each he was given stays a while, the oldest falls first
	  Glad.ball(n, count, beat) -> side, high       -1..1 from hand to hand, 0..1 up: one lands on every beat
]]

local Glad = {
	HOUSE = 24, -- studs: nobody smaller moves the spoon
	FALL = 1.5,
	LIES = 50,
	RISE = 4,
	BEARS = 8,
	OVER = 9,
	MOST = 7, -- balls
	KEEP = 24, -- beats until he lets one drop
}

export type Paws = { at: number, count: number }

function Glad.leans(dx: number, dz: number, tall: number): boolean
	local reach = tall * 0.45 + 6
	return tall >= Glad.HOUSE and dx * dx + dz * dz < reach * reach
end

function Glad.spoon(t: number): number
	if t <= 0 then
		return 0
	elseif t < Glad.FALL then
		return (t / Glad.FALL) ^ 2.4
	elseif t < Glad.FALL + Glad.LIES then
		local after = t - Glad.FALL -- it springs twice
		return 1 - 0.09 * math.exp(-after * 3) * math.abs(math.sin(after * 6))
	end
	local up = math.clamp((t - Glad.FALL - Glad.LIES) / Glad.RISE, 0, 1)
	return 1 - up * up * (3 - 2 * up)
end

function Glad.happy(t: number): boolean
	return t > Glad.FALL and t < Glad.FALL + Glad.LIES + Glad.RISE
end

function Glad.paws(): Paws
	return { at = 0, count = 0 }
end

function Glad.paw(run: Paws, n: number, tapped: boolean): number?
	if not tapped then
		run.count = 0
		run.at = n
		return nil
	end
	run.count = if run.count == 0 or n ~= run.at then 1 else run.count + 1
	if run.count >= Glad.BEARS then
		run.count, run.at = 0, 0
		return Glad.OVER
	end
	run.at = n % Glad.BEARS + 1
	return run.at
end

function Glad.balls(count: number, since: number): number
	return math.clamp(count - math.floor(math.max(since, 0) / Glad.KEEP), 0, Glad.MOST)
end

function Glad.ball(n: number, count: number, beat: number): (number, number)
	local t = (beat + n) / count
	local throw, u = math.floor(t), t % 1
	local from = if (throw + n) % 2 == 0 then -1 else 1
	return from * (1 - 2 * u), 4 * u * (1 - u)
end

return Glad
