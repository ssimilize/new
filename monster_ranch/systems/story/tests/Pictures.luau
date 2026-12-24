-- Pictures out of the first minute, for scenes: Pictures(s, rows)
-- rows = { phase, seconds, name, the silhouette that was tapped just before? }; at the lake the seconds count from where she wades in.
-- The whole film in one scene takes longer than a run may last on a full PC, so first and thief share it.
return function(s, PICTURES: { any })
	local g = require("./Ground")(s)
	for _, row in PICTURES do
		if row[4] then
			g.to(row[1], row[2] - 0.8)
			s.kernel:Get("Big"):Tap(row[4])
		end
		if row[1] == "lake" then
			local reel = g.story:Reel()
			g.till(function()
				return (reel.wade or 0) >= row[2]
			end, 40)
			g.shot(row[3])
		elseif g.to(row[1], row[2]) then
			g.shot(row[3])
		end
	end
end
