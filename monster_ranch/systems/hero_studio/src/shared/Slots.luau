--!strict
--[[
	Slots: where on a hero something can go. A piece names its slot by the folder it lies in (Wear/<slot>/<id>).

		{ id, page, name, icon, must?, kind, view, react }
	must     it is never empty: without it she would be bald or in her underwear
	kind     "wear" = a shape she wears, "face" = a feature the face is painted with, "fx" = an effect, "motion",
	         "stuff" = what her clothes are made of
	view     where the camera goes while one chooses
	The order is part of the short code (Look): new ones only at the end of LIST; ORDER says how they stand on the screen.
]]

export type Slot = {
	id: string,
	page: string,
	name: string,
	icon: string,
	kind: string,
	view: string,
	must: boolean?,
	number: number,
}

local function slot(
	id: string,
	page: string,
	name: string,
	icon: string,
	kind: string,
	view: string,
	must: boolean?
): Slot
	return {
		id = id,
		page = page,
		name = name,
		icon = icon,
		kind = kind,
		view = view,
		must = must,
		number = 0,
	}
end

local LIST: { Slot } = {
	-- the first four are in every look
	slot("hair", "hair", "Hair", "hair", "wear", "head", true),
	slot("top", "outfit", "Top", "shirt", "wear", "chest", true),
	slot("bottom", "outfit", "Trousers and skirts", "trousers", "wear", "legs", true),
	slot("shoes", "outfit", "Shoes", "shoe", "wear", "feet", true),
	slot("gloves", "outfit", "Gloves", "hand", "wear", "chest"),
	slot("neck", "outfit", "Scarves", "scarf", "wear", "chest"),
	slot("hat", "hair", "Hats", "hat", "wear", "head"),
	slot("ears", "hair", "Ears", "ears", "wear", "head"),
	slot("horns", "hair", "Horns", "horns", "wear", "head"),
	slot("halo", "hair", "Halos", "crown", "wear", "head"),
	slot("glasses", "face", "Glasses", "glasses", "wear", "face"),
	slot("mask", "face", "Masks", "mask", "wear", "face"),
	slot("wings", "back", "Wings", "wings", "wear", "back"),
	slot("tail", "back", "Tails", "tail", "wear", "back"),
	slot("cape", "back", "Capes", "flag", "wear", "back"),
	slot("pack", "back", "On the back", "bag", "wear", "back"),
	slot("hand", "outfit", "In the hand", "lasso", "wear", "hand"),
	slot("eyes", "face", "Eyes", "eye", "face", "face"),
	slot("pupils", "face", "Pupils", "heart", "face", "eyes"),
	slot("brows", "face", "Brows", "brow", "face", "face"),
	slot("mouth", "face", "Mouths", "mouth", "face", "face"),
	slot("marks", "face", "Marks", "star", "face", "face"),
	slot("makeup", "face", "Make-up", "drop", "face", "face"),
	slot("aura", "fx", "Auras", "aurora", "fx", "whole"),
	slot("trail", "fx", "Trails", "comet", "fx", "whole"),
	slot("steps", "fx", "Footsteps", "paw", "fx", "feet"),
	slot("entrance", "fx", "Entrances", "home", "fx", "whole"),
	slot("awakening", "fx", "Awakenings", "bolt", "fx", "whole"),
	slot("pose", "motion", "Poses", "pose", "motion", "whole"),
	slot("idle", "motion", "Standing", "hand", "motion", "whole"),
	slot("go", "motion", "Walking and running", "shoe", "motion", "whole"),
	slot("fly", "motion", "Flying", "feather", "motion", "whole"),
	slot("dance", "motion", "Dances", "note", "motion", "whole"),
	slot("fabric", "outfit", "Fabrics", "fabric", "stuff", "whole"),
	slot("friend", "back", "Companions", "friend", "wear", "friend"),
}

local Slots = { LIST = LIST, ById = {} :: { [string]: Slot }, MUST = 4 }
for number, row in LIST do
	row.number = number
	Slots.ById[row.id] = row
end

Slots.PAGES = {
	{
		id = "face",
		name = "Face",
		icon = "face",
		slots = { "eyes", "pupils", "brows", "mouth", "marks", "makeup", "glasses", "mask" },
	},
	{ id = "hair", name = "Hair", icon = "hair", slots = { "hair", "hat", "ears", "horns", "halo" } },
	{
		id = "outfit",
		name = "Outfit",
		icon = "shirt",
		slots = { "top", "bottom", "shoes", "gloves", "neck", "fabric", "hand" },
	},
	{ id = "back", name = "Wings", icon = "wings", slots = { "wings", "tail", "cape", "pack", "friend" } },
	{
		id = "fx",
		name = "Effects",
		icon = "bolt",
		slots = { "aura", "trail", "steps", "entrance", "awakening" },
	},
	{ id = "motion", name = "Motion", icon = "pose", slots = { "dance", "pose", "idle", "go", "fly" } },
	{ id = "sets", name = "Sets", icon = "crown", slots = {} :: { string } },
}

return Slots
