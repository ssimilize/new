--[[
	Thorn: something sticks in its paw. Pure, like Breakfast (its header says who the people are); hx, hz = in the frame of the giant.
	Nothing is pulled: one creeps into the gap beside it as a kitten and grows while the giant breathes out.

	  wedge   three times: as a horse, as a house, and with all the lights there are, as long as it breathes out. Each time it slides out a piece.
	          Who grows while it breathes in is squeezed out like a stone out of a cherry. The paw twitches now and then: a second before that its
	          ears fold back. A kitten holds on between the hairs, everybody larger slides down
	  fly     out! It flies up, opens, and comes down to him who lost it, with those hanging on it who stood in the gap
	  ease    it licks the paw and breathes; then the other paw, `round` 2
	  thanks  the paw with everybody on it rises to its eye; then it throws them gently
	  done

		Thorn.paw(site, round) -> x, z                 where the gap is, in the frame of the giant
		Thorn.lands(round) -> x, z                     where it comes down, in the frame of the site
		Thorn.breath(now) -> out, share                 does it breathe out, and how far is it in this half
		Thorn.twitch(site, now) -> seconds             until the next one; 0 to TWITCH.long while it lasts, below 0: -seconds since it began
		Thorn.lift(play, now, site) -> studs              of the paw, in thanks
		Thorn.hill(hx, hz, play, now, site) -> studs | nil      ground that is there because of that
	play.stage 0..3 = how far it is out; play.inn = { ["u" .. user] = size } who is wedged; play.things = { name, name }
]]
local Costs = require(game:GetService("ReplicatedStorage").Content.Big)
local Form = require(game:GetService("ReplicatedStorage").Systems.Hills.Form)
local Site = require(script.Parent.Site)

local sqrt, clamp = math.sqrt, math.clamp

local Thorn = {
	THINGS = { "umbrella", "flag", "key" },
	OWNERS = { umbrella = "honk", flag = "nib", key = "baron" },
	GAP = 8, -- studs round it: a kitten is in
	SLIP = 17, -- who grew there and stands no further away still holds
	PAW = 30, -- so far the paw reaches: who is larger than a kitten there is thrown when it twitches
	PERIOD = 6, -- seconds of a breath, like Hills.Lie.breath
	LATE = 0.45, -- news of her growing is so old
	HOLD = { 0.5, 0.6, 1.5 },
	TWITCH = { every = 9.5, warn = 1, long = 0.7 },
	FLY = 6.4,
	EASE = 4,
	THANKS = 11,
	LIFT = { from = 1.2, up = 4.6, throw = 8.2, down = 10.4, high = 22 },
	ROUNDS = 2,
	-- Whose soles stand upright, or who has arms: where one can stand; and they lift nobody, one is before their eye already.
	OTHER = {
		posy = { { -56, 44 }, { 56, 44 } },
		blot = { { -12, 76 }, { 26, 76 } },
	} :: { [string]: { { number } } },
	RING = 70, -- studs from the paw
	OWNER = { 0, -4 }, -- where he stands, in the frame of the site
}
local T = Thorn

function T.paw(site: any, round: number): (number, number)
	local other = T.OTHER[site.row.form]
	if other then
		local at = other[(round - 1) % 2 + 1]
		return at[1], at[2]
	end
	local p = site.form.paws[(round - 1) % #site.form.paws + 1]
	local form, best, bx, bz = site.form, -1, p[1], p[3]
	-- on the paw itself, not where the head begins
	for d = 14, -4, -2 do
		local y = Form.feet(form, p[1], p[3] + d)
		if y > 5 and best < 0 then
			best, bx, bz = y, p[1], p[3] + d - 8
		end
	end
	return bx, bz
end

-- Where it comes down with whoever hangs on it, before the feet of its owner: in the frame of the site.
function T.lands(round: number): (number, number)
	return T.OWNER[1] + (round - 1) * 15, T.OWNER[2] + 16
end

function T.breath(now: number): (boolean, number)
	local t = now % T.PERIOD / T.PERIOD
	if t >= 0.25 and t < 0.75 then
		return true, (t - 0.25) * 2
	end
	return false, (t + 0.25) % 1 * 2
end

function T.twitch(site: any, now: number): number
	local off = (site.row.x + site.row.z) % T.TWITCH.every
	local t = (now + off) % T.TWITCH.every
	return if t < T.TWITCH.long then -t else T.TWITCH.every - t
end

function T.new(rng: any, _site: any): any
	local first = rng:Int(1, #T.THINGS)
	return {
		step = "wedge",
		at = 0,
		hands = 1,
		round = 1,
		stage = 0,
		inn = {},
		who = {},
		things = { T.THINGS[first], T.THINGS[first % #T.THINGS + 1] },
	}
end

-- Lights that have to be in the gap together.
function T.need(play: any): number
	return if play.stage == 0 then 1 elseif play.stage == 1 then 3 else clamp(3 * play.hands, 3, 8)
end

function T.lift(play: any, now: number, site: any): number
	if play.step ~= "thanks" or T.OTHER[site.row.form] then
		return 0
	end
	local t, l = now - play.at, T.LIFT
	local k = if t < l.throw
		then clamp((t - l.from) / (l.up - l.from), 0, 1)
		else 1 - clamp((t - l.throw - 0.6) / (l.down - l.throw - 0.6), 0, 1)
	return l.high * k * k * (3 - 2 * k)
end

function T.top(_x: number, _z: number, _play: any): number?
	return nil
end

function T.hill(hx: number, hz: number, play: any, now: number, site: any): number?
	local up = T.lift(play, now, site)
	if up <= 0 then
		return nil
	end
	local x, z = T.paw(site, 1)
	local d = sqrt((hx - x) ^ 2 + (hz - z) ^ 2)
	return if d < 19 then Form.feet(site.form, x, z) + up - 3 * (d / 19) ^ 2 else nil
end

function T.inside(site: any, x: number, z: number, hx: number, hz: number, out: number): boolean
	for round = 1, 2 do
		local px, pz = T.paw(site, round)
		if (hx - px) ^ 2 + (hz - pz) ^ 2 < (T.RING + out) ^ 2 then
			return true
		end
	end
	return x * x + z * z < (50 + out) ^ 2
end

local minds: { [any]: any } = setmetatable({}, { __mode = "k" }) :: any

local function wedge(play: any, now: number, people: { any }, tell: (any) -> (), mind: any, site: any)
	local px, pz = T.paw(site, play.round)
	-- what one saw a moment ago is what she grew by
	local out = T.breath(now) or T.breath(now - T.LATE)
	local total, inn = 0, 0
	for _, p in people do
		local id = "u" .. p.user
		local d = sqrt((p.hx - px) ^ 2 + (p.hz - pz) ^ 2)
		if p.size == 0 then
			if play.inn[id] then
				play.inn[id], play.news = nil, true
			end
			if d < T.GAP and not mind.near[id] then
				tell({ what = "creep", user = p.user })
			end
			mind.near[id] = if d < T.GAP
				then now
				else mind.near[id] and now - mind.near[id] < 0.7 and mind.near[id] or nil
		elseif play.inn[id] then
			if d > T.SLIP then
				play.inn[id], play.news = nil, true
			elseif play.inn[id] ~= p.size then
				play.inn[id], play.news = p.size, true
			end
		elseif p.was == 0 and d < T.SLIP and mind.near[id] then
			mind.near[id] = nil
			if out then
				play.inn[id], play.news = p.size, true
				tell({ what = "wedge", user = p.user, size = p.size, help = true })
			else
				tell({ what = "pinch", user = p.user })
			end
		end
		if play.inn[id] then
			inn += 1
			total += Costs.cost(p.size)
			for _, pal in p.pals or {} do
				if (pal.hx - px) ^ 2 + (pal.hz - pz) ^ 2 < (T.SLIP + 4) ^ 2 then
					total += Costs.cost(pal.size)
				end
			end
		end
	end
	for id in play.inn do -- gone in the middle of it
		local here = false
		for _, p in people do
			here = here or "u" .. p.user == id
		end
		if not here then
			play.inn[id], play.news = nil, true
		end
	end
	if total ~= mind.total then
		mind.total, play.lights, play.news = total, total, true
	end
	if inn > 0 and total >= T.need(play) then
		mind.held = mind.held or now
		if now - mind.held >= T.HOLD[play.stage + 1] then
			play.stage += 1
			play.news = true
			mind.held = nil
			for id in play.inn do
				local user = tonumber(string.sub(id, 2)) :: number
				tell({ what = "slip", user = user, n = play.stage, help = true })
				play.who[id] = true
			end
			if play.stage >= 3 then
				local dx, dz = T.lands(play.round)
				local ox, oz = Site.out(site, dx, dz)
				for _, p in people do
					if play.inn["u" .. p.user] then
						-- the server has her until she is down again
						tell({ what = "hang", user = p.user, take = T.FLY, x = ox, z = oz })
					end
				end
				play.who, play.inn = play.inn, {}
				play.step, play.at = "fly", now
				tell({ what = "fly" })
			end
			return
		end
	else
		mind.held = nil
	end
	if inn > 0 and not out then
		-- it breathes in again
		for id in play.inn do
			tell({ what = "pinch", user = tonumber(string.sub(id, 2)) })
		end
		play.inn, play.news = {}, true
	end
end

function T.step(play: any, now: number, _dt: number, people: { any }, _rng: any, site: any): { any }
	local facts = {}
	local mind = minds[play]
	if not mind then
		mind = { near = {}, total = 0 }
		minds[play] = mind
	end
	local function tell(fact: any)
		table.insert(facts, fact)
	end
	local function go(step: string)
		play.step, play.at, play.news = step, now, true
	end
	local gone = now - play.at
	if play.step == "wedge" then
		wedge(play, now, people, tell, mind, site)
	elseif play.step == "fly" and gone > T.FLY + 0.4 then
		go(if play.round < T.ROUNDS then "ease" else "thanks")
		tell({ what = play.step })
	elseif play.step == "ease" and gone > T.EASE then
		play.round, play.stage, play.inn = 2, 0, {}
		mind.near, mind.held = {}, nil
		go("wedge")
		tell({ what = "other" })
	elseif play.step == "thanks" and gone > T.THANKS then
		go("done")
		tell({ what = "done" })
	end
	return facts
end

function T.hint(play: any, me: any, now: number, site: any): any
	local px, pz = T.paw(site, if play.step == "thanks" then 1 else play.round)
	local x, z = Site.world(site, px, pz)
	x, z = Site.into(site, x, z)
	if play.step == "thanks" and now - play.at < T.LIFT.from + 1 then
		return { x = x, z = z, size = 0, near = 2 }
	elseif play.step ~= "wedge" then
		return nil
	end
	local d = sqrt((me.hx - px) ^ 2 + (me.hz - pz) ^ 2)
	local out, share = T.breath(now)
	local size = 0
	if me.size > 0 then
		size = if play.inn["u" .. tostring(me.user)] then me.size else 0
	elseif d < T.GAP - 2 and out and share < 0.45 then
		size = if play.stage == 0 then 1 else 2
	end
	return { x = x, z = z, size = size, near = 2, now = size > 0 }
end

return Thorn
