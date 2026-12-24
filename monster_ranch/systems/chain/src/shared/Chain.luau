--!strict
--[[
	Chain: things that set each other off (design/wild/home/BUILDING.md 3, 4 and 7). Pure: the server and every phone work out the
	same row from the same list of pieces, so only the first touch goes over the wire.

		Chain.run(pieces, start) -> { Link }, in the order in which they go off
		  Link = { slot, at = seconds after the touch, verb, size, to = { slots it set off }, dx, dz = which way it goes, lasts,
		           edge, tall = where it tips over and how high it is, in studs, base = the foot of the tower it falls with?, far = studs to what it leans on?, tink = what was too heavy for it? }
		Chain.sum(pieces, links) -> { seconds, links, kinds = { recipe }, hill, laugh }     laugh = seconds the one below laughs, 0 = it twitches
		Chain.shape(id, size) -> high, half its width, half its depth (towards its front), in studs
		Chain.share(gap, high) -> when it touches what stands so far away, 1 = the usual time
		Chain.falls(id) -> boolean      a verb of it says so, or it is at least 1.3 times as high as wide
		Chain.topples(high, other) -> boolean         the one law: at most four times as high as itself; a tower counts with all it carries

	What stands where comes from Home.Stack; x, z are studs from the middle of the ranch, +z of a piece is its front.
	Times: a thing that falls touches the next after 0.12 x the root of its height at the usual distance (half its height), sooner
	when it stands close, later when it stands far: so a row laid with care is a tune. Every other verb answers after WAIT[size].
	What lies inside a house hears nothing and is not seen: it takes no part.
]]

local replicated = game:GetService("ReplicatedStorage")
local Big = require(replicated.Content.Big)
local Stack = require(replicated.Systems.Home.Stack)
local Things = require(replicated.Systems.Home.Things)
local Verbs = require(script.Parent.Verbs)

export type Link = {
	slot: string,
	at: number,
	verb: string,
	size: number,
	to: { string },
	dx: number,
	dz: number,
	lasts: number,
	edge: number, -- of a fall: how far before its middle it tips over
	tall: number, -- how high it is, a tower with all it carries
	base: string?,
	far: number?,
	tink: string?,
}

local Chain = {
	WAIT = { 0.15, 0.3, 0.6, 1.2 }, -- seconds from being touched to saying something, by size
	FALL = 0.12,
	TOPPLE = 4,
	PUSH = 26, -- studs a push goes at most, beyond the edge of the thing
	THIN = 1.3, -- so much higher than wide, and it falls
	MOST = 300, -- links
}

local min, max, abs, sqrt, cos, sin = math.min, math.max, math.abs, math.sqrt, math.cos, math.sin
local BODY = { 8, 30, 120, 124 } -- how far something is thrown, by size
local SOUND = { 12, 30, 62, 124 }
local LIGHT = { 12, 30, 60, 124 }
local WIND = { 8, 25, 40, 62 }
local WATER = { 1.5, 4, 10, 30 } -- what touches; whatever pours reaches further
local POUR = { 3, 12, 62, 124 }
local EARS = 3 -- a sound wakes so many
local AHEAD = math.cos(math.rad(50)) -- 45 and a little: at home things stand on a grid, and next to each other often means diagonally
local BESIDE = math.cos(math.rad(80)) -- two so far apart in the eyes of the first are still side by side
local BEAM = math.cos(math.rad(20))
local BRICK = { 0.31, 0.16 } -- half as wide and half as deep as high

function Chain.shape(id: string, size: number): (number, number, number)
	local studs = Big.SIZES[size + 1].studs
	if id == "home_brick" then
		return studs, studs * BRICK[1], studs * BRICK[2]
	end
	local thing = Things.get(id)
	if not thing then
		return 0, 0, 0
	end
	local scale = Things.scale(thing, size)
	local wide = thing.radius * scale
	return (Stack.top(id)) * scale, wide, wide
end

local falling: { [string]: boolean } = {}

function Chain.falls(id: string): boolean
	local known = falling[id]
	if known == nil then
		known = table.find(Verbs.of(id).verbs, "fall") ~= nil
		if not known then
			local high, wide = Chain.shape(id, 1)
			known = high >= Chain.THIN * wide * 2
		end
		falling[id] = known
	end
	return known
end

function Chain.topples(high: number, other: number): boolean
	return other <= high * Chain.TOPPLE + 0.01
end

-- When it touches something so far away, as a share of the usual time.
function Chain.share(gap: number, high: number): number
	return 0.6 + 0.8 * min(1, gap / high)
end

-- ─── What stands there ───────────────────────────────────────────────────────────────

type Body = {
	slot: string,
	id: string,
	size: number,
	x: number,
	y: number,
	z: number,
	high: number,
	wide: number,
	deep: number,
	fx: number, -- its front
	fz: number,
	on: string?,
	tower: string, -- the foot of what falls together with it
	tall: number, -- the tower from its foot to its top
	top: { string }, -- directly on it
}

local function order(a: string, b: string): boolean
	return if #a ~= #b then #a < #b else a < b
end

local function survey(pieces: any): ({ [string]: Body }, { Body })
	local all: { [string]: Body } = {}
	local list: { Body } = {}
	for slot, piece in pieces do
		local at, inside = piece, false
		for _ = 1, 40 do
			if not at.on or not pieces[at.on] then
				break
			end
			inside = inside or (at.at or "top") ~= "top"
			at = pieces[at.on]
		end
		if inside then
			continue
		end
		local spot = Stack.spot(pieces, slot)
		if not spot then
			-- A thing home does not know yet stands on the ground.
			if piece.on or piece.recipe ~= "home_brick" then
				continue
			end
			spot = { x = piece.x, y = 0, z = piece.z, turn = piece.turn, size = piece.size }
		end
		local high, wide, deep = Chain.shape(piece.recipe, piece.size)
		local a = math.rad(spot.turn * 45)
		local body: Body = {
			slot = slot,
			id = piece.recipe,
			size = piece.size,
			x = spot.x,
			y = spot.y,
			z = spot.z,
			high = high,
			wide = wide,
			deep = deep,
			fx = sin(a),
			fz = cos(a),
			on = if piece.on and pieces[piece.on] then piece.on else nil,
			tower = slot,
			tall = high,
			top = {},
		}
		all[slot] = body
		table.insert(list, body)
	end
	table.sort(list, function(a, b)
		return order(a.slot, b.slot)
	end)
	for _, body in list do
		if body.on then
			if all[body.on] then
				table.insert(all[body.on].top, body.slot)
			else
				body.on = nil
			end
		end
	end
	-- A tower is what stands on something of its own size or smaller that can fall. A small thing on a large one stands on a table.
	for _, body in list do
		local foot = body
		for _ = 1, 40 do
			local under = foot.on and all[foot.on]
			if not under or not Chain.falls(under.id) or under.size > foot.size then
				break
			end
			foot = under
		end
		body.tower = foot.slot
	end
	for _, body in list do
		local foot = all[body.tower]
		foot.tall = max(foot.tall, body.y + body.high - foot.y)
	end
	return all, list
end

-- Half of it along a direction: a brick is thin where it looks.
local function half(body: Body, dx: number, dz: number): number
	local front = dx * body.fx + dz * body.fz
	local side = dx * body.fz - dz * body.fx
	return sqrt((front * body.deep) ^ 2 + (side * body.wide) ^ 2)
end

-- From edge to edge, and the way there.
local function between(a: Body, b: Body): (number, number, number)
	local dx, dz = b.x - a.x, b.z - a.z
	local far = sqrt(dx * dx + dz * dz)
	if far < 0.001 then
		return 0, a.fx, a.fz
	end
	dx, dz = dx / far, dz / far
	return max(0, far - half(a, dx, dz) - half(b, dx, dz)), dx, dz
end

-- ─── The row ─────────────────────────────────────────────────────────────────────────

type Event = { at: number, n: number, slot: string, verb: string, dx: number, dz: number }

function Chain.run(pieces: any, start: string): { Link }
	local all, list = survey(pieces)
	local first = all[start]
	local links: { Link } = {}
	if not first then
		return links
	end
	local done: { [string]: boolean } = {} -- answered, or will
	local queue: { Event } = {}
	local count = 0

	local function call(at: number, body: Body, verb: string, dx: number, dz: number)
		done[body.slot] = true
		count += 1
		table.insert(queue, { at = at, n = count, slot = body.slot, verb = verb, dx = dx, dz = dz })
	end

	-- What a thing does when it hears this, as strong as something so high; nil: nothing, or not again. Second: it was too heavy.
	local function answer(body: Body, signal: string, high: number): (string?, boolean)
		if done[body.slot] then
			return nil, false
		end
		local verb = Verbs.answer(body.id, signal)
		if
			not verb
			and Chain.falls(body.id)
			and (signal == "push" or signal == "body" or signal == "wind")
		then
			verb = "fall"
		end
		if not verb then
			return nil, false
		end
		if verb == "fall" then
			-- A push at any part of a tower is one at its foot.
			local foot = all[body.tower]
			if done[foot.slot] then
				return nil, false
			end
			return verb, not Chain.topples(high, foot.tall)
		elseif signal == "push" or signal == "body" then
			return verb, not Chain.topples(high, body.high)
		end
		return verb, false
	end

	local function wake(at: number, body: Body, verb: string, dx: number, dz: number)
		if verb == "fall" then
			call(at, all[body.tower], verb, dx, dz)
		else
			call(at, body, verb, dx, dz)
		end
	end

	-- The nearest that hear it, in a cone (cone = cosine, -1 = all round) and within `reach` of its edge.
	local function near(
		from: Body,
		signal: string,
		high: number,
		reach: number,
		cone: number,
		dx: number,
		dz: number,
		level: boolean
	): ({ any }, Body?)
		local found: { any } = {}
		local heavy: Body?, heavyAt = nil, math.huge
		for _, body in list do
			if
				not done[body.slot]
				and body ~= from
				and body.tower ~= from.slot
				and not (level and body.on ~= from.on)
			then
				local gap, x, z = between(from, body)
				if gap <= reach and x * dx + z * dz >= cone then
					local verb, no = answer(body, signal, high)
					if no then
						if gap < heavyAt then
							heavy, heavyAt = body, gap
						end
					elseif verb then
						table.insert(found, { body = body, gap = gap, x = x, z = z, verb = verb })
					end
				end
			end
		end
		table.sort(found, function(a, b)
			return if a.gap ~= b.gap then a.gap < b.gap else order(a.body.slot, b.body.slot)
		end)
		if #found > 0 and heavyAt > found[1].gap + 0.01 then
			heavy = nil -- it is stopped before it gets there
		end
		return found, heavy
	end

	local function fall(event: Event, foot: Body)
		local high = foot.tall
		local wait = Chain.FALL * sqrt(high)
		local link: Link = {
			slot = foot.slot,
			at = event.at,
			verb = "fall",
			size = foot.size,
			to = {},
			dx = event.dx,
			dz = event.dz,
			lasts = wait * 1.4,
			edge = half(foot, event.dx, event.dz),
			tall = high,
		}
		table.insert(links, link)
		-- All that stands on it falls with it, as one long brick.
		local riders, index = table.clone(foot.top), 1
		while riders[index] do
			local rider = all[riders[index]]
			if not done[rider.slot] then
				done[rider.slot] = true
				table.insert(links, {
					slot = rider.slot,
					at = event.at,
					verb = "fall",
					size = rider.size,
					to = {},
					dx = event.dx,
					dz = event.dz,
					lasts = link.lasts,
					edge = link.edge,
					tall = high,
					base = foot.slot,
				})
			end
			table.move(rider.top, 1, #rider.top, #riders + 1, riders)
			index += 1
		end
		local reach = min(high, Chain.PUSH)
		local found, heavy = near(foot, "push", high, reach, AHEAD, event.dx, event.dz, true)
		if heavy then
			link.tink, link.far = heavy.slot, (between(foot, heavy))
		end
		local side = max(half(foot, event.dz, -event.dx), 0.5)
		for _, one in found do
			-- The nearest stops it; whoever stands beside that one, within its width, is hit as well.
			if one.gap > found[1].gap + side then
				break
			end
			local share = Chain.share(one.gap, high)
			table.insert(link.to, one.body.slot)
			link.far = min(link.far or math.huge, one.gap)
			wake(event.at + wait * share, one.body, one.verb, one.x, one.z)
		end
		-- Over the edge of a table: it drops down in front of it, as anything that flies.
		if #found == 0 and foot.on then
			local under = all[foot.on]
			local out = (foot.x - under.x) * event.dx + (foot.z - under.z) * event.dz
			local edge = half(under, event.dx, event.dz) - out
			if edge < high then
				for _, body in list do
					if body.on == under.on and body ~= under then
						local x, z = body.x - foot.x, body.z - foot.z
						local along = x * event.dx + z * event.dz
						local aside = abs(x * event.dz - z * event.dx)
						if
							along > edge - 1
							and along - half(body, event.dx, event.dz) < edge + high
							and aside < side + body.wide
						then
							local verb, no = answer(body, "body", high)
							if verb and not no then
								table.insert(link.to, body.slot)
								wake(event.at + wait * 1.6, body, verb, event.dx, event.dz)
								break
							end
						end
					end
				end
			end
		end
	end

	local function act(event: Event, body: Body)
		local verb, step = event.verb, body.size + 1
		local rule = Verbs.VERBS[verb]
		local wait = Chain.WAIT[step] * (rule.delay and rule.delay + 1 or 1)
		local dx, dz = body.fx, body.fz
		if verb == "roll" or verb == "bounce" then
			dx, dz = event.dx, event.dz -- on in the same direction
		end
		local link: Link = {
			slot = body.slot,
			at = event.at,
			verb = verb,
			size = body.size,
			to = {},
			dx = dx,
			dz = dz,
			lasts = max(wait, 0.8),
			edge = 0,
			tall = body.high,
		}
		table.insert(links, link)
		local at, says = event.at + wait, rule.says
		local function tell(one: any, later: number?)
			table.insert(link.to, one.body.slot)
			wake(at + (later or 0), one.body, one.verb, one.x, one.z)
		end
		local found, heavy = {} :: { any }, nil :: Body?
		if says == "push" then
			local round = verb == "spin"
			local reach = if verb == "roll" or verb == "ride" then BODY[step] else min(body.high, Chain.PUSH)
			if round then
				found, heavy = near(body, "push", body.high, reach * 0.6, -1, dx, dz, true)
			else
				found, heavy = near(body, "push", body.high, reach, AHEAD, dx, dz, true)
				if found[2] then
					found = { found[1] } -- it meets one
				end
			end
			for _, one in found do
				tell(one, one.gap / 60)
			end
		elseif says == "body" then
			-- Something flies to where it looks (a bounce: on in the same direction), and it finds whoever hears it there.
			local reach = BODY[step]
			local hits
			hits, heavy = near(body, "body", body.high, reach * 1.25, AHEAD, dx, dz, false)
			local best, score = nil, math.huge
			for _, one in hits do
				if one.body.on ~= body.slot then
					local off = one.gap - reach * 0.6
					local aside = 1 - (one.x * dx + one.z * dz)
					local miss = abs(off) + aside * reach * 3
					if miss < score then
						best, score = one, miss
					end
				end
			end
			if best then
				tell(best, 0.25 + best.gap / 120)
				link.far = best.gap
			end
		elseif says == "sound" then
			found = near(body, "sound", body.high, SOUND[step], -1, dx, dz, false)
			for index, one in found do
				if verb ~= "call" and index > EARS then
					break
				end
				tell(one)
			end
		elseif says == "light" then
			found = near(body, "light", body.high, LIGHT[step], BEAM, dx, dz, false)
			if found[1] then
				tell(found[1])
			end
		elseif says == "wind" then
			found = near(body, "wind", body.high, WIND[step], AHEAD, dx, dz, false)
			for _, one in found do
				tell(one, one.gap / 80)
			end
		elseif says == "water" then
			local reach = if verb == "pour" then POUR[step] else WATER[step]
			found = near(body, "water", body.high, reach, -1, dx, dz, false)
			for _, one in found do
				tell(one)
			end
		end
		link.tink = if #link.to == 0 and heavy then heavy.slot else nil
	end

	-- A finger is always strong enough, and everything answers it with the first thing it can do. It falls towards whatever it can reach.
	local verb = Verbs.of(first.id).verb
	local begin = if verb == "fall" then all[first.tower] else first
	local dx, dz = begin.fx, begin.fz
	if verb == "fall" or verb == "roll" or verb == "bounce" then
		done[begin.slot] = true
		local best, hits = math.huge, {}
		for _, body in list do
			if body ~= begin and body.tower ~= begin.slot and body.on == begin.on then
				local gap, x, z = between(begin, body)
				if gap <= min(begin.tall, Chain.PUSH) then
					local heard, no = answer(body, "push", begin.tall)
					if heard and not no then
						best = min(best, gap)
						table.insert(hits, { gap = gap, x = x, z = z, slot = body.slot })
					end
				end
			end
		end
		-- Towards the nearest one; between two that stand there side by side, so that both are hit.
		table.sort(hits, function(a, b)
			return if a.gap ~= b.gap then a.gap < b.gap else order(a.slot, b.slot)
		end)
		local first = hits[1]
		if first then
			local x, z = first.x, first.z
			local side = max(half(begin, first.z, -first.x), 0.5)
			for index = 2, #hits do
				local one = hits[index]
				if one.gap <= best + side and one.x * first.x + one.z * first.z >= BESIDE then
					x += one.x
					z += one.z
				end
			end
			local long = sqrt(x * x + z * z)
			dx, dz = x / long, z / long
		end
	end
	call(0, begin, verb, dx, dz)

	while #queue > 0 and #links < Chain.MOST do
		local at = 1
		for index = 2, #queue do
			local a, b = queue[index], queue[at]
			if a.at < b.at or a.at == b.at and a.n < b.n then
				at = index
			end
		end
		local event = table.remove(queue, at) :: Event
		local body = all[event.slot]
		if event.verb == "fall" then
			fall(event, body)
		else
			act(event, body)
		end
	end
	return links
end

function Chain.sum(pieces: any, links: { Link }): any
	local kinds, seen, seconds, hill = {}, {}, 0, false
	for _, link in links do
		local id = pieces[link.slot].recipe
		if not seen[id] then
			seen[id] = true
			table.insert(kinds, id)
		end
		hill = hill or link.verb == "fall" and link.size == 3
		seconds = max(seconds, link.at + (if link.verb == "fall" then link.lasts / 1.4 else link.lasts))
	end
	return {
		seconds = seconds,
		links = #links,
		kinds = kinds,
		hill = hill,
		laugh = if hill then min(14, 2 + #kinds) else 0,
	}
end

return Chain
