-- everything of some kits in rows, each at one height
local PAGES = {
	{
		"toon/cottage",
		"toon/street",
		"toon/mill",
		"toon/treehouse",
		"toon/grove",
		"toon/leaf",
		"toon/lolly",
		"toon/roots",
		"toon/stalk",
		"toon/grandpa",
		"toon/land",
		"toon/sleeper",
		"toon/downs_far",
		"toon/mown",
		"toon/flowers",
		"toon/patch",
		"toon/isle_root",
		"toon/fence",
		"toon/pond",
		"toon/snail",
		"toon/sunflower",
		"toon/bale",
		"toon/hill",
		"toon/decor_tree",
	},
	{
		"toon/decor_snail",
		"toon/daisies",
		"toon/lantern",
		"toon/turf",
		"toon/lawn",
		"toon/quilt",
		"toon/monument",
		"toon/gate",
		"toon/dog",
		"toon/plaza",
		"toon/puffy",
		"toon/river",
		"toon/brook",
		"toon/field",
		"toon/engine",
		"toon/wagon",
		"toon/mole",
		"toon/molehill",
		"toon/scarecrow",
		"toon/sprinkler",
		"toon/bunting",
		"toon/rainbow",
		"toon/frog_king",
		"toon/paths",
	},
	{
		"fluff/knoll",
		"fluff/tree",
		"fluff/decor_igloo",
		"fluff/yeti",
		"fluff/beast",
		"painted/tree",
		"painted/isle",
		"painted/trunk",
		"painted/decor_sunflower",
		"painted/palette",
		"painted/decor_can",
		"painted/bear",
		"jelly/isle_cake",
		"jelly/lolly",
		"jelly/pudding",
		"jelly/bear",
		"jelly/cane",
		"jelly/medusa",
		"plush/hill",
		"plush/tree",
		"plush/bear",
		"plush/spool",
		"plush/quilt",
		"plush/decor_fort",
	},
	{
		"moon/isle_crater",
		"moon/station",
		"moon/rocket",
		"moon/biscuit",
		"moon/crystals",
		"moon/rock",
		"film/street",
		"film/hut",
		"film/reel",
		"film/house_cinema",
		"film/house_clock",
		"film/projector",
		"clay/mesa",
		"clay/hoodoo",
		"clay/cactus",
		"clay/pots",
		"clay/isle_arch",
		"clay/tree",
		"foil/isle_tent",
		"foil/balloon",
		"foil/wheel",
		"foil/decor_ferris",
		"foil/lion",
		"foil/king_cat",
	},
	{
		"meadow/hill",
		"meadow/mountain",
		"meadow/house",
		"meadow/pond",
		"meadow/isle",
		"meadow/arch",
		"meadow/turf",
		"meadow/mill",
		"sugar/castle",
		"sugar/hill",
		"sugar/cupcake",
		"sugar/rainbow",
		"sugar/cake",
		"sugar/tier",
		"castle/castle",
		"castle/moon_asleep",
		"castle/fir",
		"shrine/gate",
		"shrine/isle",
		"shrine/moon",
		"pixel/village",
		"pixel/hill",
		"toys/house",
		"toys/horse",
	},
}
return function(s)
	W.open(s)
	W.part(V(900, 1, 900), CFrame.new(0, -400.5, 0), W.hex(0x9fc7a0))
	for page, names in PAGES do
		local have = {}
		for _, n in names do
			if W.Kit:_all()[n] then
				table.insert(have, n)
			else
				print("no " .. n)
			end
		end
		names = have
		s.Core.World.Kit:Ready(names, 200)
		local made = {}
		for i, name in names do
			if not W.Kit:_all()[name] then
				print("no " .. name)
				continue
			end
			local x, z = ((i - 1) % 6) * 20 - 50, ((i - 1) // 6)
			local thing = W.Kit:Put(name, CFrame.new(0, 0, 0))
			local cf, size
			if thing:IsA("Model") then
				cf, size = thing:GetBoundingBox()
			else
				cf, size = thing.CFrame, thing.Size
			end
			local big = max(size.X, size.Y * 1.1, size.Z)
			W.Kit:Drop(thing)
			local k = 15 / big
			thing =
				W.Kit:Put(name, CFrame.new(x - cf.X * k, 36 - z * 17 - cf.Y * k, -cf.Z * k), { scale = k })
			table.insert(made, thing)
			print(
				string.format("%d %s %d x %d x %d low %d", i, name, size.X, size.Y, size.Z, cf.Y - size.Y / 2)
			)
		end
		s:Camera(CFrame.lookAt(V(0, 40, 120), V(0, 10, 0)), 36)
		s:Step(0.2)
		s:Shot("p" .. page)
		for _, t in made do
			W.Kit:Drop(t)
		end
	end
end
