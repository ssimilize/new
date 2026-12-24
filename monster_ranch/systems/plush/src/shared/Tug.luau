--!strict
--[[
	Tug: tug of war against twelve sheep who are always at it. They heave for two seconds and get their breath for three. Whoever walks pulls;
	whoever stands is dug in: he gains nothing then, but holds twice of what he pulls.

	  Tug.new() -> tug                                  { rope = -1 (in the buttons) .. 1 (theirs in the buttons), t }
	  Tug.step(tug, dt, pulls, digs) -> "won" | "lost" | nil      pulls, digs = force of those who walk, and of those who stand
	  Tug.heaves(tug) -> boolean, share                 are they heaving, and how far in it
]]

local TUG = require(script.Parent.Config).TUG

export type Tug = { rope: number, t: number, calm: number }

local Tug = {}

function Tug.new(): Tug
	return { rope = 0, t = 0, calm = 0 }
end

function Tug.heaves(tug: Tug): (boolean, number)
	local rest, heave = TUG.rest[2], TUG.heave[2]
	local at = tug.t % (rest + heave)
	if at < rest then
		return false, at / rest
	end
	return true, (at - rest) / heave
end

function Tug.step(tug: Tug, dt: number, pulls: number, digs: number): string?
	if tug.calm > 0 then -- everybody climbs out of the buttons
		tug.calm = math.max(0, tug.calm - dt)
		tug.rope *= math.exp(-dt * 1.2)
		return nil
	elseif pulls + digs <= 0 then
		tug.t = 0
		tug.rope -= math.sign(tug.rope) * math.min(math.abs(tug.rope), TUG.back * dt)
		return nil
	end
	local theirs = if Tug.heaves(tug) then TUG.heave[1] else TUG.rest[1]
	tug.t += dt
	local net = pulls + digs - theirs
	if digs > 0 then
		net = math.min(math.max(0, pulls - theirs), pulls + digs * TUG.dug - theirs)
	end
	tug.rope = math.clamp(tug.rope + net * TUG.by * dt, -1, 1)
	if math.abs(tug.rope) >= 1 then
		tug.calm = TUG.calm
		tug.t = 0
		return if tug.rope > 0 then "won" else "lost"
	end
	return nil
end

return Tug
