--!strict
--[[
	Balloon: a ride where the wind blows, once round Toon Meadows. How large one is decides how high one flies: a kitten goes up to the
	clouds, a horse sees the roofs, a house sinks and is too much for it after a while, and as a hill one stands on the grass again, with a bang.

		Balloon.new() -> trip = { leg, heavy, t }
		Balloon.step(trip, dt, x, y, z, size, stickX, stickZ, ground) -> vx, vy, vz, over     the speed it wants now;
		                                    over = "bang" | "landed" | nil      ground: the height under it
]]
local Config = require(script.Parent.Config)

local P = Config.POST
local Balloon = {}

function Balloon.new(): any
	return { leg = 1, heavy = 0, t = 0 }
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
	if size == 3 or trip.heavy > P.holds then
		return 0, 0, 0, "bang"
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
	local want = ground + P.high[size + 1]
	return vx, math.clamp((want - y) * 0.7, -20, 22), vz, nil
end

return Balloon
