--# selene: allow(unused_variable)
-- She sits, lies and eats on the ground of the ranch: close, and as the player sees it. python tools/shot.py ranch/ranch_rest --strip 2
return function(s)
	local plot = s.Content.Sky.plot(1)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local c, h, player, Ranch = home({ pets = { { "staticat", 21 } }, jump = { "staticat" }, hours = 0.2 })
	s:Avatar(plot * CFrame.new(47, 0.1, 10) * CFrame.Angles(0, math.rad(41.7), 0))
	local C = s.Core.Critters
	local at = plot * CFrame.new(52.4, 0, 9.2) * CFrame.Angles(0, math.rad(151), 0) -- beside the player, seen from the side
	local pet = C.New({ line = "staticat", form = 3, size = 5.4, own = true, still = true, detail = "full" })
	pet:Place(at)
	s:Camera(Ranch.View(plot), 70)
	s:Step(2)
	C.World.sparks:Ready("staticat")
	s:Step(1)
	local middle = at.Position + Vector3.new(0, 2.1, 0)
	local close = CFrame.lookAt(middle + plot:VectorToWorldSpace(Vector3.new(7.3, 0.5, 8.2)), middle)
	for _, act in { "sit", "lie", "eat" } do
		local handle = if act == "eat" then pet:Own("eat") else pet:Do(act)
		s:Camera(close, 40)
		s:Step(if act == "eat" then 0.84 / (pet.pace * pet.mood.quick) else 2.6)
		s:Shot(act .. ", close")
		s:Camera(Ranch.View(plot), 70)
		s:Step(0.05)
		s:Shot(act .. ", as the player sees it")
		handle:Stop()
		s:Step(1.6)
	end
end
