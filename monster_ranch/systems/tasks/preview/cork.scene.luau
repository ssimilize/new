-- The giant in the burrow. python tools/shot.py tasks/cork --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local Plan = require(s.game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Cork)
	local f = Film.new(s, { task = "stuck_giant", at = { 14, 74 }, size = 1, lights = 3 })
	s:Step(2)
	s:Shot("a bottom looks out of a hill")
	f:Look({ -30, 16, -78 }, { 0, 6, -40 }, 50)
	s:Shot("and behind it a nose")
	f:Eyes()
	f:Size(2)
	f:Go(0, Plan.STAND)
	s:Step(1)
	f:Ask()
	s:Step(1.2)
	local seen: { [string]: boolean } = {}
	local function once(name: string, words: string)
		if not seen[name] then
			seen[name] = true
			s:Shot(words)
		end
	end
	local wrong = true -- the first time she does not let go
	for _ = 1, 400 do
		local view = f:View()
		if view.done then
			break
		end
		local _, out, share = Plan.at(view.plan, view.shelf.Now() - f:Now().at)
		if view.mine then
			local pull = out and share < 0.85 or wrong and (out or view.bump <= 0)
			if view.bump > 0 then
				wrong = false
			end
			f.real:Run(function()
				view:_hold(pull)
			end)
		end
		s:Step(0.1)
		if out and view.finger and share > 0.5 then
			once("pull", "thin: pull")
		elseif view.bump > 0.4 then
			once("bump", "thick: he pulls her back")
		elseif f:Now().out >= 3 then
			once("half", "half way")
		end
	end
	s:Step(0.55)
	s:Shot("like a cork")
	s:Step(1.8)
	s:Shot("and what he had been lying on")
end
