-- The board of the twelve rules and the neck stretch: one place in the line instead of two.
--   python tools/shot.py folk/all_signs --size 568x320 --strip 4 --limit 3000
return function(s)
	for index, scene in
		{
			require("./folk_rules.scene"),
			require("./folk_neck.scene"),
		}
	do
		local ok, why = pcall(scene, s)
		print(`number {index}: {if ok then "ok" else why}`)
	end
end
