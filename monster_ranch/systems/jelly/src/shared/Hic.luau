--!strict
--[[
	Hic: way 7, the hiccups (design/wild/WAYS.md). Every three to five seconds it hops and something comes out of it; in between it
	listens to itself. Creep up behind it as a kitten, and when you have been there long enough, be a house: right between two hics.

	  Hic.gap(seed, n) -> beats            from its hic n to the next one: 6 to 10, always on a beat
	  Hic.behind(dx, dz, r) -> boolean     you stand at dx, dz from it, it looks to r: it does not see you
	  Hic.sneaks(dx, dz, r, size, speed) -> boolean       a kitten, near, behind it, and quiet
	  Hic.caught(dx, dz, r, size) -> boolean              a kitten right under its nose
	  Hic.fright(crept, since, till, tries) -> "cured" | "early" | "hic"       somebody has just grown behind it: seconds crept, beats
	                                       since its last hic and until the next one, how often it has got away. The third one always works
	  Hic.around(r, turn) -> r             where it looks next
]]

local Hic = {
	WAY = "hiccups",
	LINES = { "bubblin", "staticat", "mudpuff", "cindlet" },
	OPENS = 15 * 60, -- seconds of play
	CREEP = 6, -- seconds behind it
	NEAR = 16, -- studs
	NOSE = 9,
	QUIET = 13, -- studs a second: half a thumb; a kitten can run 20
	BIGGER = 2, -- sizes at once
	BETWEEN = 1, -- beats to either hic
	ALWAYS = 2, -- so often it gets away
	AGAIN = 10, -- seconds until it has calmed down
	LISTENS = 14, -- then it turns a little, unless somebody makes faces in front of it
	FACES = 34, -- studs: so near a friend makes them
	LIFE = 900,
}

function Hic.gap(seed: number, n: number): number
	return 6 + (seed * 7 + n * n * 3 + n) % 5
end

local function front(dx: number, dz: number, r: number): number
	local far = math.sqrt(dx * dx + dz * dz)
	return if far < 0.01 then 1 else (-math.sin(r) * dx - math.cos(r) * dz) / far
end

function Hic.behind(dx: number, dz: number, r: number): boolean
	return front(dx, dz, r) < 0.1
end

function Hic.sneaks(dx: number, dz: number, r: number, size: number, speed: number): boolean
	return size == 0
		and dx * dx + dz * dz < Hic.NEAR * Hic.NEAR
		and speed <= Hic.QUIET
		and Hic.behind(dx, dz, r)
end

function Hic.caught(dx: number, dz: number, r: number, size: number): boolean
	return size == 0 and dx * dx + dz * dz < Hic.NOSE * Hic.NOSE and front(dx, dz, r) > 0.35
end

function Hic.fright(crept: number, since: number, till: number, tries: number): string
	if tries >= Hic.ALWAYS then
		return "cured"
	elseif crept < Hic.CREEP then
		return "early"
	end
	return if since >= Hic.BETWEEN and till >= Hic.BETWEEN then "cured" else "hic"
end

function Hic.around(r: number, turn: number): number
	return (r + (0.6 + 0.9 * turn) * math.pi) % (2 * math.pi)
end

return Hic
