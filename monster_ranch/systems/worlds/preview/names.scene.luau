-- The names of all worlds as they stand in the sky: a new one, a known one, the longest. python tools/shot.py worlds/names --strip 4 --size 568x320
return function(s)
	local out
	s:Play({ systems = { "pets", "worlds" }, clients = { "worlds" } }, function(c)
		out = c
	end)
	local Banner = out:require(out.systems:FindFirstChild("Worlds").Banner)
	local kernel = out.kernel
	local ctx = {
		UI = s.Core.UI,
		Prefs = kernel.Prefs,
		Player = kernel.Player or game.Players.LocalPlayer,
		World = s.Core.World,
	}
	s:Camera(CFrame.lookAt(Vector3.new(0, 600, 0), Vector3.new(0, 700, -100)), 70)
	for place = 1, 9 do
		Banner.Big(ctx, place, 1)
		s:Step(1.2)
		s:Shot("new " .. place)
	end
	for _, place in { 1, 5, 7 } do
		Banner.Small(ctx, place)
		s:Step(0.7)
		s:Shot("known " .. place)
	end
end
