-- What comes to a ranch: thoughts over heads, the goose, an egg on her back, a hatching, the bath, and the Baron: one place in the line instead of many.
--   python tools/shot.py folk/all_home --size 568x320 --strip 4 --limit 3000
return function(s)
	for index, scene in
		{
			require("../../village/preview/thoughts.scene"),
			require("../../village/preview/goose.scene"),
			require("../../nests/preview/nests_back.scene"),
			require("../../nests/preview/nests_hatch_a.scene"),
			require("../../stowaway/preview/bath.scene"),
			require("./folk_baron.scene"),
		}
	do
		local ok, why = pcall(scene, s)
		print(`number {index}: {if ok then "ok" else why}`)
	end
end
