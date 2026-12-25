--!strict
--[[
	Turns: every week the cups have another rule (design/wild/CALENDAR.md 3), the same for everybody, twelve in a row. What a rule does
	lies in systems/ring (Laws.ByCup); here is how it looks: a picture on the lanterns, on the sash of a champion, and, for the first ring
	won under it, on the belt of whoever has won. A rule that ring has not built yet is passed over and never shown.

		Turns.of(week) -> n | nil            the rule of this week       Turns.now(unix) -> n | nil
		Turns.List[n] -> { icon, says, shows }      the picture on the toast, one line, and the same without words: what stands in a row on the board.
		                                     "1" .. "4" = a body, from the kitten to the hill, with "-" behind it: in the shade; else an icon.
		                                     An arrow between two bodies says who beats whom, so it has to be true (Laws: wins)
		Turns.cup(n) -> which law of ring | nil     New rows only at the end: a belt keeps the place (core/tests/SaveOrder)
		Turns.patch(n) -> name of the Kit    Turns.key(n) -> its key in the save
		Turns.brain(n) -> name | nil         who of ring's Brains plays it well: a row of Laws may say so itself
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Laws: any = require(ReplicatedStorage.Systems.Ring.Laws)

export type Turn = { icon: string, says: string, shows: { string }, cup: number?, gone: boolean? }

local Turns = {}

Turns.List = {
	{
		icon = "paw",
		says = "This week small beats big, and big sits on the kitten.",
		shows = { "1", "arrowRight", "2", "arrowRight", "3", "arrowRight", "4", "arrowRight", "1" },
	},
	{
		icon = "cross",
		says = "This week nobody becomes a horse. The house catches the kitten.",
		shows = { "2-", "cross", "3", "arrowRight", "1" },
	},
	{ icon = "note", says = "This week powers only work together.", shows = { "bolt", "plus", "bolt" } },
	{
		icon = "lock",
		says = "This week whoever is hit stays what it is.",
		shows = { "bolt", "arrowRight", "2", "lock" },
	},
	{
		icon = "drop",
		says = "This week everybody is made of jelly.",
		shows = { "1", "3", "arrowRight", "drop", "drop" },
	},
	{
		icon = "crown",
		says = "This week one monster does it all, and its power comes back.",
		shows = { "3", "2-", "2-", "bolt", "turn" },
	},
	{
		icon = "question",
		says = "This week nobody sees the bodies before the clash.",
		shows = { "question", "bolt", "question" },
	},
	{ icon = "turn", says = "This week you play the team of the other one.", shows = { "1", "turn", "4" } },
	{
		icon = "twin",
		says = "This week a tie counts for both.",
		shows = { "3", "3", "arrowRight", "star", "star" },
	},
	{ icon = "star", says = "This week whoever is behind gets a light.", shows = { "1-", "plus", "star" } },
	-- Two that were planned and never played: ring built 13 and 14 instead. Their places stay taken.
	{ icon = "copy", says = "", shows = {}, gone = true },
	{ icon = "friends", says = "", shows = {}, gone = true },
	{
		icon = "flame",
		cup = 11,
		says = "This week being big uses up your lights.",
		shows = { "star", "star", "star", "arrowRight", "3" },
	},
	{
		icon = "bubble",
		cup = 12,
		says = "This week what you were last fights beside you.",
		shows = { "2-", "plus", "3" },
	},
} :: { Turn }

-- The place in this list is what a save keeps (r1 ..), the number of ring's law is `cup` where the two are not the same.
function Turns.cup(n: number?): number?
	local turn = n and Turns.List[n]
	return if turn and not turn.gone then turn.cup or n else nil
end

local function built(): { number }
	local list = {}
	for n = 1, #Turns.List do
		local cup = Turns.cup(n)
		if cup and Laws.ByCup[cup] then
			table.insert(list, n)
		end
	end
	return list
end

function Turns.of(week: number): number?
	-- When a round is through the list moves on by one, else each champion would only ever meet the same rules (both turn in threes).
	local list = built()
	local moved = if #list > 2 then week // #list else 0
	return if #list > 0 then list[(week + moved) % #list + 1] else nil
end

function Turns.now(unix: number): number?
	return Turns.of(Calendar.week(unix))
end

function Turns.patch(n: number): string
	return "folk/patch_" .. (Turns.cup(n) or n) -- drawn for the law
end

function Turns.key(n: number): string
	return "r" .. n
end

function Turns.brain(n: number?): string?
	local cup = Turns.cup(n)
	local law = cup and Laws.ByCup[cup]
	return law and law.brain or nil
end

return Turns
