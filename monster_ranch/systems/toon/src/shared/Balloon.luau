--!strict
--[[
	Balloon: a ride where the wind blows, once round Toon Meadows. How large one is decides how high one flies: a kitten goes up to the
	clouds, a horse sees the roofs, a house sinks. Whoever is large takes several: two lift a house, all four a hill, and they burst one after
	the other. As a hill under a single one, one stands on the grass again, with a bang.

		Balloon.new(held?) -> trip = { leg, heavy, t, held = balloons over her }
		Balloon.lifts(size, held) -> are they enough?
		Balloon.step(trip, dt, x, y, z, size, stickX, stickZ, ground) -> vx, vy, vz, over     the speed it wants now;
		                                    over = "bang" | "landed" | nil      ground: the height under it.
		                                    over = "pop": one of them has burst, the others go on
]]
local Config = require(script.Parent.Config)

local P = Config.POST
local Balloon = {}

function Balloon.new(held: number?): any
	return { leg = 1, heavy = 0, t = 0, held = held or 1, popped = false }
end

function Balloon.lifts(size: number, held: number): boolean
	return held >= P.needs[size + 1]
end

function Balloon.step(
	trip: any,
	dt: number,
	x: number,
	y: number,
	z: number,
	size: number,
	stickX: number,
	stickZ: number,
	ground: number
): (number, number, number, string?)
	trip.t += dt
	trip.heavy = if size >= 2 then trip.heavy + dt else math.max(0, trip.heavy - dt)
	local said: string? = nil
	if size == 3 and trip.held == 1 and not trip.popped then
		return 0, 0, 0, "bang"
	elseif size >= 2 and trip.heavy > P.holds[size + 1] then
		if trip.held <= 1 then
			return 0, 0, 0, "bang"
		end
		trip.held -= 1
		trip.heavy, trip.popped, said = 0, true, "pop"
	elseif trip.t > P.seconds then
		return 0, 0, 0, "landed"
	end
	local to = P.way[trip.leg]
	local dx, dz = to[1] - x, to[2] - z
	local far = math.sqrt(dx * dx + dz * dz)
	if far < 70 then
		trip.leg = trip.leg % #P.way + 1
	end
	far = math.max(far, 1)
	local blows = math.min(1, trip.t / 4) -- it lifts off first
	local vx = dx / far * P.wind * blows + stickX * P.thumb
	local vz = dz / far * P.wind * blows + stickZ * P.thumb
	local needs = P.needs[size + 1]
	local share = if trip.held > needs then 1 + P.more * (trip.held - needs) else trip.held / needs
	return vx, math.clamp((ground + P.high[size + 1] * share - y) * 0.7, -20, 22), vz, said
end

return Balloon
