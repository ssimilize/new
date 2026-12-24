--!strict
--[[
	Kick: the soft spot under her big toe. Rub it, the toes curl, the foot kicks, and every size gets another kick.

	  Kick.rub(rubbed, dt, moves) -> rubbed, "curl" | "kick" | nil      standing still tickles nobody: it is forgotten twice as fast
	  Kick.under(x, up, z) -> boolean             she hangs or stands under the toes; up = over the grass
	  Kick.of(size) -> { x, z, high, seconds, spins } | { hug, seconds }
	  Kick.at(size, x, y, z, ground, share) -> x, y, z, turn            on the way, share 0 to 1; ground = where the heap of cloud lies
]]

local TOE = require(script.Parent.Config).TOE

local Kick = {}

function Kick.rub(rubbed: number, dt: number, moves: boolean): (number, string?)
	local now = if moves then rubbed + dt else math.max(0, rubbed - dt * 2)
	if now >= TOE.rub then
		return 0, "kick"
	end
	return now, if rubbed < TOE.curls and now >= TOE.curls then "curl" else nil
end

function Kick.under(x: number, up: number, z: number): boolean
	local U = TOE.under
	return math.abs(x - U.x) < U.wide and math.abs(z - U.z) < U.wide and up > U.low and up < U.high
end

function Kick.of(size: number): any
	return TOE.kicks[size + 1]
end

function Kick.at(
	size: number,
	x: number,
	y: number,
	z: number,
	ground: number,
	share: number
): (number, number, number, number)
	local kick = Kick.of(size)
	if kick.hug then
		return x, y, z, 0
	end
	local s = math.clamp(share, 0, 1)
	return x + (kick.x - x) * s,
		y + (ground - y) * s + kick.high * 4 * s * (1 - s),
		z + (kick.z - z) * s,
		kick.spins * 2 * math.pi * s
end

return Kick
