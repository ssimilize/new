--[[
	Bath: a giant that has rolled in the mud, and a tub beside its nose. Pure, like Breakfast (its header says who the people are); hx, hz = the
	same place in the frame of the giant, `swims` = her feet are in water.

	  scrub   kittens are the sponges: where one runs over a spot, foam grows. Whoever carries water takes it away: a horse that has been in
	          the tub (or in any water) and comes up the back dripping, or a house that jumps beside the tub and blows an arc.
	          One spot is ticklish: rubbed before the others are white it shakes everybody off, laughing
	  shake   that; then on with it, and now everybody knows which one
	  turn    clean: it turns over with a sigh, and shines
	Under every third spot lies something it had lost; it wears it until sunrise.

		play.spots = { { x, z = in the frame of the giant, foam 0..1, clean = false | since, tickle = true | nil } }
		play.wet = { ["u" .. user] = until }     play.found = { [name] = true }     play.known = one knows the ticklish one
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Form = require(ReplicatedStorage.Systems.Hills.Form)
local Hops = require(script.Parent.Hops)
local Site = require(script.Parent.Site)

local sqrt, min = math.sqrt, math.min

local Bath = {
	R = 27, -- of the tub, inside
	RIM = 31,
	DEEP = 4, -- its floor and its rim over the ground
	HIGH = 9,
	REACH = 12, -- studs from the middle of a spot
	RUB = 3, -- seconds of a running kitten
	RINSE = 0.6, -- of a dripping horse
	WET = 16, -- so long she drips
	BLOW = { near = 34, rest = 1.2, air = 1.1 }, -- studs from the rim; seconds between two arcs, and of an arc in the air
	FIRST = 5, -- spots, and one more for each pair of hands
	MOST = 14,
	SHAKE = 5,
	TURN = 7,
	LOST = { "hat", "stowaway", "duck", "spoon" },
	RING = 80, -- studs from the tub, or on it
}
local B = Bath

local function far(ax: number, az: number, bx: number, bz: number): number
	return sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end

-- Where on its back one can stand and rub: high enough, not steep, not under its head, not in its trees, not in one of the itches' lanterns.
function B.places(site: any, rng: any): { any }
	local form, list = site.form, {}
	for try = 1, 1800 do
		local strict = if try < 500 then 1 else 0.6 -- a small back: closer together
		local low = if try < 900 then 16 else 5 -- a tower with a skirt (Blot): the skirt as well
		local a, r = rng:Float(0, 2 * math.pi), form.reach * sqrt(rng:Next())
		local x, z = form.middle[1] + math.sin(a) * r, form.middle[2] + math.cos(a) * r
		local y = Form.top(form, x, z)
		local dx = Form.feet(form, x + 6, z) - Form.feet(form, x - 6, z)
		local dz = Form.feet(form, x, z + 6) - Form.feet(form, x, z - 6)
		local ok = y > low and Form.feet(form, x, z) < y + 1 and sqrt(dx * dx + dz * dz) / 12 < 0.95 / strict
		for _, one in list do
			ok = ok and far(x, z, one.x, one.z) > 31 * strict
		end
		for _, grove in form.groves or {} do
			ok = ok and far(x, z, grove[2], grove[3]) > 13 * strict
		end
		if ok then
			table.insert(list, { x = x, z = z, foam = 0, clean = false })
			if #list >= B.MOST or try >= 900 and #list >= B.FIRST + 2 then
				break
			end
		end
	end
	return list
end

-- Not in the state: what a step remembers of the one before, and the spots still to come.
local minds: { [any]: any } = setmetatable({}, { __mode = "k" }) :: any

function B.new(rng: any, site: any): any
	local places = B.places(site, rng)
	local play = {
		step = "scrub",
		at = 0,
		hands = 1,
		spots = {},
		wet = {},
		found = {},
		known = false,
		shakes = 0,
	}
	minds[play] = { hops = {}, places = places, pals = {}, blew = {} }
	for n = 1, min(B.FIRST, #places) do
		play.spots[n] = table.remove(places, 1)
	end
	play.spots[min(3, #play.spots)].tickle = true
	return play
end

function B.top(x: number, z: number, _play: any): number?
	local r = sqrt(x * x + z * z)
	return if r < B.R then B.DEEP elseif r < B.RIM + 1 then B.HIGH else nil
end

function B.inside(site: any, x: number, z: number, hx: number, hz: number, out: number): boolean
	local mid = site.form.middle
	return x * x + z * z < (B.RING + out) ^ 2 or far(hx, hz, mid[1], mid[2]) < site.form.reach + 25 + out
end

-- How many are still brown, and how many white.
function B.count(play: any): (number, number)
	local brown, white = 0, 0
	for _, spot in play.spots do
		if not spot.clean then
			brown += if spot.foam < 1 then 1 else 0
			white += if spot.foam >= 1 then 1 else 0
		end
	end
	return brown, white
end

local function scrub(play: any, now: number, dt: number, people: { any }, tell: (any) -> (), mind: any)
	-- more hands, more spots: as long as there is more to do than has been done
	local done = 0
	for _, spot in play.spots do
		done += if spot.clean then 1 else 0
	end
	while #play.spots < B.FIRST - 1 + play.hands and #mind.places > 0 and done < #play.spots / 2 do
		table.insert(play.spots, table.remove(mind.places, 1))
		play.news = true
	end
	local function foam(spot: any, n: number, user: number, much: number)
		local was = spot.foam
		spot.foam = min(1, was + much)
		if math.floor(was * 4) ~= math.floor(spot.foam * 4) then
			play.news = true
			tell({ what = "foam", n = n, user = user, share = spot.foam, help = true })
		end
	end
	local function clean(spot: any, n: number, user: number, how: string, later: number)
		spot.clean, play.news = now + later, true
		tell({ what = how, n = n, user = user, help = true })
		if n % 3 == 0 then
			local thing = B.LOST[(n // 3 - 1) % #B.LOST + 1]
			play.found[thing] = now + later
			tell({ what = "found", n = n, thing = thing, user = user })
		end
	end
	for _, p in people do
		local id = "u" .. p.user
		local r = sqrt(p.x * p.x + p.z * p.z)
		if p.size == 1 and (r < B.R + 2 or p.swims) and (play.wet[id] or 0) < now + B.WET - 1.5 then
			if (play.wet[id] or 0) < now then
				tell({ what = "wet", user = p.user })
			end
			play.wet[id], play.news = now + B.WET, true
		elseif play.wet[id] and (p.size ~= 1 or play.wet[id] < now) then
			play.wet[id], play.news = nil, true
		end
		for n, spot in play.spots do
			if
				not spot.clean
				and far(p.hx, p.hz, spot.x, spot.z) < B.REACH + (if p.size > 0 then 4 else 0)
			then
				if spot.foam < 1 and p.size == 0 and p.moved > 0.35 then
					local others = B.count(play)
					foam(spot, n, p.user, dt / B.RUB)
					if spot.tickle and spot.foam > 0.5 and others > 1 and play.shakes < 2 then
						spot.foam, play.known, play.shakes = 0, true, play.shakes + 1
						play.step, play.at, play.news = "shake", now, true
						tell({ what = "shake", n = n, user = p.user })
						return
					end
				elseif spot.foam >= 1 and play.wet[id] then
					spot.rinse = (spot.rinse or 0) + dt
					if spot.rinse > B.RINSE then
						clean(spot, n, p.user, "rinse", 0)
					end
				end
			end
		end
		local came = Hops.landed(mind.hops, id, p.up)
		if came and p.size >= 2 and r < B.RIM + B.BLOW.near and now - (mind.blew[id] or -9) > B.BLOW.rest then
			mind.blew[id] = now
			local best, near = nil, math.huge
			for n, spot in play.spots do
				local d = far(spot.x, spot.z, p.hx, p.hz)
				if spot.foam >= 1 and not spot.clean and d < near then
					best, near = n, d
				end
			end
			if best then
				clean(play.spots[best], best, p.user, "arc", B.BLOW.air)
			else
				tell({ what = "spray", user = p.user })
			end
		end
		for _, pal in p.pals or {} do -- one who was set down on its back rubs what is there, more slowly
			if pal.size == 0 then
				for n, spot in play.spots do
					if spot.foam < 1 and not spot.tickle and far(pal.hx, pal.hz, spot.x, spot.z) < 26 then
						foam(spot, n, p.user, dt / B.RUB / 3)
						break
					end
				end
			end
		end
	end
	local brown, white = B.count(play)
	if brown + white == 0 then
		for _, spot in play.spots do
			if spot.clean > now - 0.8 then
				return -- the last arc is still in the air
			end
		end
		play.step, play.at, play.news = "turn", now, true
		tell({ what = "turn" })
	end
end

function B.step(play: any, now: number, dt: number, people: { any }, _rng: any, _site: any): { any }
	local facts, mind = {}, minds[play]
	local function tell(fact: any)
		table.insert(facts, fact)
	end
	if play.step == "scrub" then
		scrub(play, now, dt, people, tell, mind)
	elseif play.step == "shake" and now - play.at > B.SHAKE then
		play.step, play.at, play.news = "scrub", now, true
	elseif play.step == "turn" and now - play.at > B.TURN then
		play.step, play.at, play.news = "done", now, true
		tell({ what = "done" })
	end
	return facts
end

-- me.n = the how manieth of them she is: every second one brings the water, the third blows it.
function B.hint(play: any, me: any, now: number, site: any): any
	if play.step ~= "scrub" then
		return nil
	end
	local brown, white = B.count(play)
	local n = me.n or 1
	local water = if n % 2 == 0 then white > 0 else brown == 0 or white > 0 and me.size == 1
	local best, near = nil, math.huge
	for _, spot in play.spots do
		if not spot.clean and (spot.foam >= 1) == water then
			local d = far(spot.x, spot.z, me.hx, me.hz) + (if spot.tickle and play.known then 900 else 0)
			if d < near then
				best, near = spot, d
			end
		end
	end
	near = if best then far(best.x, best.z, me.hx, me.hz) else near
	if not best then
		return nil
	elseif water and n % 4 == 0 then
		return { x = 0, z = B.RIM + 16, size = 2, jump = true }
	elseif water and (play.wet["u" .. tostring(me.user)] or 0) < now + 1 then
		return { x = 0, z = 0, size = 1 }
	end
	local x, z = Site.world(site, best.x, best.z)
	x, z = Site.into(site, x, z)
	if not water and near < 14 then
		x += math.sin(now * 2.4) * 7
		z += math.cos(now * 2.4) * 7
	end
	return { x = x, z = z, size = if water then 1 else 0, near = 1 }
end

return Bath
