-- The way under the dog, through the lining and through the straw. python tools/shot.py tasks/through --strip 4 --size 568x320 --limit 900
return function(s)
	local Film = require("../tests/Film")
	local Plan = require(s.game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Through)
	for _, id in { "under_the_dog", "zip", "under_candy" } do
		local f = Film.new(s, { task = id, at = { 4, 20 }, size = 0, lights = 1 })
		local Mount = f.real.Mount
		if id == "under_the_dog" then
			s:Shot("light that beats in a small round hole")
		end
		f:Eyes()
		f:Ask()
		s:Step(1.2)
		local base = f:View().way.base
		local function to(ahead, right)
			local at = base * Vector3.new(right or 0, 0, ahead)
			Mount:Put(
				s.player,
				at.X,
				-240,
				at.Z,
				"film",
				f:View().place.turn and f:View().place.turn + math.pi or math.pi
			)
			s:Step(0.5)
		end
		s:Shot("inside")
		local lost = f:Now().lost
		to(lost.z - 7, lost.x * 0.5)
		s:Shot("something lies there")
		to(Plan.hollow(1))
		for _ = 1, 60 do
			if f:View().way.rolls[2].lean > 0.95 then
				break
			end
			s:Step(0.1)
		end
		s:Shot("they lean in")
		to(Plan.hollow(2))
		to(Plan.hollow(3))
		to(Plan.hollow(4))
		s:Shot("light from the other side")
		to(Plan.END + 3)
		s:Step(0.5)
		s:Shot("out, far away")
	end
end
