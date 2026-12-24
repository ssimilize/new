--[[
	Limits: how many bodies a device shows and how much memory their meshes and pictures may take, by Prefs.Quality (1 = a weak
	phone, 3 = a PC). The numbers and where they come from: README.md, "What is loaded when".

		full, light     bodies at once; light = few triangles, small picture
		mb              all workshop bodies together, computed (Meshes:Weight). Above it nobody new gets a full body and what
		                nobody wears goes at once
		crowd           light bodies when it is crowded (init, World:_crowded); without it there is no such rule
		named           full bodies then: the own three, a woken hill, whoever is fought, three ridden ones
		keep, idle      so many unworn bodies stay, the others go after `idle` seconds
]]

return {
	-- The old game: one ranch with up to twenty own pets.
	sky = {
		{ full = 9, light = 6, mb = 85, keep = 10, idle = 60 },
		{ full = 15, light = 10, mb = 130, keep = 10, idle = 60 },
		{ full = 20, light = 12, mb = 165, keep = 10, idle = 60 },
	},
	-- The open world: herds, seen from further away, and new families all the time.
	wild = {
		{ full = 4, light = 14, crowd = 100, named = 8, mb = 50, keep = 4, idle = 20 },
		{ full = 8, light = 22, mb = 110, keep = 8, idle = 40 },
		{ full = 12, light = 26, mb = 160, keep = 10, idle = 60 },
	},
}
