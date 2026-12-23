-- Every piece of decor of this world, three at a time. python tools/shot.py decor/decor_lantern --strip 3 --size 1136x640
return function(s)
	local shared = game:GetService("ReplicatedStorage")
	require(shared.Systems.Decor.Gallery)(s, "lantern")
end
