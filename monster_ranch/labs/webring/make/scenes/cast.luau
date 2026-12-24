return function(s)
	W.open(s)
	W.bare()
	for k, id in ARGS do
		for f = 1, 4 do
			local size = ({ 2, 2.8, 3.8, 5.2 })[f]
			W.pet(
				id,
				f,
				size,
				CFrame.new(({ -9, -5.5, -0.5, 7 })[f] + (k - 1) % 2 * 24, 0, 0)
					* CFrame.Angles(0, pi + 0.6, 0)
			)
		end
		if k % 2 == 0 or k == #ARGS then
			W.run(1.2)
			W.cam(V(12, 3, 34), V(12, 2.6, 0), 27)
			W.run(0.1)
			s:Shot(id)
			for _, p in s.Core.Critters.List() do
				p:Destroy()
			end
			W.run(0.1)
		end
	end
end
