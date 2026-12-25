-- People, seen by a child on a small phone: three lands from fifty steps, a camp: one place in the line instead of many.
--   python tools/shot.py folk/all_people --size 568x320 --strip 4 --limit 3000
return function(s)
	for index, scene in
		{
			require("./folk_seen_toon.scene"),
			require("./folk_seen_jelly.scene"),
			require("./folk_seen_plush.scene"),
			require("./folk_camp.scene"),
		}
	do
		local ok, why = pcall(scene, s)
		print(`number {index}: {if ok then "ok" else why}`)
	end
end
