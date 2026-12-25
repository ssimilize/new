--[[
	Twelve: the kinds of things in each land that have a golden rim and do something in all four sizes (design/wild/NUMBERS.md 14).
	Everything else is scenery. What a touch does: Golden; what a chain of them does: systems/chain (Verbs).

		Twelve[land] = { recipe }        Twelve.has(recipe) -> boolean
]]

local Twelve: { [string]: any } = {
	toon = {
		"toon/sunflower",
		"toon/bale",
		"toon/lantern",
		"toon/cottage",
		"toon/balloon",
		"toon/lolly",
		"toon/decor_berries",
		"toon/snail",
		"toon/decor_bouncer",
		"toon/decor_gong",
		"toon/decor_cannon",
		"toon/decor_fountain",
	},
	plush = {
		"plush/spool",
		"plush/sock",
		"plush/pincushion",
		"plush/lamp",
		"plush/needle",
		"plush/isle_hat",
		"plush/yarn",
		"plush/cloud",
		"plush/toy_ball",
		"plush/decor_pillow",
		"plush/decor_tunnel",
		"plush/decor_music",
	},
	jelly = {
		"jelly/lolly",
		"jelly/cane",
		"jelly/cherry",
		"jelly/gum",
		"jelly/gummy",
		"jelly/bubble",
		"jelly/tub",
		"jelly/spoon",
		"jelly/nest",
		"jelly/toy_ball",
		"jelly/decor_xylo",
		"jelly/decor_gumball",
	},
}

local all: { [string]: boolean } = {}
for _, list in Twelve do
	for _, recipe in list do
		all[recipe] = true
	end
end

function Twelve.has(recipe: string): boolean
	return all[recipe] == true
end

return Twelve
