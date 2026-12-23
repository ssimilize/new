--[[
	Milestones, rules. got = { [stat] = steps reached }, as the save has it.

		Rules.reached(stat, value) -> steps
		Rules.metal(steps of the ladder, index) -> 1 bronze, 2 silver, 3 gold, 4 star
		Rules.family(got, family) -> have, of           Rules.count(got) -> all medals
		Rules.cup(have, of) -> 0 none, 1 bronze, 2 silver, 3 gold, 4 star
		Rules.cups(got) -> "120340010": one digit a family, for the eyes of others
		Rules.code(typed) -> what a code looks like: capitals and digits, or nil
]]

local Medals = require(script.Parent.Medals)

local Rules = {}

function Rules.reached(stat: string, value: number): number
	local ladder = Medals.ByStat[stat]
	local steps = 0
	for index, step in ladder.steps do
		if value >= step then
			steps = index
		end
	end
	return steps
end

-- The last step of a long ladder is a star, the first one is bronze; a ladder of one or two steps ends in gold.
function Rules.metal(of: number, index: number): number
	if of <= 2 then
		return if index == of then 3 else 1
	end
	return 1 + math.floor((index - 1) / (of - 1) * 3 + 1e-6)
end

function Rules.family(got: { [string]: number }, family: any): (number, number)
	local have, of = 0, 0
	for _, ladder in family.ladders do
		have += math.min(got[ladder.stat] or 0, #ladder.steps)
		of += #ladder.steps
	end
	return have, of
end

function Rules.count(got: { [string]: number }): number
	local sum = 0
	for _, family in Medals.List do
		sum += (Rules.family(got, family))
	end
	return sum
end

function Rules.cup(have: number, of: number): number
	if have <= 0 then
		return 0
	elseif have >= of then
		return 4
	end
	return if have / of >= 0.7 then 3 elseif have / of >= 0.35 then 2 else 1
end

function Rules.cups(got: { [string]: number }): string
	local out = {}
	for index, family in Medals.List do
		out[index] = tostring(Rules.cup(Rules.family(got, family)))
	end
	return table.concat(out)
end

function Rules.code(typed: string): string?
	local plain = string.upper((string.gsub(typed, "[^%w]", "")))
	return if #plain >= 3 and #plain <= 20 then plain else nil
end

return Rules
