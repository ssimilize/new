return function(s)
	W.open(s)
	W.bare()
	W.cam(V(0, 2, 14), V(0, 2, 0), 26)
	s:Step(1.7)
	s:Shot("a")
	for _, d in s.workspace:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("ParticleEmitter") or d:IsA("Beam") then
			print(
				d:GetFullName(),
				d.ClassName,
				if d:IsA("BasePart") then d.Size else "",
				if d:IsA("BasePart") then d.Transparency else ""
			)
		end
	end
	for _, d in s.workspace:GetDescendants() do
		if d:IsA("ParticleEmitter") or d:IsA("Beam") then
			d.Enabled = false
			d:Clear()
		end
	end
	s:Shot("b")
end
