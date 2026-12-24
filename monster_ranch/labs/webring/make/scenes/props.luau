-- Things that stand in front of the meadow, each alone on nothing, from low down.
return function(s)
	W.open(s)
	W.bare()
	W.tufts()
	for _, row in
		{
			{ "toon/wp_tuft", 3, 1.6 },
			{ "toon/daisies", 3.4, 1.4 },
			{ "toon/daisies_pink", 3.4, 1.4 },
			{ "toon/lolly", 26, 13 },
			{ "toon/hat_mushroom", 4, 1.4 },
		}
	do
		W.names = { row[1] }
		local thing = W.put(row[1], 0, 0, 0, 20)
		W.ready()
		W.run(0.4)
		W.cam(V(0, row[3] * 0.6, row[2] * 1.9), V(0, row[3], 0), 34)
		W.run(0.1)
		s:Shot(row[1])
		thing:Destroy()
	end
end
