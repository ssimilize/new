--[[
	Breakfast: a pan as wide as a pond, and what goes into it. Pure; the server runs step, the client reads `play` and the same formulas.
	Frame of the site: the pan in the middle, the giant's face at -z, the handle out to +z, where everybody stands.

	  mix     all at once: berries on the backs of kittens, the egg rolled in by a horse, three jumps of a house on the sack of flour
	  dough   whoever gets smaller beside the pan pours what she loses into it: grow, pour, grow, pour, until it is as wide as the pan
	  turn    a drum; on its beat houses land on the handle. Three beats running and the pancake flies. A beat missed: it flies too soon
	  flop    and lies on the giant's nose, or on somebody (`on`), who looks out of the hole; then once more
	  fly     high, slow, over everybody's head
	  eat     in one bite; the tongue; and "more!": dough again, a little less, then done

		Breakfast.new(rng) -> play          Breakfast.step(play, now, dt, people, rng) -> { fact }
		Breakfast.top(x, z, play) -> studs | nil      the pan, its handle and the sack as ground, over the ground of the site
		Breakfast.egg(play, now) -> x, z, speed       Breakfast.beat(play, now) -> n, share      the n-th beat of the drum and how far to the next
		Breakfast.need(play) -> houses                how many have to land together
		Breakfast.hint(play, me, now) -> { x, z, size }       what somebody alone would do next: the ghosts, the specs, the bot
	people = { { user, x, z, up = studs over what lies there, size, was = size before, moved = studs since the last step,
	           pals = { { key, x, z, size, was } } } }
	play is sent whole whenever `play.news` was set: a plain table without functions
]]
local Costs = require(game:GetService("ReplicatedStorage").Content.Big)
local Hops = require(script.Parent.Hops)

local sqrt, min, max, clamp = math.sqrt, math.min, math.max, math.clamp

local Breakfast = {
	R = 30, -- of the pancake
	RIM = 34,
	DEEP = 7, -- the floor of the pan over the ground
	HANDLE = { from = 33, till = 94, wide = 15, high = 9.5, low = 2.5 },
	BUSHES = { { -74, 34 }, { -56, 74 }, { -78, -6 } },
	BUSH = 9,
	EGG = { x = 76, z = 66, r = 8, speed = 40, slows = 0.75 },
	SACK = { x = 57, z = 8, r = 17, high = 15 },
	POUR = 26, -- studs from the rim
	BEAT = 2.4,
	FIRST = 4.2, -- after the dough is done, the first beat
	EARLY = 0.55, -- a landing so long before the beat counts, ..
	LATE = 1.35, -- .. or so long after it: a child presses when the ring is shut, and comes down a second later
	GOOD = 3, -- beats running
	FLOP = 5,
	FLY = 5.4,
	EAT = 7,
	ROUNDS = 2,
	RING = 110, -- studs from the pan: she is in
}
local B = Breakfast

local function far(ax: number, az: number, bx: number, bz: number): number
	return sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end

local function hands(play: any): number
	return clamp(play.hands or 1, 1, 10)
end

function B.wants(play: any): (number, number, number)
	local n = hands(play)
	return 6 + 2 * n, 2 + min(n, 3), (if play.round > 1 then 4 else 8) + 4 * min(n, 8)
end

function B.need(play: any): number
	return if play.flops >= 2 then 1 else clamp(math.ceil(hands(play) / 2), 1, 4)
end

function B.new(_rng: any, _site: any): any
	return {
		step = "mix",
		at = 0,
		round = 1,
		hands = 1,
		berries = 0,
		flour = 0,
		egg = { x = B.EGG.x, z = B.EGG.z, vx = 0, vz = 0, since = 0, out = false },
		carry = {}, -- ["u" .. user] = true: a berry on her back
		dough = 0,
		drum = 0, -- when its first beat was, or will be
		good = 0,
		flops = 0,
		on = false, -- on whom a pancake lies
	}
end

-- Not in the state: what a step remembers of the one before.
local minds: { [any]: any } = setmetatable({}, { __mode = "k" }) :: any
local function mindOf(play: any): any
	local mind = minds[play]
	if not mind then
		mind = { hops = {}, said = {}, pals = {}, landed = {}, beat = nil, flour = 0 }
		minds[play] = mind
	end
	return mind
end

function B.egg(play: any, now: number): (number, number, number)
	local egg = play.egg
	local t = max(0, now - egg.since)
	local gone = math.exp(-B.EGG.slows * t)
	local way = (1 - gone) / B.EGG.slows
	return egg.x + egg.vx * way, egg.z + egg.vz * way, sqrt(egg.vx ^ 2 + egg.vz ^ 2) * gone
end

function B.beat(play: any, now: number): (number, number)
	local t = (now - play.drum) / B.BEAT
	return math.floor(t), t % 1
end

function B.top(x: number, z: number, play: any): number?
	local r = sqrt(x * x + z * z)
	local h = B.HANDLE
	if r < B.RIM + 1 then
		return if r > B.RIM - 3 then B.DEEP + 3 else B.DEEP
	elseif math.abs(x) < h.wide and z > h.from and z < h.till then
		return h.high + (h.low - h.high) * (z - h.from) / (h.till - h.from)
	end
	local s = B.SACK
	local d = far(x, z, s.x, s.z) / s.r
	if play and play.step == "mix" and d < 1 then
		return s.high * (1 - 0.16 * min(play.flour, 4)) * (1 - d ^ 4) ^ 0.5
	end
	return nil
end

function B.inside(_site: any, x: number, z: number, _hx: number, _hz: number, out: number): boolean
	return x * x + z * z < (B.RING + out) ^ 2
end

local function go(play: any, step: string, now: number)
	play.step, play.at, play.news = step, now, true
end

local function mix(play: any, now: number, people: { any }, tell: (any) -> (), mind: any)
	local berries, flour = B.wants(play)
	local ex, ez, speed = B.egg(play, now)
	local px, pz, pushers = 0, 0, 0
	for _, p in people do
		local id = "u" .. p.user
		local often = function(what: string, wait: number): boolean
			local key = what .. id
			if now - (mind.said[key] or -99) < wait then
				return false
			end
			mind.said[key] = now
			return true
		end
		-- berries
		if play.carry[id] then
			if p.size > 0 then
				play.carry[id], play.news = nil, true
				tell({ what = "squash", user = p.user })
			elseif p.x * p.x + p.z * p.z < (B.RIM + 10) ^ 2 then
				play.carry[id], play.news = nil, true
				play.berries += 1
				tell({ what = "berry", user = p.user, n = play.berries, help = true })
			end
		elseif play.berries < berries then
			for n, bush in B.BUSHES do
				if far(p.x, p.z, bush[1], bush[2]) < B.BUSH + (if p.size == 0 then 1 else 3) then
					if p.size == 0 then
						play.carry[id], play.news = true, true
						tell({ what = "pick", user = p.user, n = n })
					elseif often("bush", 4) then
						tell({ what = "bush", user = p.user, n = n })
					end
				end
			end
		end
		-- the egg
		if not play.egg.out then
			local d = far(p.x, p.z, ex, ez)
			if p.size == 1 and d < B.EGG.r + 6 and p.moved > 0.8 then
				pushers += 1
				px += (ex - p.x) / max(d, 0.1)
				pz += (ez - p.z) / max(d, 0.1)
				p.helps = true
			elseif p.size == 0 and d < B.EGG.r + 3 and often("egg", 3) then
				tell({ what = "heavy", user = p.user })
			elseif p.size >= 2 and d < B.EGG.r + 12 and p.moved > 0.8 and often("egg", 2.5) then
				local w = 26 / max(d, 0.1)
				play.egg =
					{ x = ex, z = ez, vx = (ex - p.x) * w, vz = (ez - p.z) * w, since = now, out = false }
				play.news = true
				tell({ what = "scare", user = p.user })
				ex, ez, speed = B.egg(play, now)
			end
		end
		-- the sack
		local came = Hops.landed(mind.hops, id, p.up)
		if came and far(p.x, p.z, B.SACK.x, B.SACK.z) < B.SACK.r + 2 and play.flour < flour then
			if p.size >= 2 then
				if now - mind.flour > 0.7 then
					mind.flour = now
					play.flour += 1
					play.news = true
					tell({ what = "flour", user = p.user, n = play.flour, help = true })
				end
			else
				tell({ what = "boing", user = p.user })
			end
		end
		-- friends who were set down work by themselves, more slowly
		for _, pal in p.pals or {} do
			local ready = now - (mind.pals[pal.key] or now - 3) > 5
			if pal.size == 0 and ready and play.berries < berries then
				for _, bush in B.BUSHES do
					if far(pal.x, pal.z, bush[1], bush[2]) < 16 then
						mind.pals[pal.key], ready = now, false
						play.berries += 1
						play.news = true
						tell({ what = "berry", x = pal.x, z = pal.z, n = play.berries, help = p.user })
						break
					end
				end
			elseif
				pal.size == 2
				and ready
				and play.flour < flour
				and far(pal.x, pal.z, B.SACK.x, B.SACK.z) < B.SACK.r + 6
			then
				mind.pals[pal.key] = now
				play.flour += 1
				play.news = true
				tell({ what = "flour", x = pal.x, z = pal.z, n = play.flour, help = p.user })
			end
		end
	end
	if pushers > 0 and not play.egg.out then
		-- half where they push it, half where it has to go: a thumb is no billiard cue
		local r = max(sqrt(ex * ex + ez * ez), 0.1)
		local l = max(sqrt(px * px + pz * pz), 0.01)
		local dx, dz = px / l, pz / l
		if dx * -ex / r + dz * -ez / r > -0.2 then
			dx, dz = dx * 0.45 - ex / r * 0.55, dz * 0.45 - ez / r * 0.55
			l = max(sqrt(dx * dx + dz * dz), 0.01)
			dx, dz = dx / l, dz / l
		end
		local fast = B.EGG.speed * (0.8 + 0.2 * min(pushers, 4))
		if speed < fast * 0.75 or (play.egg.vx * dx + play.egg.vz * dz) < speed * 0.8 then
			play.egg = { x = ex, z = ez, vx = dx * fast, vz = dz * fast, since = now, out = false }
			play.news = true
			tell({ what = "push" })
		end
	end
	if not play.egg.out then
		local r = sqrt(ex * ex + ez * ez)
		if r < B.RIM + B.EGG.r then
			play.egg = { x = ex, z = ez, vx = 0, vz = 0, since = now, out = now }
			play.news = true
			tell({ what = "egg", x = ex, z = ez })
		elseif r > 108 or ez < -14 then -- it comes back by itself
			play.egg = { x = ex, z = ez, vx = -ex / r * 22, vz = -ez / r * 22 + 8, since = now, out = false }
			play.news = true
		end
	end
	if play.berries >= berries and play.flour >= flour and play.egg.out and now - play.egg.out > 1.5 then
		go(play, "dough", now)
		tell({ what = "mixed" })
	end
end

local function dough(play: any, now: number, people: { any }, tell: (any) -> (), mind: any)
	local _, _, wants = B.wants(play)
	local function pour(key: string, x: number, z: number, was: number, size: number, user: number)
		local lost = Costs.cost(was) - Costs.cost(size)
		if lost > 0 and x * x + z * z < (B.RIM + B.POUR + Costs.SIZES[was + 1].studs / 2) ^ 2 then
			play.dough = min(wants, play.dough + lost)
			play.news = true
			tell({ what = "pour", x = x, z = z, n = lost, help = user, pal = key })
		end
	end
	for _, p in people do
		pour("u" .. p.user, p.x, p.z, p.was, p.size, p.user)
		for _, pal in p.pals or {} do
			local was = mind.pals[pal.key .. "s"] or pal.size
			mind.pals[pal.key .. "s"] = pal.size
			pour(pal.key, pal.x, pal.z, was, pal.size, p.user)
		end
	end
	if play.dough >= wants then
		play.drum, play.good, play.flops = now + B.FIRST, 0, 0
		go(play, "turn", now)
		tell({ what = "rise" })
	end
end

local function handled(x: number, z: number): boolean
	return math.abs(x) < B.HANDLE.wide + 7 and z > B.HANDLE.from - 2 and z < B.HANDLE.till + 8
end

local function turn(play: any, now: number, people: { any }, tell: (any) -> (), mind: any)
	local houses = 0
	for _, p in people do
		local came = Hops.landed(mind.hops, "u" .. p.user, p.up)
		if came and handled(p.x, p.z) then
			if p.size >= 2 then
				table.insert(mind.landed, { now, p.user, p.size })
			else
				tell({ what = "small", user = p.user })
			end
		end
		for _, pal in p.pals or {} do
			houses += if pal.size >= 2 and handled(pal.x, pal.z) then 1 else 0
		end
	end
	-- The beat whose window is open or has just shut; as soon as enough of them have come down it is good, nobody waits for the end of it.
	local n = math.floor((now - play.drum + B.EARLY) / B.BEAT)
	if n < 0 or n == mind.beat then
		return
	end
	local at = play.drum + n * B.BEAT
	local came, who, any = 0, {}, false
	for _, one in mind.landed do
		any = true
		if one[1] > at - B.EARLY and one[1] <= at + B.LATE and not who[one[2]] then
			who[one[2]] = true
			came += if one[3] >= 3 then 2 else 1
		end
	end
	if came > 0 then
		came += houses -- they jump along with her, never without her
	end
	if came < B.need(play) and now < at + B.LATE then
		return
	end
	mind.beat = n
	table.clear(mind.landed)
	if came >= B.need(play) then
		play.good += 1
		play.news = true
		tell({ what = "good", n = play.good })
		for user in who do
			tell({ what = "lifted", user = user, help = true })
		end
		if play.good >= B.GOOD then
			go(play, "fly", now)
			tell({ what = "fly" })
		end
	elseif play.good > 0 then
		play.good = 0
		play.flops += 1
		play.on = false
		if play.flops % 2 == 0 then
			for _, p in people do -- the one who stands nearest to it looks out of the hole
				if p.z > 0 and (not play.on or p.x * p.x + p.z * p.z < play.near) then
					play.on, play.near = p.user, p.x * p.x + p.z * p.z
				end
			end
			play.near = nil
		end
		go(play, "flop", now)
		tell({ what = "flop", user = play.on or nil })
	elseif any then
		tell({ what = "off" })
	end
end

function B.step(play: any, now: number, _dt: number, people: { any }, _rng: any, _site: any): { any }
	local facts, mind = {}, mindOf(play)
	local function tell(fact: any)
		table.insert(facts, fact)
	end
	local gone = now - play.at
	if play.step == "mix" then
		mix(play, now, people, tell, mind)
	elseif play.step == "dough" then
		dough(play, now, people, tell, mind)
	elseif play.step == "turn" then
		turn(play, now, people, tell, mind)
	elseif play.step == "flop" and gone > B.FLOP then
		play.drum, play.on, mind.beat = now + 2.4, false, nil
		table.clear(mind.landed)
		go(play, "turn", now)
	elseif play.step == "fly" and gone > B.FLY then
		go(play, "eat", now)
		tell({ what = "eat" })
	elseif play.step == "eat" and gone > B.EAT then
		if play.round < B.ROUNDS then
			play.round += 1
			play.dough, play.good, mind.beat = 0, 0, nil
			go(play, "dough", now)
			tell({ what = "more" })
		else
			go(play, "done", now)
			tell({ what = "done" })
		end
	end
	return facts
end

function B.hint(play: any, me: any, now: number): any
	local berries, flour = B.wants(play)
	if play.step == "mix" then
		if me.carry then
			return { x = -20, z = 28, size = 0 }
		elseif play.berries < berries then
			return { x = B.BUSHES[1][1], z = B.BUSHES[1][2], size = 0 }
		elseif not play.egg.out then
			local x, z = B.egg(play, now)
			local r = max(sqrt(x * x + z * z), 1)
			return { x = x + x / r * 9, z = z + z / r * 9, size = 1, push = true }
		elseif play.flour < flour then
			return { x = B.SACK.x, z = B.SACK.z, size = 2, jump = true }
		end
	elseif play.step == "dough" then
		return { x = 14, z = 46, size = if me.size == 0 then 2 else 0 }
	elseif play.step == "turn" then
		return { x = 0, z = 70, size = 2, beat = true }
	end
	return nil
end

return Breakfast
