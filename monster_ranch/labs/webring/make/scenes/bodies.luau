-- One monster in all four bodies, all frames of the toy. ARGS: line, then for each body: eye height, distance, middle (in body heights), angle
return function(s)
	W.open(s)
	W.bare()
	local C = s.Core.Critters
	local line = ARGS[1]
	local SIZE = 3
	-- name, act, seconds into it, turn away from us
	local list = {
		{ "stand", nil, 1, 0.5 },
		{ "blink", "pet", 0.3, 0.5 },
		{ "win1", "cheer", 0.8, 0.35 },
		{ "win2", "cheer", 1.1, 0.35 },
		{ "win3", "cheer", 1.5, 0.35 },
		{ "wind", "shove", 0.18, 0.85 },
		{ "hit", "shove", 0.42, 0.85 },
		{ "yell", "bump", 0.08, 0.6 },
		{ "ouch", "sneeze", 0.88, 0.5 },
		{ "shock", "sneeze", 1.05, 0.5 },
		{ "dizzy1", "bump", 0.5, 0.4 },
		{ "dizzy2", "bump", 0.9, 0.4 },
		{ "laugh1", "roll", 0.7, 0.4 },
		{ "laugh2", "roll", 1.0, 0.4 },
		{ "giggle", "stretch", 0.8, 0.45 },
		{ "sneak", "lie", 1, 0.8 },
		{ "air", "fall", 0.4, 0.7 },
	}
	for form = 1, 4 do
		local eye, far, mid, fov =
			tonumber(ARGS[form * 4 - 2]),
			tonumber(ARGS[form * 4 - 1]),
			tonumber(ARGS[form * 4]),
			tonumber(ARGS[form * 4 + 1])
		for _, row in list do
			local pet = C.New({
				line = line,
				form = form,
				size = SIZE,
				still = true,
				detail = "full",
				own = true,
				quiet = true,
			})
			pet:Place(CFrame.Angles(0, pi + row[4], 0))
			if not row[2] or row[1] == "sneak" then
				pet:LookAt(if form == 1 then V(5, 7, 8) elseif form == 4 then V(5, -1, 11) else V(6, 2.4, 10))
			end
			W.cam(V(0, eye * SIZE, far * SIZE), V(0, mid * SIZE, 0), fov)
			s:Step(0.7)
			if row[2] then
				pet:Do(row[2])
			end
			s:Step(row[3])
			s:Shot(row[1])
			pet:Destroy()
		end
	end
end
