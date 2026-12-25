-- Written by `lune run systems/decor/tools/names`, never by hand: the names of the recipes in Works/<world>.luau.
-- true = a landmark. The file of a world is read when somebody makes one of its things, not before.
local Shelf = require(game:GetService("ReplicatedStorage").Packages.Shelf)
local Works = script.Parent.Parent.Works

local NAMES: { [string]: { [string]: boolean } } = {
	clay = {
		["clay/food_corn"] = false,
		["clay/food_dumpling"] = false,
		["clay/food_mudpie"] = false,
		["clay/hat_dino"] = false,
		["clay/hat_pot"] = false,
		["clay/hat_volcano"] = false,
		["clay/toy_ball"] = false,
	},
	film = {
		["film/food_hotdog"] = false,
		["film/food_pie"] = false,
		["film/food_soda"] = false,
		["film/hat_director"] = false,
		["film/hat_light"] = false,
		["film/hat_top"] = false,
		["film/toy_ball"] = false,
		["film/toy_spot"] = false,
	},
	fluff = {
		["fluff/food_cone"] = false,
		["fluff/food_mallow"] = false,
		["fluff/food_milk"] = false,
		["fluff/hat_bobble"] = false,
		["fluff/hat_cloud"] = false,
		["fluff/hat_earmuffs"] = false,
		["fluff/toy_ball"] = false,
	},
	foil = {
		["foil/food_candy"] = false,
		["foil/food_cotton"] = false,
		["foil/food_popcorn"] = false,
		["foil/hat_ferris"] = false,
		["foil/hat_popcorn"] = false,
		["foil/hat_wizard"] = false,
		["foil/toy_ball"] = false,
	},
	jelly = {
		["jelly/food_cube"] = false,
		["jelly/food_tea"] = false,
		["jelly/food_worm"] = false,
		["jelly/hat_duck"] = false,
		["jelly/hat_pudding"] = false,
		["jelly/hat_shark"] = false,
		["jelly/toy_ball"] = false,
	},
	lantern = {
		["lantern/hat_cake"] = false,
		["lantern/hat_dragon"] = true,
		["lantern/hat_jar"] = false,
		["lantern/hat_lamp"] = false,
		["lantern/hat_moon"] = false,
		["lantern/hat_moth"] = true,
		["lantern/hat_owl"] = true,
		["lantern/hat_star"] = false,
		["lantern/hat_tower"] = true,
		["lantern/toy_ball"] = false,
	},
	moon = {
		["moon/food_cheese"] = false,
		["moon/food_noodles"] = false,
		["moon/food_star"] = false,
		["moon/hat_antenna"] = false,
		["moon/hat_helmet"] = false,
		["moon/hat_ufo"] = false,
		["moon/toy_ball"] = false,
	},
	painted = {
		["painted/food_melon"] = false,
		["painted/food_pop"] = false,
		["painted/food_rainbow"] = false,
		["painted/hat_beret"] = false,
		["painted/hat_nest"] = false,
		["painted/hat_sun"] = false,
		["painted/toy_ball"] = false,
	},
	plush = {
		["plush/food_berry"] = false,
		["plush/food_button"] = false,
		["plush/food_spaghetti"] = false,
		["plush/hat_bunny"] = false,
		["plush/hat_nightcap"] = false,
		["plush/hat_teapot"] = false,
		["plush/toy_ball"] = false,
		["plush/toy_feather"] = false,
	},
	spring = {
		["spring/hat_beehive"] = true,
		["spring/hat_butterfly"] = false,
		["spring/hat_can"] = true,
		["spring/hat_egg"] = false,
		["spring/hat_frog"] = true,
		["spring/hat_ladybird"] = true,
		["spring/hat_sprout"] = false,
		["spring/hat_tulip"] = true,
		["spring/hat_worm"] = false,
		["spring/toy_ball"] = false,
	},
	toon = {
		["toon/food_apple"] = false,
		["toon/food_carrot"] = false,
		["toon/food_honey"] = false,
		["toon/hat_chef"] = false,
		["toon/hat_crown"] = false,
		["toon/hat_mushroom"] = false,
		["toon/hat_party"] = false,
		["toon/hat_propeller"] = false,
		["toon/toy_ball"] = false,
		["toon/toy_disc"] = false,
	},
}

local Kit = {}
for world, names in NAMES do
	for name, landmark in names do
		Kit[name] = {
			landmark = landmark,
			make = function(make)
				local recipe = (Shelf.load(Works, world) or error(name .. ": its recipe did not come", 0))[name]
				return if type(recipe) == "table" then recipe.make(make) else recipe(make)
			end,
		}
	end
end
return Kit
