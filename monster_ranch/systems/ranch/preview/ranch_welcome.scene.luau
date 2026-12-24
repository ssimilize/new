-- The first arrival of a session: from Big Mama back over the meadow to the player; a poor and a rich ranch.
-- python tools/shot.py ranch/ranch_welcome --strip 5
return function(s)
	local plot = s.Content.Sky.plot(1)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local lines, pages = {}, {}
	for index, line in s.Content.Lines.List do
		if index <= 27 then
			lines[#lines + 1] = { line.id, 40 * 1.9 ^ (index % 14), 1 + index % 4 }
		end
	end
	for place = 1, 9 do
		pages[place] = place
	end
	local jump = { lines[1][1], lines[2][1], lines[3][1] }
	local _, _, _, Ranch =
		home({ pets = lines, jump = jump, jar = 48000, pages = pages, open = 9, hours = 6, wait = 2 })
	s:Avatar(plot * CFrame.new(47, 0.1, 10) * CFrame.Angles(0, math.rad(51.9), 0))
	for _, u in { 0, 0.35, 0.55, 0.75, 1 } do
		s:Camera(Ranch.Glide(plot, u), 70)
		s:Step(0.4)
		s:Shot("welcome " .. u)
	end
end
