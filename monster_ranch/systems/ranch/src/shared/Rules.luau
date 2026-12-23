--!strict
--[[
	Ranch, the rules: what grazes how fast, how high Big Mama throws, which wish can come true and which flight
	grants it, and what the neighbours see of a ranch.
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Worlds = require(replicated.Content.Worlds)
local Config = require(script.Parent.Config)

export type Wish = { line: string, kind: string, place: number? }
export type State = {
	open: number, -- highest open place
	best: number, -- metres
	seats: number, -- usable now
	places: number, -- on the ramp
	kg: { [string]: number }, -- everybody who lives here
}

local Rules = {}

-- ─── The pile ────────────────────────────────────────────────────────────────────────

-- Forms of the jumpers, and one for each line that lives here.
function Rules.points(jump: { string }, kg: { [string]: number }): number
	local points = 0
	for _ in kg do
		points += 1
	end
	for _, line in jump do
		if kg[line] then
			points += Laws.form(kg[line])
		end
	end
	return points
end

-- Stars a second. `value` = what a star of the best world is worth, `share` = shine and coats.
function Rules.rate(points: number, value: number, share: number): number
	return Config.GRAZE * math.sqrt(points) * value * (1 + share)
end

-- The pile after so many seconds more, and the seconds since the last landing. Server and phone count alike.
function Rules.graze(pile: number, grazed: number, seconds: number, rate: number): (number, number)
	local counts = math.clamp(seconds, 0, math.max(0, Config.GRAZE_SECONDS - grazed))
	return pile + counts * rate, grazed + counts
end

-- 0 to 8: hours of grazing that lie there. This is all that others learn about it.
function Rules.pileHours(pile: number, rate: number): number
	return if pile < 1 or rate <= 0 then 0 else math.clamp(math.ceil(pile / rate / 3600), 1, 8)
end

-- ─── Big Mama ────────────────────────────────────────────────────────────────────────

-- A whole world above the best height.
function Rules.mamaHeight(best: number): number
	return Laws.metres(math.min(Laws.z(best) + 1, Laws.LAST_PLACE))
end

-- ─── Wishes ──────────────────────────────────────────────────────────────────────────

local function placeOf(line: string): number
	for place, world in Worlds.List do
		if world.id == Lines.ById[line].world then
			return place
		end
	end
	return 1
end
Rules.placeOf = placeOf

-- Height she would reach with the heaviest others beside her, a good beat and ten rings.
local function reach(line: string, state: State): number
	local others = {}
	for other, kg in state.kg do
		if other ~= line then
			table.insert(others, kg)
		end
	end
	table.sort(others, function(a, b)
		return a > b
	end)
	local sum = state.kg[line]
	for index = 1, math.min(state.places - 1, #others) do
		sum += others[index]
	end
	return Laws.height(sum, 0, 1.08, 10)
end

local function lives(state: State): number
	local count = 0
	for _ in state.kg do
		count += 1
	end
	return count
end

local POSSIBLE: { [string]: (string, State) -> boolean } = {
	fly = function(_, state)
		return state.seats >= 1 and lives(state) >= 2
	end,
	home = function(line, state)
		return placeOf(line) <= state.open
	end,
	chain = function(_, state) -- short climbs hold too few rings
		return state.open >= 3
	end,
	fevers = function(_, state)
		return state.open >= 5
	end,
	duet = function(_, state)
		return state.seats >= 2 and lives(state) >= 3
	end,
	storm = function(_, state)
		return state.open >= 3
	end,
	alone = function(line, state)
		return state.seats >= 1 and reach(line, state) >= Config.ALONE * state.best
	end,
}

function Rules.possible(kind: string, line: string, state: State): boolean
	local check = POSSIBLE[kind]
	return state.kg[line] ~= nil and (check == nil or check(line, state))
end

-- A new wish: a pet without one, a kind nobody else wishes for. nil when nothing fits.
function Rules.wish(rng: any, wishes: { Wish }, state: State): Wish?
	local busy, taken = {}, {}
	for _, wish in wishes do
		busy[wish.line], taken[wish.kind] = true, true
	end
	local free = {}
	for _, row in Lines.List do
		if state.kg[row.id] and not busy[row.id] then
			table.insert(free, row.id)
		end
	end
	rng:Shuffle(free)
	for _, line in free do
		local kinds = {}
		for _, row in Config.Wishes do
			if not taken[row.kind] and Rules.possible(row.kind, line, state) then
				table.insert(kinds, row.kind)
			end
		end
		if #kinds > 0 then
			local kind = rng:Pick(kinds)
			return { line = line, kind = kind, place = if kind == "home" then placeOf(line) else nil }
		end
	end
	return nil
end

type Seen = { jumps: boolean, flies: boolean, aboard: boolean, best: number }
local GRANTS: { [string]: (Wish, any, Seen) -> boolean } = {
	fly = function(_, _, seen)
		return seen.flies
	end,
	home = function(wish, result, seen)
		return seen.aboard and result.egg ~= false and result.nest == (wish.place or placeOf(wish.line))
	end,
	beat = function(_, result, seen)
		return seen.jumps and result.full
	end,
	chain = function(_, result, seen)
		return seen.aboard and result.run >= Config.RUN
	end,
	fevers = function(_, result, seen)
		return seen.aboard and result.fevers >= Config.FEVERS
	end,
	glow = function(_, result, seen)
		return seen.aboard and result.glow >= Config.GLOW
	end,
	bullseye = function(_, result, seen)
		return seen.aboard and result.bullseye
	end,
	duet = function(wish, result)
		return table.find(result.duets, wish.line) ~= nil
	end,
	first = function(wish, result)
		return result.jumpers[1] == wish.line
	end,
	storm = function(_, result, seen)
		return seen.aboard and result.coat ~= false
	end,
	alone = function(_, result, seen)
		return seen.jumps and #result.crew == 0 and result.metres >= Config.ALONE * seen.best
	end,
}

-- Did this flight (Flight.Landed) grant it? `best` = the best height with this flight. Pats are counted elsewhere.
function Rules.granted(wish: Wish, result: any, best: number): boolean
	local grant = GRANTS[wish.kind]
	local jumps = table.find(result.jumpers, wish.line) ~= nil
	local flies = table.find(result.crew, wish.line) ~= nil
	return grant ~= nil
		and grant(wish, result, { jumps = jumps, flies = flies, aboard = jumps or flies, best = best })
end

-- ─── For the neighbours ──────────────────────────────────────────────────────────────

-- Two digits: how big she looks, not what she weighs.
function Rules.roughKg(kg: number): number
	return tonumber(string.format("%.1e", kg)) :: number
end

-- One pet as others see her. `job`: 0 at home, 1 to 6 her place on the ramp, 7 to 9 her seat.
function Rules.petView(pet: any, kg: number, job: number): { [string]: any }
	return {
		kg = Rules.roughKg(kg),
		coat = pet.worn,
		rank = pet.rank,
		twins = pet.twins,
		gift = pet.gift,
		name = pet.name,
		job = job,
	}
end

return Rules
