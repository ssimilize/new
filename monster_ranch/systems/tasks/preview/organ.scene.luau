-- The snore organ: the sign from far, two wrong, the gold ones, the whole tune. python tools/shot.py tasks/organ --strip 4 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local Plan = require(s.game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Organ)
	local f = Film.new(s, { task = "snore_meadow", at = { 0, 100 }, size = 1, lights = 3, sight = 300 })
	s:Step(1.3)
	s:Shot("four snore, from 100 studs")
	f:Go(0, 24)
	s:Step(1.1)
	s:Shot("near: all wrong or nearly")
	-- does the next slide of the hint; how many are still wrong
	local function slide(): number
		local plan = Plan.make(f:Now().seed, "toon")
		local hint = f.real.Tasks:Hint(s.player, "snore_meadow")
		if hint.key then
			f:Slide(hint.key, hint.to)
		end
		s:Step(0.6)
		local wrong = 0
		for n, key in f:Now().keys do
			wrong += if f.real.Big:Size(key) ~= plan.wanted[n] then 1 else 0
		end
		return wrong
	end
	for _ = 1, 4 do
		if slide() <= 2 then
			break
		end
	end
	s:Step(0.35)
	s:Shot("two gold, two squeak")
	f:Look({ 26, 18, 30 }, { -6, 5, -22 }, 60)
	s:Step(0.55)
	s:Shot("from the side")
	f:Eyes()
	for _ = 1, 4 do
		if slide() <= 0 then
			break
		end
	end
	s:Step(1.3)
	s:Shot("all right: the whole tune")
	s:Step(2.2)
	s:Shot("the bubbles rise")
	s:Step(2.3)
	s:Shot("they turn over")
	s:Step(2.5)
	s:Shot("and sleep on")
end
