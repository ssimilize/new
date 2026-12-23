-- One line of pets on the real ranch, beside the player's hero: every form stands, walks, sits, sleeps, shows her own moves, evolves.
-- python tools/shot.py labs/film/line.scene.luau --strip 4   (the line stands in build/film_line.txt)
return function(s)
	local fs = s.Files or {}
	local line = fs.line or "LINE"
	local plot = s.Content.Sky.plot(1)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	home({ pets = { { line, 21 } }, jump = { line }, hours = 0.2 })
	s:Avatar(plot * CFrame.new(47, 0.1, 10) * CFrame.Angles(0, math.rad(41.7), 0))
	local C = s.Core.Critters
	local at = plot * CFrame.new(51, 0, 13) * CFrame.Angles(0, math.rad(151), 0)
	for form = FROM, TO do
		local size = ({ 2.6, 4.6, 7 })[form]
		local pet =
			C.New({ line = line, form = form, size = size, own = true, still = true, detail = "full" })
		pet:Place(at)
		s:Step(2)
		local middle = (at * CFrame.new(0, size * 0.45, -size * 0.1)).Position
		local close = CFrame.lookAt((at * CFrame.new(-size * 1.1, size * 0.7, -size * 1.9)).Position, middle)
		s:Camera(close, 40)
		s:Step(0.1)
		s:Shot(form .. " stands")
		pet:WalkTo((at * CFrame.new(0, 0, -size)).Position)
		s:Step(0.55)
		s:Shot(form .. " walks")
		pet:Stop()
		pet:Place(at)
		s:Step(0.6)
		for _, act in { "sit", "sleep", "cheer" } do
			local handle = pet:Do(act)
			s:Step(if act == "cheer" then 0.7 else 2.4)
			s:Shot(form .. " " .. act)
			handle:Stop()
			s:Step(1.2)
		end
		for _, name in pet:Tricks() do
			local handle = pet:Own(name)
			s:Step(1.3)
			s:Shot(form .. " " .. name)
			s:Step(1.2)
			s:Shot(form .. " " .. name .. " later")
			handle:Stop()
			s:Step(1)
		end
		pet:Destroy()
		s:Step(0.3)
	end
end
