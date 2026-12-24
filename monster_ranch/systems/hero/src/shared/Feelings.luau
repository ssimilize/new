--!strict
--[[
	The eight feelings of the wheel, which are the eight signs of the game (design/wild/HERO.md 3, NUMBERS.md 21.18), in the order in
	which they stand on it. acts = what there is of each, so that it is never quite the same; stays = until she moves on, or the same
	one is chosen again. icon = core/client/UI/Pictures.

	help: the paw held up. In a fight of mine everybody may walk in from then on (Ring:Help), anywhere else it is just a sign.
	hide: she covers her ears. When others are near the wheel asks whom she does not want to see (Hud:Hide), and nobody is told.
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
	{ id = "sit", icon = "leaf", acts = { "rest", "doze" }, stays = true },
	{ id = "cheer", icon = "star", acts = { "victory", "fistpump", "jacks", "wonstar" } },
	{ id = "help", icon = "paw", acts = { "help" } }, -- the sixth: key 6
	{ id = "thank", icon = "heart", acts = { "bow", "hug" } },
	{ id = "hide", icon = "mute", acts = { "hide" } },
}

local Of: { [string]: Feeling } = {}
for _, row in LIST do
	Of[row.id] = row
end

return { LIST = LIST, Of = Of }
