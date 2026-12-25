--!strict
--[[
	Run: how far he is, as a pure function of time and of how he was braked. The row is all that anybody needs to know:
		run = { at, s, v, to, tau }      at that second he was at s and went v; from then on his speed tends to `to`

		Run.at(run, now) -> s, v
		Run.bend(run, now, to, tau) -> run          from now on another speed
		Run.speed(lights, most) -> to               so many lights are on the rails before him: eight stop him dead, three let him crawl
]]

local Config = require(script.Parent.Config)

local Run = {}

function Run.at(run: any, now: number): (number, number)
	local t = math.max(0, now - run.at)
	local rest = math.exp(-t / run.tau)
	return run.s + run.to * t + (run.v - run.to) * run.tau * (1 - rest), run.to + (run.v - run.to) * rest
end

function Run.bend(run: any, now: number, to: number, tau: number): any
	local s, v = Run.at(run, now)
	return { at = now, s = s, v = if v < 0.15 and to == 0 then 0 else v, to = to, tau = tau }
end

function Run.speed(lights: number, most: number): number
	local rest = math.max(0, 1 - lights / Config.STOPS)
	return if rest <= 0 then 0 else math.max(1.2, most * rest ^ 2.6)
end

return Run
