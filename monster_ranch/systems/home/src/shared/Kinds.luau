--!strict
--[[
	Kinds: what a thing is, read from its name: a house, something to bounce on, something that rings ... The phone picks its act by
	it (client World/Natures), the server which visitors it draws (Guests).

		Kinds.of("toon/cottage") -> "house" | "bounce" | "ring" | "leaf" | "beast" | "wet" | "spin" | "plain"
]]

local Kinds = {}

-- The first line with a word of the name wins.
local WORDS = {
	{
		"house",
		"cottage house hut igloo castle tower mill lighthouse shop school storey tent igl gable camp mine isle_tent",
	},
	{
		"bounce",
		"cushion pillow bed drum jelly puff puffy pudding gummy dough bun trampoline bouncer lily flowers_bed quilt mallow dollop pincushion bounce slime cloud heap mound",
	},
	{
		"ring",
		"bell chime gramophone record piano harp drum_kit band xylophone phone megaphone keys gong amp mic alarm lamp lantern candle torch glow lolly",
	},
	{
		"leaf",
		"tree bush grove flower flowers sunflower bloom seed leaf laurel fir kelp coral cactus plant wheat reef branch petals stalk",
	},
	{
		"beast",
		"sheep cow hen pig lamb duck goose bee snail mole cat dog bear lion fox owl bat frog bird goat llama lizard tortoise dillo beetle worm rabbit deer hedgehog cub crane fish shark whale ray seahorse octo hippo axolotl calf fish yeti hamster pony mouse caterpillar elephant giraffe bunny teddy robot jack bather sailor captain angler clam puffer comb hero dragon hare",
	},
	{ "wet", "pond pool fountain mud bath fountain hydrant tub vent well vase teapot" },
	{
		"spin",
		"wheel swing carousel seesaw rocker mobile ball globe top zoetrope satellite radar star balloon spool yarn reel ring record coin",
	},
}

local kinds: { [string]: string } = {}
for index = #WORDS, 1, -1 do
	for word in string.gmatch(WORDS[index][2], "%S+") do
		kinds[word] = WORDS[index][1]
	end
end

function Kinds.of(id: string): string
	local name = string.match(id, "/(.+)$") or string.match(id, "^%l+_(.+)$") or id
	if kinds[name] then
		return kinds[name]
	end
	for word in string.gmatch(name, "%a+") do
		if kinds[word] then
			return kinds[word]
		end
	end
	return "plain"
end

return Kinds
