--!strict
--[[
	Golden: what the twelve kinds of a land that have a golden rim do when somebody touches them (design/wild/NUMBERS.md 14). Each has one
	act of its own; how large the thing is just now says how far it goes, so whoever slides it up first gets another answer. No reward, no
	text: it is fun, and it is a way to get somewhere. Pure: server, phones and specs read the same.

		Golden.of(recipe) -> act | nil                        "spin" ..
		Golden.long(act, size) -> seconds
		Golden.pose(act, share, size, tall, wx, wz, n) -> x, y, z, lean, turn      where the thing is, from its foot: studs, then radians it
		                                                      leans along (wx, wz) and turns round itself; share 0..1
		Golden.beats(act, size) -> { { share, up, out, all } }     when it throws; all = everybody within its reach, else only who touched it
		Golden.throw(beat, act, size, body, n) -> up, out      studs a second, for a body of that size. n: the how manieth touch in a row
		Golden.way(act, wx, wz, dx, dz, front) -> x, z         where to; w: from the thing to who touched it, d: from it to who is thrown
		Golden.reach(act, size) -> studs                       from its rim
		Golden.near(x, z, reach) -> { row }                    rows of Things with a golden rim

	spin      it spins, and who stands at it leaves it like a drop       spit      it swallows, and spits you over itself
	pling     each hit in a row throws higher, a note higher, five       light     it bows, and is a lamp for a while: a ring of light runs out
	catapult  it bends down to you and springs back                      tip       it tips up and throws whoever is on its brim
	tow       it runs round its place and pulls you along                lift      it breathes in and carries everybody up
	kick      it flies off, bounces, and comes back to its place         burst     it is far too full: everybody tumbles away
	whoosh    in on the one side, out on the other                       tune      eight beats, everybody hops, on the last one high
]]

local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)
local Things = require(script.Parent.Things)
local Twelve = require(script.Parent.Twelve)

local Golden = {}

local sin, cos, pi, abs, max, min, sqrt, exp =
	math.sin, math.cos, math.pi, math.abs, math.max, math.min, math.sqrt, math.exp

local OF: { [string]: string } = {
	["plush/spool"] = "spin",
	["plush/sock"] = "spit",
	["plush/pincushion"] = "pling",
	["plush/lamp"] = "light",
	["plush/needle"] = "catapult",
	["plush/isle_hat"] = "tip",
	["plush/yarn"] = "tow",
	["plush/cloud"] = "lift",
	["plush/toy_ball"] = "kick",
	["plush/decor_pillow"] = "burst",
	["plush/decor_tunnel"] = "whoosh",
	["plush/decor_music"] = "tune",

	["toon/lolly"] = "spin",
	["toon/cottage"] = "spit",
	["toon/decor_bouncer"] = "pling",
	["toon/lantern"] = "light",
	["toon/sunflower"] = "catapult",
	["toon/decor_berries"] = "tip",
	["toon/snail"] = "tow",
	["toon/balloon"] = "lift",
	["toon/bale"] = "kick",
	["toon/decor_fountain"] = "burst",
	["toon/decor_cannon"] = "whoosh",
	["toon/decor_gong"] = "tune",

	["jelly/lolly"] = "spin",
	["jelly/gummy"] = "spit",
	["jelly/cherry"] = "pling",
	["jelly/tub"] = "tip",
	["jelly/spoon"] = "catapult",
	["jelly/nest"] = "light",
	["jelly/cane"] = "tow",
	["jelly/bubble"] = "lift",
	["jelly/toy_ball"] = "kick",
	["jelly/gum"] = "burst",
	["jelly/decor_gumball"] = "whoosh",
	["jelly/decor_xylo"] = "tune",
}
Golden.OF = OF

local SLOW = { 0.8, 1, 1.3, 1.7 } -- large things take their time
local LONG = {
	spin = 1.7,
	spit = 1.1,
	pling = 0.55,
	light = 1.2,
	catapult = 1.15,
	tip = 1,
	tow = 1.6,
	lift = 1.9,
	kick = 2.4,
	burst = 0.8,
	whoosh = 0.9,
	tune = 4, -- eight beats of the music, whatever its size
}
local HIGH = { 8, 20, 46, 100 } -- studs that a full throw of a thing of this size goes up
local FAR = { 34, 62, 100, 150 } -- and studs a second to the side
local REACH = { 5, 11, 26, 62 }
local WIDE: { [string]: number } = { light = 1.8, tune = 1.6, burst = 1.3 }
local RISE = 280 -- twice what Mount weighs
local TOP = 168 -- Mount lets nobody rise faster than 170

-- When, how much up, how much out, and whom.
local BEATS: { [string]: { any } } = {
	spin = { { 0.62, 0.35, 1, true } },
	spit = { { 0.42, 1, 0.35, false } },
	pling = { { 0.2, 0.42, 0.06, false } },
	light = { { 0.42, 0.16, 0, true } },
	catapult = { { 0.56, 0.75, 1, false } },
	tip = { { 0.2, 0.75, 0.22, true } },
	tow = { { 0.3, 0.05, 1.5, false } },
	lift = { { 0.32, 1.15, 0, true } },
	kick = { { 0.97, 0.55, 0.4, true } },
	burst = { { 0.2, 0.4, 0.95, true } },
	whoosh = { { 0.35, 0.18, 1.7, false } },
	tune = {
		{ 0.125, 0.07, 0, true },
		{ 0.25, 0.07, 0, true },
		{ 0.375, 0.1, 0, true },
		{ 0.5, 0.1, 0, true },
		{ 0.625, 0.13, 0, true },
		{ 0.75, 0.13, 0, true },
		{ 0.875, 0.16, 0, true },
		{ 0.98, 0.9, 0.1, true },
	},
}

function Golden.of(recipe: string): string?
	return OF[recipe]
end

function Golden.long(act: string, size: number): number
	return LONG[act] * (if act == "tune" then 1 else SLOW[size + 1])
end

function Golden.beats(act: string, _size: number): { any }
	return BEATS[act]
end

function Golden.reach(act: string, size: number): number
	return REACH[size + 1] * (WIDE[act] or 1)
end

-- A thing smaller than she is tickles her; one that is larger throws her a little further than one of her own size.
function Golden.throw(beat: any, act: string, size: number, body: number, n: number): (number, number)
	local less = body - size
	local share = if less > 0 then 0.3 ^ less else 1 - 0.1 * less
	local high = HIGH[size + 1] * beat[2] * share
	if act == "pling" then
		high *= 1 + 0.4 * (min(n, 5) - 1)
	end
	return min(TOP, sqrt(RISE * max(0, high))), FAR[size + 1] * beat[3] * sqrt(share)
end

function Golden.way(
	act: string,
	wx: number,
	wz: number,
	dx: number,
	dz: number,
	front: number
): (number, number)
	local far = sqrt(dx * dx + dz * dz)
	if far > 0.1 then
		dx, dz = dx / far, dz / far
	else
		dx, dz = wx, wz
	end
	if act == "spin" then
		-- as a drop leaves a wheel: along its rim, and a little outwards
		local x, z = 0.92 * dz + 0.4 * dx, -0.92 * dx + 0.4 * dz
		return x, z
	elseif act == "spit" or act == "catapult" then
		return -wx, -wz -- over it, to where she looked
	elseif act == "whoosh" then
		-- through it, along its front, away from where she came in
		local x, z = sin(front), cos(front)
		if x * wx + z * wz > 0 then
			return -x, -z
		end
		return x, z
	end
	return dx, dz
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- A spring that comes to rest: 0 at t = 0, goes about `turns` times to and fro.
local function rings(t: number, turns: number): number
	return if t <= 0 then 0 else sin(t * turns * 2 * pi) * exp(-4 * t) * (1 - t)
end

function Golden.pose(
	act: string,
	u: number,
	size: number,
	tall: number,
	wx: number,
	wz: number,
	n: number
): (number, number, number, number, number)
	u = math.clamp(u, 0, 1)
	if u >= 1 then
		return 0, 0, 0, 0, 0
	end
	if act == "spin" then
		return 0, 0.06 * tall * sin(pi * u), 0, 0.08 * sin(u * 6 * pi) * (1 - u), 6 * pi * smooth(u)
	elseif act == "spit" then
		if u < 0.36 then
			return 0, -0.16 * tall * smooth(u / 0.36), 0, 0.1 * smooth(u / 0.36), 0
		end
		local v = (u - 0.36) / 0.64
		return 0, max(-0.02, 0.3 * tall * rings(v, 1.6) - 0.16 * tall * exp(-14 * v)), 0, 0.1 * exp(-9 * v), 0
	elseif act == "pling" then
		return 0, -0.12 * tall * (1 + 0.1 * n) * rings(u, 2.2), 0, 0.05 * rings(u, 3), 0
	elseif act == "light" then
		return 0, 0, 0, 0.34 * sin(pi * smooth(u)), 0
	elseif act == "catapult" then
		if u < 0.5 then
			return 0, 0, 0, 0.62 * smooth(u / 0.5), 0
		end
		local v = (u - 0.5) / 0.5
		return 0, 0, 0, 0.62 * exp(-9 * v) * cos(v * 5 * pi) * (1 - v), 0
	elseif act == "tip" then
		local up = sin(pi * min(1, u / 0.7))
		return 0, 0.3 * tall * up, 0, -0.42 * up + 0.12 * rings(max(0, u - 0.7) / 0.3, 1.5), 0
	elseif act == "tow" then
		local a, r = 2 * pi * smooth(u), 0.4 * tall
		-- a circle that begins and ends at its place
		local ox, oz = r * (1 - cos(a)), r * sin(a)
		return -(ox * wx) - oz * wz, 0.05 * tall * abs(sin(u * 5 * pi)), -(ox * wz) + oz * wx, 0, a
	elseif act == "lift" then
		if u < 0.22 then
			return 0, -0.1 * tall * smooth(u / 0.22), 0, 0, 0
		end
		local v = (u - 0.22) / 0.78
		return 0,
			HIGH[size + 1] * 0.5 * sin(pi * v) - 0.1 * tall * (1 - v),
			0,
			0.06 * sin(v * 4 * pi) * (1 - v),
			0
	elseif act == "kick" then
		-- away, two bounces, and home
		local far = (FAR[size + 1] * 0.5) * sin(pi * u)
		local hop = if u < 0.5
			then sin(pi * u / 0.5) * 0.5
			elseif u < 0.8 then sin(pi * (u - 0.5) / 0.3) * 0.28
			else sin(pi * (u - 0.8) / 0.2) * 0.12
		return -wx * far, HIGH[size + 1] * hop, -wz * far, -far / max(1, 0.5 * tall), 0
	elseif act == "burst" then
		return 0, 0.14 * tall * rings(u, 1.4), 0, 0.12 * rings(u, 3), 0.2 * rings(u, 2)
	elseif act == "whoosh" then
		return 0, 0.06 * tall * abs(sin(u * 4 * pi)) * (1 - u), 0, 0.14 * rings(u, 2.4), 0
	elseif act == "tune" then
		-- on every beat a little further round, and a bow at the end
		local b = u * 8
		local k = math.floor(b)
		return 0,
			0.05 * tall * abs(sin(pi * b)),
			0,
			0.07 * sin(pi * b) * (if k % 2 == 0 then 1 else -1),
			(k + smooth((b - k) * 2)) / 8 * 2 * pi
	end
	return 0, 0, 0, 0, 0
end

local kept: { [string]: { any } } = {}
function Golden.list(land: string): { any }
	local list = kept[land]
	if not list then
		list = {}
		for _, row in Things.keyed(land) do
			if OF[row.recipe] and Twelve.has(row.recipe) and row.natural and not row.on then
				table.insert(list, row)
			end
		end
		kept[land] = list
	end
	return list
end

function Golden.near(x: number, z: number, reach: number): { any }
	local list = {}
	for _, land in Lands.List do
		if Lands.open(land.id) and max(abs(land.x - x), abs(land.z - z)) < Lands.SIDE / 2 + reach then
			for _, row in Golden.list(land.id) do
				local far = reach + row.wide / 2
				if (row.x - x) ^ 2 + (row.z - z) ^ 2 <= far * far then
					table.insert(list, row)
				end
			end
		end
	end
	return list
end

return Golden
