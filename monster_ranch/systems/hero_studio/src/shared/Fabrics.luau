--!strict
--[[
	Fabrics: what her clothes are made of. Rows for packages/Wear/Stuff: the same jacket in stripes, of gold, of the night sky.
		{ id, slot = "fabric", name, icon, tier, way? }
	Worn as one piece of the slot "fabric" for all she wears, or given to a single piece with colours of its own
	(look.paint[slot].fabric). Quiet ones everybody has; the loud ones cost hearts of the ranch or come with the book.
]]

local function row(id: string, name: string, tier: number, icon: string, book: number?): any
	return {
		id = id,
		slot = "fabric",
		name = name,
		icon = icon,
		tier = tier,
		way = if book then { kind = "book", n = book } else nil,
	}
end

return {
	List = {
		row("stripes", "Stripes", 1, "fabric"),
		row("dots", "Polka dots", 1, "fabric"),
		row("checks", "Picnic checks", 1, "fabric"),
		row("stars", "Starry print", 2, "star"),
		row("hearts", "Full of hearts", 2, "heart"),
		row("paws", "Paw prints", 2, "paw", 25),
		row("rainbow", "Over the rainbow", 3, "aurora"),
		row("patchwork", "Patchwork", 3, "fabric", 35),
		row("comic", "Comic ink", 3, "bolt"),
		row("candy", "Hard candy", 3, "candy"),
		row("silver", "Liquid silver", 4, "drop", 55),
		row("beetle", "Beetle shell", 4, "gem"),
		row("ice", "Frozen solid", 4, "snow", 75),
		row("lava", "Hot lava", 4, "flame"),
		row("gold", "Solid gold", 5, "crown"),
		row("holo", "Holo foil", 5, "gem", 100),
		row("galaxy", "Made of night", 5, "moon", 120),
	} :: { any },
}
