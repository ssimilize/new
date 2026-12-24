--!strict
--[[
	The eight feelings of the wheel (design/wild/HERO.md, 3), in the order in which they stand on it. acts = what there is of each, so
	that it is never quite the same; stays = until she moves on, or the same one is chosen again. icon = core/client/UI/Pictures.
]]

export type Feeling = { id: string, icon: string, acts: { string }, stays: boolean? }

local LIST: { Feeling } = {
	{ id = "wave", icon = "hand", acts = { "hello", "call" } },
	{ id = "laugh", icon = "bubble", acts = { "wonlaugh", "giggle" } },
	{
		id = "dance",
		icon = "note",
		acts = { "paws", "starshuffle", "washer", "jelly", "moonhop", "sockslide", "idol", "robot" },
		stays = true,
	},
	{ id = "sit", icon = "leaf", acts = { "rest" }, stays = true },
	{ id = "cheer", icon = "star", acts = { "victory", "fistpump", "jacks", "wonstar" } },
	{ id = "thank", icon = "heart", acts = { "bow", "hug" } },
	{ id = "sorry", icon = "drop", acts = { "sorry" } },
	{ id = "sleep", icon = "moon", acts = { "doze" }, stays = true },
}

local Of: { [string]: Feeling } = {}
for _, row in LIST do
	Of[row.id] = row
end

return { LIST = LIST, Of = Of }
