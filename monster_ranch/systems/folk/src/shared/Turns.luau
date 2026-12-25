--!strict
--[[
	Turns: every week the cups have another rule (design/wild/CALENDAR.md 3), the same for everybody, twelve in a row. What a rule does
	lies in systems/ring (Laws.ByCup); here is how it looks: a picture on the lanterns, on the sash of a champion, and, for the first ring
	won under it, on the belt of whoever has won. A rule that ring has not built yet is passed over and never shown.

		Turns.of(week) -> n | nil            the rule of this week       Turns.now(unix) -> n | nil
		Turns.List[n] -> { icon, says }      the picture on the board, and one line
		Turns.patch(n) -> name of the Kit    Turns.key(n) -> its key in the save
		Turns.brain(n) -> name | nil         who of ring's Brains plays it well: a row of Laws may say so itself
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Laws: any = require(ReplicatedStorage.Systems.Ring.Laws)

export type Turn = { icon: string, says: string }

local Turns = {}

Turns.List = {
	{ icon = "paw", says = "This week small beats big." },
	{ icon = "cross", says = "This week nobody becomes a horse." },
	{ icon = "note", says = "This week powers only work together." },
	{ icon = "lock", says = "This week you cannot change size after the bow." },
	{ icon = "drop", says = "This week everybody is made of jelly." },
	{ icon = "crown", says = "This week one monster does it all alone." },
	{ icon = "question", says = "This week nobody sees the bodies before the clash." },
	{ icon = "turn", says = "This week you play the team of the other one." },
	{ icon = "twin", says = "This week a tie counts for both." },
	{ icon = "star", says = "This week whoever is behind gets a light." },
	{ icon = "copy", says = "This week two rings at once, one for each thumb." },
	{ icon = "friends", says = "This week two friends stand against two." },
} :: { Turn }

local function built(): { number }
	local list = {}
	for n = 1, #Turns.List do
		if Laws.ByCup[n] then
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
	return "folk/patch_" .. n
end

function Turns.key(n: number): string
	return "r" .. n
end

function Turns.brain(n: number?): string?
	local law = n and Laws.ByCup[n]
	return law and law.brain or nil
end

return Turns
