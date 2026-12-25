--[[
	Mouse (only the kitten): she wants to play, and her mouse is you. A great paw hangs over whoever is as small as a mouse, its shadow grows, it comes
	down: whoever runs on gets it on the nose, for she looks ahead; whoever stops or turns on her heel slips out between the toes. Nobody
	is hurt: under the paw one is flat for a moment and flies up. Larger ones are no mice; she does not even look.

	play = { x, z, from, at, n }      the paw hangs over there from `from` on and is down at `at`; nobody = true: she only shows how it goes
	Facts  { what = "missed", user, x, z }  { what = "flat", user }
]]

local Mouse = { id = "mouse", size = 0, need = 5, few = 1.6, own = "kitten" }

Mouse.PAW = 13 -- as wide as it is from its middle
Mouse.HANGS = 1.45 -- seconds
local LIES, RESTS = 0.45, 0.75
local REACH, NEXT = 172, 64 -- so far she reaches, and not nearer than that
local CLOSE = 46 -- so near to it one has slipped away from it
local AHEAD = 17 -- studs: so far she looks ahead of whoever runs

local function clamp(see: any, x: number, z: number): (number, number)
	local dx, dz = x - see.x, z - see.z
	local far = math.max(1, math.sqrt(dx * dx + dz * dz))
	local want = math.clamp(far, NEXT, REACH)
	return see.x + dx / far * want, see.z + dz / far * want
end

function Mouse.begin(visit: any, now: number)
	visit.mem = { at = {}, ran = {} }
	visit.see.play = { n = 0, x = visit.see.x, z = visit.see.z, from = now, at = now, done = true }
end

local function aim(visit: any, now: number, folk: { any })
	local see, mem = visit.see, visit.mem
	local mice = {}
	for _, me in folk do
		local far = math.sqrt((me.x - see.x) ^ 2 + (me.z - see.z) ^ 2)
		if me.size == 0 and far < REACH + 20 and me.user ~= mem.last then
			table.insert(mice, me)
		end
	end
	for _, me in folk do -- alone it is her again
		if #mice == 0 and me.user == mem.last and me.size == 0 then
			table.insert(mice, me)
		end
	end
	local play: any = { n = see.play.n + 1, from = now, at = now + Mouse.HANGS }
	local me = if #mice > 0 then mice[visit.rng:Int(1, #mice)] else nil
	if me and (me.x - see.x) ^ 2 + (me.z - see.z) ^ 2 < (REACH + 20) ^ 2 then
		local was = mem.at[me.user] or me
		local dx, dz = me.x - was.x, me.z - was.z
		local far = math.sqrt(dx * dx + dz * dz)
		local ahead = if far > 0.8 then AHEAD / far else 0
		play.x, play.z = clamp(see, me.x + dx * ahead, me.z + dz * ahead)
		mem.last = me.user
	else
		local a = math.atan2(-see.fz, -see.fx) + (visit.rng:Next() - 0.5) * 1.8
		play.x, play.z = see.x + math.cos(a) * 104, see.z + math.sin(a) * 104
		play.nobody = true
	end
	see.play, visit.moved = play, true
	table.clear(mem.ran)
end

function Mouse.step(visit: any, now: number, _dt: number, folk: { any }, facts: { any }, helps: any): number
	local play, mem, work = visit.see.play, visit.mem, 0
	for _, me in folk do -- who lies still is no mouse, wherever the paw comes down
		mem.ran[me.user] = (mem.ran[me.user] or 0) + me.moved
	end
	if not play.done and now >= play.at then
		play.done = true
		for _, me in folk do
			local far = math.sqrt((me.x - play.x) ^ 2 + (me.z - play.z) ^ 2)
			if me.size == 0 and far < Mouse.PAW and (me.up or 0) < 6 then
				table.insert(facts, { what = "flat", user = me.user })
			elseif me.size == 0 and far < CLOSE and not play.nobody and (mem.ran[me.user] or 0) > 6 then
				work = 1
				helps(visit, me.user, 4)
				table.insert(facts, { what = "missed", user = me.user, x = play.x, z = play.z })
			end
		end
	elseif play.done and now >= play.at + LIES + RESTS then
		aim(visit, now, folk)
	end
	for _, me in folk do
		mem.at[me.user] = { x = me.x, z = me.z }
	end
	return work
end

-- How high the paw hangs over its spot, 0 to 1, and how far it is from her side to there.
function Mouse.paw(play: any, now: number): (number, number)
	local t = now - play.from
	local out = math.clamp(t / 0.45, 0, 1)
	local back = math.clamp((now - play.at - LIES) / 0.35, 0, 1)
	local share = out * out * (3 - 2 * out) * (1 - back)
	local down = math.clamp((now - play.at + 0.16) / 0.16, 0, 1)
	return (1 - down * down) * (0.8 + 0.2 * math.sin(t * 9)) + back * 0.6, share
end

return Mouse
