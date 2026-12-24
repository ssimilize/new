--[[
	Wishes: what the third sleeper wants (README). Pure rows; the wish belongs to the family: Wishes.of(line).

	  find    "take"  something lies in the side room of each floor and comes along once a body of the right size is there
	          "wake"  somebody sits there and follows from then on
	          "wear"  it is put on, given or hung there: the thing stays and changes
	  last    how the last floor ends: "pair" two things the same size, "tickle" kitten under a hill, "tall" be as big as you can,
	          "chord" three sizes one after the other, "home" just be there
	  gift    what one takes home from it (Bag, kind dream)
	The wish is never needed to get out.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lines = require(ReplicatedStorage.Content.Lines)

local List: { any } = {
	{ id = "sock", name = "Find my sock", find = "take", last = "pair", gift = "hugging_socks" },
	{
		id = "laugh",
		name = "Make the king laugh",
		find = "wake",
		last = "tickle",
		gift = "crown_that_giggles",
	},
	{ id = "moon", name = "Carry me to the moon", find = "take", last = "tall", gift = "paper_moon" },
	{ id = "choir", name = "Sing me my lullaby", find = "take", last = "chord", gift = "humming_stone" },
	{ id = "party", name = "Nobody came to my party", find = "wake", last = "home", gift = "late_candle" },
	{ id = "button", name = "The sky has lost a button", find = "take", last = "tall", gift = "sky_button" },
	{ id = "tea", name = "Tea with a giant", find = "take", last = "pair", gift = "never_empty_cup" },
	{ id = "hide", name = "Come and find me", find = "wake", last = "home", gift = "shy_lamp" },
	{
		id = "night",
		name = "Say good night to everybody",
		find = "wear",
		last = "chord",
		gift = "warm_blanket",
	},
	{
		id = "tall",
		name = "I want to be tall, just once",
		find = "wake",
		last = "tall",
		gift = "tiptoe_stool",
	},
	{
		id = "letter",
		name = "A letter for somebody small",
		find = "wear",
		last = "tickle",
		gift = "letter_box",
	},
	{
		id = "paw",
		name = "I cannot find the way out",
		find = "wake",
		last = "home",
		gift = "door_to_nowhere",
	},
}

local ById: { [string]: any } = {}
for _, row in List do
	ById[row.id] = row
end

local Wishes = { List = List, ById = ById }

-- Three families for each wish, spread so that the three of one power, and the four of one land, all want something else.
local index: { [string]: string } = {}
do
	local powers, order = {}, {}
	for _, line in Lines.List do
		if not powers[line.trick] then
			powers[line.trick] = { at = #order, n = 0 }
			table.insert(order, line.trick)
		end
		local power = powers[line.trick]
		index[line.id] = List[(power.at + power.n * 5) % #List + 1].id
		power.n += 1
	end
end

function Wishes.of(line: string): any
	return ById[index[line] or List[1].id]
end

return Wishes
