--!strict
--[[
	Wishes: what a visitor would like, a picture over its head (design/wild/home/TOGETHER.md 6). Not "bring me five" but "make that
	one fit". `g` is the size of the guest itself.

	  id, n     name in the save, number on the page
	  want      which things it means (Match), or pal = true: one of the monsters of the ranch
	  add / is  how large it has to be: so much larger than the guest, or this size. Without both: any
	  guests    only guests of these sizes ask for it; without: all for whom that size exists
	  two       two guests are there      count   so many of them, each that large      sizes   three of them in three sizes, side by side
	  beside    { want, add | is }: that has to stand beside it as well      on = true: it stands on something      holds: on it lies such a thing
	  rule      a condition with a name of its own (Fits.RULES)
	  live      what only the moment knows (Fits.now, live): "turn" all look away, "grow", "look", "up", "land", "seek"
	  leaves    S stuff, T treats, * stars, D a thing, B a slow seed, P a photo, L it liked it twice
	  shows     the picture: an icon or a Kinds word; drawn with the body of the guest beside it

		Wishes.size(row, g) -> 0..3 | nil     Wishes.may(row, g) -> boolean     Wishes.leaves(row, first) -> { [stuff | treat | ...] = n }
]]

local Config = require(script.Parent.Config)

export type Row = { [string]: any }

local BED = "bed cushion pillow quilt hammock"
local LAMP = "lamp lantern candle torch glow spot"
local FOOD =
	"apple bun cake cookie cheese banana popcorn cocoa soda berries pudding honey carrot bread pie candy lolly tomato mallow dollop"

local List: { Row } = {
	{ id = "tub", want = { kind = "wet" }, add = 1, leaves = "T" },
	{ id = "swim", want = { kind = "wet" }, add = 2, guests = { 0, 1 }, leaves = "TL" },
	{ id = "boat", want = { kind = "wet" }, is = 3, guests = { 0 }, leaves = "D" },
	{ id = "foot", want = { kind = "wet" }, add = -1, leaves = "S" },
	{ id = "straw", want = { kind = "wet" }, add = 0, two = true, leaves = "T" },
	{ id = "bed", want = { words = BED }, add = 1, leaves = "LP" },
	{ id = "meadow", want = { words = BED }, add = 2, leaves = "*" },
	{ id = "pillow", want = { words = BED }, add = -1, leaves = "S" },
	{ id = "jump", want = { kind = "bounce" }, add = 1, leaves = "T" },
	{
		id = "roof",
		want = { kind = "bounce" },
		add = 0,
		beside = { want = { kind = "house" }, add = 1 },
		leaves = "*L",
	},
	{ id = "turns", want = { kind = "bounce" }, sizes = true, leaves = "D" },
	{ id = "house", want = { kind = "house" }, add = 1, leaves = "L" },
	{ id = "hide", want = { kind = "house" }, add = 0, live = "turn", leaves = "S" },
	{ id = "wear", want = { kind = "house" }, add = -1, leaves = "P*" },
	{ id = "doll", want = { kind = "house" }, is = 0, guests = { 2 }, leaves = "D" },
	{ id = "parasol", want = { kind = "leaf" }, add = 2, leaves = "S" },
	{ id = "flower", want = { kind = "leaf" }, is = 0, leaves = "T" },
	{ id = "swing", want = { kind = "leaf" }, add = 2, beside = { want = { kind = "spin" } }, leaves = "L" },
	{ id = "seek", want = { kind = "leaf" }, add = 1, count = 5, live = "seek", leaves = "*P" },
	{ id = "bell", want = { kind = "ring" }, add = 1, leaves = "S" },
	{ id = "collar", want = { kind = "ring" }, is = 0, leaves = "T" },
	{ id = "chord", want = { kind = "ring" }, sizes = true, leaves = "*L" },
	{ id = "boom", want = { kind = "ring" }, is = 3, leaves = "D" },
	{ id = "round", want = { kind = "spin" }, add = 1, leaves = "T" },
	{ id = "top", want = { kind = "spin" }, is = 0, guests = { 2 }, leaves = "S" },
	{ id = "cock", want = { kind = "spin" }, add = 1, on = true, leaves = "P" },
	{ id = "twin", pal = true, add = 0, leaves = "L" },
	{ id = "ride", pal = true, add = 1, leaves = "T" },
	{ id = "carry", pal = true, add = -1, leaves = "TL" },
	{ id = "boo", pal = true, is = 2, live = "grow", leaves = "*" },
	{ id = "tickle", pal = true, is = 0, guests = { 2 }, leaves = "S" },
	{ id = "statue", want = { kind = "beast" }, add = 0, leaves = "P" },
	{ id = "pat", want = { kind = "beast" }, add = -1, leaves = "S" },
	{ id = "gallop", want = { kind = "beast" }, add = 1, leaves = "T" },
	{ id = "table", want = { kind = "plain" }, add = 0, holds = { words = FOOD }, leaves = "TL" },
	{ id = "stage", want = { flat = true }, add = 1, live = "look", leaves = "*P" },
	{ id = "lookout", want = { any = true }, rule = "lookout", leaves = "SL" },
	{
		id = "bridge",
		want = { words = "bridge arch plank log train tunnel rail" },
		add = 0,
		beside = { want = { kind = "wet" } },
		leaves = "B",
	},
	{ id = "night", want = { words = LAMP }, is = 0, beside = { want = { words = BED } }, leaves = "B" },
	{ id = "sun", want = { words = LAMP }, is = 3, leaves = "*" },
	{ id = "smell", want = { ids = "work_oven" }, leaves = "T" },
	{ id = "tidy", want = { any = true }, rule = "tidy", leaves = "DL" },
	{ id = "wrong", want = { any = true }, rule = "wrong", leaves = "P" },
	{ id = "view", live = "up", leaves = "*P" },
	{ id = "sea", live = "land", leaves = "DL" },
	{ id = "largest", want = { any = true }, rule = "largest", leaves = "DP" },
}

local GIVES = {
	S = "stuff",
	T = "treat",
	["*"] = "own",
	D = "thing",
	B = "seed",
	P = "photo",
	L = "like",
}

local ById: { [string]: Row } = {}
for index, row in List do
	row.n = index
	ById[row.id] = row
end

local Wishes = { List = List, ById = ById }

function Wishes.size(row: Row, g: number): number?
	local size = row.is or row.add and g + row.add
	return if size and size >= 0 and size <= 3 then size else nil
end

-- Can a guest that large ask for it at all?
function Wishes.may(row: Row, g: number): boolean
	if row.guests and not table.find(row.guests, g) then
		return false
	elseif (row.add or row.is) and not Wishes.size(row, g) then
		return false
	end
	local beside = row.beside
	return not (beside and beside.add) or Wishes.size(beside, g) ~= nil
end

-- What stays when it was met; the first of its kind pays twice. A guest likes it once in any case.
function Wishes.leaves(row: Row, first: boolean): { [string]: number }
	local list = {}
	for letter in string.gmatch(row.leaves, ".") do
		local kind = GIVES[letter]
		local as = if kind == "own" then "stuff" else kind
		list[as] = (list[as] or 0)
			+ Config.GIVES[kind]
				* (if first and kind ~= "like" and kind ~= "photo" then Config.FIRST else 1)
	end
	return list
end

return Wishes
