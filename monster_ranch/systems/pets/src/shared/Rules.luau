--!strict
--[[
	Pets, the rules: family, shine, pouring, gifts and who may stand in the team. Pure: the server decides with
	them and the client shows the same numbers before the answer is there.
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Config = require(script.Parent.Config)

export type Pet = {
	eaten: number,
	rank: number,
	twins: number,
	coats: { string },
	worn: string | false,
	name: string | false,
	hearts: number,
	gift: number,
	shown: number,
}
export type Team = { jump: { string }, fly: { string } }

local Rules = {}

-- How many steps of a rising list a number has reached.
local function steps(list: { number }, value: number): number
	local count = 0
	for _, need in list do
		if value >= need then
			count += 1
		end
	end
	return count
end

function Rules.newborn(): Pet
	return {
		eaten = 0,
		rank = 0,
		twins = 0,
		coats = {},
		worn = false,
		name = false,
		hearts = 0,
		gift = 0,
		shown = 1,
	}
end

function Rules.kg(pet: Pet?): number
	return if pet then Laws.kg(pet.eaten, pet.rank) else 0
end

-- 0 to 5.
function Rules.family(twins: number): number
	return steps(Config.FAMILY, twins)
end

-- Twins at which the next family rank comes; nil at the last one.
function Rules.nextFamily(twins: number): number?
	return Config.FAMILY[Rules.family(twins) + 1]
end

-- What a pet adds to all stars while she is on board: 0.02 is 2% more.
function Rules.shine(line: string, twins: number): number
	local row = Lines.ById[line]
	return if row then Lines.Rarities[row.rarity].share / 100 * (1 + Rules.family(twins)) else 0
end

function Rules.teamShine(pets: { [string]: Pet }, lines: { string }): number
	local sum = 0
	for _, line in lines do
		local pet = pets[line]
		sum += if pet then Rules.shine(line, pet.twins) else 0
	end
	return sum
end

-- Stars that have left a jar after `held` seconds of pouring; `jar` = what was in it at the touch.
function Rules.pour(jar: number, held: number): number
	if jar < 1 or held <= 0 then
		return 0
	end
	return math.clamp(math.floor(jar * math.min(1, held / Config.POUR)), 1, jar)
end

-- The best present her hearts have opened, 0 to 4.
function Rules.gift(hearts: number): number
	return steps(Config.GIFTS, hearts)
end

-- nil when the team may stand like this, or the sentence that says why not.
function Rules.checkTeam(team: Team, pets: { [string]: Pet }, places: number, seats: number): string?
	local seen = {}
	for _, group in { team.jump, team.fly } do
		for _, line in group do
			if not pets[line] then
				return "That pet does not live here yet."
			elseif seen[line] then
				return "A pet can only be in the team once."
			end
			seen[line] = true
		end
	end
	if #team.jump > places then
		return "There is no place for one more on the plank yet."
	elseif #team.fly > seats then
		return "There is no seat for one more yet."
	end
	return nil
end

-- Whom the Feed button means: the first pet as long as she is alone, else the lightest jumper. Every meal then
-- goes where it lifts the plank most.
function Rules.suggest(pets: { [string]: Pet }, team: Team): string?
	local best, lightest = nil, math.huge
	for _, group in { team.jump, team.fly } do
		for _, line in group do
			local pet = pets[line]
			local kg = Rules.kg(pet)
			if pet and kg < lightest then
				best, lightest = line, kg
			end
		end
		if best then
			return best
		end
	end
	for _, row in Lines.List do
		if pets[row.id] then
			return row.id
		end
	end
	return nil
end

return Rules
