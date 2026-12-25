-- The board of the rules and the neck stretch, the champions face to face, and what comes to a ranch: thoughts over heads and the goose: one place in the line instead of many.
--   python tools/shot.py folk/all_home --size 568x320 --strip 4 --limit 3000
return function(s)
	for index, scene in
		{
			require("./folk_rules.scene"),
			require("./folk_neck.scene"),
			require("./folk_meet.scene"),
			require("../../village/preview/thoughts.scene"),
			require("../../village/preview/goose.scene"),
		}
	do
		local ok, why = pcall(scene, s)
		print(`number {index}: {if ok then "ok" else why}`)
	end
end
