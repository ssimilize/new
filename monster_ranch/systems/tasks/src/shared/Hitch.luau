--!strict
--[[
	Hitch: whoever has only ridden for a while meets somebody by the wayside who waves. In passing he hops on her head, has a wish on the
	way, and hops off again beside the next thing there is to do. The rules, the same on both sides.

		Hitch.make(seed, land) -> { line, n }                 who, and how many of them (one stands on the other)
		Hitch.spot(x, z, dx, dz, side) -> x, z                where he waits: AHEAD of her on her way, a little beside it
		Hitch.wish(seed, size, most) -> size                  the size he would like; her own: he only wants to ride
		Hitch.reach(size) -> studs                            how near she passes for him to hop on

	Session Tasks.hitch = false | { seed, land, x, z, act = "waits" | "rides" | "off", wish, glad?, to = { x, z }? }
]]
local Hitch = {}

Hitch.WAIT = 25 -- seconds of nothing but riding until one stands there
Hitch.AGAIN = 100 -- seconds from one who got off to the next
Hitch.SLOW = 7 -- studs a second: slower is not riding
Hitch.AHEAD, Hitch.BESIDE = 75, 7
Hitch.LOST = 170 -- studs: she rode somewhere else, he sits down again
Hitch.STILL = 12 -- seconds she stands about: then he gets off, there is no ride here
Hitch.LONG = 26 -- seconds he stays at most
Hitch.GLAD = 7 -- seconds he stays when he has what he wished for
Hitch.HOP = 0.55
Hitch.OFF = 6 -- seconds one still sees him run
Hitch.STARS, Hitch.TIMES = 40, 6 -- so many a game day pay
Hitch.SEE = 260 -- studs: so far off he knows of something to do

local LINES: { [string]: { string } } = {
	plush = { "mochibun", "boolet", "mossbun" },
	jelly = { "jellow", "bubblin", "budling" },
	toon = { "budling", "mochibun", "twinklet", "inklet" },
}

local function dice(seed: number, n: number): number
	return (math.sin(seed * 12.9898 + n * 78.233) * 43758.5453) % 1
end

function Hitch.make(seed: number, land: string): { line: string, n: number }
	local lines = LINES[land] or LINES.toon
	local roll = dice(seed, 2)
	return {
		line = lines[1 + math.floor(dice(seed, 1) * #lines)],
		n = if roll < 0.55 then 1 elseif roll < 0.85 then 2 else 3,
	}
end

function Hitch.spot(x: number, z: number, dx: number, dz: number, side: number): (number, number)
	return x + dx * Hitch.AHEAD + dz * side * Hitch.BESIDE, z + dz * Hitch.AHEAD - dx * side * Hitch.BESIDE
end

function Hitch.wish(seed: number, size: number, most: number): number
	local up, down = size + 1 <= most, size > 0
	if up and (not down or dice(seed, 3) < 0.6) then
		return size + 1 -- there must be a view from up there
	elseif down then
		return size - 1 -- oh, that is high!
	end
	return size
end

function Hitch.reach(size: number): number
	return 13 + ({ 1, 4, 13, 40 })[size + 1]
end

return Hitch
