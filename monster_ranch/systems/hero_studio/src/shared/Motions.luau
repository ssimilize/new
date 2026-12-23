--!strict
--[[
	Motions: how she shows herself. A pose is one of packages/Wear/Poses; it is held in the studio, on the stage of the plaza, on
	photos and when somebody taps the hero. Every tenth piece in the book pays the next one.
		{ id, slot = "pose" | "idle", name, icon, tier, way? }
]]
local function pose(id: string, name: string, icon: string, tier: number, way: any?): any
	return { id = id, slot = "pose", name = name, icon = icon, tier = tier, way = way }
end

return {
	List = {
		{ id = "stand", slot = "idle", name = "Easy", icon = "hand", tier = 1 },
		pose("star", "Star jump", "star", 1),
		pose("cheer", "Hooray!", "trophy", 1),
		pose("wave", "Hello there", "hand", 1),
		pose("power", "Full power", "bolt", 2, { kind = "book", n = 10 }),
		pose("float", "Light as air", "cloud", 3, { kind = "book", n = 20 }),
		pose("gather", "Deep breath", "ring", 3, { kind = "book", n = 30 }),
	} :: { any },
}
