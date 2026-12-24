-- Postcards: what can be chosen, and how the picture is taken.
return {
	-- act: what the pets do (core/client/Critters); nil = they stand and look. A short act is done again and again.
	-- hero: what the player's hero does with them (packages/Wear: Poses, Acts, Stances).
	POSES = {
		{ id = "look", icon = "heart", hero = "stand" },
		{ id = "wave", icon = "hand", act = "wave", again = 1.6, hero = "wave" },
		{ id = "cheer", icon = "star", act = "cheer", hero = "cheer" },
		{ id = "sit", icon = "paw", act = "sit", hero = "sit" },
		{ id = "proud", icon = "crown", act = "proud", hero = "flex" },
		{ id = "dance", icon = "music", act = "dance", hero = "paws" },
		{ id = "hop", icon = "jump", act = "hop", again = 0.9, hero = "leap" },
		{ id = "sleep", icon = "moon", act = "sleep", hero = "nap" },
	} :: { { id: string, icon: string, act: string?, again: number?, hero: string } },
	STICKERS = {
		"star",
		"heart",
		"rainbow",
		"crown",
		"comet",
		"music",
		"egg",
		"paw",
		"candy",
		"flame",
		"snow",
		"leaf",
		"gem",
		"bubble",
		"rocket",
		"aurora",
	},
	MOST_STICKERS = 8,
	STICKER = 0.2, -- of the height of the picture
	SPOTS = {
		{ 0.2, 0.24 },
		{ 0.76, 0.5 },
		{ 0.36, 0.16 },
		{ 0.17, 0.6 },
		{ 0.64, 0.17 },
		{ 0.62, 0.36 },
		{ 0.5, 0.13 },
		{ 0.3, 0.74 },
	},
	SIZES = { 1, 1.6, 0.6 }, -- a tap on a sticker takes the next one

	MOST_PETS = 6,
	DISTANCES = { 1, 0.62, 1.7 }, -- times the distance that shows everybody
	LOOK_FROM = { 0, 25, -25, 50, -50, 80, -80 }, -- degrees: the first one with nothing in front of the group
	PITCH = { -4, 55 }, -- degrees the camera may look down on them
	TURN = 0.42, -- degrees for each pixel of the finger

	-- After the touch: the stamp falls, then the picture is taken, then the flash.
	STAMP = 0.12,
	SHOT = 0.62,
	FLASH = 0.16,
	AFTER = 0.9,
}
