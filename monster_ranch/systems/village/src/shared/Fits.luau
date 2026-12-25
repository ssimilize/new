--!strict
--[[
	Fits: does what stands here fit the wish of this guest, and if not, which thing is one size off? Pure; the phone draws the wish by
	it, the server pays by it.

	  live = { pals = { { id, size, was? } }, guests = n, turned = boolean, looks = n, up = boolean, land = id, wants = id,
	           seek = seconds, works = { [work id] = true },           what no layout knows; everything may be missing
	           lights = all her lights, hand = those that are hers alone, may = fn(slot, size) -> boolean }      so that nobody asks for
	                                                                   more than she can make; without them: whatever there is

		Fits.now(wish id, g, pieces, live?) ->
			{ met = true, slot? }                it fits
			{ slot, size }                       this thing (or pal = id) has to become that large; then look again
			{ wait = "turn" | "grow" | ... }     only the moment is missing
			nil                                  not with what stands here: it has shown something new
		Fits.pick(user, visit, index, g, pieces, live, past) -> wish id | nil      which wish the `index`th guest of this visit brings.
			Two of three can be met with what one has, the third shows something new. past = { id }, the newest last
		Fits.fair(wish id, g, live) -> boolean     could she make it out of nothing, with all her lights?
]]

local BigRules = require(game:GetService("ReplicatedStorage").Content.Big)
local systems = game:GetService("ReplicatedStorage").Systems
local Stack = require(systems.Home.Stack)
local Things = require(systems.Home.Things)
local Config = require(script.Parent.Config)
local Match = require(script.Parent.Match)
local Wishes = require(script.Parent.Wishes)

type Pieces = { [string]: any }
export type Live = { [string]: any }
export type Answer = { met: boolean?, slot: string?, pal: string?, size: number?, wait: string? }

local Fits = {}
local MET: Answer = { met = true }

-- What her lights allow in the question that is answered just now (nothing in here ever waits): set by `with`.
local allows: ((string, number) -> boolean)? = nil

local function with<T>(live: Live, fn: () -> T): T
	allows = live.may
	local ok, answer = pcall(fn)
	allows = nil
	if not ok then
		error(answer, 0)
	end
	return answer
end

-- May it become that large? A workplace never does, and what lies in a room only as large as the room.
local function able(pieces: Pieces, slot: string, size: number): boolean
	if allows and not allows(slot, size) then
		return false
	end
	local piece = pieces[slot]
	local thing = Things.get(piece.recipe)
	if not thing or thing.kind == "work" or size > thing.cap then
		return false
	elseif piece.on then
		return (Stack.may(pieces, slot, piece.recipe, size, piece))
	end
	return true
end

local function off(a: number, b: number): number
	return math.abs(a - b)
end

-- Of these the one that is nearest to the size: { met } or { slot, size }.
local function nearest(pieces: Pieces, list: { Match.Spot }, size: number): Answer?
	local best: Match.Spot?, far = nil, math.huge
	for _, spot in list do
		if spot.size == size then
			return { met = true, slot = spot.slot }
		elseif off(spot.size, size) < far and able(pieces, spot.slot, size) then
			best, far = spot, off(spot.size, size)
		end
	end
	return if best then { slot = best.slot, size = size } else nil
end

-- Things that stand side by side, each within reach of the next one. The largest crowd first.
local function crowds(list: { Match.Spot }): { { Match.Spot } }
	local all, seen = {}, {}
	for _, spot in list do
		if not seen[spot.slot] then
			seen[spot.slot] = true
			local crowd, at = { spot }, 1
			while at <= #crowd do
				for _, other in list do
					if not seen[other.slot] and Match.gap(crowd[at], other) <= Config.BESIDE then
						seen[other.slot] = true
						table.insert(crowd, other)
					end
				end
				at += 1
			end
			table.insert(all, crowd)
		end
	end
	table.sort(all, function(a, b)
		return if #a ~= #b then #a > #b else Match.before(a[1].slot, b[1].slot)
	end)
	return all
end

-- A crowd that shows so many different sizes; else the first of a pair that could take one that is missing.
local function sizes(pieces: Pieces, all: { { Match.Spot } }, many: number): Answer?
	local first: Answer?
	for _, crowd in all do
		local has, spare = {}, {}
		local count = 0
		for _, spot in crowd do
			if has[spot.size] then
				table.insert(spare, spot)
			else
				has[spot.size] = true
				count += 1
			end
		end
		if count >= many then
			return { met = true, slot = crowd[1].slot }
		elseif not first and #crowd >= many then
			for size = 0, 3 do
				for _, spot in spare do
					if not first and not has[size] and able(pieces, spot.slot, size) then
						first = { slot = spot.slot, size = size }
					end
				end
			end
		end
	end
	return first
end

local function same(yard: Match.Yard): { [string]: { Match.Spot } }
	local list = {}
	for _, spot in Match.list(yard, { any = true }) do
		list[spot.recipe] = list[spot.recipe] or {}
		table.insert(list[spot.recipe], spot)
	end
	return list
end

local function names(list: { [string]: any }): { string }
	local all = {}
	for name in list do
		table.insert(all, name)
	end
	table.sort(all)
	return all
end

-- ─── Conditions with a name of their own ─────────────────────────────────────────────

Fits.RULES = {} :: { [string]: (Pieces, Match.Yard, number) -> Answer? }

-- Four equal things, one in each size, side by side.
function Fits.RULES.tidy(pieces, yard)
	local first
	local groups = same(yard)
	for _, recipe in names(groups) do
		if #groups[recipe] >= 4 then
			local one = sizes(pieces, crowds(groups[recipe]), 4)
			if one and one.met then
				return one
			end
			first = first or one
		end
	end
	return first
end

-- The same thing twice: a kitten and a hill.
function Fits.RULES.wrong(pieces, yard)
	local first
	local groups = same(yard)
	for _, recipe in names(groups) do
		local list = groups[recipe]
		if #list >= 2 then
			table.sort(list, function(a, b)
				return if a.size ~= b.size then a.size < b.size else Match.before(a.slot, b.slot)
			end)
			local low, high = list[1], list[#list]
			if low.size == 0 and high.size == 3 then
				return { met = true, slot = high.slot }
			elseif not first then
				if low.size > 0 and able(pieces, low.slot, 0) then
					first = { slot = low.slot, size = 0 }
				elseif low.size == 0 and able(pieces, high.slot, 3) then
					first = { slot = high.slot, size = 3 }
				end
			end
		end
	end
	return first
end

-- One thing as a hill, and nothing else larger than a horse.
function Fits.RULES.largest(pieces, yard)
	local list = Match.list(yard, { any = true })
	if #list < 2 then
		return nil
	end
	table.sort(list, function(a, b)
		return if a.size ~= b.size then a.size > b.size else Match.before(a.slot, b.slot)
	end)
	if list[2].size >= 2 then
		return if able(pieces, list[2].slot, 1) then { slot = list[2].slot, size = 1 } else nil
	elseif list[1].size == 3 then
		return { met = true, slot = list[1].slot }
	end
	return if able(pieces, list[1].slot, 3) then { slot = list[1].slot, size = 3 } else nil
end

-- The highest top of the ranch is free, and a tower leads up to it whose steps are no larger than the guest.
function Fits.RULES.lookout(pieces, yard, g)
	local top, high = nil, -1
	for _, spot in Match.list(yard, { any = true }) do
		local up = spot.y + (Stack.top(spot.recipe)) * Things.scale(Things.get(spot.recipe) :: any, spot.size)
		if up > high + 0.01 then
			top, high = spot.slot, up
		end
	end
	if not top or not pieces[top].on then
		return nil
	end
	local at = top
	while pieces[at] and pieces[at].on do
		at = pieces[at].on
		if pieces[at].size > g then
			return if able(pieces, at, g) then { slot = at, size = g } else nil
		end
	end
	return { met = true, slot = top }
end

-- ─── One wish ────────────────────────────────────────────────────────────────────────

-- The moment: true when it is there.
local LIVE: { [string]: (Live) -> boolean } = {
	turn = function(live)
		return live.turned == true
	end,
	seek = function(live)
		return (live.seek or 0) >= 40
	end,
	look = function(live)
		return (live.looks or 0) >= 2
	end,
	up = function(live)
		return live.up == true
	end,
	land = function(live)
		return live.wants ~= nil and live.land == live.wants
	end,
}

local function pals(row: Wishes.Row, g: number, live: Live): Answer?
	local size, best, far = Wishes.size(row, g) :: number, nil, math.huge
	if live.hand and BigRules.cost(size) > live.hand then
		return nil
	end
	for _, pal in live.pals or {} do
		if row.live == "grow" then
			-- It has to be a kitten first, and then suddenly a house.
			if pal.size == size and pal.was == 0 then
				return { met = true, pal = pal.id }
			elseif pal.size == 0 then
				return { pal = pal.id, size = size }
			elseif not best then
				best = { pal = pal.id, size = 0 }
			end
		elseif pal.size == size then
			return { met = true, pal = pal.id }
		elseif off(pal.size, size) < far then
			best, far = { pal = pal.id, size = size }, off(pal.size, size)
		end
	end
	return best
end

local function layout(row: Wishes.Row, g: number, pieces: Pieces, yard: Match.Yard, live: Live): Answer?
	if not row.want then
		return MET
	elseif row.rule then
		return Fits.RULES[row.rule](pieces, yard, g)
	end
	local list = Match.list(yard, row.want)
	if row.on or row.holds then
		local some = {}
		for _, spot in list do
			local good = not row.on or pieces[spot.slot].on ~= nil
			if row.holds then
				good = false
				for _, other in Stack.on(pieces, spot.slot, "top") do
					good = good or Match.is(pieces[other].recipe, row.holds)
				end
			end
			if good then
				table.insert(some, spot)
			end
		end
		list = some
	end
	if #list == 0 then
		return nil
	elseif row.sizes then
		return sizes(pieces, crowds(list), 3)
	end
	local size = Wishes.size(row, g)
	if not size then
		-- Any size: a workplace is there when it works.
		return if (live.works or {})[list[1].recipe]
			then { met = true, slot = list[1].slot }
			else { wait = "work" }
	elseif row.count then
		local first, many = nil, 0
		for _, spot in list do
			if spot.size == size then
				many += 1
			elseif not first and able(pieces, spot.slot, size) then
				first = { slot = spot.slot, size = size }
			end
		end
		return if #list < row.count then nil elseif many >= row.count then MET else first
	elseif row.beside then
		-- The pair that is nearest to it: first the thing itself, then the one beside it.
		local want = row.beside
		local other = if want.add then Wishes.size(want, g) else nil
		local near = Match.list(yard, want.want)
		local best, far = nil, math.huge
		for _, spot in list do
			for _, two in near do
				if two.slot ~= spot.slot and Match.gap(spot, two) <= Config.BESIDE then
					local rest = off(spot.size, size) + (if other then off(two.size, other) else 0)
					if rest == 0 then
						return { met = true, slot = spot.slot }
					elseif rest < far then
						local now = if spot.size ~= size
							then { slot = spot.slot, size = size }
							else { slot = two.slot, size = other :: number }
						if able(pieces, now.slot, now.size) then
							best, far = now, rest
						end
					end
				end
			end
		end
		return best
	end
	return nearest(pieces, list, size)
end

local function look(row: Wishes.Row, g: number, pieces: Pieces, yard: Match.Yard, live: Live): Answer?
	if not Wishes.may(row, g) then
		return nil
	end
	local answer = if row.pal then pals(row, g, live) else layout(row, g, pieces, yard, live)
	if answer and answer.met then
		if row.two and (live.guests or 1) < 2 then
			return { wait = "two" }
		elseif row.live and LIVE[row.live] and not LIVE[row.live](live) then
			return { wait = row.live, slot = answer.slot }
		end
	end
	return answer
end

function Fits.now(id: string, g: number, pieces: Pieces, live: Live?): Answer?
	local row = Wishes.ById[id]
	local now = live or {}
	return if row
		then with(now, function()
			return look(row, g, pieces, Match.yard(pieces), now)
		end)
		else nil
end

-- The largest size that is in it: what the picture shows must be within her reach, also when nothing of it stands here yet.
local LARGE = { tidy = 3, wrong = 3, largest = 3 }

function Fits.fair(id: string, g: number, live: Live): boolean
	local row = Wishes.ById[id]
	if not row then
		return false -- from before an update that took it out of the game
	end
	local most = if row.rule then LARGE[row.rule] or g elseif row.sizes then 2 else Wishes.size(row, g) or 0
	if row.beside and row.beside.add then
		most = math.max(most, Wishes.size(row.beside, g) or 0)
	end
	local lights = if row.pal then live.hand else live.lights
	return lights == nil or BigRules.cost(most) <= lights
end

-- ─── Which one ───────────────────────────────────────────────────────────────────────

function Fits.pick(
	user: number,
	visit: number,
	index: number,
	g: number,
	pieces: Pieces,
	live: Live?,
	past: { string }
): string?
	local yard, now = Match.yard(pieces), live or {}
	local can, new = {}, {}
	for _, row in Wishes.List do
		local old = false
		for back = math.max(1, #past - Config.PAST + 1), #past do
			old = old or past[back] == row.id
		end
		if not old and Wishes.may(row, g) then
			local answer = with(now, function()
				return look(row, g, pieces, yard, now)
			end)
			if not answer then
				if Fits.fair(row.id, g, now) then
					table.insert(new, row.id)
				end
			elseif not answer.met then -- what fits already is no wish
				table.insert(can, row.id)
			end
		end
	end
	local list = if (index % 3 == 0 or #can == 0) and #new > 0 then new else can
	if #list == 0 then
		return nil
	end
	local state = (user * 31 + visit * 7919 + index * 104729 + 17) % 2147483647
	for _ = 1, 3 do
		state = (state * 16807 + 11) % 2147483647
	end
	return list[state // 127 % #list + 1]
end

return Fits
