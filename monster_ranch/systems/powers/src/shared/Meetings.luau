--!strict
--[[
	Meetings: two powers in one place (README, A). A cast into the air of another power makes a wonder: `gives` is cast there, one
	body larger than the larger of the two. Pairs without a row are a heart: both hang half as long again.

		Meetings.of(a, b) -> row | nil          row = { id, gives, name }
]]

export type Meeting = { id: string, pair: { string }, gives: string, name: string }

local List: { Meeting } = {
	{ id = "storm", pair = { "bolt", "cloud" }, gives = "bolt", name = "BIG STORM!" },
	{ id = "sun", pair = { "bubble", "comet" }, gives = "comet", name = "SUN BUBBLE!" },
	{ id = "tornado", pair = { "bloom", "updraft" }, gives = "bloom", name = "FLOWER TORNADO!" },
	{ id = "cheese", pair = { "copy", "echo" }, gives = "copy", name = "SAY CHEESE!" },
	{ id = "burp", pair = { "blackhole", "comet" }, gives = "blackhole", name = "COSMIC BURP!" },
	{ id = "boing", pair = { "float", "slam" }, gives = "float", name = "BOING!" },
	{ id = "catch", pair = { "blackhole", "lasso" }, gives = "blackhole", name = "BIG CATCH!" },
	{ id = "bath", pair = { "bubble", "float" }, gives = "bubble", name = "BATH TIME!" },
	{ id = "popcorn", pair = { "bloom", "bolt" }, gives = "bloom", name = "POPCORN!" },
	{ id = "floss", pair = { "cloud", "updraft" }, gives = "cloud", name = "COTTON CANDY!" },
	{ id = "strike", pair = { "lasso", "slam" }, gives = "slam", name = "STRIKE!" },
	{ id = "disco", pair = { "comet", "echo" }, gives = "echo", name = "DISCO!" },
}

local byPair: { [string]: Meeting } = {}
local ById: { [string]: Meeting } = {}

local function key(a: string, b: string): string
	return if a < b then a .. "+" .. b else b .. "+" .. a
end

for _, row in List do
	byPair[key(row.pair[1], row.pair[2])] = row
	ById[row.id] = row
end

return {
	List = List,
	ById = ById,
	LONGER = 1.5, -- a pair without a wonder: both airs hang so much longer
	of = function(a: string, b: string): Meeting?
		return byPair[key(a, b)]
	end,
}
