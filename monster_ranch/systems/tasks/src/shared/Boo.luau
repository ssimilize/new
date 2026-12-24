--!strict
--[[
	Boo: sneak up on a wild one as a kitten and pop big behind its back. The rule, the same on both sides.

		Boo.look(me, it) -> "boo" | "seen" | nil       me = { x, z }, it = { x, z, r, size, studs, act, way?, held? }; nil = not one to startle
		Boo.reach(it) -> studs         Boo.stars(it, size) -> stars      two sizes up count double
		Boo.start(id) -> act           how this one is startled: always the same way, so that one gets to know it
]]
local Boo = {}

Boo.STARS = 20
Boo.TWICE = 10 -- a game day: after so many it is only fun
Boo.JUMP, Boo.GIGGLE = 1.5, 2.6 -- seconds
local BEHIND = 0.35 -- cosine: what it sees without turning its head

-- It is looking at somebody, or it has other things on its mind.
local AWAKE = {
	look = true,
	tilt = true,
	peek = true,
	bow = true,
	boop = true,
	wave = true,
	shy = true,
	beg = true,
	awe = true,
	wow = true,
	surprised = true,
	giggle = true,
	flee = true,
	run = true,
	held = true,
	arrive = true,
}

local STARTS = { "surprised", "tumble", "hop", "tailspin", "roll", "shake", "boing", "scared", "spin" }

function Boo.reach(it: any): number
	return 9 + 1.6 * it.studs
end

function Boo.look(me: any, it: any): string?
	local dx, dz = me.x - it.x, me.z - it.z
	local far = math.sqrt(dx * dx + dz * dz)
	if it.way or it.held or it.size > 2 or far > Boo.reach(it) then
		return nil
	elseif it.act == "flee" or it.act == "held" or it.act == "sleep" then
		return nil -- who sleeps is left to sleep
	end
	local front = (-math.sin(it.r) * dx - math.cos(it.r) * dz) / math.max(far, 0.1)
	return if AWAKE[it.act] or front > BEHIND then "seen" else "boo"
end

function Boo.stars(it: any, size: number): number
	return if size - it.size >= 2 then Boo.STARS * 2 else Boo.STARS
end

function Boo.start(id: number): string
	return STARTS[id % #STARTS + 1]
end

return Boo
