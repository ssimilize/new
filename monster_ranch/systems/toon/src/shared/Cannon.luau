--!strict
--[[
	Cannon: the hat cannon of Toon. It looks about while it waits; whoever is in it flies where it looks in that moment.

		Cannon.angle(beat) -> radians                 0 = south, a quarter turn = east
		Cannon.muzzle(beat, floor) -> x, y, z         floor: the ground under it
		Cannon.shot(size, beat, floor, ground) -> flight      ground(x, z) -> height. A hill does not fit into it: she sits on it, it
		                                              goes off below her, and then the cannon flies
		Cannon.loop(t) -> along, up, turned | nil     the cannon itself, t seconds after a hill has plugged it: studs behind it, over
		                                              the ground, and how far it has turned over; nil = it stands again
		Cannon.at(flight, t) -> x, y, z               t in seconds, 0 to flight.seconds
		Cannon.goes(loaded, beat, pressed) -> beat | nil      when it goes off: on a beat, when one presses or when the fuse is down
]]
local Config = require(script.Parent.Config)

local C = Config.CANNON
local Cannon = {}

export type Flight = {
	ax: number,
	ay: number,
	az: number,
	bx: number,
	by: number,
	bz: number,
	high: number,
	seconds: number,
}

function Cannon.angle(beat: number): number
	return C.turn + C.sway * math.sin(beat / C.round * 2 * math.pi)
end

function Cannon.muzzle(beat: number, floor: number): (number, number, number)
	local a = Cannon.angle(beat)
	return C.x + math.sin(a) * C.out, floor + C.up, C.z + math.cos(a) * C.out
end

function Cannon.shot(size: number, beat: number, floor: number, ground: (number, number) -> number): Flight
	local shot = C.shots[size + 1]
	local a = Cannon.angle(beat)
	local ax, ay, az = Cannon.muzzle(beat, floor)
	if size == 3 then
		ax, ay, az = C.x, floor + C.plug + C.fuse * C.pumps, C.z
	end
	local bx, bz = C.x + math.sin(a) * shot.far, C.z + math.cos(a) * shot.far
	return {
		ax = ax,
		ay = ay,
		az = az,
		bx = bx,
		by = ground(bx, bz),
		bz = bz,
		high = shot.high,
		seconds = shot.seconds,
	}
end

function Cannon.at(flight: Flight, t: number): (number, number, number)
	local s = math.clamp(t / flight.seconds, 0, 1)
	local lift = math.max(0, flight.by - flight.ay) -- over the higher end
	return flight.ax + (flight.bx - flight.ax) * s,
		flight.ay + (flight.by - flight.ay) * s + 4 * (flight.high + lift / 2) * s * (1 - s),
		flight.az + (flight.bz - flight.az) * s
end

function Cannon.loop(t: number): (number?, number?, number?)
	local L = C.loop
	if t < 0 or t >= L.seconds then
		return nil, nil, nil
	end
	local s = t / L.seconds
	return L.back * math.sin(s * math.pi), 4 * L.high * s * (1 - s), L.turns * 2 * math.pi * s
end

function Cannon.goes(loaded: number, beat: number, pressed: number?): number?
	local by = loaded + C.fuse
	if pressed and pressed > loaded + 0.5 then
		by = math.min(by, pressed)
	end
	local on = math.ceil(by - 1e-6)
	return if beat >= on then on else nil
end

return Cannon
