--[[
	Cradle (only the kitten): a hill and a house at the same time. One end of her thread lies on the back of somebody as large as a hill, the other
	goes down to a house, and her ball of wool rolls down it. Each time the thread ends somewhere else, so the house runs, and the hill stands still
	and is the mountain. From eleven lights on one does both alone: a friend set down is the hill, she herself is the house.

	play = { k = which end, hill = somebody is there, house = the same down there, roll = since when it rolls | 0, n }
	Facts  { what = "caught", user, x, z }  { what = "dropped", x, z }

	  Cradle.high(see) -> x, z          where the hill stands         Cradle.low(see, k) -> x, z       where the thread ends
	  Cradle.ball(see, now) -> share    of the way down, or nil
]]

local Cradle = {
	id = "cradle",
	size = 2,
	need = 3,
	few = 1.4,
	alone = false,
	pool = 11,
	other = "tower",
	own = "kitten",
}

Cradle.ROLLS = 3.6 -- seconds from the back of the hill to the ground
Cradle.HILL, Cradle.HOUSE = 44, 25 -- so near is there
local RESTS = 1.1
-- Studs before her and to her left. The hill stands on her left, the ends lie on her right, far from her tail.
local HIGH = { 98, 92 }
local LOW = { { 152, -22 }, { 118, -78 }, { 186, 18 }, { 160, -72 } }

local function spot(see: any, p: { number }): (number, number)
	local x, z = -see.fx, -see.fz
	return see.x + x * p[1] + z * p[2], see.z + z * p[1] - x * p[2]
end

function Cradle.high(see: any): (number, number)
	return spot(see, HIGH)
end

function Cradle.low(see: any, k: number): (number, number)
	return spot(see, LOW[k])
end

function Cradle.ball(see: any, now: number): number?
	local play = see.play
	if not play or not play.roll or play.roll == 0 then
		return nil
	end
	local t = math.clamp((now - play.roll) / Cradle.ROLLS, 0, 1)
	return t * t * (1.6 - 0.6 * t) -- slowly at first
end

function Cradle.begin(visit: any, now: number)
	visit.mem = { rest = now + 2 }
	visit.see.play = { k = visit.rng:Int(1, #LOW), hill = false, house = false, roll = 0, n = 0 }
end

-- Bodies near a spot: { me = whose, size, lights }.
local function there(folk: { any }, x: number, z: number, reach: number): { any }
	local list = {}
	for _, me in folk do
		for _, body in { me, table.unpack(me.pals or {}) } do
			if (body.x - x) ^ 2 + (body.z - z) ^ 2 < reach * reach then
				table.insert(list, { me = me, size = body.size, lights = body.lights or 0 })
			end
		end
	end
	return list
end

function Cradle.step(visit: any, now: number, _dt: number, folk: { any }, facts: { any }, helps: any): number
	local see, mem = visit.see, visit.mem
	local play = see.play
	local x, z = Cradle.high(see)
	local up, lights, hills = false, 0, {}
	for _, body in there(folk, x, z, Cradle.HILL) do
		if body.size == 3 then
			up = true
			table.insert(hills, body.me)
		else
			lights += body.lights
			table.insert(hills, body.me)
		end
	end
	up = up or lights >= 8 -- many small ones on each other's backs are a hill, too
	if up ~= play.hill then
		play.hill, visit.moved = up, true
	end
	local lx, lz = Cradle.low(see, play.k)
	local below = false
	local low = there(folk, lx, lz, Cradle.HOUSE)
	for _, body in low do
		below = below or body.size == 2
	end
	if below ~= play.house then
		play.house, visit.moved = below, true
	end
	if play.roll == 0 then
		if up and now >= mem.rest then
			play.roll, visit.moved = now, true
		end
		return 0
	elseif now < play.roll + Cradle.ROLLS then
		return 0
	end
	local work = 0
	for _, body in low do
		if body.size == 2 then
			work = 1
			helps(visit, body.me.user, 9)
			table.insert(facts, { what = "caught", user = body.me.user, x = lx, z = lz })
			break
		end
	end
	if work == 1 then
		for _, me in hills do
			helps(visit, me.user, 7)
		end
		play.k = (play.k + visit.rng:Int(1, #LOW - 1) - 1) % #LOW + 1
	else
		table.insert(facts, { what = "dropped", x = lx, z = lz })
	end
	play.roll, play.n, mem.rest = 0, play.n + 1, now + RESTS
	visit.moved = true
	return work
end

return Cradle
