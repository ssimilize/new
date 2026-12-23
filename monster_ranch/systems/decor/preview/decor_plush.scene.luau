-- Every piece of decor of this world, three at a time. python tools/shot.py decor/decor_plush --strip 3 --size 1136x640
return function(s)
	local shared = game:GetService("ReplicatedStorage")
	require(shared.Systems.Decor.Gallery)(s, "plush")
end
