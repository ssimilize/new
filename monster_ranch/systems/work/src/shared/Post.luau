--[[
	Post, rules: what goes out of the post, as far as both sides count it. The numbers: Config.POST.

		Rules.invitable(line, lines = Lines.ById, open(land) -> boolean) -> boolean     may one be asked to come?
		Rules.faces(met = { line }, lines, open, n, turn) -> { line }    up to n of those she has met, each once; another turn, others
		Rules.treat(have = { [food] = n }) -> food | nil                  the one she has most of
		Rules.back(foods = { food }, given, turn) -> food                 what comes back: another than what went, if there is one
]]
local Rules = {}

local RARE = 3 -- what is rarer than this is met out there and is not sent for

function Rules.invitable(line: any, lines: { [string]: any }, open: (string) -> boolean): boolean
	local row = type(line) == "string" and lines[line]
	return row ~= nil and row ~= false and row.rarity <= RARE and open(row.world)
end

function Rules.faces(
	met: { string },
	lines: { [string]: any },
	open: (string) -> boolean,
	n: number,
	turn: number
): { string }
	local all, seen = {}, {}
	for _, line in met do
		if not seen[line] and Rules.invitable(line, lines, open) then
			seen[line] = true
			table.insert(all, line)
		end
	end
	table.sort(all)
	local faces = {}
	for i = 1, math.min(n, #all) do
		faces[i] = all[(turn * n + i - 1) % #all + 1]
	end
	return faces
end

function Rules.treat(have: { [string]: number }): string?
	local best, most = nil, 0
	for food, n in have do
		if n > most or n == most and n > 0 and food < best then
			best, most = food, n
		end
	end
	return best
end

function Rules.back(foods: { string }, given: string, turn: number): string
	local others = {}
	for _, food in foods do
		if food ~= given then
			table.insert(others, food)
		end
	end
	return if #others > 0 then others[turn % #others + 1] else given
end

return Rules
