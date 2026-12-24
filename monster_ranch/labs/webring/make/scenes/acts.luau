return function(s)
	W.open(s)
	W.bare()
	local C = s.Core.Critters
	local line, form = ARGS[1], tonumber(ARGS[2])
	local list = {
		{ "idle", { 1 } },
		{ "cheer", { 0.2, 0.5, 0.8, 1.1, 1.5 } },
		{ "pet", { 0.3, 0.8, 1.4 } },
		{ "shove", { 0.18, 0.3, 0.42, 0.6 } },
		{ "bump", { 0.08, 0.2, 0.5, 0.9 } },
		{ "tumble", { 0.2, 0.5, 0.95, 1.4, 1.7 } },
		{ "shake", { 0.3, 0.6 } },
		{ "fall", { 0.4, 0.8 } },
		{ "sit", { 1 } },
		{ "lie", { 1 } },
		{ "roll", { 0.4, 0.7, 1.0 } },
		{ "proud", { 0.6, 1.0 } },
		{ "peek", { 0.6, 1.5 } },
		{ "shiver", { 0.5 } },
		{ "hop", { 0.12, 0.3, 0.45 } },
		{ "dance", { 0.3, 0.6, 0.9, 1.2 } },
		{ "sleep", { 1.5 } },
		{ "sneeze", { 0.6, 0.88, 1.05 } },
		{ "shy", { 0.8 } },
		{ "stretch", { 0.8 } },
	}
	local cell = 0
	for _, row in list do
		for _, t in row[2] do
			local pet = C.New({
				line = line,
				form = form,
				size = 3,
				still = true,
				detail = "full",
				own = true,
				quiet = true,
			})
			pet:Place(CFrame.new((cell % 10) * 6.4, 0, 0) * CFrame.Angles(0, pi + 0.5, 0))
			s:Step(0.7)
			if row[1] ~= "idle" then
				pet:Do(row[1])
			end
			s:Step(t)
			W.cam(V((cell % 10) * 6.4, 1.6, 14), V((cell % 10) * 6.4, 1.9, 0), 26)
			s:Shot(row[1] .. " " .. t)
			pet:Destroy()
			cell += 1
		end
	end
end
